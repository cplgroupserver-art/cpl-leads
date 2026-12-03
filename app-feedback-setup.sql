-- ตารางเก็บเรื่องที่ผู้ใช้กด "แจ้งปัญหา" (เมนูบัญชี)
create table if not exists public.app_feedback(
  id bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  created_by uuid default auth.uid() references auth.users(id) on delete set null,
  kind text check (kind in ('bug','hard','idea')),
  msg text not null check (length(msg) between 1 and 1500),
  page text, role text, name text, ua text, err text,
  done boolean not null default false
);
alter table public.app_feedback enable row level security;
drop policy if exists fb_insert on public.app_feedback;
create policy fb_insert on public.app_feedback for insert to authenticated with check (created_by = auth.uid());
drop policy if exists fb_admin on public.app_feedback;
create policy fb_admin on public.app_feedback for all to authenticated
  using (exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin'))
  with check (exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin'));
