-- RLS is enabled on all sensitive tables. Backend service-role operations bypass RLS,
-- so Flask MUST perform explicit authorization before privileged access.
alter table public.profiles enable row level security;
alter table public.doctor_verification enable row level security;
alter table public.patient_doctor_relationships enable row level security;
alter table public.xrays enable row level security;
alter table public.model_versions enable row level security;
alter table public.analyses enable row level security;
alter table public.predictions enable row level security;
alter table public.visualizations enable row level security;
alter table public.reports enable row level security;
alter table public.clinician_notes enable row level security;
alter table public.recommendations enable row level security;
alter table public.comparisons enable row level security;
alter table public.audit_events enable row level security;
alter table public.login_events enable row level security;

-- Profiles: users can read/update only basic own profile fields. Role/status changes are not granted here.
drop policy if exists "profile_select_self" on public.profiles;
create policy "profile_select_self" on public.profiles for select to authenticated using (id = auth.uid());
drop policy if exists "profile_update_self" on public.profiles;
create policy "profile_update_self" on public.profiles for update to authenticated using (id = auth.uid()) with check (id = auth.uid());

-- Relationship records are visible to either participant. Only server-side admin workflow should authorize/revoke.
drop policy if exists "relationship_select_participant" on public.patient_doctor_relationships;
create policy "relationship_select_participant" on public.patient_doctor_relationships for select to authenticated using (patient_id = auth.uid() or doctor_id = auth.uid());

-- Patient-owned records.
drop policy if exists "xrays_select_owner" on public.xrays;
create policy "xrays_select_owner" on public.xrays for select to authenticated using (patient_id = auth.uid());
drop policy if exists "analyses_select_owner" on public.analyses;
create policy "analyses_select_owner" on public.analyses for select to authenticated using (patient_id = auth.uid());
drop policy if exists "reports_select_owner" on public.reports;
create policy "reports_select_owner" on public.reports for select to authenticated using (patient_id = auth.uid());
drop policy if exists "comparisons_select_owner" on public.comparisons;
create policy "comparisons_select_owner" on public.comparisons for select to authenticated using (patient_id = auth.uid());

-- Doctor access requires an authorized relationship.
drop policy if exists "xrays_select_authorized_doctor" on public.xrays;
create policy "xrays_select_authorized_doctor" on public.xrays for select to authenticated using (
  exists (select 1 from public.patient_doctor_relationships r where r.patient_id = xrays.patient_id and r.doctor_id = auth.uid() and r.status = 'authorized')
);
drop policy if exists "analyses_select_authorized_doctor" on public.analyses;
create policy "analyses_select_authorized_doctor" on public.analyses for select to authenticated using (
  exists (select 1 from public.patient_doctor_relationships r where r.patient_id = analyses.patient_id and r.doctor_id = auth.uid() and r.status = 'authorized')
);
drop policy if exists "reports_select_authorized_doctor" on public.reports;
create policy "reports_select_authorized_doctor" on public.reports for select to authenticated using (
  exists (select 1 from public.patient_doctor_relationships r where r.patient_id = reports.patient_id and r.doctor_id = auth.uid() and r.status = 'authorized')
);
drop policy if exists "notes_select_participants" on public.clinician_notes;
create policy "notes_select_participants" on public.clinician_notes for select to authenticated using (
 doctor_id = auth.uid() or (patient_id = auth.uid()) or exists (select 1 from public.patient_doctor_relationships r where r.patient_id = clinician_notes.patient_id and r.doctor_id = auth.uid() and r.status = 'authorized')
);

-- No direct client INSERT/UPDATE policies are provided for sensitive records. Use trusted server-side endpoints.
-- Model metadata may be readable by authenticated users; it contains no patient information.
drop policy if exists "model_versions_read_authenticated" on public.model_versions;
create policy "model_versions_read_authenticated" on public.model_versions for select to authenticated using (true);

-- Private buckets; create through SQL where supported. Do not make buckets public.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values
 ('xray-originals','xray-originals',false,15728640,array['image/jpeg','image/png','application/pdf']),
 ('xray-derived','xray-derived',false,15728640,array['image/png','image/jpeg']),
 ('xray-reports','xray-reports',false,15728640,array['application/pdf','application/json'])
on conflict (id) do nothing;

-- Storage reads are restricted to owner-prefixed paths: <auth.uid()>/<object>. Server-side upload paths must use this convention.
drop policy if exists "read_own_xray_objects" on storage.objects;
create policy "read_own_xray_objects" on storage.objects for select to authenticated using (
 bucket_id in ('xray-originals','xray-derived','xray-reports') and (storage.foldername(name))[1] = auth.uid()::text
);
-- Client direct writes are intentionally denied; Flask should authorize and upload server-side.
