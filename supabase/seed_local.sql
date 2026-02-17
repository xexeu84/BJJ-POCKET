-- Seed data for local/dev testing
-- Run after supabase/schema.sql

insert into academies (name, slug, address, city, country, location, verified, is_active)
values
  (
    'Alliance San Diego',
    'alliance-san-diego',
    '123 Mission St',
    'San Diego',
    'US',
    st_setsrid(st_makepoint(-117.1611, 32.7157), 4326)::geography,
    true,
    true
  ),
  (
    'Gracie Barra Austin',
    'gracie-barra-austin',
    '456 Congress Ave',
    'Austin',
    'US',
    st_setsrid(st_makepoint(-97.7431, 30.2672), 4326)::geography,
    true,
    true
  ),
  (
    'Atos HQ',
    'atos-hq',
    '789 Market St',
    'San Diego',
    'US',
    st_setsrid(st_makepoint(-117.1296, 32.8328), 4326)::geography,
    true,
    true
  )
on conflict (slug) do nothing;

insert into federation_orgs (code, name, country, website, is_active)
values
  ('IBJJF', 'International Brazilian Jiu-Jitsu Federation', 'US', 'https://ibjjf.com', true),
  ('AJP', 'Abu Dhabi Jiu-Jitsu Pro', 'AE', 'https://ajptour.com/en', true),
  ('JJIF', 'Ju-Jitsu International Federation', 'AE', 'https://jjif.sport', true),
  ('CBJJ', 'Confederacao Brasileira de Jiu-Jitsu', 'BR', 'https://cbjj.com.br', true),
  ('NABJJF', 'North American BJJ Federation', 'US', 'https://nabjjf.com', true),
  ('SMOOTHCOMP', 'Smoothcomp', 'SE', 'https://smoothcomp.com', true),
  ('GRAPPLING_INDUSTRIES', 'Grappling Industries', 'US', 'https://grapplingindustries.com', true)
on conflict (code) do update
set
  name = excluded.name,
  country = excluded.country,
  website = excluded.website,
  is_active = excluded.is_active;

-- Optional Open Mat samples can be created after users exist.
-- Example:
-- insert into open_mat_sessions (host_user_id, academy_id, title, gi_mode, start_at, end_at, capacity)
-- values (
--   '00000000-0000-0000-0000-000000000000',
--   (select id from academies where slug = 'alliance-san-diego'),
--   'Sunday Open Mat',
--   'both',
--   now() + interval '1 day',
--   now() + interval '1 day 2 hour',
--   24
-- );
