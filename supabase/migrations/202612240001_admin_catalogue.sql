create table public.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

create table public.products (
  id uuid primary key default gen_random_uuid(),
  product_code text not null unique check (length(trim(product_code)) between 1 and 80),
  product_name text not null check (length(trim(product_name)) between 1 and 180),
  category text not null check (length(trim(category)) between 1 and 100),
  brand text,
  description text,
  price numeric not null check (price >= 0 and scale(price) <= 2 and price <= 9999999999.99),
  image_url text,
  image_path text,
  is_active boolean not null default true,
  featured boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index products_active_name_idx on public.products (is_active, product_name);
create index products_updated_at_idx on public.products (updated_at desc);
create unique index products_product_code_case_insensitive_idx on public.products (lower(product_code));

create table public.price_history (
  id bigint generated always as identity primary key,
  product_id uuid not null,
  product_code text not null,
  product_name text not null,
  old_price numeric not null check (old_price >= 0 and scale(old_price) <= 2 and old_price <= 9999999999.99),
  new_price numeric not null check (new_price >= 0 and scale(new_price) <= 2 and new_price <= 9999999999.99),
  changed_by uuid not null,
  changed_at timestamptz not null default now()
);

comment on column public.price_history.product_id is
  'Historical product UUID retained even after the live product row is deleted.';
create index price_history_changed_at_idx on public.price_history (changed_at desc);
create index price_history_product_id_idx on public.price_history (product_id, changed_at desc);

create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select exists (
    select 1 from public.admin_users where user_id = (select auth.uid())
  );
$$;

revoke all on function public.is_admin() from public;
grant execute on function public.is_admin() to anon, authenticated;

create or replace function public.set_product_updated_at()
returns trigger
language plpgsql
set search_path = public, pg_temp
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger products_set_updated_at
before update on public.products
for each row execute function public.set_product_updated_at();

create or replace function public.record_product_price_change()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  insert into public.price_history (product_id, product_code, product_name, old_price, new_price, changed_by)
  values (old.id, old.product_code, old.product_name, old.price, new.price, (select auth.uid()));
  return new;
end;
$$;

create trigger products_record_price_change
after update of price on public.products
for each row
when (old.price is distinct from new.price)
execute function public.record_product_price_change();

create or replace function public.apply_price_updates(p_updates jsonb)
returns integer
language plpgsql
security invoker
set search_path = public, pg_temp
as $$
declare
  v_item jsonb;
  v_product_id uuid;
  v_new_price numeric;
  v_seen uuid[] := array[]::uuid[];
  v_updated integer := 0;
  v_row_count integer;
begin
  if not public.is_admin() then
    raise exception 'Administrator access required' using errcode = '42501';
  end if;
  if jsonb_typeof(p_updates) is distinct from 'array' then
    raise exception 'Price updates must be a JSON array';
  end if;
  if jsonb_array_length(p_updates) = 0 then
    raise exception 'At least one price update is required';
  end if;

  for v_item in select value from jsonb_array_elements(p_updates)
  loop
    begin
      v_product_id := (v_item ->> 'product_id')::uuid;
      v_new_price := (v_item ->> 'new_price')::numeric;
    exception when invalid_text_representation or numeric_value_out_of_range then
      raise exception 'A product ID or price is invalid';
    end;

    if v_new_price is null or v_new_price < 0 or scale(v_new_price) > 2 or v_new_price > 9999999999.99 then
      raise exception 'Price must be non-negative, at most two decimal places, and within the supported range';
    end if;
    if v_product_id = any(v_seen) then
      raise exception 'A product appears more than once in the import';
    end if;
    v_seen := array_append(v_seen, v_product_id);

    update public.products set price = v_new_price where id = v_product_id;
    get diagnostics v_row_count = row_count;
    if v_row_count <> 1 then
      raise exception 'A product in the import no longer exists';
    end if;
    v_updated := v_updated + 1;
  end loop;

  return v_updated;
end;
$$;

revoke all on function public.apply_price_updates(jsonb) from public, anon;
grant execute on function public.apply_price_updates(jsonb) to authenticated;

alter table public.admin_users enable row level security;
alter table public.products enable row level security;
alter table public.price_history enable row level security;

revoke all on public.admin_users from anon, authenticated;
grant select on public.admin_users to authenticated;
create policy "Admins can read their own admin membership"
  on public.admin_users for select to authenticated
  using (user_id = (select auth.uid()) or (select public.is_admin()));

revoke all on public.products from anon, authenticated;
grant select on public.products to anon, authenticated;
grant insert, update, delete on public.products to authenticated;
create policy "Visitors can read active products and admins can read all"
  on public.products for select to anon, authenticated
  using (is_active or (select public.is_admin()));
create policy "Admins can insert products"
  on public.products for insert to authenticated
  with check ((select public.is_admin()));
create policy "Admins can update products"
  on public.products for update to authenticated
  using ((select public.is_admin()))
  with check ((select public.is_admin()));
create policy "Admins can delete products"
  on public.products for delete to authenticated
  using ((select public.is_admin()));

revoke all on public.price_history from anon, authenticated;
grant select on public.price_history to authenticated;
create policy "Admins can read price history"
  on public.price_history for select to authenticated
  using ((select public.is_admin()));

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('product-images', 'product-images', true, 8388608, array['image/webp', 'image/jpeg', 'image/png'])
on conflict (id) do update
set public = excluded.public,
    file_size_limit = excluded.file_size_limit,
    allowed_mime_types = excluded.allowed_mime_types;

create policy "Visitors can view product images"
  on storage.objects for select to anon, authenticated
  using (bucket_id = 'product-images');
create policy "Admins can upload product images"
  on storage.objects for insert to authenticated
  with check (bucket_id = 'product-images' and (select public.is_admin()));
create policy "Admins can update product images"
  on storage.objects for update to authenticated
  using (bucket_id = 'product-images' and (select public.is_admin()))
  with check (bucket_id = 'product-images' and (select public.is_admin()));
create policy "Admins can delete product images"
  on storage.objects for delete to authenticated
  using (bucket_id = 'product-images' and (select public.is_admin()));

do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime')
     and not exists (
       select 1 from pg_publication_tables
       where pubname = 'supabase_realtime'
         and schemaname = 'public'
         and tablename = 'products'
     ) then
    alter publication supabase_realtime add table public.products;
  end if;
end;
$$;
