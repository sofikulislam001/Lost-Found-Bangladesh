-- Certificate module. Adds isolated tables; does not modify or delete existing school tables.
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  role text not null default 'teacher' check (role in ('admin','teacher')),
  active boolean not null default true,
  created_at timestamptz not null default now()
);
create table if not exists public.certificate_templates (
  template_key text primary key,
  settings jsonb not null default '{}'::jsonb,
  updated_by uuid references public.profiles(id),
  updated_at timestamptz not null default now()
);
create table if not exists public.certificate_records (
  id uuid primary key default gen_random_uuid(),
  student_name text not null,
  roll text not null,
  class_name text not null default '',
  academic_year text not null default '',
  payload jsonb not null default '{}'::jsonb,
  created_by uuid not null references public.profiles(id),
  created_at timestamptz not null default now()
);
create index if not exists certificate_records_name_idx on public.certificate_records (student_name);
create index if not exists certificate_records_roll_idx on public.certificate_records (roll);
create index if not exists certificate_records_created_idx on public.certificate_records (created_at desc);

create or replace function public.is_certificate_admin()
returns boolean language sql stable security definer set search_path=public
as $$ select exists(select 1 from public.profiles p where p.id=auth.uid() and p.role='admin' and p.active=true); $$;
create or replace function public.is_certificate_user()
returns boolean language sql stable security definer set search_path=public
as $$ select exists(select 1 from public.profiles p where p.id=auth.uid() and p.active=true); $$;

alter table public.profiles enable row level security;
alter table public.certificate_templates enable row level security;
alter table public.certificate_records enable row level security;

drop policy if exists "profiles_read_self_or_admin" on public.profiles;
create policy "profiles_read_self_or_admin" on public.profiles for select to authenticated
using (id=auth.uid() or public.is_certificate_admin());
drop policy if exists "profiles_admin_manage" on public.profiles;
create policy "profiles_admin_manage" on public.profiles for all to authenticated
using (public.is_certificate_admin()) with check (public.is_certificate_admin());

drop policy if exists "templates_read_active_users" on public.certificate_templates;
create policy "templates_read_active_users" on public.certificate_templates for select to authenticated
using (public.is_certificate_user());
drop policy if exists "templates_admin_write" on public.certificate_templates;
create policy "templates_admin_write" on public.certificate_templates for all to authenticated
using (public.is_certificate_admin()) with check (public.is_certificate_admin());

drop policy if exists "cert_records_read_active_users" on public.certificate_records;
create policy "cert_records_read_active_users" on public.certificate_records for select to authenticated
using (public.is_certificate_user());
drop policy if exists "cert_records_insert_active_users" on public.certificate_records;
create policy "cert_records_insert_active_users" on public.certificate_records for insert to authenticated
with check (created_by=auth.uid() and public.is_certificate_user());
drop policy if exists "cert_records_update_admin_or_creator" on public.certificate_records;
create policy "cert_records_update_admin_or_creator" on public.certificate_records for update to authenticated
using (created_by=auth.uid() or public.is_certificate_admin())
with check (created_by=auth.uid() or public.is_certificate_admin());
drop policy if exists "cert_records_delete_admin" on public.certificate_records;
create policy "cert_records_delete_admin" on public.certificate_records for delete to authenticated
using (public.is_certificate_admin());

-- New auth users are teachers by default; promote the first administrator manually in SQL.
create or replace function public.handle_new_certificate_user()
returns trigger language plpgsql security definer set search_path=public
as $$
begin
  insert into public.profiles(id,full_name,role)
  values(new.id, coalesce(new.raw_user_meta_data->>'full_name',''), 'teacher')
  on conflict(id) do nothing;
  return new;
end;
$$;
drop trigger if exists on_auth_user_created_certificate on auth.users;
create trigger on_auth_user_created_certificate after insert on auth.users
for each row execute procedure public.handle_new_certificate_user();

insert into public.certificate_templates(template_key,settings)
values('default','{"school":"সরকারি প্রাথমিক বিদ্যালয়","title":"প্রত্যয়নপত্র","teacherLabel":"শ্রেণি শিক্ষক","headLabel":"প্রধান শিক্ষক"}'::jsonb)
on conflict(template_key) do nothing;
