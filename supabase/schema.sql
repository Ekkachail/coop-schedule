-- ระบบจัดตารางนำเสนอสหกิจศึกษา: ตาราง + สิทธิ์ (รันครั้งเดียวใน Supabase → SQL Editor)

-- ผู้มีสิทธิ์ใช้งาน: admin = ผู้ดูแล (กำหนดอีเมลได้), editor = ผู้แก้ไขตาราง
create table if not exists public.coop_members (
  email     text primary key check (email = lower(email)),
  role      text not null default 'editor' check (role in ('admin','editor')),
  added_by  text,
  added_at  timestamptz not null default now()
);

-- ข้อมูลตารางทั้งชุดเป็น JSON แถวเดียว (id = 'main') + version กันบันทึกทับกัน
create table if not exists public.coop_state (
  id          text primary key,
  data        jsonb not null default '{}'::jsonb,
  version     integer not null default 1,
  updated_at  timestamptz not null default now(),
  updated_by  text
);

-- สิทธิ์ของผู้ที่เข้าสู่ระบบอยู่ (null = ไม่มีสิทธิ์)
create or replace function public.coop_role() returns text
language sql stable security definer set search_path = public as $$
  select role from public.coop_members where email = lower(auth.jwt() ->> 'email')
$$;

-- เปิดให้ Data API เข้าถึงตาราง (กรณีสร้างโปรเจกต์โดยไม่ติ๊ก "Grant API access to new tables automatically")
-- เฉพาะผู้ที่เข้าสู่ระบบแล้ว (authenticated) — แถวที่เห็น/แก้ได้จริงคุมด้วย RLS ด้านล่าง
grant usage on schema public to authenticated;
grant select, insert, update, delete on public.coop_members to authenticated;
grant select, update on public.coop_state to authenticated;
grant execute on function public.coop_role() to authenticated;

alter table public.coop_members enable row level security;
alter table public.coop_state   enable row level security;

drop policy if exists "members read"   on public.coop_members;
drop policy if exists "members admin"  on public.coop_members;
drop policy if exists "state read"     on public.coop_state;
drop policy if exists "state write"    on public.coop_state;

create policy "members read"  on public.coop_members for select to authenticated using (public.coop_role() is not null);
create policy "members admin" on public.coop_members for all    to authenticated using (public.coop_role() = 'admin') with check (public.coop_role() = 'admin');
create policy "state read"    on public.coop_state   for select to authenticated using (public.coop_role() is not null);
create policy "state write"   on public.coop_state   for update to authenticated using (public.coop_role() in ('admin','editor')) with check (public.coop_role() in ('admin','editor'));

-- แจ้งเตือนแบบ realtime เมื่อมีผู้อื่นบันทึก
do $$ begin
  alter publication supabase_realtime add table public.coop_state;
exception when duplicate_object then null; end $$;

-- ผู้ดูแลคนแรก: แก้เป็นอีเมลของคุณก่อนรัน
insert into public.coop_members (email, role, added_by)
values (lower('YOUR_EMAIL@nu.ac.th'), 'admin', 'setup')
on conflict (email) do update set role = 'admin';
