-- Run this entire script in Supabase SQL Editor.
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text unique not null,
  display_name text not null default '',
  role text not null check (role in ('admin','viewer')) default 'viewer',
  created_at timestamptz not null default now()
);

create table if not exists public.loads (
  id uuid primary key default gen_random_uuid(),
  load_date date not null default current_date,
  vehicle_no text not null,
  company text not null,
  tonnage numeric(12,3) not null check (tonnage >= 0),
  material text not null default '',
  delivery text not null default '',
  remarks text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists loads_date_idx on public.loads(load_date desc);
create index if not exists loads_vehicle_idx on public.loads(vehicle_no);
create index if not exists loads_company_idx on public.loads(company);

alter table public.profiles enable row level security;
alter table public.loads enable row level security;

drop policy if exists "Users can read own profile" on public.profiles;
create policy "Users can read own profile" on public.profiles for select to authenticated using (id = auth.uid());

drop policy if exists "Authenticated users can view loads" on public.loads;
create policy "Authenticated users can view loads" on public.loads for select to authenticated using (true);

drop policy if exists "Admins can insert loads" on public.loads;
create policy "Admins can insert loads" on public.loads for insert to authenticated
with check (exists(select 1 from public.profiles p where p.id=auth.uid() and p.role='admin'));

drop policy if exists "Admins can update loads" on public.loads;
create policy "Admins can update loads" on public.loads for update to authenticated
using (exists(select 1 from public.profiles p where p.id=auth.uid() and p.role='admin'))
with check (exists(select 1 from public.profiles p where p.id=auth.uid() and p.role='admin'));

drop policy if exists "Admins can delete loads" on public.loads;
create policy "Admins can delete loads" on public.loads for delete to authenticated
using (exists(select 1 from public.profiles p where p.id=auth.uid() and p.role='admin'));

-- Create the four Supabase Auth users using private internal email addresses
-- (these are not shown to app users), then insert their Auth UUIDs below.
-- Example:
-- insert into public.profiles(id,username,display_name,role) values
-- ('ADMIN-USER-UUID','admin01','Admin','admin'),
-- ('VIEWER1-USER-UUID','viewer01','Viewer 1','viewer'),
-- ('VIEWER2-USER-UUID','viewer02','Viewer 2','viewer'),
-- ('VIEWER3-USER-UUID','viewer03','Viewer 3','viewer');
