-- Confirmed Clean House residential cleaning service catalog seed.
-- Unconfirmed categories (e.g. pest control, AC cleaning) are intentionally excluded.

insert into public.services (id, title, category, description, duration_minutes, base_price_paise, is_active)
values
  ('regular-home', 'Regular Home Cleaning', 'regular_home', 'Dusting, sweeping, and mopping across living and bedrooms.', 90, 5900, true),
  ('deep-cleaning', 'Full Home Deep Cleaning', 'deep_cleaning', 'Room-by-room sanitization covering floors, upholstery, bathrooms, and kitchen surfaces with eco-safe solutions.', 270, 12900, true),
  ('kitchen-cleaning', 'Kitchen Cleaning', 'kitchen', 'Degreasing, exterior surface care, sink, and counter polish.', 75, 4900, true),
  ('bathroom-cleaning', 'Bathroom Cleaning', 'bathroom', 'Descaling, tile scrub, and fixture sanitization.', 60, 3900, true),
  ('sofa-upholstery', 'Sofa & Upholstery Cleaning', 'sofa_upholstery', 'Foam and steam extraction for fabric and leatherette sofas.', 75, 4900, true),
  ('carpet-rug', 'Carpet & Rug Cleaning', 'carpet_rug', 'Deep steam and stain removal for area rugs and carpets.', 60, 4500, true),
  ('window-cleaning', 'Window Cleaning', 'window', 'Streak-free glass, frames, and sliding tracks.', 50, 3500, true)
on conflict (id) do nothing;
