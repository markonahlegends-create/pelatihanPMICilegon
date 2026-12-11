-- Initial persistent CRUD storage for the PMI Cilegon app. Additive-only on cilegon-enggih.
create extension if not exists pgcrypto;
create or replace function public.can_manage() returns boolean
language sql stable security definer set search_path=public
as $$ select coalesce((select role='admin' and active from public.profiles where id=auth.uid()),false) $$;
create table if not exists public.trainings (
 id uuid primary key default gen_random_uuid(), code text unique not null, title text not null, category text,
 description text, venue text, starts_on date, ends_on date, capacity integer not null default 30 check(capacity>0),
 status text not null default 'draft' check(status in ('draft','preparation','ongoing','completed','cancelled')),
 created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
 check(ends_on is null or starts_on is null or ends_on>=starts_on));
create table if not exists public.participants (
 id uuid primary key default gen_random_uuid(), full_name text not null, pin text, organization text,
 position text, phone text, email text, created_at timestamptz not null default now(), updated_at timestamptz not null default now());
create table if not exists public.training_participants (
 id uuid primary key default gen_random_uuid(), training_id uuid not null references public.trainings(id) on delete cascade,
 participant_id uuid not null references public.participants(id) on delete restrict,
 attendance_status text not null default 'registered', certificate_number text, unique(training_id,participant_id));
create table if not exists public.assessments (
 id uuid primary key default gen_random_uuid(), training_id uuid not null references public.trainings(id) on delete cascade,
 participant_id uuid not null references public.participants(id) on delete cascade,
 assessment_type text not null check(assessment_type in ('pre_test','post_test','knowledge','attitude','skill','daily')),
 label text, assessed_on date, score numeric(5,2) check(score between 0 and 100), notes text,
 entered_by uuid references auth.users(id), created_at timestamptz not null default now());
create table if not exists public.scoring_rules (
 training_id uuid primary key references public.trainings(id) on delete cascade,
 knowledge_weight numeric(5,2) not null default 40 check(knowledge_weight between 0 and 100),
 attitude_weight numeric(5,2) not null default 20 check(attitude_weight between 0 and 100),
 skill_weight numeric(5,2) not null default 40 check(skill_weight between 0 and 100),
 pass_mark numeric(5,2) not null default 75 check(pass_mark between 0 and 100),
 check(knowledge_weight+attitude_weight+skill_weight=100));
DO $$ DECLARE t text; p text; BEGIN FOREACH t IN ARRAY ARRAY['trainings','participants','training_participants','assessments','scoring_rules'] LOOP
 EXECUTE format('alter table public.%I enable row level security',t);
 p := t || ' authenticated read';
 IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename=t AND policyname=p) THEN
  EXECUTE format('create policy %I on public.%I for select to authenticated using(true)',p,t);
 END IF;
 p := t || ' admin write';
 IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename=t AND policyname=p) THEN
  EXECUTE format('create policy %I on public.%I for all to authenticated using(public.can_manage()) with check(public.can_manage())',p,t);
 END IF;
END LOOP; END $$;
