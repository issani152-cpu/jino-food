-- =============================================
-- Jino Food — إعداد قاعدة البيانات في Supabase
-- انسخ هذا الملف كله في: Supabase > SQL Editor > New query > Run
-- مهم: غيّر admin@jinofood.com إلى بريد صاحب المطعم (في 3 أماكن أدناه)
-- =============================================

create table if not exists public.jino_orders (
  id            uuid primary key default gen_random_uuid(),
  code          text not null,
  customer_id   uuid not null default auth.uid(),
  customer_name text not null,
  phone         text not null,
  address       text not null,
  note          text default '',
  items         jsonb not null,
  subtotal      integer not null,
  delivery_fee  integer not null default 100,
  total         integer not null,
  status        text not null default 'pending'
                check (status in ('pending','preparing','on_the_way','delivered','rejected')),
  created_at    timestamptz not null default now()
);

alter table public.jino_orders enable row level security;

-- الزبون يرسل طلبًا باسمه فقط، وحالته "في الانتظار"
drop policy if exists "customer insert" on public.jino_orders;
create policy "customer insert" on public.jino_orders
  for insert to authenticated
  with check (customer_id = auth.uid() and status = 'pending');

-- الزبون يقرأ طلبه هو فقط (ليعرف إن قُبل أو رُفض)، وصاحب المطعم يقرأ كل الطلبات
drop policy if exists "read orders" on public.jino_orders;
create policy "read orders" on public.jino_orders
  for select to authenticated
  using (
    customer_id = auth.uid()
    or (auth.jwt() ->> 'email') = 'admin@jinofood.com'
  );

-- صاحب المطعم فقط يقبل / يرفض / يغيّر الحالة
drop policy if exists "admin update" on public.jino_orders;
create policy "admin update" on public.jino_orders
  for update to authenticated
  using ((auth.jwt() ->> 'email') = 'admin@jinofood.com')
  with check ((auth.jwt() ->> 'email') = 'admin@jinofood.com');

-- تحديث مباشر (Realtime) حتى تظهر الطلبات فورًا
do $$
begin
  alter publication supabase_realtime add table public.jino_orders;
exception when duplicate_object then null;
end $$;
