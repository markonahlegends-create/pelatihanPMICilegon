-- Pelatihan PMI Cilegon — initial relational schema
-- Run in Supabase SQL Editor after creating a project. Admin-managed data; Auth users are staff.
create extension if not exists pgcrypto;
create type public.app_role as enum ('admin','manager','facilitator','viewer');
create type public.training_status as enum ('draft','preparation','ongoing','completed','cancelled');
create table public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 full_name text not null,
 role public.app_role not null default 'viewer',
 active boolean not null default true,
 created_at timestamptz not null default now()
);
create table public.trainings (
 id uuid primary key default gen_random_uuid(),
 code text unique not null,
 title text not null,
 category text,
 description text,
 objectives text,
 legal_basis text,
 venue text,
 starts_on date,
 ends_on date,
 capacity integer not null default 30 check(capacity > 0),
 status public.training_status not null default 'draft',
 created_by uuid references public.profiles(id),
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now(),
 check(ends_on is null or starts_on is null or ends_on >= starts_on)
);
create table public.participants (
 id uuid primary key default gen_random_uuid(),
 full_name text not null,
 gender text check(gender in ('L','P')),
 pin text,
 birth_place text,
 birth_date date,
 address text,
 phone text,
 email text,
 education text,
 organization text,
 position text,
 pmi_active_since date,
 motivation text,
 commitment_agreed boolean,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
alter table public.participants add column if not exists pin text;
create table public.training_participants (
 id uuid primary key default gen_random_uuid(),
 training_id uuid not null references public.trainings(id) on delete cascade,
 participant_id uuid not null references public.participants(id) on delete restrict,
 attendance_status text not null default 'registered' check(attendance_status in ('registered','accepted','declined','completed')),
 certificate_number text,
 unique(training_id, participant_id)
);
create table public.staff_directory (
 id uuid primary key default gen_random_uuid(),
 full_name text not null,
 role_title text not null check(role_title in ('facilitator','committee')),
 organization text,
 contact_email text,
 created_at timestamptz not null default now()
);
create table public.training_staff (
 training_id uuid not null references public.trainings(id) on delete cascade,
 staff_id uuid not null references public.staff_directory(id) on delete cascade,
 assigned_topic text,
 primary key(training_id,staff_id)
);
create table public.training_sessions (
 id uuid primary key default gen_random_uuid(),
 training_id uuid not null references public.trainings(id) on delete cascade,
 session_date date not null,
 title text not null,
 start_time time,
 end_time time,
 method text,
 process_notes text,
 observation_notes text,
 facilitator_id uuid references public.staff_directory(id) on delete set null
);
create table public.attendance (
 session_id uuid not null references public.training_sessions(id) on delete cascade,
 participant_id uuid not null references public.participants(id) on delete cascade,
 present boolean not null default false,
 note text,
 recorded_by uuid references public.profiles(id),
 primary key(session_id,participant_id)
);
-- Editable rules per training; defaults reflect supplied workbook and are not hard-coded in client.
create table public.scoring_rules (
 training_id uuid primary key references public.trainings(id) on delete cascade,
 knowledge_weight numeric(5,2) not null default 40 check(knowledge_weight between 0 and 100),
 attitude_weight numeric(5,2) not null default 20 check(attitude_weight between 0 and 100),
 skill_weight numeric(5,2) not null default 40 check(skill_weight between 0 and 100),
 pass_mark numeric(5,2) not null default 75 check(pass_mark between 0 and 100),
 updated_by uuid references public.profiles(id),
 updated_at timestamptz not null default now(),
 check(knowledge_weight + attitude_weight + skill_weight = 100)
);
create table public.assessments (
 id uuid primary key default gen_random_uuid(),
 training_id uuid not null references public.trainings(id) on delete cascade,
 participant_id uuid not null references public.participants(id) on delete cascade,
 assessment_type text not null check(assessment_type in ('pre_test','post_test','knowledge','attitude','skill','daily')),
 label text,
 assessed_on date,
 score numeric(5,2) check(score between 0 and 100),
 notes text,
 entered_by uuid references public.profiles(id),
 created_at timestamptz not null default now()
);
create table public.evaluation_questions (
 id uuid primary key default gen_random_uuid(),
 training_id uuid not null references public.trainings(id) on delete cascade,
 stage text not null check(stage in ('daily','final','behavioral')),
 prompt text not null,
 sort_order integer not null default 0,
 active boolean not null default true
);
create table public.evaluation_responses (
 id uuid primary key default gen_random_uuid(),
 question_id uuid not null references public.evaluation_questions(id) on delete cascade,
 participant_id uuid not null references public.participants(id) on delete cascade,
 score smallint check(score between 1 and 4),
 comment text,
 responded_at timestamptz not null default now(),
 unique(question_id,participant_id)
);
create table public.training_reports (
 id uuid primary key default gen_random_uuid(),
 training_id uuid not null references public.trainings(id) on delete cascade,
 background text,
 evaluation_summary text,
 future_improvements text,
 recommendations text,
 closing_notes text,
 prepared_by uuid references public.profiles(id),
 updated_at timestamptz not null default now(),
 unique(training_id)
);
create or replace function public.current_role() returns public.app_role
language sql stable security definer set search_path=public
as $$ select role from public.profiles where id=auth.uid() and active=true $$;
create or replace function public.can_manage() returns boolean
language sql stable security definer set search_path=public
as $$ select coalesce(public.current_role() in ('admin','manager'),false) $$;
-- Row-level security: admin/manager can manage; authenticated users with any role can read.
alter table public.profiles enable row level security;
alter table public.trainings enable row level security;
alter table public.participants enable row level security;
alter table public.training_participants enable row level security;
alter table public.staff_directory enable row level security;
alter table public.training_staff enable row level security;
alter table public.training_sessions enable row level security;
alter table public.attendance enable row level security;
alter table public.scoring_rules enable row level security;
alter table public.assessments enable row level security;
alter table public.evaluation_questions enable row level security;
alter table public.evaluation_responses enable row level security;
alter table public.training_reports enable row level security;
create policy "profiles self or manager read" on public.profiles for select to authenticated using(id=auth.uid() or public.can_manage());
create policy "managers manage profiles" on public.profiles for all to authenticated using(public.current_role()='admin') with check(public.current_role()='admin');
-- Read access requires authentication. Actual app is admin-entered; facilitator-specific restrictions can be added before launch.
do $$ declare t text; begin foreach t in array array['trainings','participants','training_participants','staff_directory','training_staff','training_sessions','attendance','scoring_rules','assessments','evaluation_questions','evaluation_responses','training_reports'] loop
 execute format('create policy "%s authenticated read" on public.%I for select to authenticated using(true)',t,t);
 execute format('create policy "%s manager write" on public.%I for all to authenticated using(public.can_manage()) with check(public.can_manage())',t,t);
end loop; end $$;
-- Keep updated_at fresh.
create or replace function public.touch_updated_at() returns trigger language plpgsql as $$ begin new.updated_at=now(); return new; end $$;
create trigger trainings_touch before update on public.trainings for each row execute function public.touch_updated_at();
create trigger participants_touch before update on public.participants for each row execute function public.touch_updated_at();
