-- Additive-only access model for one worksheet per assessor account.
-- Does not alter/delete existing application tables or Supabase Auth settings.
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  role text not null default 'assessor' check (role in ('admin','assessor')),
  active boolean not null default true,
  created_at timestamptz not null default now()
);
alter table public.profiles enable row level security;
revoke all on public.profiles from anon, authenticated;
grant select on public.profiles to authenticated;
create policy "users read own profile" on public.profiles for select to authenticated using (id=auth.uid());

create table if not exists public.worksheet_invites (
  id uuid primary key default gen_random_uuid(),
  email text not null,
  full_name text not null,
  worksheet_key text not null check (worksheet_key in ('free_test','daily_test','post_test','kap','daily_final','attitude','transcript')),
  invited_by uuid not null references auth.users(id),
  created_at timestamptz not null default now(),
  unique (email)
);

create table if not exists public.worksheet_access (
  user_id uuid primary key references auth.users(id) on delete cascade,
  worksheet_key text not null check (worksheet_key in ('free_test','daily_test','post_test','kap','daily_final','attitude','transcript')),
  full_name text not null,
  active boolean not null default true,
  granted_by uuid references auth.users(id),
  created_at timestamptz not null default now()
);

alter table public.worksheet_invites enable row level security;
alter table public.worksheet_access enable row level security;
revoke all on public.worksheet_invites from anon, authenticated;
revoke all on public.worksheet_access from anon, authenticated;
-- Only signed-in users may read their own worksheet assignment; all writes are service-role-only.
grant select on public.worksheet_access to authenticated;
create policy "assessors read own worksheet access" on public.worksheet_access
 for select to authenticated using (user_id = auth.uid());

create or replace function public.is_worksheet_assessor()
returns boolean language sql stable security definer set search_path = public
as $$ select exists(select 1 from public.worksheet_access where user_id=auth.uid() and active) $$;

-- Restrict assessors to one worksheet's route in the UI. Data-table RLS for scoring data
-- must be added alongside each worksheet's persistence mapping before production scores are stored.
comment on table public.worksheet_access is 'Exactly one active worksheet assignment per user. Writes are restricted to trusted server/service-role functions.';
comment on table public.worksheet_invites is 'Invitation audit/preparation records; only service role may access.';
