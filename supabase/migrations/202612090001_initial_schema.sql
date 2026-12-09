-- Clean House initial privacy-first schema

create extension if not exists "pgcrypto";

create table if not exists public.services (
  id text primary key,
  title text not null,
  category text not null,
  description text not null,
  duration_minutes integer not null check (duration_minutes > 0),
  base_price_paise integer not null check (base_price_paise >= 0),
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.packages (
  id text primary key,
  title text not null,
  subtitle text not null,
  service_ids text[] not null,
  visit_count integer not null default 1 check (visit_count > 0),
  price_paise integer not null check (price_paise >= 0),
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

-- Privacy-first bookings: user_id is nullable for guest checkout.
-- Ephemeral address details are scoped to the booking record only.
create table if not exists public.bookings (
  id uuid primary key default gen_random_uuid(),
  booking_code text unique not null,
  user_id uuid references auth.users(id) on delete set null,
  service_title text not null,
  service_ids text[] not null,
  ephemeral_address jsonb not null,
  scheduled_at timestamptz not null,
  total_amount_paise integer not null check (total_amount_paise >= 0),
  status text not null default 'pending',
  created_at timestamptz not null default now()
);

alter table public.services enable row level security;
alter table public.packages enable row level security;
alter table public.bookings enable row level security;

-- Public catalog read policies
create policy "Public can view active services"
  on public.services for select
  using (is_active = true);

create policy "Public can view active packages"
  on public.packages for select
  using (is_active = true);

-- Bookings: authenticated users can only read their own bookings.
-- Guest booking lookups must go through a verified server-side edge function.
create policy "Authenticated users read own bookings"
  on public.bookings for select
  to authenticated
  using (auth.uid() = user_id);
