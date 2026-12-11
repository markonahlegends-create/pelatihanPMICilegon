import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'
const appOrigin = Deno.env.get('APP_ORIGIN') ?? 'https://pelatihan-pmi-cilegon-markonahlegends-2875s-projects.vercel.app'
const cors = { 'Access-Control-Allow-Origin': appOrigin, 'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type', 'Access-Control-Allow-Methods': 'POST, OPTIONS' }
Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: cors })
  if (req.method !== 'POST') return Response.json({ error: 'Method not allowed' }, { status: 405, headers: cors })
  const url = Deno.env.get('SUPABASE_URL')!, anon = Deno.env.get('SUPABASE_ANON_KEY')!, service = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!
  const auth = req.headers.get('Authorization') ?? ''
  const callerClient = createClient(url, anon, { global: { headers: { Authorization: auth } } }), admin = createClient(url, service)
  const { data: { user }, error } = await callerClient.auth.getUser()
  if (error || !user) return Response.json({ error: 'Masuk terlebih dahulu.' }, { status: 401, headers: cors })
  if (user.email?.toLowerCase() !== 'diklatpmikotacilegon@gmail.com') return Response.json({ error: 'Email ini bukan email admin awal yang diizinkan.' }, { status: 403, headers: cors })
  const { count, error: countError } = await admin.from('profiles').select('id', { count: 'exact', head: true }).eq('role', 'admin').eq('active', true)
  if (countError) return Response.json({ error: countError.message }, { status: 500, headers: cors })
  if ((count ?? 0) > 0) return Response.json({ error: 'Admin sudah disiapkan; bootstrap awal ditutup.' }, { status: 409, headers: cors })
  const fullName = String(user.user_metadata?.full_name ?? 'Admin PMI Kota Cilegon')
  const { error: writeError } = await admin.from('profiles').upsert({ id: user.id, full_name: fullName, role: 'admin', active: true })
  if (writeError) return Response.json({ error: writeError.message }, { status: 500, headers: cors })
  return Response.json({ ok: true }, { headers: cors })
})
