begin;

create schema if not exists shop_easy_private;
revoke all on schema shop_easy_private from public, anon, authenticated;
grant usage on schema shop_easy_private to authenticated;

create table public.orders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id),
  request_id uuid not null,
  subtotal bigint not null check (subtotal >= 0),
  shipping_fee bigint not null check (shipping_fee >= 0),
  total bigint generated always as (subtotal + shipping_fee) stored,
  status text not null default 'pending',
  created_at timestamptz not null default now(),
  unique (user_id, request_id)
);

create table public.order_items (
  order_id uuid not null references public.orders (id) on delete cascade,
  product_id bigint not null,
  product_name text not null,
  unit_price bigint not null check (unit_price >= 0),
  quantity integer not null check (quantity > 0),
  primary key (order_id, product_id)
);

alter table public.orders enable row level security;
alter table public.order_items enable row level security;
revoke all on table public.orders, public.order_items from public, anon, authenticated;
grant select on table public.orders, public.order_items to authenticated;

create policy orders_read_own
  on public.orders for select to authenticated
  using (user_id = (select auth.uid()));

create policy order_items_read_own
  on public.order_items for select to authenticated
  using (
    exists (
      select 1 from public.orders
      where orders.id = order_items.order_id
        and orders.user_id = (select auth.uid())
    )
  );

create function shop_easy_private.save_order(
  p_items jsonb,
  p_request_id uuid,
  p_expected_total bigint
) returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  customer_id uuid := auth.uid();
  saved_order_id uuid;
  item_count bigint;
  priced_items jsonb;
  order_subtotal bigint;
  fee bigint;
begin
  if customer_id is null then
    raise exception using message = 'ORDER_AUTH_REQUIRED', errcode = '42501';
  end if;

  -- Reuse the original order when the client retries after a timeout.
  select id into saved_order_id
  from public.orders
  where user_id = customer_id and request_id = p_request_id;

  if saved_order_id is not null then
    return saved_order_id;
  end if;

  if jsonb_typeof(p_items) is distinct from 'array' or p_request_id is null then
    raise exception using message = 'ORDER_INVALID_ITEMS', errcode = '22023';
  end if;

  select count(*) into item_count
  from jsonb_to_recordset(p_items) as item(product_id bigint, quantity integer)
  having count(*) = count(distinct item.product_id)
     and bool_and(item.quantity is not null and item.quantity > 0);

  if item_count is null or item_count = 0 then
    raise exception using message = 'ORDER_INVALID_ITEMS', errcode = '22023';
  end if;

  -- Store the exact name and price used to calculate this order.
  with prices as (
    select p.id as product_id, p.title as product_name,
           round(p.price::numeric)::bigint as unit_price, item.quantity
    from jsonb_to_recordset(p_items) as item(product_id bigint, quantity integer)
    join public.products p on p.id = item.product_id
    where p.price >= 0 and p.title is not null
  )
  select jsonb_agg(to_jsonb(prices)), sum(unit_price::numeric * quantity)
  into priced_items, order_subtotal
  from prices
  having count(*) = item_count;

  if priced_items is null then
    raise exception using message = 'ORDER_PRODUCT_UNAVAILABLE', errcode = '22023';
  end if;

  fee := case when order_subtotal >= 500000 then 0 else 30000 end;
  if p_expected_total is distinct from order_subtotal + fee then
    raise exception using message = 'ORDER_TOTAL_CHANGED', errcode = '22023';
  end if;

  insert into public.orders (user_id, request_id, subtotal, shipping_fee)
  values (customer_id, p_request_id, order_subtotal, fee)
  on conflict (user_id, request_id) do nothing
  returning id into saved_order_id;

  if saved_order_id is null then
    select id into strict saved_order_id
    from public.orders
    where user_id = customer_id and request_id = p_request_id;
    return saved_order_id;
  end if;

  insert into public.order_items (order_id, product_id, product_name, unit_price, quantity)
  select saved_order_id, item.product_id, item.product_name, item.unit_price, item.quantity
  from jsonb_to_recordset(priced_items) as item(
    product_id bigint, product_name text, unit_price bigint, quantity integer
  );

  return saved_order_id;
end;
$$;

create function public.create_order(
  p_items jsonb,
  p_request_id uuid,
  p_expected_total bigint
) returns uuid
language sql
security invoker
set search_path = ''
as $$
  select shop_easy_private.save_order(p_items, p_request_id, p_expected_total);
$$;

revoke all on function shop_easy_private.save_order(jsonb, uuid, bigint)
  from public, anon, authenticated;
revoke all on function public.create_order(jsonb, uuid, bigint)
  from public, anon, authenticated;
grant execute on function shop_easy_private.save_order(jsonb, uuid, bigint) to authenticated;
grant execute on function public.create_order(jsonb, uuid, bigint) to authenticated;

notify pgrst, 'reload schema';

commit;
