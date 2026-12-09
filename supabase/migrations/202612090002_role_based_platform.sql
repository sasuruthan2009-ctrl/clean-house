-- Clean House role-based platform schema & RLS

-- 1. Server-controlled user roles
create table if not exists public.user_roles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  role text not null default 'client' check (role in ('client', 'worker', 'admin')),
  created_at timestamptz not null default now()
);

alter table public.user_roles enable row level security;

create or replace function public.has_role(target_role text)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.user_roles
    where user_id = auth.uid() and role = target_role
  );
$$;

create policy "Users can read own role"
  on public.user_roles for select
  to authenticated
  using (auth.uid() = user_id);

create policy "Admins can manage roles"
  on public.user_roles for all
  to authenticated
  using (public.has_role('admin'))
  with check (public.has_role('admin'));

-- 2. Workers & availability
create table if not exists public.workers (
  id uuid primary key default gen_random_uuid(),
  user_id uuid unique references auth.users(id) on delete cascade,
  full_name text not null,
  is_approved boolean not null default false,
  is_available boolean not null default false,
  service_area text not null default '',
  service_categories text[] not null default '{}',
  created_at timestamptz not null default now()
);

alter table public.workers enable row level security;

create policy "Public can view approved available workers"
  on public.workers for select
  using (is_approved = true and is_available = true);

create policy "Workers can view own profile"
  on public.workers for select
  to authenticated
  using (auth.uid() = user_id);

create policy "Approved workers can update own availability"
  on public.workers for update
  to authenticated
  using (auth.uid() = user_id and is_approved = true)
  with check (auth.uid() = user_id and is_approved = true);

create policy "Admins manage all workers"
  on public.workers for all
  to authenticated
  using (public.has_role('admin'))
  with check (public.has_role('admin'));

-- 3. Booking assignments & validated job status history
create table if not exists public.booking_assignments (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid not null references public.bookings(id) on delete cascade,
  worker_id uuid not null references public.workers(id) on delete restrict,
  status text not null default 'assigned' check (
    status in (
      'assigned',
      'accepted',
      'on_the_way',
      'arrived',
      'service_started',
      'service_completed'
    )
  ),
  operational_lat double precision,
  operational_lng double precision,
  updated_at timestamptz not null default now()
);

create table if not exists public.booking_status_history (
  id uuid primary key default gen_random_uuid(),
  assignment_id uuid not null references public.booking_assignments(id) on delete cascade,
  from_status text,
  to_status text not null,
  changed_by uuid references auth.users(id) on delete set null,
  changed_at timestamptz not null default now()
);

alter table public.booking_assignments enable row level security;
alter table public.booking_status_history enable row level security;

create policy "Workers read own assignments"
  on public.booking_assignments for select
  to authenticated
  using (
    exists (
      select 1 from public.workers w
      where w.id = worker_id and w.user_id = auth.uid()
    )
  );

create policy "Workers update own assignment status"
  on public.booking_assignments for update
  to authenticated
  using (
    exists (
      select 1 from public.workers w
      where w.id = worker_id and w.user_id = auth.uid() and w.is_approved = true
    )
  );

create policy "Clients read assignments for own bookings"
  on public.booking_assignments for select
  to authenticated
  using (
    exists (
      select 1 from public.bookings b
      where b.id = booking_id and b.user_id = auth.uid()
    )
  );

create policy "Admins manage all assignments"
  on public.booking_assignments for all
  to authenticated
  using (public.has_role('admin'))
  with check (public.has_role('admin'));

create policy "Admins and participants read status history"
  on public.booking_status_history for select
  to authenticated
  using (
    public.has_role('admin') or exists (
      select 1 from public.booking_assignments a
      join public.workers w on w.id = a.worker_id
      where a.id = assignment_id and w.user_id = auth.uid()
    )
  );

-- 4. Inbox conversations & messages
create table if not exists public.conversations (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid references public.bookings(id) on delete set null,
  client_user_id uuid references auth.users(id) on delete set null,
  worker_user_id uuid references auth.users(id) on delete set null,
  title text not null,
  is_support boolean not null default false,
  updated_at timestamptz not null default now()
);

create table if not exists public.messages (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references public.conversations(id) on delete cascade,
  sender_user_id uuid not null references auth.users(id) on delete cascade,
  sender_role text not null check (sender_role in ('client', 'worker', 'admin')),
  body text not null check (char_length(body) between 1 and 2000),
  is_read boolean not null default false,
  created_at timestamptz not null default now()
);

alter table public.conversations enable row level security;
alter table public.messages enable row level security;

create policy "Participants and admins access conversations"
  on public.conversations for select
  to authenticated
  using (
    auth.uid() = client_user_id
    or auth.uid() = worker_user_id
    or public.has_role('admin')
  );

create policy "Participants and admins read messages"
  on public.messages for select
  to authenticated
  using (
    exists (
      select 1 from public.conversations c
      where c.id = conversation_id
        and (
          auth.uid() = c.client_user_id
          or auth.uid() = c.worker_user_id
          or public.has_role('admin')
        )
    )
  );

create policy "Participants and admins send messages"
  on public.messages for insert
  to authenticated
  with check (
    auth.uid() = sender_user_id
    and exists (
      select 1 from public.conversations c
      where c.id = conversation_id
        and (
          auth.uid() = c.client_user_id
          or auth.uid() = c.worker_user_id
          or public.has_role('admin')
        )
    )
  );

-- 5. Policies & Admin Audit Logs
create table if not exists public.policies (
  slug text primary key,
  title text not null,
  summary text not null,
  content text not null,
  is_published boolean not null default true,
  updated_at timestamptz not null default now()
);

create table if not exists public.admin_audit_logs (
  id uuid primary key default gen_random_uuid(),
  actor_user_id uuid references auth.users(id) on delete set null,
  action text not null,
  target_type text not null,
  target_id text not null,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

alter table public.policies enable row level security;
alter table public.admin_audit_logs enable row level security;

create policy "Public reads published policies"
  on public.policies for select
  using (is_published = true);

create policy "Admins manage policies"
  on public.policies for all
  to authenticated
  using (public.has_role('admin'))
  with check (public.has_role('admin'));

create policy "Admins read and write audit logs"
  on public.admin_audit_logs for all
  to authenticated
  using (public.has_role('admin'))
  with check (public.has_role('admin'));
