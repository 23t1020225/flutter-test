begin;

create table if not exists public.admin_users (
  user_id uuid primary key references auth.users (id) on delete cascade
);

alter table public.admin_users enable row level security;

revoke all on table public.admin_users from public, anon, authenticated;
grant select on table public.admin_users to authenticated;

drop policy if exists "shop_easy_admin_read_self" on public.admin_users;
create policy "shop_easy_admin_read_self"
  on public.admin_users for select to authenticated
  using (user_id = (select auth.uid()));

drop policy if exists "shop_easy_admin_limit_select" on public.admin_users;
create policy "shop_easy_admin_limit_select"
  on public.admin_users as restrictive for select to authenticated
  using (user_id = (select auth.uid()));

alter table public.products enable row level security;
revoke insert, update, delete, truncate on table public.products from public, anon;
revoke truncate on table public.products from authenticated;
grant select, insert, update, delete on table public.products to authenticated;

-- Allow the default product ID to be generated when an admin adds a product.
do $$
declare
  product_id_sequence regclass := pg_get_serial_sequence('public.products', 'id')::regclass;
begin
  if product_id_sequence is not null then
    execute format('grant usage on sequence %s to authenticated', product_id_sequence);
  end if;
end;
$$;

drop policy if exists "shop_easy_products_read" on public.products;
create policy "shop_easy_products_read"
  on public.products for select to authenticated
  using (true);

drop policy if exists "shop_easy_products_admin_manage" on public.products;
create policy "shop_easy_products_admin_manage"
  on public.products as permissive for all to authenticated
  using (exists (select 1 from public.admin_users where user_id = (select auth.uid())))
  with check (exists (select 1 from public.admin_users where user_id = (select auth.uid())));

-- Restrictive policies also apply when an old permissive policy grants writes.
drop policy if exists "shop_easy_products_admin_insert_only" on public.products;
create policy "shop_easy_products_admin_insert_only"
  on public.products as restrictive for insert to authenticated
  with check (exists (select 1 from public.admin_users where user_id = (select auth.uid())));

drop policy if exists "shop_easy_products_admin_update_only" on public.products;
create policy "shop_easy_products_admin_update_only"
  on public.products as restrictive for update to authenticated
  using (exists (select 1 from public.admin_users where user_id = (select auth.uid())))
  with check (exists (select 1 from public.admin_users where user_id = (select auth.uid())));

drop policy if exists "shop_easy_products_admin_delete_only" on public.products;
create policy "shop_easy_products_admin_delete_only"
  on public.products as restrictive for delete to authenticated
  using (exists (select 1 from public.admin_users where user_id = (select auth.uid())));

-- Keep the user's existing profile readable after enforcing ownership.
do $$
begin
  if exists (
    select 1 from public.profiles p
    where not exists (select 1 from auth.users u where u.id = p.id)
  ) then
    raise exception 'profiles.id must match auth.users.id before applying profile RLS';
  end if;
end;
$$;

alter table public.profiles enable row level security;
revoke select, insert, update, delete, truncate on table public.profiles from public, anon;
revoke truncate on table public.profiles from authenticated;
grant select on table public.profiles to authenticated;

drop policy if exists "shop_easy_profiles_read_self" on public.profiles;
create policy "shop_easy_profiles_read_self"
  on public.profiles for select to authenticated
  using (id = (select auth.uid()));

drop policy if exists "shop_easy_profiles_limit_to_self" on public.profiles;
create policy "shop_easy_profiles_limit_to_self"
  on public.profiles as restrictive for all to authenticated
  using (id = (select auth.uid()))
  with check (id = (select auth.uid()));

notify pgrst, 'reload schema';

commit;

-- Grant admin access from the Supabase SQL Editor after choosing an existing
-- user in Authentication > Users and copying their UUID:
-- insert into public.admin_users (user_id)
-- values ('UUID_FROM_AUTH_USERS'::uuid)
-- on conflict (user_id) do nothing;
