import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'

const appOrigin = Deno.env.get('APP_ORIGIN') ?? 'https://pelatihan-pmi-cilegon-markonahlegends-2875s-projects.vercel.app'
const cors = {
  'Access-Control-Allow-Origin': appOrigin,
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
}
const worksheetKeys = new Set(['free_test', 'daily_test', 'post_test', 'kap', 'daily_final', 'attitude', 'transcript'])

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: cors })
  if (req.method !== 'POST') return Response.json({ error: 'Method not allowed' }, { status: 405, headers: cors })

  const url = Deno.env.get('SUPABASE_URL')!
  const serviceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!
  const authHeader = req.headers.get('Authorization') ?? ''
  const callerClient = createClient(url, Deno.env.get('SUPABASE_ANON_KEY')!, { global: { headers: { Authorization: authHeader } } })
  const adminClient = createClient(url, serviceKey)
  const { data: { user: caller }, error: authError } = await callerClient.auth.getUser()
  if (authError || !caller) return Response.json({ error: 'Authentication required' }, { status: 401, headers: cors })

  // Existing profile role is authoritative; never trust role data supplied by the browser.
  const { data: profile } = await adminClient.from('profiles').select('role,active').eq('id', caller.id).maybeSingle()
  if (!profile || profile.role !== 'admin' || profile.active !== true) {
    return Response.json({ error: 'Administrator permission required' }, { status: 403, headers: cors })
  }

  let payload: { email?: string; full_name?: string; worksheet_key?: string }
  try { payload = await req.json() } catch { return Response.json({ error: 'Invalid JSON' }, { status: 400, headers: cors }) }
  const email = payload.email?.trim().toLowerCase()
  const fullName = payload.full_name?.trim()
  const worksheet = payload.worksheet_key
  if (!email || !fullName || !worksheet || !worksheetKeys.has(worksheet)) {
    return Response.json({ error: 'Nama, email, dan satu worksheet yang valid wajib diisi' }, { status: 400, headers: cors })
  }

  const { error: inviteError } = await adminClient.from('worksheet_invites').upsert({
    email, full_name: fullName, worksheet_key: worksheet, invited_by: caller.id,
  }, { onConflict: 'email' })
  if (inviteError) return Response.json({ error: inviteError.message }, { status: 400, headers: cors })

  const { data: invited, error } = await adminClient.auth.admin.inviteUserByEmail(email, {
    data: { full_name: fullName },
    redirectTo: Deno.env.get('APP_ORIGIN') ?? 'https://pelatihan-pmi-cilegon-markonahlegends-2875s-projects.vercel.app',
  })
  if (error) return Response.json({ error: error.message }, { status: 400, headers: cors })
  if (!invited.user) return Response.json({ error: 'Undangan dikirim, tetapi ID pengguna belum tersedia.' }, { status: 202, headers: cors })
  const { error: profileError } = await adminClient.from('profiles').upsert({
    id: invited.user.id, full_name: fullName, role: 'assessor', active: true,
  })
  if (profileError) return Response.json({ error: `Undangan terkirim; profil belum tersimpan: ${profileError.message}` }, { status: 500, headers: cors })
  const { error: accessError } = await adminClient.from('worksheet_access').upsert({
    user_id: invited.user.id, worksheet_key: worksheet, full_name: fullName, active: true, granted_by: caller.id,
  })
  if (accessError) return Response.json({ error: `Undangan terkirim; akses worksheet belum tersimpan: ${accessError.message}` }, { status: 500, headers: cors })
  return Response.json({ ok: true, email, worksheet_key: worksheet }, { headers: cors })
})
