-- تم تطبيق هذا الإعداد على مشروعك مسبقًا (بدون دخول مجهول)
alter table public.jino_orders alter column customer_id drop default;
drop policy if exists "customer insert" on public.jino_orders;
create policy "customer insert" on public.jino_orders for insert to anon, authenticated
  with check (status = 'pending' and customer_id is not null);
drop policy if exists "read orders" on public.jino_orders;
create policy "read orders" on public.jino_orders for select to authenticated
  using (((select auth.jwt()) ->> 'email') = 'admin@jinofood.com');
create or replace function public.jino_my_orders(p_device uuid)
returns setof public.jino_orders language sql security definer set search_path = '' stable as $$
  select * from public.jino_orders where customer_id = p_device order by created_at desc limit 20; $$;
revoke all on function public.jino_my_orders(uuid) from public;
grant execute on function public.jino_my_orders(uuid) to anon, authenticated;
