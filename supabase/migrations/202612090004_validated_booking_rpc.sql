-- Backend-authoritative booking creation and price validation RPC.
-- Never trusts client-submitted prices; computes total from public.services.

create or replace function public.create_validated_booking(
  p_items jsonb,
  p_ephemeral_address jsonb,
  p_scheduled_at timestamptz,
  p_expected_total_paise integer default null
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
    status
  )
  values (
    v_booking_code,
    auth.uid(),
    v_first_title,
    v_service_ids,
    coalesce(p_ephemeral_address, '{}'::jsonb),
    p_scheduled_at,
    v_total_paise,
    'pending'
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

revoke all on function public.create_validated_booking(jsonb, jsonb, timestamptz, integer) from public;
grant execute on function public.create_validated_booking(jsonb, jsonb, timestamptz, integer) to anon, authenticated;
