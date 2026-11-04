-- Apply in Supabase SQL editor or via Supabase CLI migrations.
create extension if not exists pgcrypto;

do $$ begin
  create type public.app_role as enum ('patient','doctor','admin');
exception when duplicate_object then null; end $$;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text,
  display_name text,
  role public.app_role not null default 'patient',
  status text not null default 'active' check (status in ('active','pending','suspended')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.doctor_verification (
  id uuid primary key default gen_random_uuid(),
  doctor_id uuid not null unique references public.profiles(id) on delete cascade,
  registration_number text,
  verification_status text not null default 'pending' check (verification_status in ('pending','approved','rejected','suspended')),
  reviewed_by uuid references public.profiles(id),
  reviewed_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists public.patient_doctor_relationships (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null references public.profiles(id) on delete cascade,
  doctor_id uuid not null references public.profiles(id) on delete cascade,
  status text not null default 'pending' check (status in ('pending','authorized','revoked')),
  authorized_at timestamptz,
  created_at timestamptz not null default now(),
  unique(patient_id, doctor_id)
);

create table if not exists public.xrays (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null references public.profiles(id) on delete cascade,
  original_storage_path text not null,
  source_filename text,
  mime_type text not null,
  upload_kind text not null check (upload_kind in ('image','pdf')),
  uploaded_at timestamptz not null default now(),
  status text not null default 'uploaded' check (status in ('uploaded','queued','processing','complete','failed')),
  metadata jsonb not null default '{}'::jsonb
);

create table if not exists public.model_versions (
  id uuid primary key default gen_random_uuid(),
  model_name text not null,
  model_version text not null,
  task_type text not null check (task_type in ('multiclass','multilabel','mock')),
  label_mapping jsonb not null default '{}'::jsonb,
  preprocessing jsonb not null default '{}'::jsonb,
  approved_for_research boolean not null default false,
  created_at timestamptz not null default now(),
  unique(model_name, model_version)
);

create table if not exists public.analyses (
  id uuid primary key default gen_random_uuid(),
  xray_id uuid not null references public.xrays(id) on delete cascade,
  patient_id uuid not null references public.profiles(id) on delete cascade,
  model_version_id uuid references public.model_versions(id),
  status text not null default 'queued' check (status in ('queued','processing','complete','failed')),
  result_type text not null default 'mock' check (result_type in ('mock','research','clinical_unvalidated')),
  error_code text,
  created_at timestamptz not null default now(),
  completed_at timestamptz,
  metadata jsonb not null default '{}'::jsonb
);

create table if not exists public.predictions (
  id uuid primary key default gen_random_uuid(),
  analysis_id uuid not null references public.analyses(id) on delete cascade,
  label text not null,
  score double precision not null check (score >= 0 and score <= 1),
  created_at timestamptz not null default now(),
  unique(analysis_id, label)
);

create table if not exists public.visualizations (
  id uuid primary key default gen_random_uuid(),
  analysis_id uuid not null references public.analyses(id) on delete cascade,
  kind text not null check (kind in ('gradcam','processed_image')),
  storage_path text not null,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table if not exists public.reports (
  id uuid primary key default gen_random_uuid(),
  analysis_id uuid not null unique references public.analyses(id) on delete cascade,
  patient_id uuid not null references public.profiles(id) on delete cascade,
  storage_path text,
  report_json jsonb not null default '{}'::jsonb,
  clinician_review_status text not null default 'unreviewed' check (clinician_review_status in ('unreviewed','reviewed','amended')),
  created_at timestamptz not null default now()
);

create table if not exists public.clinician_notes (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null references public.profiles(id) on delete cascade,
  doctor_id uuid not null references public.profiles(id) on delete cascade,
  analysis_id uuid references public.analyses(id) on delete set null,
  note text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.recommendations (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null references public.profiles(id) on delete cascade,
  doctor_id uuid not null references public.profiles(id) on delete cascade,
  analysis_id uuid references public.analyses(id) on delete set null,
  recommendation text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.comparisons (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null references public.profiles(id) on delete cascade,
  earlier_analysis_id uuid not null references public.analyses(id) on delete cascade,
  later_analysis_id uuid not null references public.analyses(id) on delete cascade,
  label text not null,
  score_delta double precision,
  relative_score_change_percent double precision,
  status text not null,
  warning text not null default 'Model score comparison only; not clinical disease progression.',
  created_at timestamptz not null default now(),
  check (earlier_analysis_id <> later_analysis_id)
);

create table if not exists public.audit_events (
  id uuid primary key default gen_random_uuid(),
  actor_id uuid references public.profiles(id) on delete set null,
  event_type text not null,
  target_type text,
  target_id text,
  request_id text,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table if not exists public.login_events (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references public.profiles(id) on delete set null,
  event_type text not null,
  success boolean not null,
  created_at timestamptz not null default now()
);

create index if not exists idx_xrays_patient_uploaded on public.xrays(patient_id, uploaded_at desc);
create index if not exists idx_analyses_patient_created on public.analyses(patient_id, created_at desc);
create index if not exists idx_predictions_analysis on public.predictions(analysis_id);
create index if not exists idx_relationship_doctor on public.patient_doctor_relationships(doctor_id, status);
create index if not exists idx_audit_created on public.audit_events(created_at desc);

-- Create profile on sign-up. Role is always patient by default; requested role is not trusted.
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profiles (id, email, display_name, role, status)
  values (new.id, new.email, coalesce(new.raw_user_meta_data->>'display_name',''), 'patient', 'active')
  on conflict (id) do nothing;
  if new.raw_user_meta_data->>'requested_role' = 'doctor' then
    insert into public.doctor_verification (doctor_id, verification_status)
    values (new.id, 'pending') on conflict (doctor_id) do nothing;
  end if;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
for each row execute procedure public.handle_new_user();

-- Prevent authenticated users from escalating their own role or changing account status.
create or replace function public.protect_profile_role_fields()
returns trigger language plpgsql security invoker set search_path = '' as $$
begin
  if auth.uid() is not null and auth.uid() = old.id and (new.role is distinct from old.role or new.status is distinct from old.status) then
    raise exception 'role and status changes require an administrative workflow';
  end if;
  return new;
end;
$$;
drop trigger if exists protect_profile_role_fields on public.profiles;
create trigger protect_profile_role_fields before update on public.profiles
for each row execute function public.protect_profile_role_fields();
