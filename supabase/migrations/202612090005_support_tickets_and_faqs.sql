-- Support Tickets, Conversations, Internal Notes, Status History, Dynamic FAQs,
-- and Secure Booking Tracking.

-- 1. Dynamic FAQs
create table if not exists public.faqs (
  id uuid primary key default gen_random_uuid(),
  question text not null check (char_length(trim(question)) between 5 and 300),
  answer text not null check (char_length(trim(answer)) between 5 and 2000),
  category text not null check (
    category in (
      'Account & Registration',
      'Services & Packages',
      'Booking & Scheduling',
      'Payments & Refunds',
      'Workers & Service Delivery',
      'Cancellation & Rescheduling',
      'Privacy & Security',
      'Technical Support'
    )
  ),
  display_order integer not null default 0,
  is_published boolean not null default false,
  needs_review boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_faqs_published_order
  on public.faqs (is_published, display_order);

alter table public.faqs enable row level security;

create policy "Public reads published faqs"
  on public.faqs for select
  using (is_published = true);

create policy "Admins manage all faqs"
  on public.faqs for all
  to authenticated
  using (public.has_role('admin'))
  with check (public.has_role('admin'));

-- Seed verified Clean House FAQs reflecting only confirmed facts.
insert into public.faqs (question, answer, category, display_order, is_published, needs_review)
values
  (
    'Do I need an account to book?',
    'No. Clean House supports privacy-first guest checkout without mandatory registration.',
    'Account & Registration',
    1,
    true,
    false
  ),
  (
    'Which cleaning services are available?',
    'Confirmed services include Regular Home Cleaning, Full Home Deep Cleaning, Kitchen Cleaning, Bathroom Cleaning, Sofa & Upholstery Cleaning, Carpet & Rug Cleaning, and Window Cleaning.',
    'Services & Packages',
    2,
    true,
    false
  ),
  (
    'Are my address or card details saved?',
    'No. Visit addresses are used for the active booking only, and card credentials or CVV details are never stored.',
    'Privacy & Security',
    3,
    true,
    false
  ),
  (
    'Which payment methods are supported?',
    'Clean House supports UPI / Instant Pay, Credit / Debit Card via external payment checkout, and Pay on Visit.',
    'Payments & Refunds',
    4,
    true,
    false
  )
on conflict do nothing;

-- 2. Support Tickets
create table if not exists public.support_tickets (
  id uuid primary key default gen_random_uuid(),
  ticket_ref text unique not null,
  user_id uuid references auth.users(id) on delete set null,
  guest_token_hash text,
  booking_code text,
  subject text not null check (char_length(trim(subject)) between 3 and 160),
  category text not null check (
    category in (
      'Booking Issue',
      'Payment Issue',
      'Service Quality',
      'Worker-related Issue',
      'Cancellation / Refund',
      'App / Technical Issue',
      'Other'
    )
  ),
  description text not null check (char_length(trim(description)) between 5 and 2000),
  status text not null default 'Open' check (
    status in ('Open', 'In Progress', 'Waiting on Customer', 'Resolved', 'Closed')
  ),
  assigned_admin_id uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_support_tickets_user_updated
  on public.support_tickets (user_id, updated_at desc);

create index if not exists idx_support_tickets_status_category
  on public.support_tickets (status, category);

alter table public.support_tickets enable row level security;

create policy "Authenticated users read own tickets"
  on public.support_tickets for select
  to authenticated
  using (auth.uid() = user_id);

create policy "Admins manage all tickets"
  on public.support_tickets for all
  to authenticated
  using (public.has_role('admin'))
  with check (public.has_role('admin'));

-- 3. Ticket Conversation Messages
create table if not exists public.support_ticket_messages (
  id uuid primary key default gen_random_uuid(),
  ticket_id uuid not null references public.support_tickets(id) on delete cascade,
  sender_user_id uuid references auth.users(id) on delete set null,
  sender_role text not null check (sender_role in ('customer', 'guest', 'admin', 'support')),
  sender_label text not null default 'Customer',
  body text not null check (char_length(trim(body)) between 1 and 2000),
  created_at timestamptz not null default now()
);

create index if not exists idx_support_ticket_messages_ticket_created
  on public.support_ticket_messages (ticket_id, created_at asc);

alter table public.support_ticket_messages enable row level security;

create policy "Customers read own ticket messages"
  on public.support_ticket_messages for select
  to authenticated
  using (
    exists (
      select 1 from public.support_tickets t
      where t.id = ticket_id and t.user_id = auth.uid()
    )
  );

create policy "Customers send messages on own tickets"
  on public.support_ticket_messages for insert
  to authenticated
  with check (
    sender_role = 'customer'
    and sender_user_id = auth.uid()
    and exists (
      select 1 from public.support_tickets t
      where t.id = ticket_id and t.user_id = auth.uid()
    )
  );

create policy "Admins manage all ticket messages"
  on public.support_ticket_messages for all
  to authenticated
  using (public.has_role('admin'))
  with check (public.has_role('admin'));

-- 4. Admin-Only Internal Notes (never readable by customers or guests)
create table if not exists public.support_ticket_internal_notes (
  id uuid primary key default gen_random_uuid(),
  ticket_id uuid not null references public.support_tickets(id) on delete cascade,
  author_user_id uuid references auth.users(id) on delete set null,
  note text not null check (char_length(trim(note)) between 1 and 2000),
  created_at timestamptz not null default now()
);

alter table public.support_ticket_internal_notes enable row level security;

create policy "Admins only internal notes"
  on public.support_ticket_internal_notes for all
  to authenticated
  using (public.has_role('admin'))
  with check (public.has_role('admin'));

-- 5. Ticket Status History
create table if not exists public.support_ticket_status_history (
  id uuid primary key default gen_random_uuid(),
  ticket_id uuid not null references public.support_tickets(id) on delete cascade,
  from_status text,
  to_status text not null,
  changed_by uuid references auth.users(id) on delete set null,
  changed_at timestamptz not null default now()
);

alter table public.support_ticket_status_history enable row level security;

create policy "Customers read own ticket status history"
  on public.support_ticket_status_history for select
  to authenticated
  using (
    exists (
      select 1 from public.support_tickets t
      where t.id = ticket_id and t.user_id = auth.uid()
    )
  );

create policy "Admins manage ticket status history"
  on public.support_ticket_status_history for all
  to authenticated
  using (public.has_role('admin'))
  with check (public.has_role('admin'));

-- 6. Secure RPCs for Ticket Creation, Listing, Conversation, Reopen, and Admin Status Update
create or replace function public.create_support_ticket(
  p_subject text,
  p_category text,
  p_description text,
  p_booking_code text default null,
  p_guest_token text default null
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
  v_guest_hash text := null;
  v_ticket_ref text;
  v_ticket_id uuid;
  v_sender_role text;
begin
  if v_uid is null then
    if p_guest_token is null or char_length(trim(p_guest_token)) < 16 then
      raise exception 'AUTH_REQUIRED: Valid session or guest token required.';
    end if;
    v_guest_hash := encode(digest(trim(p_guest_token), 'sha256'), 'hex');
    v_sender_role := 'guest';
  else
    v_sender_role := 'customer';
  end if;

  v_ticket_ref := 'TKT-' || upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 6));

  insert into public.support_tickets (
    ticket_ref,
    user_id,
    guest_token_hash,
    booking_code,
    subject,
    category,
    description,
    status
  )
  values (
    v_ticket_ref,
    v_uid,
    v_guest_hash,
    nullif(upper(trim(coalesce(p_booking_code, ''))), ''),
    trim(p_subject),
    p_category,
    trim(p_description),
    'Open'
  )
  returning id into v_ticket_id;

  insert into public.support_ticket_messages (
    ticket_id,
    sender_user_id,
    sender_role,
    sender_label,
    body
  )
  values (
    v_ticket_id,
    v_uid,
    v_sender_role,
    case when v_sender_role = 'guest' then 'Guest' else 'You' end,
    trim(p_description)
  );

  insert into public.support_ticket_status_history (
    ticket_id,
    from_status,
    to_status,
    changed_by
  )
  values (v_ticket_id, null, 'Open', v_uid);

  return jsonb_build_object(
    'id', v_ticket_id,
    'ticket_ref', v_ticket_ref,
    'status', 'Open'
  );
end;
$$;

create or replace function public.list_my_support_tickets(
  p_guest_token text default null
)
returns setof public.support_tickets
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
  v_guest_hash text;
begin
  if v_uid is not null then
    return query
      select * from public.support_tickets
      where user_id = v_uid
      order by updated_at desc;
  elsif p_guest_token is not null and char_length(trim(p_guest_token)) >= 16 then
    v_guest_hash := encode(digest(trim(p_guest_token), 'sha256'), 'hex');
    return query
      select * from public.support_tickets
      where guest_token_hash = v_guest_hash
      order by updated_at desc;
  end if;
  return;
end;
$$;

create or replace function public.get_support_ticket_messages_secure(
  p_ticket_id uuid,
  p_guest_token text default null
)
returns setof public.support_ticket_messages
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
  v_guest_hash text;
  v_allowed boolean := false;
begin
  if v_uid is not null then
    select exists (
      select 1 from public.support_tickets
      where id = p_ticket_id and (user_id = v_uid or public.has_role('admin'))
    ) into v_allowed;
  elsif p_guest_token is not null and char_length(trim(p_guest_token)) >= 16 then
    v_guest_hash := encode(digest(trim(p_guest_token), 'sha256'), 'hex');
    select exists (
      select 1 from public.support_tickets
      where id = p_ticket_id and guest_token_hash = v_guest_hash
    ) into v_allowed;
  end if;

  if not v_allowed then
    raise exception 'UNAUTHORIZED: You cannot access this ticket.';
  end if;

  return query
    select * from public.support_ticket_messages
    where ticket_id = p_ticket_id
    order by created_at asc;
end;
$$;

create or replace function public.send_support_ticket_message_secure(
  p_ticket_id uuid,
  p_body text,
  p_guest_token text default null
)
returns public.support_ticket_messages
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
  v_guest_hash text;
  v_ticket public.support_tickets;
  v_role text;
  v_label text;
  v_msg public.support_ticket_messages;
begin
  select * into v_ticket from public.support_tickets where id = p_ticket_id;
  if not found then
    raise exception 'NOT_FOUND: Ticket not found.';
  end if;

  if v_uid is not null and public.has_role('admin') then
    v_role := 'support';
    v_label := 'Clean House Support';
  elsif v_uid is not null and v_ticket.user_id = v_uid then
    v_role := 'customer';
    v_label := 'You';
  elsif p_guest_token is not null and char_length(trim(p_guest_token)) >= 16 then
    v_guest_hash := encode(digest(trim(p_guest_token), 'sha256'), 'hex');
    if v_ticket.guest_token_hash <> v_guest_hash then
      raise exception 'UNAUTHORIZED: Invalid guest session for this ticket.';
    end if;
    v_role := 'guest';
    v_label := 'Guest';
  else
    raise exception 'UNAUTHORIZED: You cannot reply to this ticket.';
  end if;

  insert into public.support_ticket_messages (
    ticket_id,
    sender_user_id,
    sender_role,
    sender_label,
    body
  )
  values (
    p_ticket_id,
    v_uid,
    v_role,
    v_label,
    trim(p_body)
  )
  returning * into v_msg;

  update public.support_tickets
  set updated_at = now()
  where id = p_ticket_id;

  return v_msg;
end;
$$;

create or replace function public.reopen_support_ticket_secure(
  p_ticket_id uuid,
  p_guest_token text default null
)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
  v_guest_hash text;
  v_ticket public.support_tickets;
  v_allowed boolean := false;
begin
  select * into v_ticket from public.support_tickets where id = p_ticket_id;
  if not found then
    raise exception 'NOT_FOUND: Ticket not found.';
  end if;

  if v_uid is not null and v_ticket.user_id = v_uid then
    v_allowed := true;
  elsif p_guest_token is not null and char_length(trim(p_guest_token)) >= 16 then
    v_guest_hash := encode(digest(trim(p_guest_token), 'sha256'), 'hex');
    v_allowed := (v_ticket.guest_token_hash = v_guest_hash);
  end if;

  if not v_allowed then
    raise exception 'UNAUTHORIZED: Cannot reopen this ticket.';
  end if;

  if v_ticket.status <> 'Resolved' then
    raise exception 'INVALID_TRANSITION: Only resolved tickets can be reopened.';
  end if;

  update public.support_tickets
  set status = 'Open', updated_at = now()
  where id = p_ticket_id;

  insert into public.support_ticket_status_history (
    ticket_id,
    from_status,
    to_status,
    changed_by
  )
  values (p_ticket_id, v_ticket.status, 'Open', v_uid);
end;
$$;

-- 7. Secure Booking Tracking (requires ownership or guest verification; never booking_code alone)
alter table public.bookings
  add column if not exists tracking_token_hash text;

create or replace function public.track_booking_secure(
  p_booking_code text,
  p_tracking_token text default null
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
  v_code text := upper(trim(coalesce(p_booking_code, '')));
  v_booking public.bookings;
  v_worker_name text;
  v_assignment_status text;
  v_authorized boolean := false;
begin
  if v_code = '' then
    return null;
  end if;

  select * into v_booking
  from public.bookings
  where booking_code = v_code;

  if not found then
    return null;
  end if;

  if v_uid is not null and (v_booking.user_id = v_uid or public.has_role('admin')) then
    v_authorized := true;
  elsif p_tracking_token is not null and char_length(trim(p_tracking_token)) >= 16 then
    v_authorized := (
      v_booking.tracking_token_hash =
      encode(digest(trim(p_tracking_token), 'sha256'), 'hex')
    );
  end if;

  if not v_authorized then
    return jsonb_build_object('authorized', false);
  end if;

  select w.full_name, a.status
  into v_worker_name, v_assignment_status
  from public.booking_assignments a
  left join public.workers w on w.id = a.worker_id
  where a.booking_id = v_booking.id
  order by a.updated_at desc
  limit 1;

  return jsonb_build_object(
    'authorized', true,
    'booking_id', v_booking.id,
    'booking_code', v_booking.booking_code,
    'service_title', v_booking.service_title,
    'scheduled_at', v_booking.scheduled_at,
    'total_amount_paise', v_booking.total_amount_paise,
    'status', coalesce(v_assignment_status, v_booking.status),
    'assigned_worker', v_worker_name,
    'address_area', coalesce(v_booking.ephemeral_address->>'area', '')
  );
end;
$$;

revoke all on function public.create_support_ticket(text, text, text, text, text) from public;
grant execute on function public.create_support_ticket(text, text, text, text, text) to anon, authenticated;

revoke all on function public.list_my_support_tickets(text) from public;
grant execute on function public.list_my_support_tickets(text) to anon, authenticated;

revoke all on function public.get_support_ticket_messages_secure(uuid, text) from public;
grant execute on function public.get_support_ticket_messages_secure(uuid, text) to anon, authenticated;

revoke all on function public.send_support_ticket_message_secure(uuid, text, text) from public;
grant execute on function public.send_support_ticket_message_secure(uuid, text, text) to anon, authenticated;

revoke all on function public.reopen_support_ticket_secure(uuid, text) from public;
grant execute on function public.reopen_support_ticket_secure(uuid, text) to anon, authenticated;

revoke all on function public.track_booking_secure(text, text) from public;
grant execute on function public.track_booking_secure(text, text) to anon, authenticated;

create or replace function public.create_validated_booking(
  p_items jsonb,
  p_ephemeral_address jsonb,
  p_scheduled_at timestamptz,
  p_expected_total_paise integer default null,
  p_tracking_token text default null
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_item jsonb;
  v_service_id text;
  v_qty integer;
  v_service record;
  v_total_paise integer := 0;
  v_service_ids text[] := '{}';
  v_titles text[] := '{}';
  v_booking_code text;
  v_booking_id uuid;
  v_first_title text;
  v_tracking_hash text := null;
begin
  if p_items is null or jsonb_typeof(p_items) <> 'array' or jsonb_array_length(p_items) = 0 then
    raise exception 'CART_EMPTY: Cart must contain at least one service.';
  end if;

  for v_item in select * from jsonb_array_elements(p_items)
  loop
    v_service_id := coalesce(v_item->>'service_id', '');
    v_qty := coalesce((v_item->>'quantity')::integer, 0);

    if v_service_id = '' or v_qty <= 0 then
      raise exception 'INVALID_ITEM: Each cart item requires a valid service and positive quantity.';
    end if;

    select id, title, base_price_paise, is_active
    into v_service
    from public.services
    where id = v_service_id;

    if not found or not v_service.is_active then
      raise exception 'SERVICE_UNAVAILABLE: %', v_service_id;
    end if;

    v_total_paise := v_total_paise + (v_service.base_price_paise * v_qty);
    v_service_ids := array_append(v_service_ids, v_service.id);
    v_titles := array_append(v_titles, v_service.title);
  end loop;

  if p_expected_total_paise is not null and p_expected_total_paise <> v_total_paise then
    raise exception 'PRICE_CHANGED: %', v_total_paise;
  end if;

  if p_tracking_token is not null and char_length(trim(p_tracking_token)) >= 16 then
    v_tracking_hash := encode(digest(trim(p_tracking_token), 'sha256'), 'hex');
  end if;

  v_booking_code := 'CH-' || upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 6));
  v_first_title := case
    when array_length(v_titles, 1) > 1 then v_titles[1] || ' +' || (array_length(v_titles, 1) - 1)::text || ' more'
    else v_titles[1]
  end;

  insert into public.bookings (
    booking_code,
    user_id,
    service_title,
    service_ids,
    ephemeral_address,
    scheduled_at,
    total_amount_paise,
    status,
    tracking_token_hash
  )
  values (
    v_booking_code,
    auth.uid(),
    v_first_title,
    v_service_ids,
    coalesce(p_ephemeral_address, '{}'::jsonb),
    p_scheduled_at,
    v_total_paise,
    'pending',
    v_tracking_hash
  )
  returning id into v_booking_id;

  return jsonb_build_object(
    'booking_id', v_booking_id,
    'booking_code', v_booking_code,
    'total_amount_paise', v_total_paise,
    'status', 'pending'
  );
end;
$$;

revoke all on function public.create_validated_booking(jsonb, jsonb, timestamptz, integer, text) from public;
grant execute on function public.create_validated_booking(jsonb, jsonb, timestamptz, integer, text) to anon, authenticated;
