-- Chief Pi — Supabase schema
-- Run this once in the new project's SQL Editor.
--
-- After creating your admin user (Authentication → Users → Add user,
-- with "Auto Confirm User" enabled), run the INSERT at the bottom with
-- your email address. Only users listed in public.admins can write.

create extension if not exists pgcrypto;

-- ---------------------------------------------------------------- products
create table if not exists public.products (
  id             text primary key,
  title          text not null,
  brand          text not null default '',
  mark           text not null default '',
  category       text not null default 'Gaming',
  price          numeric(10,2) not null default 0 check (price >= 0),
  original_price numeric(10,2) check (original_price is null or original_price >= 0),
  currency       text not null default 'USD',
  gradient       text[] not null default array['#302453', '#181522'],
  description    text not null default '',
  region         text not null default 'Global',
  delivery       text not null default 'Instant',
  stock          text not null default 'in' check (stock in ('in', 'limited', 'out')),
  featured       boolean not null default false,
  created_at     date not null default current_date,
  updated_at     timestamptz not null default now()
);

create index if not exists products_created_idx on public.products (created_at desc);

-- ----------------------------------------------------------------- banners
create table if not exists public.banners (
  id           uuid primary key default gen_random_uuid(),
  label        text not null default '',
  title        text not null,
  text         text not null default '',
  visual_label text not null default '',
  visual       text not null default '',
  symbol       text not null default '✦',
  position     int not null default 0,
  active       boolean not null default true,
  updated_at   timestamptz not null default now()
);

create index if not exists banners_position_idx on public.banners (position asc);

-- ------------------------------------------------------------------ admins
-- Only these users may write to the catalog. RLS is enabled with no
-- policies, so the table is readable only by the service role.
create table if not exists public.admins (
  user_id    uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

alter table public.products enable row level security;
alter table public.banners  enable row level security;
alter table public.admins   enable row level security;

create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (select 1 from public.admins where user_id = auth.uid());
$$;

-- ----------------------------------------------------------------- policies
drop policy if exists "products_public_read" on public.products;
create policy "products_public_read" on public.products
  for select to anon, authenticated
  using (true);

drop policy if exists "products_admin_write" on public.products;
create policy "products_admin_write" on public.products
  for all to authenticated
  using (public.is_admin())
  with check (public.is_admin());

drop policy if exists "banners_public_read" on public.banners;
create policy "banners_public_read" on public.banners
  for select to anon
  using (active = true);

drop policy if exists "banners_admin_all" on public.banners;
create policy "banners_admin_all" on public.banners
  for all to authenticated
  using (public.is_admin())
  with check (public.is_admin());

-- ------------------------------------------------------------- updated_at
create or replace function public.touch_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists products_touch on public.products;
create trigger products_touch
  before update on public.products
  for each row execute function public.touch_updated_at();

drop trigger if exists banners_touch on public.banners;
create trigger banners_touch
  before update on public.banners
  for each row execute function public.touch_updated_at();

-- ------------------------------------------------------------------- admin
-- Replace the email, then run this block after creating the user:
--
-- insert into public.admins (user_id)
-- select id from auth.users where email = 'you@example.com'
-- on conflict do nothing;
