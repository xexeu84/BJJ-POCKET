-- BJJ Pocket MVP schema for Supabase/PostgreSQL
-- Run in Supabase SQL editor as a single script.

create extension if not exists pgcrypto;
create extension if not exists postgis;

-- ---------- Types ----------
do $$
begin
  if not exists (select 1 from pg_type where typname = 'belt_rank') then
    create type belt_rank as enum ('white', 'blue', 'purple', 'brown', 'black');
  end if;

  if not exists (select 1 from pg_type where typname = 'mission_frequency') then
    create type mission_frequency as enum ('daily', 'weekly');
  end if;

  if not exists (select 1 from pg_type where typname = 'open_mat_status') then
    create type open_mat_status as enum ('scheduled', 'cancelled', 'completed');
  end if;

  if not exists (select 1 from pg_type where typname = 'point_source') then
    create type point_source as enum ('checkin', 'mission', 'open_mat_attendance', 'open_mat_host_bonus', 'manual_admin');
  end if;

  if not exists (select 1 from pg_type where typname = 'card_rarity') then
    create type card_rarity as enum ('common', 'uncommon', 'rare', 'epic', 'legendary', 'mythic');
  end if;

  if not exists (select 1 from pg_type where typname = 'card_source') then
    create type card_source as enum ('championship_win', 'open_mat_streak_milestone');
  end if;

  if not exists (select 1 from pg_type where typname = 'championship_tier') then
    create type championship_tier as enum ('local', 'regional', 'national', 'continental', 'world');
  end if;

  if not exists (select 1 from pg_type where typname = 'open_mat_match_status') then
    create type open_mat_match_status as enum ('pending_loser_confirmation', 'confirmed', 'rejected');
  end if;

  if not exists (select 1 from pg_type where typname = 'profile_role') then
    create type profile_role as enum ('student', 'teacher');
  end if;

  if not exists (select 1 from pg_type where typname = 'collaborator_specialty') then
    create type collaborator_specialty as enum (
      'osteopath',
      'physiotherapist',
      'nutritionist',
      'sports_psychologist',
      'strength_conditioning',
      'sports_massage'
    );
  end if;

  if not exists (select 1 from pg_type where typname = 'marketplace_seller_type') then
    create type marketplace_seller_type as enum ('academy', 'store', 'collaborator');
  end if;

  if not exists (select 1 from pg_type where typname = 'marketplace_listing_type') then
    create type marketplace_listing_type as enum (
      'kimono',
      'equipment',
      'class_package',
      'private_class',
      'new_student_signup',
      'membership',
      'recovery_session'
    );
  end if;

  if not exists (select 1 from pg_type where typname = 'marketplace_order_status') then
    create type marketplace_order_status as enum ('pending', 'completed', 'cancelled', 'refunded');
  end if;

  if not exists (select 1 from pg_type where typname = 'quality_seal_status') then
    create type quality_seal_status as enum ('none', 'verified', 'revoked');
  end if;

  if not exists (select 1 from pg_type where typname = 'federation_membership_status') then
    create type federation_membership_status as enum ('linked', 'active', 'inactive', 'suspended');
  end if;

  if not exists (select 1 from pg_type where typname = 'class_session_status') then
    create type class_session_status as enum ('scheduled', 'completed', 'cancelled');
  end if;

  if not exists (select 1 from pg_type where typname = 'class_attendance_status') then
    create type class_attendance_status as enum ('requested', 'confirmed', 'rejected');
  end if;

  if not exists (select 1 from pg_type where typname = 'skill_level') then
    create type skill_level as enum ('fundamentals', 'intermediate', 'advanced', 'expert');
  end if;

  if not exists (select 1 from pg_type where typname = 'skill_status') then
    create type skill_status as enum ('reported', 'verified', 'rejected');
  end if;

  if not exists (select 1 from pg_type where typname = 'academy_plan_tier') then
    create type academy_plan_tier as enum ('free', 'school_os_lite', 'school_os_pro');
  end if;

  if not exists (select 1 from pg_type where typname = 'academy_plan_status') then
    create type academy_plan_status as enum ('trialing', 'active', 'past_due', 'cancelled');
  end if;

  if not exists (select 1 from pg_type where typname = 'academy_member_status') then
    create type academy_member_status as enum ('active', 'paused', 'inactive');
  end if;

  if not exists (select 1 from pg_type where typname = 'school_finance_entry_type') then
    create type school_finance_entry_type as enum ('income', 'expense');
  end if;

  if not exists (select 1 from pg_type where typname = 'school_finance_entry_category') then
    create type school_finance_entry_category as enum (
      'membership',
      'product_sale',
      'service_sale',
      'payroll',
      'rent',
      'utilities',
      'equipment',
      'tax',
      'other'
    );
  end if;

  if not exists (select 1 from pg_type where typname = 'school_document_type') then
    create type school_document_type as enum ('invoice', 'receipt');
  end if;

  if not exists (select 1 from pg_type where typname = 'school_document_status') then
    create type school_document_status as enum ('draft', 'issued', 'paid', 'void');
  end if;

  if not exists (select 1 from pg_type where typname = 'inventory_movement_type') then
    create type inventory_movement_type as enum ('in', 'out', 'adjustment');
  end if;

  if not exists (select 1 from pg_type where typname = 'championship_match_status') then
    create type championship_match_status as enum ('reported', 'verified', 'rejected');
  end if;

  if not exists (select 1 from pg_type where typname = 'bjj_event_type') then
    create type bjj_event_type as enum (
      'championship',
      'seminar',
      'camp',
      'open_mat',
      'workshop',
      'superfight',
      'other'
    );
  end if;

  if not exists (select 1 from pg_type where typname = 'event_status') then
    create type event_status as enum ('scheduled', 'completed', 'cancelled');
  end if;

  if not exists (select 1 from pg_type where typname = 'crowdfunding_campaign_status') then
    create type crowdfunding_campaign_status as enum ('draft', 'active', 'funded', 'closed', 'cancelled');
  end if;

  if not exists (select 1 from pg_type where typname = 'crowdfunding_contribution_status') then
    create type crowdfunding_contribution_status as enum ('pledged', 'confirmed', 'cancelled', 'refunded');
  end if;

  if not exists (select 1 from pg_type where typname = 'crowdfunding_disbursement_status') then
    create type crowdfunding_disbursement_status as enum ('requested', 'approved', 'paid', 'rejected');
  end if;

  if not exists (select 1 from pg_type where typname = 'crowdfunding_contribution_kind') then
    create type crowdfunding_contribution_kind as enum ('altruistic_donation', 'card_purchase');
  end if;

  if not exists (select 1 from pg_type where typname = 'crowdfunding_card_offer_status') then
    create type crowdfunding_card_offer_status as enum ('active', 'sold', 'cancelled');
  end if;

  if not exists (select 1 from pg_type where typname = 'safety_incident_type') then
    create type safety_incident_type as enum (
      'harassment',
      'sexual_assault',
      'sexual_harassment',
      'stalking',
      'violence',
      'discrimination',
      'other'
    );
  end if;

  if not exists (select 1 from pg_type where typname = 'safety_report_status') then
    create type safety_report_status as enum ('submitted', 'in_review', 'escalated', 'resolved', 'dismissed');
  end if;

  if not exists (select 1 from pg_type where typname = 'women_group_visibility') then
    create type women_group_visibility as enum ('public', 'private');
  end if;

  if not exists (select 1 from pg_type where typname = 'women_group_member_role') then
    create type women_group_member_role as enum ('owner', 'moderator', 'member');
  end if;
end
$$;

alter type card_source add value if not exists 'federation_sync';
alter type card_source add value if not exists 'training_title';
alter type card_source add value if not exists 'skill_mastery';
alter type card_source add value if not exists 'graduation_milestone';
alter type card_source add value if not exists 'achievement_pack';
alter type card_source add value if not exists 'championship_duel';

-- ---------- Utility functions ----------
create or replace function set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create or replace function belt_rank_order(p_belt belt_rank)
returns smallint
language sql
immutable
as $$
  select case p_belt
    when 'white' then 1
    when 'blue' then 2
    when 'purple' then 3
    when 'brown' then 4
    when 'black' then 5
  end;
$$;

create or replace function uuid_from_text(p_input text)
returns uuid
language sql
immutable
as $$
  select (
    substr(md5(coalesce(p_input, '')), 1, 8) || '-' ||
    substr(md5(coalesce(p_input, '')), 9, 4) || '-' ||
    substr(md5(coalesce(p_input, '')), 13, 4) || '-' ||
    substr(md5(coalesce(p_input, '')), 17, 4) || '-' ||
    substr(md5(coalesce(p_input, '')), 21, 12)
  )::uuid;
$$;

-- ---------- Core tables ----------
create table if not exists academies (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug text unique,
  address text,
  city text not null,
  country text not null default 'US',
  location geography(point, 4326) not null,
  verified boolean not null default false,
  created_by uuid references auth.users(id),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_academies_location on academies using gist (location);
create index if not exists idx_academies_city on academies (city);

alter table academies
  add column if not exists quality_seal quality_seal_status not null default 'none',
  add column if not exists quality_seal_issued_at timestamptz,
  add column if not exists quality_seal_note text;

create index if not exists idx_academies_quality_seal on academies (quality_seal, city);

create table if not exists profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null,
  role profile_role not null default 'student',
  belt belt_rank not null default 'white',
  weight_kg numeric(5,2),
  city text,
  country text not null default 'US',
  home_academy_id uuid references academies(id),
  level int not null default 1 check (level >= 1),
  xp_total int not null default 0 check (xp_total >= 0),
  coins int not null default 0 check (coins >= 0),
  streak_days int not null default 0 check (streak_days >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_profiles_city on profiles (city);
create index if not exists idx_profiles_home_academy on profiles (home_academy_id);

alter table profiles
  add column if not exists role profile_role not null default 'student';

create index if not exists idx_profiles_role on profiles (role);

create or replace function is_teacher(p_user_id uuid)
returns boolean
language sql
stable
as $$
  select exists (
    select 1
    from profiles p
    where p.id = p_user_id
      and p.role = 'teacher'
  );
$$;

create or replace function is_academy_owner(
  p_academy_id uuid,
  p_user_id uuid
)
returns boolean
language sql
stable
as $$
  select exists (
    select 1
    from academies a
    where a.id = p_academy_id
      and a.created_by = p_user_id
  );
$$;

create or replace function training_title_rarity(p_level text)
returns card_rarity
language plpgsql
immutable
as $$
declare
  v_level text := lower(coalesce(p_level, ''));
begin
  if v_level like '%master%' or v_level like '%instructor head%' then
    return 'legendary';
  elsif v_level like '%black%' or v_level like '%professor%' then
    return 'epic';
  elsif v_level like '%advanced%' or v_level like '%coach%' then
    return 'rare';
  else
    return 'uncommon';
  end if;
end;
$$;

create table if not exists missions (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  title text not null,
  description text,
  frequency mission_frequency not null,
  target_count int not null default 1 check (target_count > 0),
  xp_reward int not null check (xp_reward >= 0),
  coin_reward int not null default 0 check (coin_reward >= 0),
  is_active boolean not null default true,
  starts_at timestamptz,
  ends_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists user_missions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references profiles(id) on delete cascade,
  mission_id uuid not null references missions(id) on delete cascade,
  period_start date not null,
  period_end date not null,
  progress_count int not null default 0 check (progress_count >= 0),
  is_completed boolean not null default false,
  completed_at timestamptz,
  created_at timestamptz not null default now(),
  unique (user_id, mission_id, period_start)
);

create index if not exists idx_user_missions_user_period on user_missions (user_id, period_start desc);
create index if not exists idx_user_missions_completion on user_missions (is_completed, period_end);

create table if not exists checkins (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references profiles(id) on delete cascade,
  academy_id uuid not null references academies(id) on delete cascade,
  checkin_time timestamptz not null default now(),
  checkin_day date not null default (now() at time zone 'utc')::date,
  user_lat double precision,
  user_lng double precision,
  distance_m int,
  is_valid boolean not null default false,
  validation_reason text,
  created_at timestamptz not null default now(),
  unique (user_id, academy_id, checkin_day)
);

create index if not exists idx_checkins_user_time on checkins (user_id, checkin_time desc);
create index if not exists idx_checkins_academy_day on checkins (academy_id, checkin_day desc);
create index if not exists idx_checkins_valid on checkins (is_valid, checkin_day desc);

create table if not exists open_mat_sessions (
  id uuid primary key default gen_random_uuid(),
  host_user_id uuid not null references profiles(id) on delete cascade,
  academy_id uuid not null references academies(id) on delete cascade,
  title text not null,
  gi_mode text not null default 'both' check (gi_mode in ('gi', 'nogi', 'both')),
  belt_min belt_rank,
  belt_max belt_rank,
  start_at timestamptz not null,
  end_at timestamptz not null,
  capacity int not null default 20 check (capacity between 2 and 100),
  status open_mat_status not null default 'scheduled',
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (end_at > start_at),
  check (
    belt_min is null
    or belt_max is null
    or belt_rank_order(belt_min) <= belt_rank_order(belt_max)
  )
);

create index if not exists idx_open_mat_start on open_mat_sessions (start_at);
create index if not exists idx_open_mat_academy on open_mat_sessions (academy_id, start_at);
create index if not exists idx_open_mat_host on open_mat_sessions (host_user_id, start_at desc);

create table if not exists open_mat_attendees (
  id uuid primary key default gen_random_uuid(),
  session_id uuid not null references open_mat_sessions(id) on delete cascade,
  user_id uuid not null references profiles(id) on delete cascade,
  status text not null default 'joined' check (status in ('joined', 'cancelled', 'attended')),
  joined_at timestamptz not null default now(),
  unique (session_id, user_id)
);

create index if not exists idx_open_mat_attendees_session on open_mat_attendees (session_id, status);
create index if not exists idx_open_mat_attendees_user on open_mat_attendees (user_id, joined_at desc);

create table if not exists points_ledger (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references profiles(id) on delete cascade,
  source point_source not null,
  source_id uuid,
  xp_delta int not null default 0,
  coin_delta int not null default 0,
  meta jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create index if not exists idx_points_ledger_user_time on points_ledger (user_id, created_at desc);
create index if not exists idx_points_ledger_source on points_ledger (source, created_at desc);
create unique index if not exists uq_points_ledger_source_user
  on points_ledger (source, source_id, user_id)
  where source_id is not null;

create table if not exists weekly_rankings (
  week_start date not null,
  scope text not null check (scope in ('global', 'city')),
  city text not null default '',
  user_id uuid not null references profiles(id) on delete cascade,
  xp_points int not null default 0,
  position int not null check (position > 0),
  generated_at timestamptz not null default now(),
  primary key (week_start, scope, city, user_id)
);

create index if not exists idx_weekly_rankings_lookup on weekly_rankings (scope, city, week_start, position);

create table if not exists kids_class_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references profiles(id) on delete cascade,
  class_day date not null default (now() at time zone 'utc')::date,
  focus_minutes int not null default 0 check (focus_minutes >= 0 and focus_minutes <= 120),
  warmup_completed boolean not null default false,
  teamwork_completed boolean not null default false,
  respect_completed boolean not null default false,
  note text,
  is_validated boolean not null default false,
  validated_by uuid references profiles(id),
  validated_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id, class_day)
);

create index if not exists idx_kids_class_logs_user_day on kids_class_logs (user_id, class_day desc);
create index if not exists idx_kids_class_logs_validation on kids_class_logs (is_validated, class_day desc);

create table if not exists training_class_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references profiles(id) on delete cascade,
  academy_id uuid not null references academies(id) on delete cascade,
  class_day date not null default (now() at time zone 'utc')::date,
  class_type text not null check (
    class_type in (
      'gi',
      'nogi',
      'drills',
      'mobility',
      'strength',
      'kids',
      'openmat',
      'competition_class'
    )
  ),
  duration_minutes int not null check (duration_minutes between 15 and 240),
  focus_score int not null check (focus_score between 1 and 10),
  effort_score int not null check (effort_score between 1 and 10),
  learning_note text,
  coach_feedback text,
  coach_score int check (coach_score between 1 and 10),
  validated_by_coach boolean not null default false,
  validated_by uuid references profiles(id),
  validated_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_training_class_logs_user_day on training_class_logs (user_id, class_day desc);
create index if not exists idx_training_class_logs_academy_day on training_class_logs (academy_id, class_day desc);
create index if not exists idx_training_class_logs_validation on training_class_logs (validated_by_coach, class_day desc);

create table if not exists class_sessions (
  id uuid primary key default gen_random_uuid(),
  academy_id uuid not null references academies(id) on delete cascade,
  teacher_user_id uuid not null references profiles(id) on delete cascade,
  title text not null,
  class_type text not null check (
    class_type in (
      'gi',
      'nogi',
      'drills',
      'mobility',
      'strength',
      'kids',
      'openmat',
      'competition_class'
    )
  ),
  starts_at timestamptz not null,
  ends_at timestamptz not null,
  capacity int not null default 40 check (capacity between 2 and 120),
  status class_session_status not null default 'scheduled',
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (ends_at > starts_at)
);

create index if not exists idx_class_sessions_academy_time on class_sessions (academy_id, starts_at desc);
create index if not exists idx_class_sessions_teacher_time on class_sessions (teacher_user_id, starts_at desc);
create index if not exists idx_class_sessions_status_time on class_sessions (status, starts_at);

create table if not exists class_attendances (
  id uuid primary key default gen_random_uuid(),
  session_id uuid not null references class_sessions(id) on delete cascade,
  student_user_id uuid not null references profiles(id) on delete cascade,
  status class_attendance_status not null default 'requested',
  student_note text,
  teacher_note text,
  requested_at timestamptz not null default now(),
  teacher_confirmed_by uuid references profiles(id),
  teacher_confirmed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (session_id, student_user_id)
);

create index if not exists idx_class_attendances_session_status on class_attendances (session_id, status);
create index if not exists idx_class_attendances_student_time on class_attendances (student_user_id, requested_at desc);
create index if not exists idx_class_attendances_confirmed_time on class_attendances (status, teacher_confirmed_at desc);

create table if not exists skill_catalog (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  name text not null,
  description text,
  level skill_level not null default 'fundamentals',
  target_belt belt_rank,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create index if not exists idx_skill_catalog_level on skill_catalog (level, is_active);
create index if not exists idx_skill_catalog_target_belt on skill_catalog (target_belt, is_active);

create table if not exists user_skill_achievements (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references profiles(id) on delete cascade,
  skill_id uuid not null references skill_catalog(id) on delete cascade,
  status skill_status not null default 'reported',
  note text,
  reported_at timestamptz not null default now(),
  verified_by uuid references profiles(id),
  verified_at timestamptz,
  unique (user_id, skill_id)
);

create index if not exists idx_user_skill_achievements_user on user_skill_achievements (user_id, reported_at desc);
create index if not exists idx_user_skill_achievements_status on user_skill_achievements (status, reported_at desc);

create table if not exists graduation_requirements (
  id uuid primary key default gen_random_uuid(),
  target_belt belt_rank not null unique,
  required_confirmed_attendances int not null check (required_confirmed_attendances > 0),
  required_verified_skills int not null check (required_verified_skills >= 0),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_graduation_requirements_active on graduation_requirements (is_active, target_belt);

create table if not exists teaching_resources (
  id uuid primary key default gen_random_uuid(),
  teacher_id uuid not null references profiles(id) on delete cascade,
  academy_id uuid references academies(id) on delete set null,
  resource_type text not null check (
    resource_type in (
      'lesson_plan',
      'technique',
      'drill',
      'class_sequence',
      'assessment',
      'reflection'
    )
  ),
  title text not null,
  target_group text not null default 'all' check (target_group in ('kids', 'adults', 'all')),
  belt_focus belt_rank,
  duration_minutes int check (duration_minutes is null or duration_minutes between 5 and 180),
  objective text,
  content text not null,
  tags text[] not null default '{}',
  is_archived boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_teaching_resources_teacher on teaching_resources (teacher_id, updated_at desc);
create index if not exists idx_teaching_resources_academy_group on teaching_resources (academy_id, target_group);
create index if not exists idx_teaching_resources_archived on teaching_resources (is_archived, updated_at desc);
create index if not exists idx_teaching_resources_tags on teaching_resources using gin (tags);

create table if not exists collaborator_profiles (
  id uuid primary key default gen_random_uuid(),
  display_name text not null,
  specialty collaborator_specialty not null,
  academy_id uuid references academies(id) on delete set null,
  city text,
  country text not null default 'US',
  bio text,
  contact_url text,
  verified boolean not null default false,
  is_active boolean not null default true,
  created_by uuid not null references profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_collaborator_profiles_specialty on collaborator_profiles (specialty, city);
create index if not exists idx_collaborator_profiles_academy on collaborator_profiles (academy_id, specialty);
create index if not exists idx_collaborator_profiles_creator on collaborator_profiles (created_by, updated_at desc);

create table if not exists marketplace_listings (
  id uuid primary key default gen_random_uuid(),
  seller_type marketplace_seller_type not null,
  seller_profile_id uuid references profiles(id) on delete set null,
  academy_id uuid references academies(id) on delete set null,
  collaborator_id uuid references collaborator_profiles(id) on delete set null,
  listing_type marketplace_listing_type not null,
  title text not null,
  description text,
  price_cents int not null check (price_cents >= 0),
  currency text not null default 'USD',
  commission_bps int not null default 1000 check (commission_bps between 0 and 3000),
  is_active boolean not null default true,
  created_by uuid not null references profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (
    (
      seller_type = 'academy'
      and academy_id is not null
      and collaborator_id is null
    )
    or (
      seller_type = 'collaborator'
      and collaborator_id is not null
      and academy_id is null
    )
    or (
      seller_type = 'store'
      and seller_profile_id is not null
      and academy_id is null
      and collaborator_id is null
    )
  )
);

create index if not exists idx_marketplace_listings_active on marketplace_listings (is_active, listing_type, seller_type);
create index if not exists idx_marketplace_listings_creator on marketplace_listings (created_by, updated_at desc);
create index if not exists idx_marketplace_listings_academy on marketplace_listings (academy_id, is_active);
create index if not exists idx_marketplace_listings_collaborator on marketplace_listings (collaborator_id, is_active);

create table if not exists marketplace_orders (
  id uuid primary key default gen_random_uuid(),
  listing_id uuid not null references marketplace_listings(id) on delete cascade,
  buyer_user_id uuid references profiles(id) on delete set null,
  quantity int not null default 1 check (quantity > 0),
  gross_amount_cents int not null check (gross_amount_cents >= 0),
  commission_bps int not null check (commission_bps between 0 and 3000),
  platform_fee_cents int not null check (platform_fee_cents >= 0),
  seller_amount_cents int not null check (seller_amount_cents >= 0),
  status marketplace_order_status not null default 'completed',
  external_reference text,
  note text,
  created_by uuid not null references profiles(id) on delete cascade,
  created_at timestamptz not null default now()
);

create index if not exists idx_marketplace_orders_listing_time on marketplace_orders (listing_id, created_at desc);
create index if not exists idx_marketplace_orders_buyer on marketplace_orders (buyer_user_id, created_at desc);
create index if not exists idx_marketplace_orders_status_time on marketplace_orders (status, created_at desc);
create unique index if not exists uq_marketplace_orders_external_reference
  on marketplace_orders (external_reference)
  where external_reference is not null;

create table if not exists federation_orgs (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  name text not null,
  country text not null default 'US',
  website text,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists user_federation_links (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references profiles(id) on delete cascade,
  federation_id uuid not null references federation_orgs(id) on delete cascade,
  external_member_id text not null,
  athlete_name text,
  membership_status federation_membership_status not null default 'linked',
  current_rank_position int check (current_rank_position is null or current_rank_position > 0),
  last_synced_at timestamptz,
  linked_at timestamptz not null default now(),
  meta jsonb not null default '{}'::jsonb,
  unique (user_id, federation_id, external_member_id)
);

create index if not exists idx_user_federation_links_user on user_federation_links (user_id, linked_at desc);
create index if not exists idx_user_federation_links_status on user_federation_links (membership_status, last_synced_at desc);

create table if not exists federation_rank_snapshots (
  id uuid primary key default gen_random_uuid(),
  link_id uuid not null references user_federation_links(id) on delete cascade,
  snapshot_day date not null default current_date,
  belt belt_rank,
  division text,
  rank_position int check (rank_position is null or rank_position > 0),
  ranking_points int check (ranking_points is null or ranking_points >= 0),
  source_url text,
  meta jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create index if not exists idx_federation_rank_snapshots_link_day on federation_rank_snapshots (link_id, snapshot_day desc);
create index if not exists idx_federation_rank_snapshots_rank on federation_rank_snapshots (rank_position, snapshot_day desc);
create unique index if not exists uq_federation_rank_snapshots_daily_division
  on federation_rank_snapshots (link_id, snapshot_day, coalesce(division, ''));

create table if not exists federation_rank_feed_entries (
  id uuid primary key default gen_random_uuid(),
  federation_id uuid not null references federation_orgs(id) on delete cascade,
  external_member_id text not null,
  athlete_name text,
  snapshot_day date not null default current_date,
  belt belt_rank,
  division text,
  rank_position int check (rank_position is null or rank_position > 0),
  ranking_points int check (ranking_points is null or ranking_points >= 0),
  membership_status federation_membership_status not null default 'active',
  source_url text,
  meta jsonb not null default '{}'::jsonb,
  ingested_at timestamptz not null default now()
);

create unique index if not exists uq_federation_rank_feed_daily
  on federation_rank_feed_entries (federation_id, external_member_id, snapshot_day, coalesce(division, ''));
create index if not exists idx_federation_rank_feed_member_day
  on federation_rank_feed_entries (federation_id, external_member_id, snapshot_day desc, ingested_at desc);
create index if not exists idx_federation_rank_feed_rank_day
  on federation_rank_feed_entries (rank_position, snapshot_day desc);

create table if not exists user_training_titles (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references profiles(id) on delete cascade,
  title_name text not null,
  issuing_org text not null,
  level text,
  issued_at date,
  status text not null default 'reported' check (status in ('reported', 'verified', 'rejected')),
  proof_url text,
  note text,
  verified_by uuid references profiles(id),
  verified_at timestamptz,
  created_at timestamptz not null default now()
);

create index if not exists idx_user_training_titles_user on user_training_titles (user_id, created_at desc);
create index if not exists idx_user_training_titles_status on user_training_titles (status, created_at desc);
create unique index if not exists uq_user_training_title_unique
  on user_training_titles (user_id, lower(title_name), lower(issuing_org), coalesce(issued_at, '1900-01-01'::date));

create table if not exists championships (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  organization text not null,
  tier championship_tier not null,
  importance_score int not null default 50 check (importance_score between 1 and 100),
  event_date date not null,
  city text,
  country text not null default 'US',
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_championships_event_date on championships (event_date desc);
create index if not exists idx_championships_tier on championships (tier, importance_score desc);
create unique index if not exists uq_championship_unique
  on championships (lower(name), lower(organization), event_date);

alter table championships
  add column if not exists federation_id uuid references federation_orgs(id) on delete set null,
  add column if not exists external_event_id text,
  add column if not exists registration_deadline date,
  add column if not exists event_end_date date,
  add column if not exists status event_status not null default 'scheduled',
  add column if not exists source_url text,
  add column if not exists venue_name text,
  add column if not exists is_featured boolean not null default false;

create unique index if not exists uq_championship_external_event
  on championships (federation_id, external_event_id)
  where external_event_id is not null and federation_id is not null;
create index if not exists idx_championships_status_date on championships (status, event_date desc);
create index if not exists idx_championships_federation_date on championships (federation_id, event_date desc);

create table if not exists bjj_events (
  id uuid primary key default gen_random_uuid(),
  federation_id uuid references federation_orgs(id) on delete set null,
  external_event_id text,
  event_type bjj_event_type not null default 'other',
  status event_status not null default 'scheduled',
  title text not null,
  organizer text,
  description text,
  starts_at timestamptz not null,
  ends_at timestamptz,
  registration_deadline timestamptz,
  city text,
  country text not null default 'US',
  venue_name text,
  source_url text,
  is_featured boolean not null default false,
  is_active boolean not null default true,
  meta jsonb not null default '{}'::jsonb,
  created_by uuid references profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create unique index if not exists uq_bjj_events_external
  on bjj_events (federation_id, external_event_id)
  where federation_id is not null and external_event_id is not null;
create index if not exists idx_bjj_events_type_status_start
  on bjj_events (event_type, status, starts_at desc);
create index if not exists idx_bjj_events_city_country
  on bjj_events (city, country, starts_at desc);

create table if not exists athlete_crowdfunding_campaigns (
  id uuid primary key default gen_random_uuid(),
  athlete_user_id uuid not null references profiles(id) on delete cascade,
  championship_id uuid references championships(id) on delete set null,
  bjj_event_id uuid references bjj_events(id) on delete set null,
  title text not null,
  story text,
  expense_breakdown jsonb not null default '{}'::jsonb,
  goal_amount_cents int not null check (goal_amount_cents > 0),
  funded_amount_cents int not null default 0 check (funded_amount_cents >= 0),
  currency text not null default 'USD',
  status crowdfunding_campaign_status not null default 'draft',
  starts_at timestamptz not null default now(),
  ends_at timestamptz not null,
  city text,
  country text not null default 'US',
  is_featured boolean not null default false,
  is_active boolean not null default true,
  created_by uuid not null references profiles(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (ends_at > starts_at)
);

create index if not exists idx_crowdfunding_campaigns_status_time
  on athlete_crowdfunding_campaigns (status, starts_at desc, ends_at asc);
create index if not exists idx_crowdfunding_campaigns_athlete
  on athlete_crowdfunding_campaigns (athlete_user_id, created_at desc);
create index if not exists idx_crowdfunding_campaigns_event
  on athlete_crowdfunding_campaigns (championship_id, bjj_event_id);

create table if not exists athlete_crowdfunding_card_offers (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references athlete_crowdfunding_campaigns(id) on delete cascade,
  card_id uuid not null references collectible_cards(id) on delete cascade,
  seller_user_id uuid not null references profiles(id) on delete cascade,
  ask_amount_cents int not null check (ask_amount_cents > 0),
  currency text not null default 'USD',
  status crowdfunding_card_offer_status not null default 'active',
  note text,
  listed_at timestamptz not null default now(),
  sold_at timestamptz,
  buyer_user_id uuid references profiles(id) on delete set null
);

create index if not exists idx_crowdfunding_card_offers_campaign_status
  on athlete_crowdfunding_card_offers (campaign_id, status, listed_at desc);
create index if not exists idx_crowdfunding_card_offers_seller_status
  on athlete_crowdfunding_card_offers (seller_user_id, status, listed_at desc);
create unique index if not exists uq_crowdfunding_card_offer_active_card
  on athlete_crowdfunding_card_offers (card_id)
  where status = 'active';

create table if not exists athlete_crowdfunding_contributions (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references athlete_crowdfunding_campaigns(id) on delete cascade,
  supporter_user_id uuid references profiles(id) on delete set null,
  amount_cents int not null check (amount_cents > 0),
  currency text not null default 'USD',
  status crowdfunding_contribution_status not null default 'pledged',
  is_anonymous boolean not null default false,
  external_reference text,
  note text,
  created_by uuid not null references profiles(id),
  created_at timestamptz not null default now(),
  confirmed_at timestamptz
);

create index if not exists idx_crowdfunding_contributions_campaign_time
  on athlete_crowdfunding_contributions (campaign_id, created_at desc);
create index if not exists idx_crowdfunding_contributions_supporter_time
  on athlete_crowdfunding_contributions (supporter_user_id, created_at desc);
create unique index if not exists uq_crowdfunding_contribution_external_ref
  on athlete_crowdfunding_contributions (external_reference)
  where external_reference is not null;

alter table athlete_crowdfunding_contributions
  add column if not exists contribution_kind crowdfunding_contribution_kind not null default 'altruistic_donation',
  add column if not exists reward_card_offer_id uuid references athlete_crowdfunding_card_offers(id) on delete set null;

create index if not exists idx_crowdfunding_contributions_kind
  on athlete_crowdfunding_contributions (campaign_id, contribution_kind, created_at desc);
create index if not exists idx_crowdfunding_contributions_reward_offer
  on athlete_crowdfunding_contributions (reward_card_offer_id, created_at desc);

create table if not exists athlete_crowdfunding_disbursements (
  id uuid primary key default gen_random_uuid(),
  campaign_id uuid not null references athlete_crowdfunding_campaigns(id) on delete cascade,
  amount_cents int not null check (amount_cents > 0),
  category text not null check (category in ('travel', 'lodging', 'registration', 'nutrition', 'equipment', 'other')),
  description text,
  proof_url text,
  status crowdfunding_disbursement_status not null default 'requested',
  requested_by uuid not null references profiles(id),
  approved_by uuid references profiles(id),
  requested_at timestamptz not null default now(),
  resolved_at timestamptz
);

create index if not exists idx_crowdfunding_disbursements_campaign_status
  on athlete_crowdfunding_disbursements (campaign_id, status, requested_at desc);

create table if not exists safety_incident_reports (
  id uuid primary key default gen_random_uuid(),
  reporter_user_id uuid not null references profiles(id) on delete cascade,
  accused_user_id uuid references profiles(id) on delete set null,
  academy_id uuid references academies(id) on delete set null,
  class_session_id uuid references class_sessions(id) on delete set null,
  open_mat_session_id uuid references open_mat_sessions(id) on delete set null,
  incident_type safety_incident_type not null,
  description text not null,
  evidence_url text,
  incident_at timestamptz,
  location_note text,
  status safety_report_status not null default 'submitted',
  priority smallint not null default 3 check (priority between 1 and 5),
  confidential boolean not null default true,
  assigned_to uuid references profiles(id) on delete set null,
  resolution_note text,
  resolved_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (
    class_session_id is null
    or open_mat_session_id is null
  )
);

create index if not exists idx_safety_reports_reporter_time
  on safety_incident_reports (reporter_user_id, created_at desc);
create index if not exists idx_safety_reports_accused_time
  on safety_incident_reports (accused_user_id, created_at desc);
create index if not exists idx_safety_reports_status_priority
  on safety_incident_reports (status, priority, created_at desc);

create table if not exists women_support_groups (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  description text,
  academy_id uuid references academies(id) on delete set null,
  city text,
  country text not null default 'US',
  visibility women_group_visibility not null default 'private',
  is_active boolean not null default true,
  created_by uuid not null references profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_women_support_groups_city
  on women_support_groups (city, country, created_at desc);
create index if not exists idx_women_support_groups_academy
  on women_support_groups (academy_id, created_at desc);

create table if not exists women_support_group_members (
  group_id uuid not null references women_support_groups(id) on delete cascade,
  user_id uuid not null references profiles(id) on delete cascade,
  member_role women_group_member_role not null default 'member',
  joined_at timestamptz not null default now(),
  is_active boolean not null default true,
  primary key (group_id, user_id)
);

create index if not exists idx_women_group_members_user
  on women_support_group_members (user_id, joined_at desc);

create table if not exists user_championship_results (
  id uuid primary key default gen_random_uuid(),
  championship_id uuid not null references championships(id) on delete cascade,
  user_id uuid not null references profiles(id) on delete cascade,
  position int not null check (position > 0),
  division text,
  status text not null default 'reported' check (status in ('reported', 'verified', 'rejected')),
  note text,
  reported_at timestamptz not null default now(),
  verified_by uuid references profiles(id),
  verified_at timestamptz
);

create index if not exists idx_user_championship_results_user on user_championship_results (user_id, reported_at desc);
create index if not exists idx_user_championship_results_status on user_championship_results (status, reported_at desc);
create unique index if not exists uq_user_championship_result_unique
  on user_championship_results (championship_id, user_id, coalesce(division, ''), position);

create table if not exists open_mat_matches (
  id uuid primary key default gen_random_uuid(),
  session_id uuid not null references open_mat_sessions(id) on delete cascade,
  winner_user_id uuid not null references profiles(id) on delete cascade,
  loser_user_id uuid not null references profiles(id) on delete cascade,
  winner_nfc_hash text not null,
  loser_nfc_hash text not null,
  status open_mat_match_status not null default 'pending_loser_confirmation',
  note text,
  created_by uuid not null references profiles(id),
  created_at timestamptz not null default now(),
  confirmed_by uuid references profiles(id),
  confirmed_at timestamptz,
  check (winner_user_id <> loser_user_id)
);

create index if not exists idx_open_mat_matches_session on open_mat_matches (session_id, created_at desc);
create index if not exists idx_open_mat_matches_winner on open_mat_matches (winner_user_id, status, created_at desc);
create index if not exists idx_open_mat_matches_loser on open_mat_matches (loser_user_id, status, created_at desc);
create unique index if not exists uq_open_mat_match_pending_pair
  on open_mat_matches (session_id, winner_user_id, loser_user_id)
  where status = 'pending_loser_confirmation';

create table if not exists user_open_mat_streaks (
  user_id uuid primary key references profiles(id) on delete cascade,
  current_win_streak int not null default 0 check (current_win_streak >= 0),
  best_win_streak int not null default 0 check (best_win_streak >= 0),
  last_win_match_id uuid references open_mat_matches(id),
  updated_at timestamptz not null default now()
);

create index if not exists idx_user_open_mat_streaks_best on user_open_mat_streaks (best_win_streak desc);

create table if not exists collectible_cards (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references profiles(id) on delete cascade,
  source_type card_source not null,
  source_id uuid not null,
  title text not null,
  description text,
  rarity card_rarity not null,
  art_seed text not null,
  meta jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  unique (user_id, source_type, source_id)
);

create index if not exists idx_collectible_cards_user_created on collectible_cards (user_id, created_at desc);
create index if not exists idx_collectible_cards_rarity on collectible_cards (rarity, created_at desc);

alter table collectible_cards
  add column if not exists is_transferable boolean not null default false,
  add column if not exists transfer_locked_until timestamptz,
  add column if not exists last_transferred_at timestamptz,
  add column if not exists max_units int not null default 1 check (max_units > 0),
  add column if not exists unit_no int not null default 1 check (unit_no > 0);

create index if not exists idx_collectible_cards_transferable
  on collectible_cards (user_id, is_transferable, rarity, created_at);

alter table open_mat_matches
  add column if not exists winner_confirmation_card_id uuid references collectible_cards(id) on delete set null,
  add column if not exists loser_confirmation_card_id uuid references collectible_cards(id) on delete set null;

create table if not exists card_transfer_events (
  id uuid primary key default gen_random_uuid(),
  card_id uuid,
  action text not null check (action in ('transfer', 'burn')),
  from_user_id uuid references profiles(id) on delete set null,
  to_user_id uuid references profiles(id) on delete set null,
  context_source_id uuid,
  reason text,
  created_at timestamptz not null default now()
);

create index if not exists idx_card_transfer_events_owner_time
  on card_transfer_events (from_user_id, to_user_id, created_at desc);
create index if not exists idx_card_transfer_events_card_time
  on card_transfer_events (card_id, created_at desc);

create table if not exists championship_matches (
  id uuid primary key default gen_random_uuid(),
  championship_id uuid not null references championships(id) on delete cascade,
  winner_user_id uuid not null references profiles(id) on delete cascade,
  loser_user_id uuid not null references profiles(id) on delete cascade,
  status championship_match_status not null default 'reported',
  reported_by uuid not null references profiles(id),
  reported_at timestamptz not null default now(),
  verified_by uuid references profiles(id),
  verified_at timestamptz,
  note text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (winner_user_id <> loser_user_id)
);

create index if not exists idx_championship_matches_championship_status
  on championship_matches (championship_id, status, reported_at desc);
create index if not exists idx_championship_matches_winner
  on championship_matches (winner_user_id, status, reported_at desc);
create index if not exists idx_championship_matches_loser
  on championship_matches (loser_user_id, status, reported_at desc);
create unique index if not exists uq_championship_matches_reported_pair
  on championship_matches (championship_id, winner_user_id, loser_user_id)
  where status = 'reported'::championship_match_status;

-- School OS (paid management suite for academies)
create table if not exists academy_business_plans (
  id uuid primary key default gen_random_uuid(),
  academy_id uuid not null references academies(id) on delete cascade,
  plan_tier academy_plan_tier not null default 'school_os_lite',
  status academy_plan_status not null default 'trialing',
  monthly_price_cents int not null default 9900 check (monthly_price_cents >= 0),
  max_active_students int not null default 200 check (max_active_students > 0),
  modules jsonb not null default '{}'::jsonb,
  trial_ends_at timestamptz,
  current_period_ends_at timestamptz,
  created_by uuid not null references profiles(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (academy_id)
);

create index if not exists idx_academy_business_plans_status
  on academy_business_plans (status, plan_tier, updated_at desc);

create table if not exists academy_student_enrollments (
  id uuid primary key default gen_random_uuid(),
  academy_id uuid not null references academies(id) on delete cascade,
  student_user_id uuid not null references profiles(id) on delete cascade,
  status academy_member_status not null default 'active',
  monthly_fee_cents int check (monthly_fee_cents is null or monthly_fee_cents >= 0),
  joined_on date not null default current_date,
  left_on date,
  note text,
  created_by uuid not null references profiles(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (academy_id, student_user_id)
);

create index if not exists idx_academy_student_enrollments_academy_status
  on academy_student_enrollments (academy_id, status, updated_at desc);
create index if not exists idx_academy_student_enrollments_student
  on academy_student_enrollments (student_user_id, updated_at desc);

create table if not exists school_finance_entries (
  id uuid primary key default gen_random_uuid(),
  academy_id uuid not null references academies(id) on delete cascade,
  entry_type school_finance_entry_type not null,
  category school_finance_entry_category not null,
  amount_cents int not null check (amount_cents > 0),
  occurred_on date not null default current_date,
  description text,
  related_enrollment_id uuid references academy_student_enrollments(id) on delete set null,
  related_marketplace_order_id uuid references marketplace_orders(id) on delete set null,
  created_by uuid not null references profiles(id),
  created_at timestamptz not null default now()
);

create index if not exists idx_school_finance_entries_academy_day
  on school_finance_entries (academy_id, occurred_on desc, created_at desc);
create index if not exists idx_school_finance_entries_type_category
  on school_finance_entries (entry_type, category, occurred_on desc);

create table if not exists school_payroll_entries (
  id uuid primary key default gen_random_uuid(),
  academy_id uuid not null references academies(id) on delete cascade,
  staff_user_id uuid references profiles(id) on delete set null,
  staff_name text not null,
  gross_amount_cents int not null check (gross_amount_cents > 0),
  tax_withholding_cents int not null default 0 check (tax_withholding_cents >= 0),
  net_amount_cents int not null check (net_amount_cents >= 0),
  pay_date date not null default current_date,
  note text,
  created_by uuid not null references profiles(id),
  created_at timestamptz not null default now()
);

create index if not exists idx_school_payroll_entries_academy_payday
  on school_payroll_entries (academy_id, pay_date desc, created_at desc);

create table if not exists school_billing_documents (
  id uuid primary key default gen_random_uuid(),
  academy_id uuid not null references academies(id) on delete cascade,
  document_type school_document_type not null,
  status school_document_status not null default 'issued',
  document_number text not null,
  student_user_id uuid references profiles(id) on delete set null,
  enrollment_id uuid references academy_student_enrollments(id) on delete set null,
  issue_date date not null default current_date,
  due_date date,
  amount_cents int not null check (amount_cents >= 0),
  currency text not null default 'USD',
  note text,
  meta jsonb not null default '{}'::jsonb,
  created_by uuid not null references profiles(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (academy_id, document_number)
);

create index if not exists idx_school_billing_documents_academy_status
  on school_billing_documents (academy_id, status, issue_date desc);
create index if not exists idx_school_billing_documents_student
  on school_billing_documents (student_user_id, issue_date desc);

create table if not exists school_inventory_items (
  id uuid primary key default gen_random_uuid(),
  academy_id uuid not null references academies(id) on delete cascade,
  sku text not null,
  title text not null,
  stock_qty int not null default 0 check (stock_qty >= 0),
  reorder_threshold int not null default 0 check (reorder_threshold >= 0),
  cost_cents int check (cost_cents is null or cost_cents >= 0),
  price_cents int check (price_cents is null or price_cents >= 0),
  is_active boolean not null default true,
  created_by uuid not null references profiles(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (academy_id, sku)
);

create index if not exists idx_school_inventory_items_academy_stock
  on school_inventory_items (academy_id, is_active, stock_qty asc);

create table if not exists school_inventory_movements (
  id uuid primary key default gen_random_uuid(),
  academy_id uuid not null references academies(id) on delete cascade,
  item_id uuid not null references school_inventory_items(id) on delete cascade,
  movement_type inventory_movement_type not null,
  quantity int not null check (quantity > 0),
  unit_cost_cents int check (unit_cost_cents is null or unit_cost_cents >= 0),
  note text,
  created_by uuid not null references profiles(id),
  created_at timestamptz not null default now()
);

create index if not exists idx_school_inventory_movements_item_time
  on school_inventory_movements (item_id, created_at desc);
create index if not exists idx_school_inventory_movements_academy_time
  on school_inventory_movements (academy_id, created_at desc);

-- ---------- Triggers ----------
drop trigger if exists trg_academies_updated_at on academies;
create trigger trg_academies_updated_at
before update on academies
for each row execute function set_updated_at();

drop trigger if exists trg_profiles_updated_at on profiles;
create trigger trg_profiles_updated_at
before update on profiles
for each row execute function set_updated_at();

drop trigger if exists trg_open_mat_sessions_updated_at on open_mat_sessions;
create trigger trg_open_mat_sessions_updated_at
before update on open_mat_sessions
for each row execute function set_updated_at();

drop trigger if exists trg_kids_class_logs_updated_at on kids_class_logs;
create trigger trg_kids_class_logs_updated_at
before update on kids_class_logs
for each row execute function set_updated_at();

drop trigger if exists trg_training_class_logs_updated_at on training_class_logs;
create trigger trg_training_class_logs_updated_at
before update on training_class_logs
for each row execute function set_updated_at();

drop trigger if exists trg_class_sessions_updated_at on class_sessions;
create trigger trg_class_sessions_updated_at
before update on class_sessions
for each row execute function set_updated_at();

drop trigger if exists trg_class_attendances_updated_at on class_attendances;
create trigger trg_class_attendances_updated_at
before update on class_attendances
for each row execute function set_updated_at();

drop trigger if exists trg_graduation_requirements_updated_at on graduation_requirements;
create trigger trg_graduation_requirements_updated_at
before update on graduation_requirements
for each row execute function set_updated_at();

drop trigger if exists trg_teaching_resources_updated_at on teaching_resources;
create trigger trg_teaching_resources_updated_at
before update on teaching_resources
for each row execute function set_updated_at();

drop trigger if exists trg_collaborator_profiles_updated_at on collaborator_profiles;
create trigger trg_collaborator_profiles_updated_at
before update on collaborator_profiles
for each row execute function set_updated_at();

drop trigger if exists trg_marketplace_listings_updated_at on marketplace_listings;
create trigger trg_marketplace_listings_updated_at
before update on marketplace_listings
for each row execute function set_updated_at();

drop trigger if exists trg_championships_updated_at on championships;
create trigger trg_championships_updated_at
before update on championships
for each row execute function set_updated_at();

drop trigger if exists trg_bjj_events_updated_at on bjj_events;
create trigger trg_bjj_events_updated_at
before update on bjj_events
for each row execute function set_updated_at();

drop trigger if exists trg_crowdfunding_campaigns_updated_at on athlete_crowdfunding_campaigns;
create trigger trg_crowdfunding_campaigns_updated_at
before update on athlete_crowdfunding_campaigns
for each row execute function set_updated_at();

drop trigger if exists trg_safety_reports_updated_at on safety_incident_reports;
create trigger trg_safety_reports_updated_at
before update on safety_incident_reports
for each row execute function set_updated_at();

drop trigger if exists trg_women_support_groups_updated_at on women_support_groups;
create trigger trg_women_support_groups_updated_at
before update on women_support_groups
for each row execute function set_updated_at();

drop trigger if exists trg_championship_matches_updated_at on championship_matches;
create trigger trg_championship_matches_updated_at
before update on championship_matches
for each row execute function set_updated_at();

drop trigger if exists trg_user_open_mat_streaks_updated_at on user_open_mat_streaks;
create trigger trg_user_open_mat_streaks_updated_at
before update on user_open_mat_streaks
for each row execute function set_updated_at();

drop trigger if exists trg_academy_business_plans_updated_at on academy_business_plans;
create trigger trg_academy_business_plans_updated_at
before update on academy_business_plans
for each row execute function set_updated_at();

drop trigger if exists trg_academy_student_enrollments_updated_at on academy_student_enrollments;
create trigger trg_academy_student_enrollments_updated_at
before update on academy_student_enrollments
for each row execute function set_updated_at();

drop trigger if exists trg_school_billing_documents_updated_at on school_billing_documents;
create trigger trg_school_billing_documents_updated_at
before update on school_billing_documents
for each row execute function set_updated_at();

drop trigger if exists trg_school_inventory_items_updated_at on school_inventory_items;
create trigger trg_school_inventory_items_updated_at
before update on school_inventory_items
for each row execute function set_updated_at();

create or replace function checkin_before_insert()
returns trigger
language plpgsql
as $$
declare
  academy_location geography(point, 4326);
  computed_distance int;
  recent_checkin_exists boolean;
begin
  -- Normalize day in UTC for daily uniqueness.
  new.checkin_day := (new.checkin_time at time zone 'utc')::date;

  -- Rule: 60 min cooldown across different academies.
  select exists (
    select 1
    from checkins c
    where c.user_id = new.user_id
      and c.checkin_time >= new.checkin_time - interval '60 minutes'
      and c.academy_id <> new.academy_id
  ) into recent_checkin_exists;

  if recent_checkin_exists then
    new.is_valid := false;
    new.validation_reason := 'cooldown_violation';
    return new;
  end if;

  -- Rule: require user coordinates.
  if new.user_lat is null or new.user_lng is null then
    new.is_valid := false;
    new.validation_reason := 'missing_coordinates';
    return new;
  end if;

  select a.location into academy_location
  from academies a
  where a.id = new.academy_id and a.is_active = true;

  if academy_location is null then
    new.is_valid := false;
    new.validation_reason := 'academy_not_active';
    return new;
  end if;

  computed_distance := round(
    st_distance(
      academy_location,
      st_setsrid(st_makepoint(new.user_lng, new.user_lat), 4326)::geography
    )
  );
  new.distance_m := computed_distance;

  if computed_distance <= 120 then
    new.is_valid := true;
    new.validation_reason := 'ok';
  else
    new.is_valid := false;
    new.validation_reason := 'too_far';
  end if;

  return new;
end;
$$;

drop trigger if exists trg_checkin_before_insert on checkins;
create trigger trg_checkin_before_insert
before insert on checkins
for each row execute function checkin_before_insert();

-- ---------- Points and level ----------
create or replace function grant_points(
  p_user_id uuid,
  p_source point_source,
  p_source_id uuid default null,
  p_xp_delta int default 0,
  p_coin_delta int default 0,
  p_meta jsonb default '{}'::jsonb
)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  inserted_rows int;
begin
  if p_source_id is null then
    insert into points_ledger (user_id, source, source_id, xp_delta, coin_delta, meta)
    values (p_user_id, p_source, p_source_id, p_xp_delta, p_coin_delta, coalesce(p_meta, '{}'::jsonb));
  else
    insert into points_ledger (user_id, source, source_id, xp_delta, coin_delta, meta)
    values (p_user_id, p_source, p_source_id, p_xp_delta, p_coin_delta, coalesce(p_meta, '{}'::jsonb))
    on conflict (source, source_id, user_id) where source_id is not null do nothing;

    get diagnostics inserted_rows = row_count;
    if inserted_rows = 0 then
      return;
    end if;
  end if;

  update profiles
  set
    xp_total = greatest(0, xp_total + p_xp_delta),
    coins = greatest(0, coins + p_coin_delta),
    level = greatest(1, ((greatest(0, xp_total + p_xp_delta)) / 500) + 1)
  where id = p_user_id;
end;
$$;

revoke all on function grant_points(uuid, point_source, uuid, int, int, jsonb) from public;
grant execute on function grant_points(uuid, point_source, uuid, int, int, jsonb) to service_role;

create or replace function upsert_my_profile(
  p_display_name text,
  p_belt belt_rank default 'white',
  p_weight_kg numeric default null,
  p_city text default null,
  p_country text default 'US',
  p_home_academy_id uuid default null
)
returns profiles
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_profile profiles;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  insert into profiles (id, display_name, belt, weight_kg, city, country, home_academy_id)
  values (v_user_id, p_display_name, p_belt, p_weight_kg, p_city, coalesce(p_country, 'US'), p_home_academy_id)
  on conflict (id) do update set
    display_name = excluded.display_name,
    belt = excluded.belt,
    weight_kg = excluded.weight_kg,
    city = excluded.city,
    country = excluded.country,
    home_academy_id = excluded.home_academy_id
  returning * into v_profile;

  return v_profile;
end;
$$;

revoke all on function upsert_my_profile(text, belt_rank, numeric, text, text, uuid) from public;
grant execute on function upsert_my_profile(text, belt_rank, numeric, text, text, uuid) to authenticated;

create or replace function set_my_profile_role(
  p_role profile_role
)
returns profiles
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_profile profiles;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  update profiles
  set role = coalesce(p_role, 'student'::profile_role)
  where id = v_user_id
  returning * into v_profile;

  if v_profile.id is null then
    raise exception 'profile_not_found';
  end if;

  return v_profile;
end;
$$;

revoke all on function set_my_profile_role(profile_role) from public;
grant execute on function set_my_profile_role(profile_role) to authenticated;

create or replace function upsert_teaching_resource(
  p_resource_id uuid default null,
  p_title text default null,
  p_resource_type text default 'lesson_plan',
  p_target_group text default 'all',
  p_belt_focus belt_rank default null,
  p_duration_minutes int default null,
  p_objective text default null,
  p_content text default null,
  p_tags text[] default '{}',
  p_academy_id uuid default null,
  p_is_archived boolean default false
)
returns teaching_resources
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_resource teaching_resources;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  if not is_teacher(v_user_id) then
    raise exception 'teacher_role_required';
  end if;

  if nullif(trim(coalesce(p_title, '')), '') is null then
    raise exception 'title_required';
  end if;

  if nullif(trim(coalesce(p_content, '')), '') is null then
    raise exception 'content_required';
  end if;

  if p_resource_id is null then
    insert into teaching_resources (
      teacher_id,
      academy_id,
      resource_type,
      title,
      target_group,
      belt_focus,
      duration_minutes,
      objective,
      content,
      tags,
      is_archived
    )
    values (
      v_user_id,
      p_academy_id,
      lower(coalesce(p_resource_type, 'lesson_plan')),
      trim(p_title),
      lower(coalesce(p_target_group, 'all')),
      p_belt_focus,
      p_duration_minutes,
      nullif(trim(coalesce(p_objective, '')), ''),
      trim(p_content),
      coalesce(p_tags, '{}'),
      coalesce(p_is_archived, false)
    )
    returning * into v_resource;
  else
    update teaching_resources t
    set
      academy_id = p_academy_id,
      resource_type = lower(coalesce(p_resource_type, t.resource_type)),
      title = trim(coalesce(p_title, t.title)),
      target_group = lower(coalesce(p_target_group, t.target_group)),
      belt_focus = p_belt_focus,
      duration_minutes = p_duration_minutes,
      objective = nullif(trim(coalesce(p_objective, t.objective)), ''),
      content = trim(coalesce(p_content, t.content)),
      tags = coalesce(p_tags, t.tags),
      is_archived = coalesce(p_is_archived, t.is_archived)
    where t.id = p_resource_id
      and t.teacher_id = v_user_id
    returning * into v_resource;

    if v_resource.id is null then
      raise exception 'resource_not_found_or_forbidden';
    end if;
  end if;

  return v_resource;
end;
$$;

revoke all on function upsert_teaching_resource(uuid, text, text, text, belt_rank, int, text, text, text[], uuid, boolean) from public;
grant execute on function upsert_teaching_resource(uuid, text, text, text, belt_rank, int, text, text, text[], uuid, boolean) to authenticated;

create or replace function list_my_teaching_resources(
  p_include_archived boolean default false,
  p_target_group text default null
)
returns setof teaching_resources
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  if not is_teacher(v_user_id) then
    raise exception 'teacher_role_required';
  end if;

  return query
  select t.*
  from teaching_resources t
  where t.teacher_id = v_user_id
    and (coalesce(p_include_archived, false) = true or t.is_archived = false)
    and (p_target_group is null or lower(t.target_group) = lower(p_target_group))
  order by t.updated_at desc;
end;
$$;

revoke all on function list_my_teaching_resources(boolean, text) from public;
grant execute on function list_my_teaching_resources(boolean, text) to authenticated;

create or replace function create_class_session(
  p_academy_id uuid,
  p_title text,
  p_class_type text default 'gi',
  p_starts_at timestamptz default null,
  p_ends_at timestamptz default null,
  p_capacity int default 40,
  p_notes text default null
)
returns class_sessions
language plpgsql
security definer
set search_path = public
as $$
declare
  v_teacher_id uuid;
  v_session class_sessions;
begin
  v_teacher_id := auth.uid();
  if v_teacher_id is null then
    raise exception 'not_authenticated';
  end if;

  if not is_teacher(v_teacher_id) then
    raise exception 'teacher_role_required';
  end if;

  if nullif(trim(coalesce(p_title, '')), '') is null then
    raise exception 'title_required';
  end if;

  if p_starts_at is null or p_ends_at is null or p_ends_at <= p_starts_at then
    raise exception 'invalid_session_window';
  end if;

  if not exists (
    select 1
    from academies a
    where a.id = p_academy_id
      and a.is_active = true
  ) then
    raise exception 'academy_not_found_or_inactive';
  end if;

  insert into class_sessions (
    academy_id,
    teacher_user_id,
    title,
    class_type,
    starts_at,
    ends_at,
    capacity,
    notes
  )
  values (
    p_academy_id,
    v_teacher_id,
    trim(p_title),
    lower(coalesce(p_class_type, 'gi')),
    p_starts_at,
    p_ends_at,
    greatest(2, least(coalesce(p_capacity, 40), 120)),
    nullif(trim(coalesce(p_notes, '')), '')
  )
  returning * into v_session;

  return v_session;
end;
$$;

revoke all on function create_class_session(uuid, text, text, timestamptz, timestamptz, int, text) from public;
grant execute on function create_class_session(uuid, text, text, timestamptz, timestamptz, int, text) to authenticated;

create or replace function request_class_attendance(
  p_session_id uuid,
  p_student_note text default null
)
returns class_attendances
language plpgsql
security definer
set search_path = public
as $$
declare
  v_student_id uuid;
  v_session class_sessions;
  v_attendance class_attendances;
  v_current_count int;
begin
  v_student_id := auth.uid();
  if v_student_id is null then
    raise exception 'not_authenticated';
  end if;

  if is_teacher(v_student_id) then
    raise exception 'student_role_required';
  end if;

  select *
    into v_session
  from class_sessions s
  where s.id = p_session_id
  for update;

  if v_session.id is null then
    raise exception 'class_session_not_found';
  end if;

  if v_session.status <> 'scheduled'::class_session_status then
    raise exception 'class_session_not_available';
  end if;

  if v_session.teacher_user_id = v_student_id then
    raise exception 'teacher_cannot_request_own_attendance';
  end if;

  select *
    into v_attendance
  from class_attendances a
  where a.session_id = p_session_id
    and a.student_user_id = v_student_id
  for update;

  if v_attendance.id is not null and v_attendance.status = 'confirmed'::class_attendance_status then
    return v_attendance;
  end if;

  if v_attendance.id is null or v_attendance.status = 'rejected'::class_attendance_status then
    select count(*)
      into v_current_count
    from class_attendances a
    where a.session_id = p_session_id
      and a.status in ('requested'::class_attendance_status, 'confirmed'::class_attendance_status);

    if v_current_count >= v_session.capacity then
      raise exception 'class_session_full';
    end if;
  end if;

  if v_attendance.id is null then
    insert into class_attendances (
      session_id,
      student_user_id,
      status,
      student_note
    )
    values (
      p_session_id,
      v_student_id,
      'requested'::class_attendance_status,
      nullif(trim(coalesce(p_student_note, '')), '')
    )
    returning * into v_attendance;
  else
    update class_attendances a
    set
      status = 'requested'::class_attendance_status,
      student_note = nullif(trim(coalesce(p_student_note, a.student_note)), ''),
      teacher_note = null,
      teacher_confirmed_by = null,
      teacher_confirmed_at = null,
      requested_at = now()
    where a.id = v_attendance.id
    returning * into v_attendance;
  end if;

  return v_attendance;
end;
$$;

revoke all on function request_class_attendance(uuid, text) from public;
grant execute on function request_class_attendance(uuid, text) to authenticated;

create or replace function teacher_confirm_class_attendance(
  p_attendance_id uuid,
  p_confirm boolean default true,
  p_teacher_note text default null
)
returns class_attendances
language plpgsql
security definer
set search_path = public
as $$
declare
  v_teacher_id uuid;
  v_attendance class_attendances;
  v_confirmed_count int;
  v_milestone int;
  v_rarity card_rarity;
begin
  v_teacher_id := auth.uid();
  if v_teacher_id is null then
    raise exception 'not_authenticated';
  end if;

  if not is_teacher(v_teacher_id) then
    raise exception 'teacher_role_required';
  end if;

  update class_attendances a
  set
    status = case
      when coalesce(p_confirm, true) then 'confirmed'::class_attendance_status
      else 'rejected'::class_attendance_status
    end,
    teacher_note = nullif(trim(coalesce(p_teacher_note, a.teacher_note)), ''),
    teacher_confirmed_by = v_teacher_id,
    teacher_confirmed_at = now()
  where a.id = p_attendance_id
    and exists (
      select 1
      from class_sessions s
      where s.id = a.session_id
        and s.teacher_user_id = v_teacher_id
    )
  returning * into v_attendance;

  if v_attendance.id is null then
    raise exception 'attendance_not_found_or_forbidden';
  end if;

  if v_attendance.status = 'confirmed'::class_attendance_status then
    perform grant_points(
      v_attendance.student_user_id,
      'manual_admin',
      uuid_from_text('class_attendance_confirmed:' || v_attendance.id::text),
      30,
      6,
      jsonb_build_object(
        'module', 'class_attendance_confirmed',
        'session_id', v_attendance.session_id
      )
    );

    select count(*)
      into v_confirmed_count
    from class_attendances ca
    where ca.student_user_id = v_attendance.student_user_id
      and ca.status = 'confirmed'::class_attendance_status;

    if v_confirmed_count in (25, 50, 100, 200) then
      v_milestone := v_confirmed_count;
      v_rarity := case
        when v_milestone >= 200 then 'legendary'
        when v_milestone >= 100 then 'epic'
        when v_milestone >= 50 then 'rare'
        else 'uncommon'
      end;

      insert into collectible_cards (
        user_id,
        source_type,
        source_id,
        title,
        description,
        rarity,
        art_seed,
        meta
      )
      values (
        v_attendance.student_user_id,
        'graduation_milestone',
        uuid_from_text('attendance_milestone:' || v_attendance.student_user_id::text || ':' || v_milestone::text),
        'Attendance Milestone ' || v_milestone::text,
        'Asistencias validadas por profesor.',
        v_rarity,
        'attendance-milestone:' || v_attendance.student_user_id::text || ':' || v_milestone::text,
        jsonb_build_object(
          'milestone', v_milestone,
          'confirmed_attendances', v_confirmed_count
        )
      )
      on conflict (user_id, source_type, source_id) do nothing;
    end if;
  end if;

  return v_attendance;
end;
$$;

revoke all on function teacher_confirm_class_attendance(uuid, boolean, text) from public;
grant execute on function teacher_confirm_class_attendance(uuid, boolean, text) to authenticated;

create or replace function my_class_attendance_summary(
  p_days int default 30
)
returns table (
  total_requested int,
  total_confirmed int,
  total_rejected int,
  confirmed_last_window int
)
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  if is_teacher(v_user_id) then
    raise exception 'student_role_required';
  end if;

  return query
  select
    count(*) filter (where a.status = 'requested'::class_attendance_status)::int as total_requested,
    count(*) filter (where a.status = 'confirmed'::class_attendance_status)::int as total_confirmed,
    count(*) filter (where a.status = 'rejected'::class_attendance_status)::int as total_rejected,
    count(*) filter (
      where a.status = 'confirmed'::class_attendance_status
        and a.teacher_confirmed_at >= now() - make_interval(days => greatest(1, least(coalesce(p_days, 30), 365)))
    )::int as confirmed_last_window
  from class_attendances a
  where a.student_user_id = v_user_id;
end;
$$;

revoke all on function my_class_attendance_summary(int) from public;
grant execute on function my_class_attendance_summary(int) to authenticated;

create or replace function submit_skill_achievement(
  p_skill_id uuid,
  p_note text default null
)
returns user_skill_achievements
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_achievement user_skill_achievements;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  if is_teacher(v_user_id) then
    raise exception 'student_role_required';
  end if;

  if not exists (
    select 1
    from skill_catalog s
    where s.id = p_skill_id
      and s.is_active = true
  ) then
    raise exception 'skill_not_found_or_inactive';
  end if;

  insert into user_skill_achievements (
    user_id,
    skill_id,
    status,
    note
  )
  values (
    v_user_id,
    p_skill_id,
    'reported'::skill_status,
    nullif(trim(coalesce(p_note, '')), '')
  )
  on conflict (user_id, skill_id) do update
  set
    status = 'reported'::skill_status,
    note = coalesce(excluded.note, user_skill_achievements.note),
    reported_at = now(),
    verified_by = null,
    verified_at = null
  returning * into v_achievement;

  return v_achievement;
end;
$$;

revoke all on function submit_skill_achievement(uuid, text) from public;
grant execute on function submit_skill_achievement(uuid, text) to authenticated;

create or replace function teacher_verify_skill_achievement(
  p_achievement_id uuid,
  p_validate boolean default true,
  p_note text default null
)
returns user_skill_achievements
language plpgsql
security definer
set search_path = public
as $$
declare
  v_teacher_id uuid;
  v_achievement user_skill_achievements;
  v_verified_count int;
  v_milestone int;
  v_rarity card_rarity;
begin
  v_teacher_id := auth.uid();
  if v_teacher_id is null then
    raise exception 'not_authenticated';
  end if;

  if not is_teacher(v_teacher_id) then
    raise exception 'teacher_role_required';
  end if;

  update user_skill_achievements a
  set
    status = case
      when coalesce(p_validate, true) then 'verified'::skill_status
      else 'rejected'::skill_status
    end,
    note = coalesce(p_note, a.note),
    verified_by = v_teacher_id,
    verified_at = now()
  where a.id = p_achievement_id
    and a.user_id <> v_teacher_id
  returning * into v_achievement;

  if v_achievement.id is null then
    raise exception 'skill_achievement_not_found_or_self_validation_not_allowed';
  end if;

  if v_achievement.status = 'verified'::skill_status then
    perform grant_points(
      v_achievement.user_id,
      'manual_admin',
      uuid_from_text('skill_achievement_verified:' || v_achievement.id::text),
      45,
      10,
      jsonb_build_object(
        'module', 'skill_achievement_verified',
        'skill_id', v_achievement.skill_id
      )
    );

    select count(*)
      into v_verified_count
    from user_skill_achievements usa
    where usa.user_id = v_achievement.user_id
      and usa.status = 'verified'::skill_status;

    if v_verified_count in (5, 10, 20, 40) then
      v_milestone := v_verified_count;
      v_rarity := case
        when v_milestone >= 40 then 'legendary'
        when v_milestone >= 20 then 'epic'
        when v_milestone >= 10 then 'rare'
        else 'uncommon'
      end;

      insert into collectible_cards (
        user_id,
        source_type,
        source_id,
        title,
        description,
        rarity,
        art_seed,
        meta
      )
      values (
        v_achievement.user_id,
        'skill_mastery',
        uuid_from_text('skill_mastery_milestone:' || v_achievement.user_id::text || ':' || v_milestone::text),
        'Skill Mastery x' || v_milestone::text,
        'Habilidades verificadas por profesor.',
        v_rarity,
        'skill-mastery:' || v_achievement.user_id::text || ':' || v_milestone::text,
        jsonb_build_object(
          'verified_skills', v_verified_count,
          'milestone', v_milestone
        )
      )
      on conflict (user_id, source_type, source_id) do nothing;
    end if;
  end if;

  return v_achievement;
end;
$$;

revoke all on function teacher_verify_skill_achievement(uuid, boolean, text) from public;
grant execute on function teacher_verify_skill_achievement(uuid, boolean, text) to authenticated;

create or replace function my_graduation_progress()
returns table (
  current_belt belt_rank,
  target_belt belt_rank,
  required_confirmed_attendances int,
  required_verified_skills int,
  confirmed_attendances int,
  verified_skills int,
  graduation_ready boolean,
  progress_score int
)
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_current_belt belt_rank;
  v_target_belt belt_rank;
  v_required_att int := 0;
  v_required_skills int := 0;
  v_confirmed_att int := 0;
  v_verified_skills int := 0;
  v_ready boolean := false;
  v_progress int := 0;
  v_att_weight numeric := 0.6;
  v_skill_weight numeric := 0.4;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  select p.belt
    into v_current_belt
  from profiles p
  where p.id = v_user_id;

  if v_current_belt is null then
    raise exception 'profile_not_found';
  end if;

  v_target_belt := case v_current_belt
    when 'white' then 'blue'::belt_rank
    when 'blue' then 'purple'::belt_rank
    when 'purple' then 'brown'::belt_rank
    when 'brown' then 'black'::belt_rank
    else null
  end;

  select count(*)
    into v_confirmed_att
  from class_attendances a
  where a.student_user_id = v_user_id
    and a.status = 'confirmed'::class_attendance_status;

  select count(*)
    into v_verified_skills
  from user_skill_achievements usa
  where usa.user_id = v_user_id
    and usa.status = 'verified'::skill_status;

  if v_target_belt is not null then
    select
      gr.required_confirmed_attendances,
      gr.required_verified_skills
      into v_required_att, v_required_skills
    from graduation_requirements gr
    where gr.target_belt = v_target_belt
      and gr.is_active = true
    limit 1;

    if v_required_att is null then
      v_required_att := 40;
    end if;

    if v_required_skills is null then
      v_required_skills := 8;
    end if;

    v_ready := (v_confirmed_att >= v_required_att and v_verified_skills >= v_required_skills);

    v_progress := greatest(
      0,
      least(
        100,
        round(
          (
            least(1.0, (v_confirmed_att::numeric / nullif(v_required_att::numeric, 0))) * v_att_weight +
            least(1.0, (v_verified_skills::numeric / nullif(greatest(v_required_skills, 1)::numeric, 0))) * v_skill_weight
          ) * 100
        )::int
      )
    );
  else
    v_required_att := 0;
    v_required_skills := 0;
    v_ready := false;
    v_progress := 100;
  end if;

  return query
  select
    v_current_belt,
    v_target_belt,
    v_required_att,
    v_required_skills,
    v_confirmed_att,
    v_verified_skills,
    v_ready,
    v_progress;
end;
$$;

revoke all on function my_graduation_progress() from public;
grant execute on function my_graduation_progress() to authenticated;

create or replace function claim_graduation_reward()
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_progress record;
  v_rarity card_rarity;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  select *
    into v_progress
  from my_graduation_progress();

  if v_progress.target_belt is null then
    raise exception 'no_next_belt_target';
  end if;

  if not coalesce(v_progress.graduation_ready, false) then
    raise exception 'graduation_requirements_not_met';
  end if;

  perform grant_points(
    v_user_id,
    'manual_admin',
    uuid_from_text('graduation_reward:' || v_user_id::text || ':' || v_progress.target_belt::text),
    180,
    45,
    jsonb_build_object(
      'module', 'graduation_reward',
      'target_belt', v_progress.target_belt
    )
  );

  v_rarity := case v_progress.target_belt::text
    when 'blue' then 'rare'
    when 'purple' then 'epic'
    when 'brown' then 'legendary'
    when 'black' then 'mythic'
    else 'uncommon'
  end;

  insert into collectible_cards (
    user_id,
    source_type,
    source_id,
    title,
    description,
    rarity,
    art_seed,
    meta
  )
  values (
    v_user_id,
    'graduation_milestone',
    uuid_from_text('graduation_card:' || v_user_id::text || ':' || v_progress.target_belt::text),
    'Graduation Ready: ' || upper(v_progress.target_belt::text),
    'Requisitos de asistencia y habilidades completados.',
    v_rarity,
    'graduation-reward:' || v_user_id::text || ':' || v_progress.target_belt::text,
    jsonb_build_object(
      'target_belt', v_progress.target_belt,
      'confirmed_attendances', v_progress.confirmed_attendances,
      'verified_skills', v_progress.verified_skills
    )
  )
  on conflict (user_id, source_type, source_id) do nothing;

  return jsonb_build_object(
    'status', 'ok',
    'target_belt', v_progress.target_belt,
    'confirmed_attendances', v_progress.confirmed_attendances,
    'verified_skills', v_progress.verified_skills
  );
end;
$$;

revoke all on function claim_graduation_reward() from public;
grant execute on function claim_graduation_reward() to authenticated;

create or replace function upsert_collaborator_profile(
  p_collaborator_id uuid default null,
  p_display_name text default null,
  p_specialty collaborator_specialty default 'physiotherapist',
  p_academy_id uuid default null,
  p_city text default null,
  p_country text default 'US',
  p_bio text default null,
  p_contact_url text default null,
  p_verified boolean default false,
  p_is_active boolean default true
)
returns collaborator_profiles
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_profile collaborator_profiles;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  if not is_teacher(v_user_id) then
    raise exception 'teacher_role_required';
  end if;

  if nullif(trim(coalesce(p_display_name, '')), '') is null then
    raise exception 'display_name_required';
  end if;

  if p_collaborator_id is null then
    insert into collaborator_profiles (
      display_name,
      specialty,
      academy_id,
      city,
      country,
      bio,
      contact_url,
      verified,
      is_active,
      created_by
    )
    values (
      trim(p_display_name),
      p_specialty,
      p_academy_id,
      nullif(trim(coalesce(p_city, '')), ''),
      coalesce(p_country, 'US'),
      nullif(trim(coalesce(p_bio, '')), ''),
      nullif(trim(coalesce(p_contact_url, '')), ''),
      coalesce(p_verified, false),
      coalesce(p_is_active, true),
      v_user_id
    )
    returning * into v_profile;
  else
    update collaborator_profiles c
    set
      display_name = trim(coalesce(p_display_name, c.display_name)),
      specialty = coalesce(p_specialty, c.specialty),
      academy_id = p_academy_id,
      city = nullif(trim(coalesce(p_city, c.city)), ''),
      country = coalesce(p_country, c.country),
      bio = nullif(trim(coalesce(p_bio, c.bio)), ''),
      contact_url = nullif(trim(coalesce(p_contact_url, c.contact_url)), ''),
      verified = coalesce(p_verified, c.verified),
      is_active = coalesce(p_is_active, c.is_active)
    where c.id = p_collaborator_id
      and c.created_by = v_user_id
    returning * into v_profile;

    if v_profile.id is null then
      raise exception 'collaborator_not_found_or_forbidden';
    end if;
  end if;

  return v_profile;
end;
$$;

revoke all on function upsert_collaborator_profile(uuid, text, collaborator_specialty, uuid, text, text, text, text, boolean, boolean) from public;
grant execute on function upsert_collaborator_profile(uuid, text, collaborator_specialty, uuid, text, text, text, text, boolean, boolean) to authenticated;

create or replace function list_collaborators(
  p_city text default null,
  p_specialty collaborator_specialty default null,
  p_limit int default 100
)
returns setof collaborator_profiles
language sql
security definer
set search_path = public
as $$
  select c.*
  from collaborator_profiles c
  where c.is_active = true
    and (p_city is null or lower(c.city) = lower(p_city))
    and (p_specialty is null or c.specialty = p_specialty)
  order by c.verified desc, c.updated_at desc
  limit greatest(1, least(coalesce(p_limit, 100), 300));
$$;

revoke all on function list_collaborators(text, collaborator_specialty, int) from public;
grant execute on function list_collaborators(text, collaborator_specialty, int) to authenticated;

create or replace function upsert_marketplace_listing(
  p_listing_id uuid default null,
  p_seller_type marketplace_seller_type default null,
  p_seller_profile_id uuid default null,
  p_academy_id uuid default null,
  p_collaborator_id uuid default null,
  p_listing_type marketplace_listing_type default null,
  p_title text default null,
  p_description text default null,
  p_price_cents int default null,
  p_currency text default null,
  p_commission_bps int default null,
  p_is_active boolean default null
)
returns marketplace_listings
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_listing marketplace_listings;
  v_existing marketplace_listings;
  v_seller_profile_id uuid;
  v_effective_seller_type marketplace_seller_type;
  v_effective_listing_type marketplace_listing_type;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  if p_listing_id is not null then
    select *
      into v_existing
    from marketplace_listings m
    where m.id = p_listing_id
      and m.created_by = v_user_id
    for update;

    if v_existing.id is null then
      raise exception 'listing_not_found_or_forbidden';
    end if;
  end if;

  v_effective_seller_type := coalesce(p_seller_type, v_existing.seller_type, 'academy'::marketplace_seller_type);
  v_effective_listing_type := coalesce(p_listing_type, v_existing.listing_type, 'kimono'::marketplace_listing_type);

  if p_listing_id is null and nullif(trim(coalesce(p_title, '')), '') is null then
    raise exception 'title_required';
  end if;

  if coalesce(p_price_cents, 0) < 0 then
    raise exception 'invalid_price';
  end if;

  if v_effective_seller_type in ('academy', 'collaborator') and not is_teacher(v_user_id) then
    raise exception 'teacher_role_required';
  end if;

  if v_effective_seller_type = 'academy'
     and coalesce(p_academy_id, v_existing.academy_id) is null then
    raise exception 'academy_id_required';
  end if;

  if v_effective_seller_type = 'collaborator' then
    if coalesce(p_collaborator_id, v_existing.collaborator_id) is null then
      raise exception 'collaborator_id_required';
    end if;

    if not exists (
      select 1
      from collaborator_profiles c
      where c.id = coalesce(p_collaborator_id, v_existing.collaborator_id)
        and c.created_by = v_user_id
    ) then
      raise exception 'collaborator_not_found_or_forbidden';
    end if;
  end if;

  v_seller_profile_id := case
    when v_effective_seller_type = 'store' then coalesce(p_seller_profile_id, v_existing.seller_profile_id, v_user_id)
    else null
  end;

  if p_listing_id is null then
    insert into marketplace_listings (
      seller_type,
      seller_profile_id,
      academy_id,
      collaborator_id,
      listing_type,
      title,
      description,
      price_cents,
      currency,
      commission_bps,
      is_active,
      created_by
    )
    values (
      v_effective_seller_type,
      v_seller_profile_id,
      p_academy_id,
      p_collaborator_id,
      v_effective_listing_type,
      trim(coalesce(p_title, '')),
      nullif(trim(coalesce(p_description, '')), ''),
      coalesce(p_price_cents, 0),
      upper(coalesce(p_currency, 'USD')),
      greatest(0, least(coalesce(p_commission_bps, 1000), 3000)),
      coalesce(p_is_active, true),
      v_user_id
    )
    returning * into v_listing;
  else
    update marketplace_listings m
    set
      seller_type = coalesce(p_seller_type, m.seller_type),
      seller_profile_id = case
        when coalesce(p_seller_type, m.seller_type) = 'store' then coalesce(p_seller_profile_id, m.seller_profile_id, v_user_id)
        else null
      end,
      academy_id = case
        when coalesce(p_seller_type, m.seller_type) = 'academy' then coalesce(p_academy_id, m.academy_id)
        else null
      end,
      collaborator_id = case
        when coalesce(p_seller_type, m.seller_type) = 'collaborator' then coalesce(p_collaborator_id, m.collaborator_id)
        else null
      end,
      listing_type = coalesce(p_listing_type, m.listing_type),
      title = coalesce(nullif(trim(coalesce(p_title, '')), ''), m.title),
      description = nullif(trim(coalesce(p_description, m.description)), ''),
      price_cents = greatest(0, coalesce(p_price_cents, m.price_cents)),
      currency = upper(coalesce(p_currency, m.currency)),
      commission_bps = greatest(0, least(coalesce(p_commission_bps, m.commission_bps), 3000)),
      is_active = coalesce(p_is_active, m.is_active)
    where m.id = p_listing_id
      and m.created_by = v_user_id
    returning * into v_listing;

    if v_listing.id is null then
      raise exception 'listing_not_found_or_forbidden';
    end if;
  end if;

  return v_listing;
end;
$$;

revoke all on function upsert_marketplace_listing(uuid, marketplace_seller_type, uuid, uuid, uuid, marketplace_listing_type, text, text, int, text, int, boolean) from public;
grant execute on function upsert_marketplace_listing(uuid, marketplace_seller_type, uuid, uuid, uuid, marketplace_listing_type, text, text, int, text, int, boolean) to authenticated;

create or replace function record_marketplace_sale(
  p_listing_id uuid,
  p_quantity int default 1,
  p_buyer_user_id uuid default null,
  p_gross_amount_cents int default null,
  p_external_reference text default null,
  p_note text default null
)
returns marketplace_orders
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_listing marketplace_listings;
  v_order marketplace_orders;
  v_quantity int;
  v_gross int;
  v_fee int;
  v_seller_amount int;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  v_quantity := greatest(1, coalesce(p_quantity, 1));

  select *
    into v_listing
  from marketplace_listings m
  where m.id = p_listing_id
    and m.is_active = true
  for update;

  if v_listing.id is null then
    raise exception 'listing_not_found_or_inactive';
  end if;

  if v_listing.created_by <> v_user_id then
    raise exception 'only_listing_owner_can_record_sale';
  end if;

  v_gross := coalesce(p_gross_amount_cents, v_listing.price_cents * v_quantity);
  if v_gross < 0 then
    raise exception 'invalid_gross_amount';
  end if;

  v_fee := round((v_gross::numeric * v_listing.commission_bps::numeric) / 10000.0);
  v_seller_amount := greatest(0, v_gross - v_fee);

  insert into marketplace_orders (
    listing_id,
    buyer_user_id,
    quantity,
    gross_amount_cents,
    commission_bps,
    platform_fee_cents,
    seller_amount_cents,
    status,
    external_reference,
    note,
    created_by
  )
  values (
    v_listing.id,
    p_buyer_user_id,
    v_quantity,
    v_gross,
    v_listing.commission_bps,
    v_fee,
    v_seller_amount,
    'completed',
    nullif(trim(coalesce(p_external_reference, '')), ''),
    nullif(trim(coalesce(p_note, '')), ''),
    v_user_id
  )
  returning * into v_order;

  return v_order;
end;
$$;

revoke all on function record_marketplace_sale(uuid, int, uuid, int, text, text) from public;
grant execute on function record_marketplace_sale(uuid, int, uuid, int, text, text) to authenticated;

create or replace function my_marketplace_sales_summary(
  p_days int default 30
)
returns table (
  total_orders int,
  gross_amount_cents bigint,
  platform_fee_cents bigint,
  seller_amount_cents bigint
)
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  return query
  select
    count(*)::int as total_orders,
    coalesce(sum(o.gross_amount_cents), 0)::bigint as gross_amount_cents,
    coalesce(sum(o.platform_fee_cents), 0)::bigint as platform_fee_cents,
    coalesce(sum(o.seller_amount_cents), 0)::bigint as seller_amount_cents
  from marketplace_orders o
  join marketplace_listings l on l.id = o.listing_id
  where l.created_by = v_user_id
    and o.created_at >= now() - make_interval(days => greatest(1, least(coalesce(p_days, 30), 365)));
end;
$$;

revoke all on function my_marketplace_sales_summary(int) from public;
grant execute on function my_marketplace_sales_summary(int) to authenticated;

create or replace function platform_commission_summary(
  p_days int default 30
)
returns table (
  total_orders int,
  gross_amount_cents bigint,
  platform_fee_cents bigint
)
language sql
security definer
set search_path = public
as $$
  select
    count(*)::int as total_orders,
    coalesce(sum(o.gross_amount_cents), 0)::bigint as gross_amount_cents,
    coalesce(sum(o.platform_fee_cents), 0)::bigint as platform_fee_cents
  from marketplace_orders o
  where o.created_at >= now() - make_interval(days => greatest(1, least(coalesce(p_days, 30), 365)));
$$;

revoke all on function platform_commission_summary(int) from public;
grant execute on function platform_commission_summary(int) to service_role;

create or replace function upsert_academy_business_plan(
  p_academy_id uuid,
  p_plan_tier academy_plan_tier default 'school_os_lite',
  p_status academy_plan_status default 'trialing',
  p_monthly_price_cents int default 9900,
  p_max_active_students int default 200,
  p_trial_days int default 14,
  p_modules jsonb default '{}'::jsonb
)
returns academy_business_plans
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_plan academy_business_plans;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  if not is_academy_owner(p_academy_id, v_user_id) then
    raise exception 'academy_owner_required';
  end if;

  insert into academy_business_plans (
    academy_id,
    plan_tier,
    status,
    monthly_price_cents,
    max_active_students,
    modules,
    trial_ends_at,
    current_period_ends_at,
    created_by
  )
  values (
    p_academy_id,
    coalesce(p_plan_tier, 'school_os_lite'::academy_plan_tier),
    coalesce(p_status, 'trialing'::academy_plan_status),
    greatest(0, coalesce(p_monthly_price_cents, 0)),
    greatest(1, coalesce(p_max_active_students, 200)),
    coalesce(p_modules, '{}'::jsonb),
    now() + make_interval(days => greatest(0, least(coalesce(p_trial_days, 14), 60))),
    now() + interval '30 days',
    v_user_id
  )
  on conflict (academy_id) do update
  set
    plan_tier = excluded.plan_tier,
    status = excluded.status,
    monthly_price_cents = excluded.monthly_price_cents,
    max_active_students = excluded.max_active_students,
    modules = excluded.modules,
    trial_ends_at = excluded.trial_ends_at,
    current_period_ends_at = excluded.current_period_ends_at
  returning * into v_plan;

  return v_plan;
end;
$$;

revoke all on function upsert_academy_business_plan(uuid, academy_plan_tier, academy_plan_status, int, int, int, jsonb) from public;
grant execute on function upsert_academy_business_plan(uuid, academy_plan_tier, academy_plan_status, int, int, int, jsonb) to authenticated;

create or replace function upsert_academy_student_enrollment(
  p_enrollment_id uuid default null,
  p_academy_id uuid default null,
  p_student_user_id uuid default null,
  p_status academy_member_status default 'active',
  p_monthly_fee_cents int default null,
  p_joined_on date default current_date,
  p_left_on date default null,
  p_note text default null
)
returns academy_student_enrollments
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_existing academy_student_enrollments;
  v_enrollment academy_student_enrollments;
  v_academy_id uuid;
  v_student_id uuid;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  if p_enrollment_id is not null then
    select *
      into v_existing
    from academy_student_enrollments e
    where e.id = p_enrollment_id;
  end if;

  v_academy_id := coalesce(p_academy_id, v_existing.academy_id);
  v_student_id := coalesce(p_student_user_id, v_existing.student_user_id);

  if v_academy_id is null or v_student_id is null then
    raise exception 'academy_and_student_required';
  end if;

  if not is_academy_owner(v_academy_id, v_user_id) then
    raise exception 'academy_owner_required';
  end if;

  if p_enrollment_id is null then
    insert into academy_student_enrollments (
      academy_id,
      student_user_id,
      status,
      monthly_fee_cents,
      joined_on,
      left_on,
      note,
      created_by
    )
    values (
      v_academy_id,
      v_student_id,
      coalesce(p_status, 'active'::academy_member_status),
      case when p_monthly_fee_cents is null then null else greatest(0, p_monthly_fee_cents) end,
      coalesce(p_joined_on, current_date),
      p_left_on,
      nullif(trim(coalesce(p_note, '')), ''),
      v_user_id
    )
    on conflict (academy_id, student_user_id) do update
    set
      status = excluded.status,
      monthly_fee_cents = excluded.monthly_fee_cents,
      joined_on = excluded.joined_on,
      left_on = excluded.left_on,
      note = excluded.note
    returning * into v_enrollment;
  else
    update academy_student_enrollments e
    set
      status = coalesce(p_status, e.status),
      monthly_fee_cents = coalesce(case when p_monthly_fee_cents is null then null else greatest(0, p_monthly_fee_cents) end, e.monthly_fee_cents),
      joined_on = coalesce(p_joined_on, e.joined_on),
      left_on = case when p_left_on is not null then p_left_on else e.left_on end,
      note = coalesce(nullif(trim(coalesce(p_note, '')), ''), e.note)
    where e.id = p_enrollment_id
    returning * into v_enrollment;
  end if;

  if v_enrollment.id is null then
    raise exception 'enrollment_not_found';
  end if;

  return v_enrollment;
end;
$$;

revoke all on function upsert_academy_student_enrollment(uuid, uuid, uuid, academy_member_status, int, date, date, text) from public;
grant execute on function upsert_academy_student_enrollment(uuid, uuid, uuid, academy_member_status, int, date, date, text) to authenticated;

create or replace function record_school_finance_entry(
  p_academy_id uuid,
  p_entry_type school_finance_entry_type,
  p_category school_finance_entry_category,
  p_amount_cents int,
  p_occurred_on date default current_date,
  p_description text default null,
  p_related_enrollment_id uuid default null,
  p_related_marketplace_order_id uuid default null
)
returns school_finance_entries
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_entry school_finance_entries;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  if not is_academy_owner(p_academy_id, v_user_id) then
    raise exception 'academy_owner_required';
  end if;

  insert into school_finance_entries (
    academy_id,
    entry_type,
    category,
    amount_cents,
    occurred_on,
    description,
    related_enrollment_id,
    related_marketplace_order_id,
    created_by
  )
  values (
    p_academy_id,
    p_entry_type,
    p_category,
    greatest(1, coalesce(p_amount_cents, 0)),
    coalesce(p_occurred_on, current_date),
    nullif(trim(coalesce(p_description, '')), ''),
    p_related_enrollment_id,
    p_related_marketplace_order_id,
    v_user_id
  )
  returning * into v_entry;

  return v_entry;
end;
$$;

revoke all on function record_school_finance_entry(uuid, school_finance_entry_type, school_finance_entry_category, int, date, text, uuid, uuid) from public;
grant execute on function record_school_finance_entry(uuid, school_finance_entry_type, school_finance_entry_category, int, date, text, uuid, uuid) to authenticated;

create or replace function record_school_payroll_entry(
  p_academy_id uuid,
  p_staff_name text,
  p_gross_amount_cents int,
  p_tax_withholding_cents int default 0,
  p_pay_date date default current_date,
  p_staff_user_id uuid default null,
  p_note text default null
)
returns school_payroll_entries
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_entry school_payroll_entries;
  v_net_amount int;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  if not is_academy_owner(p_academy_id, v_user_id) then
    raise exception 'academy_owner_required';
  end if;

  if nullif(trim(coalesce(p_staff_name, '')), '') is null then
    raise exception 'staff_name_required';
  end if;

  v_net_amount := greatest(0, coalesce(p_gross_amount_cents, 0) - greatest(0, coalesce(p_tax_withholding_cents, 0)));
  if v_net_amount <= 0 then
    raise exception 'invalid_payroll_amount';
  end if;

  insert into school_payroll_entries (
    academy_id,
    staff_user_id,
    staff_name,
    gross_amount_cents,
    tax_withholding_cents,
    net_amount_cents,
    pay_date,
    note,
    created_by
  )
  values (
    p_academy_id,
    p_staff_user_id,
    trim(p_staff_name),
    greatest(1, p_gross_amount_cents),
    greatest(0, coalesce(p_tax_withholding_cents, 0)),
    v_net_amount,
    coalesce(p_pay_date, current_date),
    nullif(trim(coalesce(p_note, '')), ''),
    v_user_id
  )
  returning * into v_entry;

  perform record_school_finance_entry(
    p_academy_id,
    'expense',
    'payroll',
    v_net_amount,
    coalesce(p_pay_date, current_date),
    'Payroll: ' || trim(p_staff_name),
    null,
    null
  );

  return v_entry;
end;
$$;

revoke all on function record_school_payroll_entry(uuid, text, int, int, date, uuid, text) from public;
grant execute on function record_school_payroll_entry(uuid, text, int, int, date, uuid, text) to authenticated;

create or replace function issue_school_billing_document(
  p_academy_id uuid,
  p_document_type school_document_type,
  p_document_number text,
  p_amount_cents int,
  p_student_user_id uuid default null,
  p_enrollment_id uuid default null,
  p_issue_date date default current_date,
  p_due_date date default null,
  p_currency text default 'USD',
  p_status school_document_status default 'issued',
  p_note text default null
)
returns school_billing_documents
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_doc school_billing_documents;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  if not is_academy_owner(p_academy_id, v_user_id) then
    raise exception 'academy_owner_required';
  end if;

  if nullif(trim(coalesce(p_document_number, '')), '') is null then
    raise exception 'document_number_required';
  end if;

  insert into school_billing_documents (
    academy_id,
    document_type,
    status,
    document_number,
    student_user_id,
    enrollment_id,
    issue_date,
    due_date,
    amount_cents,
    currency,
    note,
    created_by
  )
  values (
    p_academy_id,
    p_document_type,
    coalesce(p_status, 'issued'::school_document_status),
    trim(p_document_number),
    p_student_user_id,
    p_enrollment_id,
    coalesce(p_issue_date, current_date),
    p_due_date,
    greatest(0, coalesce(p_amount_cents, 0)),
    upper(left(coalesce(p_currency, 'USD'), 3)),
    nullif(trim(coalesce(p_note, '')), ''),
    v_user_id
  )
  returning * into v_doc;

  return v_doc;
end;
$$;

revoke all on function issue_school_billing_document(uuid, school_document_type, text, int, uuid, uuid, date, date, text, school_document_status, text) from public;
grant execute on function issue_school_billing_document(uuid, school_document_type, text, int, uuid, uuid, date, date, text, school_document_status, text) to authenticated;

create or replace function upsert_school_inventory_item(
  p_item_id uuid default null,
  p_academy_id uuid default null,
  p_sku text default null,
  p_title text default null,
  p_stock_qty int default 0,
  p_reorder_threshold int default 0,
  p_cost_cents int default null,
  p_price_cents int default null,
  p_is_active boolean default true
)
returns school_inventory_items
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_existing school_inventory_items;
  v_item school_inventory_items;
  v_academy_id uuid;
  v_sku text;
  v_title text;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  if p_item_id is not null then
    select *
      into v_existing
    from school_inventory_items i
    where i.id = p_item_id;
  end if;

  v_academy_id := coalesce(p_academy_id, v_existing.academy_id);
  if v_academy_id is null then
    raise exception 'academy_required';
  end if;

  if not is_academy_owner(v_academy_id, v_user_id) then
    raise exception 'academy_owner_required';
  end if;

  v_sku := nullif(trim(coalesce(p_sku, v_existing.sku, '')), '');
  v_title := nullif(trim(coalesce(p_title, v_existing.title, '')), '');
  if v_sku is null or v_title is null then
    raise exception 'sku_and_title_required';
  end if;

  if p_item_id is null then
    insert into school_inventory_items (
      academy_id,
      sku,
      title,
      stock_qty,
      reorder_threshold,
      cost_cents,
      price_cents,
      is_active,
      created_by
    )
    values (
      v_academy_id,
      v_sku,
      v_title,
      greatest(0, coalesce(p_stock_qty, 0)),
      greatest(0, coalesce(p_reorder_threshold, 0)),
      case when p_cost_cents is null then null else greatest(0, p_cost_cents) end,
      case when p_price_cents is null then null else greatest(0, p_price_cents) end,
      coalesce(p_is_active, true),
      v_user_id
    )
    on conflict (academy_id, sku) do update
    set
      title = excluded.title,
      stock_qty = excluded.stock_qty,
      reorder_threshold = excluded.reorder_threshold,
      cost_cents = excluded.cost_cents,
      price_cents = excluded.price_cents,
      is_active = excluded.is_active
    returning * into v_item;
  else
    update school_inventory_items i
    set
      sku = v_sku,
      title = v_title,
      stock_qty = greatest(0, coalesce(p_stock_qty, i.stock_qty)),
      reorder_threshold = greatest(0, coalesce(p_reorder_threshold, i.reorder_threshold)),
      cost_cents = coalesce(case when p_cost_cents is null then null else greatest(0, p_cost_cents) end, i.cost_cents),
      price_cents = coalesce(case when p_price_cents is null then null else greatest(0, p_price_cents) end, i.price_cents),
      is_active = coalesce(p_is_active, i.is_active)
    where i.id = p_item_id
    returning * into v_item;
  end if;

  if v_item.id is null then
    raise exception 'inventory_item_not_found';
  end if;

  return v_item;
end;
$$;

revoke all on function upsert_school_inventory_item(uuid, uuid, text, text, int, int, int, int, boolean) from public;
grant execute on function upsert_school_inventory_item(uuid, uuid, text, text, int, int, int, int, boolean) to authenticated;

create or replace function record_school_inventory_movement(
  p_item_id uuid,
  p_movement_type inventory_movement_type,
  p_quantity int,
  p_unit_cost_cents int default null,
  p_note text default null
)
returns school_inventory_movements
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_item school_inventory_items;
  v_movement school_inventory_movements;
  v_new_stock int;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  select *
    into v_item
  from school_inventory_items i
  where i.id = p_item_id
  for update;

  if v_item.id is null then
    raise exception 'inventory_item_not_found';
  end if;

  if not is_academy_owner(v_item.academy_id, v_user_id) then
    raise exception 'academy_owner_required';
  end if;

  if coalesce(p_quantity, 0) <= 0 then
    raise exception 'quantity_must_be_positive';
  end if;

  v_new_stock := case
    when p_movement_type = 'in' then v_item.stock_qty + p_quantity
    when p_movement_type = 'out' then greatest(0, v_item.stock_qty - p_quantity)
    else greatest(0, v_item.stock_qty + p_quantity)
  end;

  update school_inventory_items
  set stock_qty = v_new_stock
  where id = v_item.id;

  insert into school_inventory_movements (
    academy_id,
    item_id,
    movement_type,
    quantity,
    unit_cost_cents,
    note,
    created_by
  )
  values (
    v_item.academy_id,
    v_item.id,
    p_movement_type,
    p_quantity,
    case when p_unit_cost_cents is null then null else greatest(0, p_unit_cost_cents) end,
    nullif(trim(coalesce(p_note, '')), ''),
    v_user_id
  )
  returning * into v_movement;

  return v_movement;
end;
$$;

revoke all on function record_school_inventory_movement(uuid, inventory_movement_type, int, int, text) from public;
grant execute on function record_school_inventory_movement(uuid, inventory_movement_type, int, int, text) to authenticated;

create or replace function school_business_dashboard_summary(
  p_academy_id uuid,
  p_days int default 30
)
returns table (
  academy_id uuid,
  period_days int,
  total_income_cents bigint,
  total_expense_cents bigint,
  net_cashflow_cents bigint,
  active_students int,
  pending_documents int,
  low_stock_items int
)
language sql
security definer
set search_path = public
as $$
  with range_cfg as (
    select greatest(1, least(coalesce(p_days, 30), 365))::int as days_window
  ),
  auth_guard as (
    select is_academy_owner(p_academy_id, auth.uid()) as allowed
  ),
  fin as (
    select
      coalesce(sum(case when f.entry_type = 'income' then f.amount_cents else 0 end), 0)::bigint as income_cents,
      coalesce(sum(case when f.entry_type = 'expense' then f.amount_cents else 0 end), 0)::bigint as expense_cents
    from school_finance_entries f
    cross join range_cfg r
    cross join auth_guard g
    where f.academy_id = p_academy_id
      and g.allowed
      and f.occurred_on >= current_date - r.days_window
  ),
  enr as (
    select count(*)::int as active_students_count
    from academy_student_enrollments e
    cross join auth_guard g
    where e.academy_id = p_academy_id
      and g.allowed
      and e.status = 'active'::academy_member_status
  ),
  docs as (
    select count(*)::int as pending_docs_count
    from school_billing_documents d
    cross join auth_guard g
    where d.academy_id = p_academy_id
      and g.allowed
      and d.status in ('draft', 'issued')
  ),
  inv as (
    select count(*)::int as low_stock_count
    from school_inventory_items i
    cross join auth_guard g
    where i.academy_id = p_academy_id
      and g.allowed
      and i.is_active = true
      and i.stock_qty <= i.reorder_threshold
  )
  select
    p_academy_id,
    (select days_window from range_cfg),
    fin.income_cents,
    fin.expense_cents,
    fin.income_cents - fin.expense_cents,
    enr.active_students_count,
    docs.pending_docs_count,
    inv.low_stock_count
  from fin, enr, docs, inv;
$$;

revoke all on function school_business_dashboard_summary(uuid, int) from public;
grant execute on function school_business_dashboard_summary(uuid, int) to authenticated;

create or replace function upsert_championship_event(
  p_championship_id uuid default null,
  p_name text default null,
  p_organization text default null,
  p_tier championship_tier default null,
  p_importance_score int default 50,
  p_event_date date default null,
  p_city text default null,
  p_country text default 'US',
  p_is_active boolean default true,
  p_federation_code text default null,
  p_external_event_id text default null,
  p_registration_deadline date default null,
  p_event_end_date date default null,
  p_status event_status default 'scheduled',
  p_source_url text default null,
  p_venue_name text default null,
  p_is_featured boolean default false
)
returns championships
language plpgsql
security definer
set search_path = public
as $$
declare
  v_federation_id uuid;
  v_existing championships;
  v_event championships;
  v_name text := nullif(trim(coalesce(p_name, '')), '');
  v_org text := nullif(trim(coalesce(p_organization, '')), '');
  v_event_date date := coalesce(p_event_date, current_date);
begin
  if nullif(trim(coalesce(p_federation_code, '')), '') is not null then
    select f.id
      into v_federation_id
    from federation_orgs f
    where lower(f.code) = lower(trim(p_federation_code))
      and f.is_active = true
    limit 1;
  end if;

  if p_championship_id is not null then
    select *
      into v_existing
    from championships c
    where c.id = p_championship_id;
  elsif v_federation_id is not null and nullif(trim(coalesce(p_external_event_id, '')), '') is not null then
    select *
      into v_existing
    from championships c
    where c.federation_id = v_federation_id
      and c.external_event_id = trim(p_external_event_id);
  elsif v_name is not null and v_org is not null then
    select *
      into v_existing
    from championships c
    where lower(c.name) = lower(v_name)
      and lower(c.organization) = lower(v_org)
      and c.event_date = v_event_date
    limit 1;
  end if;

  if v_existing.id is null then
    if v_name is null or v_org is null then
      raise exception 'name_and_organization_required';
    end if;

    insert into championships (
      name,
      organization,
      tier,
      importance_score,
      event_date,
      city,
      country,
      is_active,
      federation_id,
      external_event_id,
      registration_deadline,
      event_end_date,
      status,
      source_url,
      venue_name,
      is_featured
    )
    values (
      v_name,
      v_org,
      coalesce(p_tier, 'regional'::championship_tier),
      greatest(1, least(coalesce(p_importance_score, 50), 100)),
      v_event_date,
      nullif(trim(coalesce(p_city, '')), ''),
      upper(left(coalesce(p_country, 'US'), 2)),
      coalesce(p_is_active, true),
      v_federation_id,
      nullif(trim(coalesce(p_external_event_id, '')), ''),
      p_registration_deadline,
      p_event_end_date,
      coalesce(p_status, 'scheduled'::event_status),
      nullif(trim(coalesce(p_source_url, '')), ''),
      nullif(trim(coalesce(p_venue_name, '')), ''),
      coalesce(p_is_featured, false)
    )
    returning * into v_event;
  else
    update championships c
    set
      name = coalesce(v_name, c.name),
      organization = coalesce(v_org, c.organization),
      tier = coalesce(p_tier, c.tier),
      importance_score = greatest(1, least(coalesce(p_importance_score, c.importance_score), 100)),
      event_date = coalesce(p_event_date, c.event_date),
      city = coalesce(nullif(trim(coalesce(p_city, '')), ''), c.city),
      country = coalesce(upper(left(nullif(trim(coalesce(p_country, '')), ''), 2)), c.country),
      is_active = coalesce(p_is_active, c.is_active),
      federation_id = coalesce(v_federation_id, c.federation_id),
      external_event_id = coalesce(nullif(trim(coalesce(p_external_event_id, '')), ''), c.external_event_id),
      registration_deadline = coalesce(p_registration_deadline, c.registration_deadline),
      event_end_date = coalesce(p_event_end_date, c.event_end_date),
      status = coalesce(p_status, c.status),
      source_url = coalesce(nullif(trim(coalesce(p_source_url, '')), ''), c.source_url),
      venue_name = coalesce(nullif(trim(coalesce(p_venue_name, '')), ''), c.venue_name),
      is_featured = coalesce(p_is_featured, c.is_featured)
    where c.id = v_existing.id
    returning * into v_event;
  end if;

  return v_event;
end;
$$;

revoke all on function upsert_championship_event(uuid, text, text, championship_tier, int, date, text, text, boolean, text, text, date, date, event_status, text, text, boolean) from public;
grant execute on function upsert_championship_event(uuid, text, text, championship_tier, int, date, text, text, boolean, text, text, date, date, event_status, text, text, boolean) to service_role;

create or replace function ingest_championship_events_feed(
  p_federation_code text,
  p_rows jsonb default '[]'::jsonb
)
returns table (imported_count int, updated_count int)
language plpgsql
security definer
set search_path = public
as $$
declare
  v_row jsonb;
  v_tier championship_tier;
  v_status event_status;
  v_imported int := 0;
  v_updated int := 0;
  v_before_id uuid;
begin
  if jsonb_typeof(coalesce(p_rows, '[]'::jsonb)) <> 'array' then
    raise exception 'rows_must_be_json_array';
  end if;

  for v_row in
    select value from jsonb_array_elements(coalesce(p_rows, '[]'::jsonb))
  loop
    v_tier := case lower(coalesce(v_row->>'tier', 'regional'))
      when 'local' then 'local'::championship_tier
      when 'regional' then 'regional'::championship_tier
      when 'national' then 'national'::championship_tier
      when 'continental' then 'continental'::championship_tier
      when 'world' then 'world'::championship_tier
      else 'regional'::championship_tier
    end;

    v_status := case lower(coalesce(v_row->>'status', 'scheduled'))
      when 'scheduled' then 'scheduled'::event_status
      when 'completed' then 'completed'::event_status
      when 'cancelled' then 'cancelled'::event_status
      else 'scheduled'::event_status
    end;

    select c.id
      into v_before_id
    from championships c
    join federation_orgs f on f.id = c.federation_id
    where lower(f.code) = lower(trim(p_federation_code))
      and c.external_event_id = nullif(trim(coalesce(v_row->>'external_event_id', '')), '')
    limit 1;

    perform upsert_championship_event(
      p_championship_id := null,
      p_name := v_row->>'name',
      p_organization := coalesce(v_row->>'organization', p_federation_code),
      p_tier := v_tier,
      p_importance_score := case when (v_row->>'importance_score') ~ '^[0-9]+$' then (v_row->>'importance_score')::int else 50 end,
      p_event_date := case when (v_row->>'event_date') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' then (v_row->>'event_date')::date else current_date end,
      p_city := v_row->>'city',
      p_country := coalesce(v_row->>'country', 'US'),
      p_is_active := coalesce((v_row->>'is_active')::boolean, true),
      p_federation_code := p_federation_code,
      p_external_event_id := v_row->>'external_event_id',
      p_registration_deadline := case when (v_row->>'registration_deadline') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' then (v_row->>'registration_deadline')::date else null end,
      p_event_end_date := case when (v_row->>'event_end_date') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' then (v_row->>'event_end_date')::date else null end,
      p_status := v_status,
      p_source_url := v_row->>'source_url',
      p_venue_name := v_row->>'venue_name',
      p_is_featured := coalesce((v_row->>'is_featured')::boolean, false)
    );

    if v_before_id is null then
      v_imported := v_imported + 1;
    else
      v_updated := v_updated + 1;
    end if;
  end loop;

  return query select v_imported, v_updated;
end;
$$;

revoke all on function ingest_championship_events_feed(text, jsonb) from public;
grant execute on function ingest_championship_events_feed(text, jsonb) to service_role;

create or replace function list_upcoming_championship_events(
  p_from_day date default current_date,
  p_days_ahead int default 180,
  p_federation_code text default null,
  p_city text default null,
  p_limit int default 100
)
returns table (
  championship_id uuid,
  name text,
  organization text,
  tier championship_tier,
  status event_status,
  event_date date,
  event_end_date date,
  registration_deadline date,
  city text,
  country text,
  venue_name text,
  source_url text,
  is_featured boolean
)
language sql
security definer
set search_path = public
as $$
  select
    c.id,
    c.name,
    c.organization,
    c.tier,
    c.status,
    c.event_date,
    c.event_end_date,
    c.registration_deadline,
    c.city,
    c.country,
    c.venue_name,
    c.source_url,
    c.is_featured
  from championships c
  left join federation_orgs f on f.id = c.federation_id
  where c.is_active = true
    and c.status <> 'cancelled'::event_status
    and c.event_date >= coalesce(p_from_day, current_date)
    and c.event_date <= coalesce(p_from_day, current_date) + greatest(1, least(coalesce(p_days_ahead, 180), 730))
    and (nullif(trim(coalesce(p_federation_code, '')), '') is null or lower(f.code) = lower(trim(p_federation_code)))
    and (nullif(trim(coalesce(p_city, '')), '') is null or lower(coalesce(c.city, '')) = lower(trim(p_city)))
  order by c.event_date asc, c.importance_score desc, c.name asc
  limit greatest(1, least(coalesce(p_limit, 100), 500));
$$;

revoke all on function list_upcoming_championship_events(date, int, text, text, int) from public;
grant execute on function list_upcoming_championship_events(date, int, text, text, int) to authenticated;

create or replace function list_past_championship_events(
  p_to_day date default current_date,
  p_days_back int default 365,
  p_federation_code text default null,
  p_city text default null,
  p_limit int default 100
)
returns table (
  championship_id uuid,
  name text,
  organization text,
  tier championship_tier,
  status event_status,
  event_date date,
  event_end_date date,
  city text,
  country text,
  venue_name text,
  source_url text,
  is_featured boolean
)
language sql
security definer
set search_path = public
as $$
  select
    c.id,
    c.name,
    c.organization,
    c.tier,
    c.status,
    c.event_date,
    c.event_end_date,
    c.city,
    c.country,
    c.venue_name,
    c.source_url,
    c.is_featured
  from championships c
  left join federation_orgs f on f.id = c.federation_id
  where c.is_active = true
    and c.event_date < coalesce(p_to_day, current_date)
    and c.event_date >= coalesce(p_to_day, current_date) - greatest(1, least(coalesce(p_days_back, 365), 3650))
    and (nullif(trim(coalesce(p_federation_code, '')), '') is null or lower(f.code) = lower(trim(p_federation_code)))
    and (nullif(trim(coalesce(p_city, '')), '') is null or lower(coalesce(c.city, '')) = lower(trim(p_city)))
  order by c.event_date desc, c.importance_score desc, c.name asc
  limit greatest(1, least(coalesce(p_limit, 100), 500));
$$;

revoke all on function list_past_championship_events(date, int, text, text, int) from public;
grant execute on function list_past_championship_events(date, int, text, text, int) to authenticated;

create or replace function upsert_bjj_event(
  p_event_id uuid default null,
  p_federation_code text default null,
  p_external_event_id text default null,
  p_event_type bjj_event_type default 'other',
  p_status event_status default 'scheduled',
  p_title text default null,
  p_organizer text default null,
  p_description text default null,
  p_starts_at timestamptz default null,
  p_ends_at timestamptz default null,
  p_registration_deadline timestamptz default null,
  p_city text default null,
  p_country text default 'US',
  p_venue_name text default null,
  p_source_url text default null,
  p_is_featured boolean default false,
  p_is_active boolean default true,
  p_meta jsonb default '{}'::jsonb
)
returns bjj_events
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_claim_role text;
  v_federation_id uuid;
  v_existing bjj_events;
  v_event bjj_events;
begin
  v_user_id := auth.uid();
  v_claim_role := coalesce(current_setting('request.jwt.claim.role', true), '');

  if v_claim_role <> 'service_role' and v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  if v_claim_role <> 'service_role' and not is_teacher(v_user_id) then
    raise exception 'teacher_role_required';
  end if;

  if p_starts_at is null and p_event_id is null then
    raise exception 'starts_at_required';
  end if;

  if nullif(trim(coalesce(p_federation_code, '')), '') is not null then
    select f.id
      into v_federation_id
    from federation_orgs f
    where lower(f.code) = lower(trim(p_federation_code))
      and f.is_active = true
    limit 1;
  end if;

  if p_event_id is not null then
    select *
      into v_existing
    from bjj_events e
    where e.id = p_event_id;
  elsif v_federation_id is not null and nullif(trim(coalesce(p_external_event_id, '')), '') is not null then
    select *
      into v_existing
    from bjj_events e
    where e.federation_id = v_federation_id
      and e.external_event_id = trim(p_external_event_id);
  end if;

  if v_existing.id is null then
    if nullif(trim(coalesce(p_title, '')), '') is null then
      raise exception 'title_required';
    end if;

    insert into bjj_events (
      federation_id,
      external_event_id,
      event_type,
      status,
      title,
      organizer,
      description,
      starts_at,
      ends_at,
      registration_deadline,
      city,
      country,
      venue_name,
      source_url,
      is_featured,
      is_active,
      meta,
      created_by
    )
    values (
      v_federation_id,
      nullif(trim(coalesce(p_external_event_id, '')), ''),
      coalesce(p_event_type, 'other'::bjj_event_type),
      coalesce(p_status, 'scheduled'::event_status),
      trim(p_title),
      nullif(trim(coalesce(p_organizer, '')), ''),
      nullif(trim(coalesce(p_description, '')), ''),
      p_starts_at,
      p_ends_at,
      p_registration_deadline,
      nullif(trim(coalesce(p_city, '')), ''),
      upper(left(coalesce(p_country, 'US'), 2)),
      nullif(trim(coalesce(p_venue_name, '')), ''),
      nullif(trim(coalesce(p_source_url, '')), ''),
      coalesce(p_is_featured, false),
      coalesce(p_is_active, true),
      coalesce(p_meta, '{}'::jsonb),
      v_user_id
    )
    returning * into v_event;
  else
    update bjj_events e
    set
      federation_id = coalesce(v_federation_id, e.federation_id),
      external_event_id = coalesce(nullif(trim(coalesce(p_external_event_id, '')), ''), e.external_event_id),
      event_type = coalesce(p_event_type, e.event_type),
      status = coalesce(p_status, e.status),
      title = coalesce(nullif(trim(coalesce(p_title, '')), ''), e.title),
      organizer = coalesce(nullif(trim(coalesce(p_organizer, '')), ''), e.organizer),
      description = coalesce(nullif(trim(coalesce(p_description, '')), ''), e.description),
      starts_at = coalesce(p_starts_at, e.starts_at),
      ends_at = coalesce(p_ends_at, e.ends_at),
      registration_deadline = coalesce(p_registration_deadline, e.registration_deadline),
      city = coalesce(nullif(trim(coalesce(p_city, '')), ''), e.city),
      country = coalesce(upper(left(nullif(trim(coalesce(p_country, '')), ''), 2)), e.country),
      venue_name = coalesce(nullif(trim(coalesce(p_venue_name, '')), ''), e.venue_name),
      source_url = coalesce(nullif(trim(coalesce(p_source_url, '')), ''), e.source_url),
      is_featured = coalesce(p_is_featured, e.is_featured),
      is_active = coalesce(p_is_active, e.is_active),
      meta = coalesce(p_meta, e.meta)
    where e.id = v_existing.id
    returning * into v_event;
  end if;

  return v_event;
end;
$$;

revoke all on function upsert_bjj_event(uuid, text, text, bjj_event_type, event_status, text, text, text, timestamptz, timestamptz, timestamptz, text, text, text, text, boolean, boolean, jsonb) from public;
grant execute on function upsert_bjj_event(uuid, text, text, bjj_event_type, event_status, text, text, text, timestamptz, timestamptz, timestamptz, text, text, text, text, boolean, boolean, jsonb) to authenticated;

create or replace function list_upcoming_bjj_events(
  p_from_at timestamptz default now(),
  p_days_ahead int default 180,
  p_event_type bjj_event_type default null,
  p_federation_code text default null,
  p_city text default null,
  p_limit int default 100
)
returns table (
  event_id uuid,
  event_type bjj_event_type,
  status event_status,
  title text,
  organizer text,
  starts_at timestamptz,
  ends_at timestamptz,
  registration_deadline timestamptz,
  city text,
  country text,
  venue_name text,
  source_url text,
  is_featured boolean
)
language sql
security definer
set search_path = public
as $$
  select
    e.id,
    e.event_type,
    e.status,
    e.title,
    e.organizer,
    e.starts_at,
    e.ends_at,
    e.registration_deadline,
    e.city,
    e.country,
    e.venue_name,
    e.source_url,
    e.is_featured
  from bjj_events e
  left join federation_orgs f on f.id = e.federation_id
  where e.is_active = true
    and e.status <> 'cancelled'::event_status
    and e.starts_at >= coalesce(p_from_at, now())
    and e.starts_at <= coalesce(p_from_at, now()) + make_interval(days => greatest(1, least(coalesce(p_days_ahead, 180), 730)))
    and (p_event_type is null or e.event_type = p_event_type)
    and (nullif(trim(coalesce(p_federation_code, '')), '') is null or lower(f.code) = lower(trim(p_federation_code)))
    and (nullif(trim(coalesce(p_city, '')), '') is null or lower(coalesce(e.city, '')) = lower(trim(p_city)))
  order by e.starts_at asc, e.is_featured desc, e.title asc
  limit greatest(1, least(coalesce(p_limit, 100), 500));
$$;

revoke all on function list_upcoming_bjj_events(timestamptz, int, bjj_event_type, text, text, int) from public;
grant execute on function list_upcoming_bjj_events(timestamptz, int, bjj_event_type, text, text, int) to authenticated;

create or replace function list_past_bjj_events(
  p_to_at timestamptz default now(),
  p_days_back int default 365,
  p_event_type bjj_event_type default null,
  p_federation_code text default null,
  p_city text default null,
  p_limit int default 100
)
returns table (
  event_id uuid,
  event_type bjj_event_type,
  status event_status,
  title text,
  organizer text,
  starts_at timestamptz,
  ends_at timestamptz,
  city text,
  country text,
  venue_name text,
  source_url text,
  is_featured boolean
)
language sql
security definer
set search_path = public
as $$
  select
    e.id,
    e.event_type,
    e.status,
    e.title,
    e.organizer,
    e.starts_at,
    e.ends_at,
    e.city,
    e.country,
    e.venue_name,
    e.source_url,
    e.is_featured
  from bjj_events e
  left join federation_orgs f on f.id = e.federation_id
  where e.is_active = true
    and e.starts_at < coalesce(p_to_at, now())
    and e.starts_at >= coalesce(p_to_at, now()) - make_interval(days => greatest(1, least(coalesce(p_days_back, 365), 3650)))
    and (p_event_type is null or e.event_type = p_event_type)
    and (nullif(trim(coalesce(p_federation_code, '')), '') is null or lower(f.code) = lower(trim(p_federation_code)))
    and (nullif(trim(coalesce(p_city, '')), '') is null or lower(coalesce(e.city, '')) = lower(trim(p_city)))
  order by e.starts_at desc, e.is_featured desc, e.title asc
  limit greatest(1, least(coalesce(p_limit, 100), 500));
$$;

revoke all on function list_past_bjj_events(timestamptz, int, bjj_event_type, text, text, int) from public;
grant execute on function list_past_bjj_events(timestamptz, int, bjj_event_type, text, text, int) to authenticated;

create or replace function ingest_bjj_events_feed(
  p_federation_code text,
  p_rows jsonb default '[]'::jsonb
)
returns table (imported_count int, updated_count int)
language plpgsql
security definer
set search_path = public
as $$
declare
  v_federation_id uuid;
  v_row jsonb;
  v_type bjj_event_type;
  v_status event_status;
  v_before_id uuid;
  v_imported int := 0;
  v_updated int := 0;
begin
  if nullif(trim(coalesce(p_federation_code, '')), '') is null then
    raise exception 'federation_code_required';
  end if;

  select f.id
    into v_federation_id
  from federation_orgs f
  where lower(f.code) = lower(trim(p_federation_code))
    and f.is_active = true
  limit 1;

  if v_federation_id is null then
    raise exception 'federation_not_found_or_inactive';
  end if;

  if jsonb_typeof(coalesce(p_rows, '[]'::jsonb)) <> 'array' then
    raise exception 'rows_must_be_json_array';
  end if;

  for v_row in
    select value from jsonb_array_elements(coalesce(p_rows, '[]'::jsonb))
  loop
    v_type := case lower(coalesce(v_row->>'event_type', 'other'))
      when 'championship' then 'championship'::bjj_event_type
      when 'seminar' then 'seminar'::bjj_event_type
      when 'camp' then 'camp'::bjj_event_type
      when 'open_mat' then 'open_mat'::bjj_event_type
      when 'workshop' then 'workshop'::bjj_event_type
      when 'superfight' then 'superfight'::bjj_event_type
      else 'other'::bjj_event_type
    end;

    v_status := case lower(coalesce(v_row->>'status', 'scheduled'))
      when 'scheduled' then 'scheduled'::event_status
      when 'completed' then 'completed'::event_status
      when 'cancelled' then 'cancelled'::event_status
      else 'scheduled'::event_status
    end;

    select e.id
      into v_before_id
    from bjj_events e
    where e.federation_id = v_federation_id
      and e.external_event_id = nullif(trim(coalesce(v_row->>'external_event_id', '')), '')
    limit 1;

    perform upsert_bjj_event(
      p_event_id := null,
      p_federation_code := p_federation_code,
      p_external_event_id := v_row->>'external_event_id',
      p_event_type := v_type,
      p_status := v_status,
      p_title := v_row->>'title',
      p_organizer := v_row->>'organizer',
      p_description := v_row->>'description',
      p_starts_at := case when (v_row->>'starts_at') is null then null else (v_row->>'starts_at')::timestamptz end,
      p_ends_at := case when (v_row->>'ends_at') is null then null else (v_row->>'ends_at')::timestamptz end,
      p_registration_deadline := case when (v_row->>'registration_deadline') is null then null else (v_row->>'registration_deadline')::timestamptz end,
      p_city := v_row->>'city',
      p_country := coalesce(v_row->>'country', 'US'),
      p_venue_name := v_row->>'venue_name',
      p_source_url := v_row->>'source_url',
      p_is_featured := coalesce((v_row->>'is_featured')::boolean, false),
      p_is_active := coalesce((v_row->>'is_active')::boolean, true),
      p_meta := coalesce(v_row->'meta', '{}'::jsonb)
    );

    if v_before_id is null then
      v_imported := v_imported + 1;
    else
      v_updated := v_updated + 1;
    end if;
  end loop;

  return query select v_imported, v_updated;
end;
$$;

revoke all on function ingest_bjj_events_feed(text, jsonb) from public;
grant execute on function ingest_bjj_events_feed(text, jsonb) to service_role;

create or replace function transfer_collectible_card(
  p_card_id uuid,
  p_from_user_id uuid,
  p_to_user_id uuid,
  p_context_source_id uuid default null,
  p_reason text default 'manual_transfer'
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_card collectible_cards;
begin
  if p_card_id is null or p_from_user_id is null or p_to_user_id is null or p_from_user_id = p_to_user_id then
    return null;
  end if;

  select *
    into v_card
  from collectible_cards c
  where c.id = p_card_id
    and c.user_id = p_from_user_id
    and c.is_transferable = true
    and (c.transfer_locked_until is null or c.transfer_locked_until <= now())
  limit 1
  for update;

  if v_card.id is null then
    return null;
  end if;

  update collectible_cards c
  set
    user_id = p_to_user_id,
    last_transferred_at = now(),
    meta = coalesce(c.meta, '{}'::jsonb) || jsonb_build_object(
      'last_transfer',
      jsonb_build_object(
        'from_user_id', p_from_user_id,
        'to_user_id', p_to_user_id,
        'at', now(),
        'reason', p_reason,
        'context_source_id', p_context_source_id
      )
    )
  where c.id = v_card.id;

  insert into card_transfer_events (
    card_id,
    action,
    from_user_id,
    to_user_id,
    context_source_id,
    reason
  )
  values (
    v_card.id,
    'transfer',
    p_from_user_id,
    p_to_user_id,
    p_context_source_id,
    p_reason
  );

  return v_card.id;
end;
$$;

revoke all on function transfer_collectible_card(uuid, uuid, uuid, uuid, text) from public;
grant execute on function transfer_collectible_card(uuid, uuid, uuid, uuid, text) to service_role;

create or replace function has_recent_competitive_activity(
  p_user_id uuid,
  p_days int default 365
)
returns boolean
language sql
stable
as $$
  select
    exists (
      select 1
      from user_championship_results r
      where r.user_id = p_user_id
        and r.status = 'verified'
        and r.reported_at >= now() - make_interval(days => greatest(30, least(coalesce(p_days, 365), 730)))
    )
    or exists (
      select 1
      from championship_matches m
      where (m.winner_user_id = p_user_id or m.loser_user_id = p_user_id)
        and m.status = 'verified'
        and m.reported_at >= now() - make_interval(days => greatest(30, least(coalesce(p_days, 365), 730)))
    );
$$;

create or replace function create_crowdfunding_campaign(
  p_title text,
  p_story text default null,
  p_goal_amount_cents int default null,
  p_currency text default 'USD',
  p_starts_at timestamptz default now(),
  p_ends_at timestamptz default null,
  p_championship_id uuid default null,
  p_bjj_event_id uuid default null,
  p_city text default null,
  p_country text default 'US',
  p_expense_breakdown jsonb default '{}'::jsonb
)
returns athlete_crowdfunding_campaigns
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_campaign athlete_crowdfunding_campaigns;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  if nullif(trim(coalesce(p_title, '')), '') is null then
    raise exception 'title_required';
  end if;

  if coalesce(p_goal_amount_cents, 0) <= 0 then
    raise exception 'goal_amount_required';
  end if;

  if not has_recent_competitive_activity(v_user_id, 365) then
    raise exception 'active_competitor_required';
  end if;

  insert into athlete_crowdfunding_campaigns (
    athlete_user_id,
    championship_id,
    bjj_event_id,
    title,
    story,
    expense_breakdown,
    goal_amount_cents,
    funded_amount_cents,
    currency,
    status,
    starts_at,
    ends_at,
    city,
    country,
    created_by
  )
  values (
    v_user_id,
    p_championship_id,
    p_bjj_event_id,
    trim(p_title),
    nullif(trim(coalesce(p_story, '')), ''),
    coalesce(p_expense_breakdown, '{}'::jsonb),
    greatest(1, p_goal_amount_cents),
    0,
    upper(left(coalesce(p_currency, 'USD'), 3)),
    'active',
    coalesce(p_starts_at, now()),
    coalesce(p_ends_at, now() + interval '45 days'),
    nullif(trim(coalesce(p_city, '')), ''),
    upper(left(coalesce(p_country, 'US'), 2)),
    v_user_id
  )
  returning * into v_campaign;

  return v_campaign;
end;
$$;

revoke all on function create_crowdfunding_campaign(text, text, int, text, timestamptz, timestamptz, uuid, uuid, text, text, jsonb) from public;
grant execute on function create_crowdfunding_campaign(text, text, int, text, timestamptz, timestamptz, uuid, uuid, text, text, jsonb) to authenticated;

drop function if exists contribute_to_crowdfunding_campaign(uuid, int, boolean, text, text);

create or replace function contribute_to_crowdfunding_campaign(
  p_campaign_id uuid,
  p_amount_cents int,
  p_is_anonymous boolean default false,
  p_note text default null,
  p_external_reference text default null,
  p_contribution_kind crowdfunding_contribution_kind default 'altruistic_donation'
)
returns athlete_crowdfunding_contributions
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_campaign athlete_crowdfunding_campaigns;
  v_contribution athlete_crowdfunding_contributions;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  if coalesce(p_amount_cents, 0) <= 0 then
    raise exception 'amount_must_be_positive';
  end if;

  select *
    into v_campaign
  from athlete_crowdfunding_campaigns c
  where c.id = p_campaign_id
  for update;

  if v_campaign.id is null then
    raise exception 'campaign_not_found';
  end if;

  if v_campaign.status not in ('active', 'funded') then
    raise exception 'campaign_not_active';
  end if;

  if v_campaign.ends_at < now() then
    raise exception 'campaign_closed';
  end if;

  if v_campaign.athlete_user_id = v_user_id then
    raise exception 'self_contribution_not_allowed';
  end if;

  if coalesce(p_contribution_kind, 'altruistic_donation'::crowdfunding_contribution_kind) <> 'altruistic_donation'::crowdfunding_contribution_kind then
    raise exception 'unsupported_contribution_kind';
  end if;

  insert into athlete_crowdfunding_contributions (
    campaign_id,
    supporter_user_id,
    amount_cents,
    currency,
    status,
    contribution_kind,
    is_anonymous,
    external_reference,
    note,
    created_by,
    confirmed_at
  )
  values (
    p_campaign_id,
    v_user_id,
    greatest(1, p_amount_cents),
    v_campaign.currency,
    'confirmed',
    'altruistic_donation',
    coalesce(p_is_anonymous, false),
    nullif(trim(coalesce(p_external_reference, '')), ''),
    nullif(trim(coalesce(p_note, '')), ''),
    v_user_id,
    now()
  )
  returning * into v_contribution;

  update athlete_crowdfunding_campaigns c
  set
    funded_amount_cents = c.funded_amount_cents + v_contribution.amount_cents,
    status = case
      when c.funded_amount_cents + v_contribution.amount_cents >= c.goal_amount_cents then 'funded'::crowdfunding_campaign_status
      else c.status
    end
  where c.id = p_campaign_id;

  return v_contribution;
end;
$$;

revoke all on function contribute_to_crowdfunding_campaign(uuid, int, boolean, text, text, crowdfunding_contribution_kind) from public;
grant execute on function contribute_to_crowdfunding_campaign(uuid, int, boolean, text, text, crowdfunding_contribution_kind) to authenticated;

create or replace function create_crowdfunding_card_offer(
  p_campaign_id uuid,
  p_card_id uuid,
  p_ask_amount_cents int,
  p_note text default null
)
returns athlete_crowdfunding_card_offers
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_campaign athlete_crowdfunding_campaigns;
  v_card collectible_cards;
  v_offer athlete_crowdfunding_card_offers;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  if coalesce(p_ask_amount_cents, 0) <= 0 then
    raise exception 'ask_amount_must_be_positive';
  end if;

  select *
    into v_campaign
  from athlete_crowdfunding_campaigns c
  where c.id = p_campaign_id
  for update;

  if v_campaign.id is null then
    raise exception 'campaign_not_found';
  end if;

  if v_campaign.athlete_user_id <> v_user_id then
    raise exception 'only_campaign_owner_can_list_cards';
  end if;

  if v_campaign.status not in ('active', 'funded') or v_campaign.ends_at < now() then
    raise exception 'campaign_not_active';
  end if;

  select *
    into v_card
  from collectible_cards cc
  where cc.id = p_card_id
    and cc.user_id = v_user_id
  for update;

  if v_card.id is null then
    raise exception 'card_not_found_or_not_owned';
  end if;

  if not v_card.is_transferable then
    raise exception 'card_not_transferable';
  end if;

  if v_card.transfer_locked_until is not null and v_card.transfer_locked_until > now() then
    raise exception 'card_transfer_locked';
  end if;

  insert into athlete_crowdfunding_card_offers (
    campaign_id,
    card_id,
    seller_user_id,
    ask_amount_cents,
    currency,
    status,
    note
  )
  values (
    p_campaign_id,
    p_card_id,
    v_user_id,
    p_ask_amount_cents,
    v_campaign.currency,
    'active',
    nullif(trim(coalesce(p_note, '')), '')
  )
  on conflict (card_id) where status = 'active' do update
  set
    ask_amount_cents = excluded.ask_amount_cents,
    note = excluded.note
  returning * into v_offer;

  return v_offer;
end;
$$;

revoke all on function create_crowdfunding_card_offer(uuid, uuid, int, text) from public;
grant execute on function create_crowdfunding_card_offer(uuid, uuid, int, text) to authenticated;

create or replace function buy_crowdfunding_reward_card(
  p_offer_id uuid,
  p_is_anonymous boolean default false,
  p_note text default null,
  p_external_reference text default null
)
returns athlete_crowdfunding_contributions
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_offer athlete_crowdfunding_card_offers;
  v_campaign athlete_crowdfunding_campaigns;
  v_contribution athlete_crowdfunding_contributions;
  v_transfer_id uuid;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  select *
    into v_offer
  from athlete_crowdfunding_card_offers o
  where o.id = p_offer_id
  for update;

  if v_offer.id is null then
    raise exception 'offer_not_found';
  end if;

  if v_offer.status <> 'active' then
    raise exception 'offer_not_active';
  end if;

  if v_offer.seller_user_id = v_user_id then
    raise exception 'self_purchase_not_allowed';
  end if;

  select *
    into v_campaign
  from athlete_crowdfunding_campaigns c
  where c.id = v_offer.campaign_id
  for update;

  if v_campaign.id is null then
    raise exception 'campaign_not_found';
  end if;

  if v_campaign.status not in ('active', 'funded') or v_campaign.ends_at < now() then
    raise exception 'campaign_not_active';
  end if;

  v_transfer_id := transfer_collectible_card(
    p_card_id := v_offer.card_id,
    p_from_user_id := v_offer.seller_user_id,
    p_to_user_id := v_user_id,
    p_context_source_id := v_offer.id,
    p_reason := 'crowdfunding_reward_card_sale'
  );

  if v_transfer_id is null then
    raise exception 'card_transfer_failed';
  end if;

  insert into athlete_crowdfunding_contributions (
    campaign_id,
    supporter_user_id,
    amount_cents,
    currency,
    status,
    contribution_kind,
    reward_card_offer_id,
    is_anonymous,
    external_reference,
    note,
    created_by,
    confirmed_at
  )
  values (
    v_campaign.id,
    v_user_id,
    v_offer.ask_amount_cents,
    v_offer.currency,
    'confirmed',
    'card_purchase',
    v_offer.id,
    coalesce(p_is_anonymous, false),
    nullif(trim(coalesce(p_external_reference, '')), ''),
    nullif(trim(coalesce(p_note, '')), ''),
    v_user_id,
    now()
  )
  returning * into v_contribution;

  update athlete_crowdfunding_card_offers o
  set
    status = 'sold',
    sold_at = now(),
    buyer_user_id = v_user_id
  where o.id = v_offer.id;

  update athlete_crowdfunding_campaigns c
  set
    funded_amount_cents = c.funded_amount_cents + v_offer.ask_amount_cents,
    status = case
      when c.funded_amount_cents + v_offer.ask_amount_cents >= c.goal_amount_cents then 'funded'::crowdfunding_campaign_status
      else c.status
    end
  where c.id = v_campaign.id;

  return v_contribution;
end;
$$;

revoke all on function buy_crowdfunding_reward_card(uuid, boolean, text, text) from public;
grant execute on function buy_crowdfunding_reward_card(uuid, boolean, text, text) to authenticated;

create or replace function list_campaign_card_offers(
  p_campaign_id uuid,
  p_only_active boolean default true
)
returns table (
  offer_id uuid,
  campaign_id uuid,
  card_id uuid,
  seller_user_id uuid,
  ask_amount_cents int,
  currency text,
  status crowdfunding_card_offer_status,
  note text,
  listed_at timestamptz,
  sold_at timestamptz,
  buyer_user_id uuid,
  card_title text,
  card_rarity card_rarity
)
language sql
security definer
set search_path = public
as $$
  select
    o.id,
    o.campaign_id,
    o.card_id,
    o.seller_user_id,
    o.ask_amount_cents,
    o.currency,
    o.status,
    o.note,
    o.listed_at,
    o.sold_at,
    o.buyer_user_id,
    c.title,
    c.rarity
  from athlete_crowdfunding_card_offers o
  join collectible_cards c on c.id = o.card_id
  where o.campaign_id = p_campaign_id
    and (not coalesce(p_only_active, true) or o.status = 'active')
  order by o.listed_at desc;
$$;

revoke all on function list_campaign_card_offers(uuid, boolean) from public;
grant execute on function list_campaign_card_offers(uuid, boolean) to authenticated;

create or replace function request_crowdfunding_disbursement(
  p_campaign_id uuid,
  p_amount_cents int,
  p_category text,
  p_description text default null,
  p_proof_url text default null
)
returns athlete_crowdfunding_disbursements
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_campaign athlete_crowdfunding_campaigns;
  v_disbursement athlete_crowdfunding_disbursements;
  v_total_paid int;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  if coalesce(p_amount_cents, 0) <= 0 then
    raise exception 'amount_must_be_positive';
  end if;

  select *
    into v_campaign
  from athlete_crowdfunding_campaigns c
  where c.id = p_campaign_id
  for update;

  if v_campaign.id is null then
    raise exception 'campaign_not_found';
  end if;

  if v_campaign.athlete_user_id <> v_user_id then
    raise exception 'only_athlete_can_request_disbursement';
  end if;

  select coalesce(sum(d.amount_cents), 0)::int
    into v_total_paid
  from athlete_crowdfunding_disbursements d
  where d.campaign_id = p_campaign_id
    and d.status in ('approved', 'paid');

  if (v_total_paid + p_amount_cents) > v_campaign.funded_amount_cents then
    raise exception 'insufficient_funded_balance';
  end if;

  insert into athlete_crowdfunding_disbursements (
    campaign_id,
    amount_cents,
    category,
    description,
    proof_url,
    status,
    requested_by
  )
  values (
    p_campaign_id,
    p_amount_cents,
    lower(trim(coalesce(p_category, 'other'))),
    nullif(trim(coalesce(p_description, '')), ''),
    nullif(trim(coalesce(p_proof_url, '')), ''),
    'requested',
    v_user_id
  )
  returning * into v_disbursement;

  return v_disbursement;
end;
$$;

revoke all on function request_crowdfunding_disbursement(uuid, int, text, text, text) from public;
grant execute on function request_crowdfunding_disbursement(uuid, int, text, text, text) to authenticated;

create or replace function resolve_crowdfunding_disbursement(
  p_disbursement_id uuid,
  p_approve boolean default true
)
returns athlete_crowdfunding_disbursements
language plpgsql
security definer
set search_path = public
as $$
declare
  v_claim_role text := coalesce(current_setting('request.jwt.claim.role', true), '');
  v_user_id uuid;
  v_disbursement athlete_crowdfunding_disbursements;
begin
  if v_claim_role <> 'service_role' then
    v_user_id := auth.uid();
    if v_user_id is null then
      raise exception 'service_role_required';
    end if;
  end if;

  update athlete_crowdfunding_disbursements d
  set
    status = case when coalesce(p_approve, true) then 'approved'::crowdfunding_disbursement_status else 'rejected'::crowdfunding_disbursement_status end,
    approved_by = coalesce(v_user_id, approved_by),
    resolved_at = now()
  where d.id = p_disbursement_id
    and d.status = 'requested'
  returning * into v_disbursement;

  if v_disbursement.id is null then
    raise exception 'disbursement_not_found_or_not_pending';
  end if;

  return v_disbursement;
end;
$$;

revoke all on function resolve_crowdfunding_disbursement(uuid, boolean) from public;
grant execute on function resolve_crowdfunding_disbursement(uuid, boolean) to service_role;

create or replace function list_active_crowdfunding_campaigns(
  p_city text default null,
  p_country text default null,
  p_limit int default 100
)
returns table (
  campaign_id uuid,
  athlete_user_id uuid,
  athlete_name text,
  title text,
  story text,
  goal_amount_cents int,
  funded_amount_cents int,
  funding_ratio numeric,
  currency text,
  starts_at timestamptz,
  ends_at timestamptz,
  city text,
  country text,
  championship_id uuid,
  bjj_event_id uuid,
  is_featured boolean
)
language sql
security definer
set search_path = public
as $$
  select
    c.id,
    c.athlete_user_id,
    p.display_name,
    c.title,
    c.story,
    c.goal_amount_cents,
    c.funded_amount_cents,
    round((c.funded_amount_cents::numeric / greatest(1, c.goal_amount_cents)::numeric), 4) as funding_ratio,
    c.currency,
    c.starts_at,
    c.ends_at,
    c.city,
    c.country,
    c.championship_id,
    c.bjj_event_id,
    c.is_featured
  from athlete_crowdfunding_campaigns c
  join profiles p on p.id = c.athlete_user_id
  where c.is_active = true
    and c.status in ('active', 'funded')
    and c.ends_at >= now()
    and (nullif(trim(coalesce(p_city, '')), '') is null or lower(coalesce(c.city, '')) = lower(trim(p_city)))
    and (nullif(trim(coalesce(p_country, '')), '') is null or upper(c.country) = upper(trim(p_country)))
  order by c.is_featured desc, c.funded_amount_cents desc, c.created_at desc
  limit greatest(1, least(coalesce(p_limit, 100), 500));
$$;

revoke all on function list_active_crowdfunding_campaigns(text, text, int) from public;
grant execute on function list_active_crowdfunding_campaigns(text, text, int) to authenticated;

create or replace function my_crowdfunding_summary()
returns table (
  campaigns_created int,
  active_campaigns int,
  total_raised_cents bigint,
  total_supported_campaigns int,
  total_contributed_cents bigint
)
language sql
security definer
set search_path = public
as $$
  with me as (
    select auth.uid() as user_id
  ),
  mine as (
    select
      count(*)::int as campaigns_created_count,
      count(*) filter (where c.status in ('active', 'funded') and c.ends_at >= now())::int as active_campaigns_count,
      coalesce(sum(c.funded_amount_cents), 0)::bigint as raised
    from athlete_crowdfunding_campaigns c
    join me on me.user_id = c.athlete_user_id
  ),
  support as (
    select
      count(distinct cc.campaign_id)::int as supported_campaigns,
      coalesce(sum(cc.amount_cents), 0)::bigint as contributed
    from athlete_crowdfunding_contributions cc
    join me on me.user_id = cc.supporter_user_id
    where cc.status in ('confirmed', 'pledged')
  )
  select
    mine.campaigns_created_count,
    mine.active_campaigns_count,
    mine.raised,
    support.supported_campaigns,
    support.contributed
  from mine, support;
$$;

revoke all on function my_crowdfunding_summary() from public;
grant execute on function my_crowdfunding_summary() to authenticated;

create or replace function submit_safety_incident_report(
  p_incident_type safety_incident_type,
  p_description text,
  p_accused_user_id uuid default null,
  p_academy_id uuid default null,
  p_class_session_id uuid default null,
  p_open_mat_session_id uuid default null,
  p_incident_at timestamptz default null,
  p_location_note text default null,
  p_evidence_url text default null,
  p_confidential boolean default true
)
returns safety_incident_reports
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_report safety_incident_reports;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  if nullif(trim(coalesce(p_description, '')), '') is null then
    raise exception 'description_required';
  end if;

  if p_accused_user_id is not null and p_accused_user_id = v_user_id then
    raise exception 'self_accused_not_allowed';
  end if;

  insert into safety_incident_reports (
    reporter_user_id,
    accused_user_id,
    academy_id,
    class_session_id,
    open_mat_session_id,
    incident_type,
    description,
    evidence_url,
    incident_at,
    location_note,
    status,
    priority,
    confidential
  )
  values (
    v_user_id,
    p_accused_user_id,
    p_academy_id,
    p_class_session_id,
    p_open_mat_session_id,
    p_incident_type,
    trim(p_description),
    nullif(trim(coalesce(p_evidence_url, '')), ''),
    p_incident_at,
    nullif(trim(coalesce(p_location_note, '')), ''),
    'submitted',
    case
      when p_incident_type in ('sexual_assault', 'sexual_harassment', 'violence') then 5
      when p_incident_type in ('harassment', 'stalking') then 4
      else 3
    end,
    coalesce(p_confidential, true)
  )
  returning * into v_report;

  return v_report;
end;
$$;

revoke all on function submit_safety_incident_report(safety_incident_type, text, uuid, uuid, uuid, uuid, timestamptz, text, text, boolean) from public;
grant execute on function submit_safety_incident_report(safety_incident_type, text, uuid, uuid, uuid, uuid, timestamptz, text, text, boolean) to authenticated;

create or replace function my_safety_incident_reports(
  p_limit int default 100
)
returns setof safety_incident_reports
language sql
security definer
set search_path = public
as $$
  select r.*
  from safety_incident_reports r
  where r.reporter_user_id = auth.uid()
  order by r.created_at desc
  limit greatest(1, least(coalesce(p_limit, 100), 500));
$$;

revoke all on function my_safety_incident_reports(int) from public;
grant execute on function my_safety_incident_reports(int) to authenticated;

create or replace function resolve_safety_incident_report(
  p_report_id uuid,
  p_status safety_report_status,
  p_priority smallint default null,
  p_resolution_note text default null,
  p_assigned_to uuid default null
)
returns safety_incident_reports
language plpgsql
security definer
set search_path = public
as $$
declare
  v_claim_role text := coalesce(current_setting('request.jwt.claim.role', true), '');
  v_report safety_incident_reports;
begin
  if v_claim_role <> 'service_role' then
    raise exception 'service_role_required';
  end if;

  update safety_incident_reports r
  set
    status = coalesce(p_status, r.status),
    priority = coalesce(greatest(1, least(p_priority, 5)), r.priority),
    resolution_note = coalesce(nullif(trim(coalesce(p_resolution_note, '')), ''), r.resolution_note),
    assigned_to = coalesce(p_assigned_to, r.assigned_to),
    resolved_at = case
      when coalesce(p_status, r.status) in ('resolved', 'dismissed') then now()
      else r.resolved_at
    end
  where r.id = p_report_id
  returning * into v_report;

  if v_report.id is null then
    raise exception 'safety_report_not_found';
  end if;

  return v_report;
end;
$$;

revoke all on function resolve_safety_incident_report(uuid, safety_report_status, smallint, text, uuid) from public;
grant execute on function resolve_safety_incident_report(uuid, safety_report_status, smallint, text, uuid) to service_role;

create or replace function create_women_support_group(
  p_name text,
  p_description text default null,
  p_academy_id uuid default null,
  p_city text default null,
  p_country text default 'US',
  p_visibility women_group_visibility default 'private'
)
returns women_support_groups
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_group women_support_groups;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  if nullif(trim(coalesce(p_name, '')), '') is null then
    raise exception 'group_name_required';
  end if;

  insert into women_support_groups (
    name,
    description,
    academy_id,
    city,
    country,
    visibility,
    is_active,
    created_by
  )
  values (
    trim(p_name),
    nullif(trim(coalesce(p_description, '')), ''),
    p_academy_id,
    nullif(trim(coalesce(p_city, '')), ''),
    upper(left(coalesce(p_country, 'US'), 2)),
    coalesce(p_visibility, 'private'),
    true,
    v_user_id
  )
  returning * into v_group;

  insert into women_support_group_members (group_id, user_id, member_role, is_active)
  values (v_group.id, v_user_id, 'owner', true)
  on conflict (group_id, user_id) do update
  set member_role = 'owner', is_active = true, joined_at = now();

  return v_group;
end;
$$;

revoke all on function create_women_support_group(text, text, uuid, text, text, women_group_visibility) from public;
grant execute on function create_women_support_group(text, text, uuid, text, text, women_group_visibility) to authenticated;

create or replace function join_women_support_group(
  p_group_id uuid
)
returns women_support_group_members
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_group women_support_groups;
  v_member women_support_group_members;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  select *
    into v_group
  from women_support_groups g
  where g.id = p_group_id
    and g.is_active = true;

  if v_group.id is null then
    raise exception 'group_not_found_or_inactive';
  end if;

  insert into women_support_group_members (group_id, user_id, member_role, is_active)
  values (p_group_id, v_user_id, 'member', true)
  on conflict (group_id, user_id) do update
  set is_active = true, joined_at = now()
  returning * into v_member;

  return v_member;
end;
$$;

revoke all on function join_women_support_group(uuid) from public;
grant execute on function join_women_support_group(uuid) to authenticated;

create or replace function leave_women_support_group(
  p_group_id uuid
)
returns women_support_group_members
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_member women_support_group_members;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  update women_support_group_members m
  set is_active = false
  where m.group_id = p_group_id
    and m.user_id = v_user_id
  returning * into v_member;

  if v_member.group_id is null then
    raise exception 'membership_not_found';
  end if;

  return v_member;
end;
$$;

revoke all on function leave_women_support_group(uuid) from public;
grant execute on function leave_women_support_group(uuid) to authenticated;

create or replace function list_women_support_groups(
  p_city text default null,
  p_country text default null,
  p_limit int default 100
)
returns table (
  group_id uuid,
  name text,
  description text,
  city text,
  country text,
  visibility women_group_visibility,
  academy_id uuid,
  created_by uuid,
  member_count int,
  is_member boolean
)
language sql
security definer
set search_path = public
as $$
  select
    g.id,
    g.name,
    g.description,
    g.city,
    g.country,
    g.visibility,
    g.academy_id,
    g.created_by,
    coalesce(mc.member_count, 0)::int as member_count,
    exists (
      select 1
      from women_support_group_members m
      where m.group_id = g.id
        and m.user_id = auth.uid()
        and m.is_active = true
    ) as is_member
  from women_support_groups g
  left join (
    select group_id, count(*) filter (where is_active = true) as member_count
    from women_support_group_members
    group by group_id
  ) mc on mc.group_id = g.id
  where g.is_active = true
    and (g.visibility = 'public'
      or exists (
        select 1
        from women_support_group_members m
        where m.group_id = g.id
          and m.user_id = auth.uid()
          and m.is_active = true
      )
      or g.created_by = auth.uid()
    )
    and (nullif(trim(coalesce(p_city, '')), '') is null or lower(coalesce(g.city, '')) = lower(trim(p_city)))
    and (nullif(trim(coalesce(p_country, '')), '') is null or upper(g.country) = upper(trim(p_country)))
  order by g.created_at desc
  limit greatest(1, least(coalesce(p_limit, 100), 500));
$$;

revoke all on function list_women_support_groups(text, text, int) from public;
grant execute on function list_women_support_groups(text, text, int) to authenticated;

create or replace function apply_federation_snapshot_to_link(
  p_link_id uuid,
  p_snapshot_day date,
  p_belt belt_rank default null,
  p_division text default null,
  p_rank_position int default null,
  p_ranking_points int default null,
  p_source_url text default null,
  p_membership_status federation_membership_status default null,
  p_meta jsonb default '{}'::jsonb
)
returns federation_rank_snapshots
language plpgsql
security definer
set search_path = public
as $$
declare
  v_link user_federation_links;
  v_snapshot federation_rank_snapshots;
  v_rarity card_rarity;
  v_previous_rank int;
  v_effective_membership federation_membership_status;
  v_division text;
  v_points_source_id uuid;
  v_bonus_source_id uuid;
begin
  select *
    into v_link
  from user_federation_links ufl
  where ufl.id = p_link_id
  for update;

  if v_link.id is null then
    raise exception 'federation_link_not_found';
  end if;

  v_previous_rank := v_link.current_rank_position;
  v_effective_membership := coalesce(p_membership_status, v_link.membership_status);
  v_division := nullif(trim(coalesce(p_division, '')), '');

  insert into federation_rank_snapshots (
    link_id,
    snapshot_day,
    belt,
    division,
    rank_position,
    ranking_points,
    source_url,
    meta
  )
  values (
    p_link_id,
    coalesce(p_snapshot_day, current_date),
    p_belt,
    v_division,
    case when p_rank_position is null then null else greatest(1, p_rank_position) end,
    case when p_ranking_points is null then null else greatest(0, p_ranking_points) end,
    nullif(trim(coalesce(p_source_url, '')), ''),
    coalesce(p_meta, '{}'::jsonb)
  )
  on conflict (link_id, snapshot_day, coalesce(division, '')) do update
  set
    belt = excluded.belt,
    rank_position = excluded.rank_position,
    ranking_points = excluded.ranking_points,
    source_url = excluded.source_url,
    meta = excluded.meta,
    created_at = now()
  returning * into v_snapshot;

  update user_federation_links
  set
    athlete_name = coalesce(v_snapshot.meta->>'athlete_name', athlete_name),
    current_rank_position = coalesce(v_snapshot.rank_position, current_rank_position),
    membership_status = v_effective_membership,
    last_synced_at = now()
  where id = p_link_id;

  v_points_source_id := uuid_from_text(
    'federation_snapshot_points:' || p_link_id::text || ':' || v_snapshot.snapshot_day::text || ':' || coalesce(v_snapshot.division, '')
  );
  perform grant_points(
    v_link.user_id,
    'manual_admin',
    v_points_source_id,
    25,
    5,
    jsonb_build_object(
      'module', 'federation_snapshot',
      'rank_position', v_snapshot.rank_position,
      'snapshot_day', v_snapshot.snapshot_day,
      'auto_sync', true
    )
  );

  if coalesce(v_snapshot.rank_position, 9999) <= 10 then
    v_bonus_source_id := uuid_from_text(
      'federation_top10_bonus:' || p_link_id::text || ':' || v_snapshot.snapshot_day::text || ':' || coalesce(v_snapshot.division, '')
    );
    perform grant_points(
      v_link.user_id,
      'manual_admin',
      v_bonus_source_id,
      20,
      4,
      jsonb_build_object(
        'module', 'federation_top10_bonus',
        'snapshot_day', v_snapshot.snapshot_day,
        'auto_sync', true
      )
    );
  end if;

  if coalesce(v_snapshot.rank_position, 9999) <= 3 then
    v_rarity := case
      when v_snapshot.rank_position = 1 then 'legendary'
      when v_snapshot.rank_position = 2 then 'epic'
      else 'rare'
    end;

    insert into collectible_cards (
      user_id,
      source_type,
      source_id,
      title,
      description,
      rarity,
      art_seed,
      meta
    )
    values (
      v_link.user_id,
      'federation_sync',
      v_snapshot.id,
      'Federation Podium',
      'Ranking federativo sincronizado en podio.',
      v_rarity,
      'federation-podium:' || v_snapshot.id::text,
      jsonb_build_object(
        'snapshot_day', v_snapshot.snapshot_day,
        'rank_position', v_snapshot.rank_position,
        'division', v_snapshot.division,
        'auto_sync', true
      )
    )
    on conflict (user_id, source_type, source_id) do nothing;
  elsif (
    coalesce(v_previous_rank, 9999) <= 3
    and coalesce(v_snapshot.rank_position, 9999) > 3
  ) or v_effective_membership in ('inactive', 'suspended') then
    perform burn_one_championship_rare_card(
      v_link.user_id,
      v_snapshot.id,
      'federation_rank_or_membership_downgrade'
    );
  end if;

  return v_snapshot;
end;
$$;

revoke all on function apply_federation_snapshot_to_link(uuid, date, belt_rank, text, int, int, text, federation_membership_status, jsonb) from public;
grant execute on function apply_federation_snapshot_to_link(uuid, date, belt_rank, text, int, int, text, federation_membership_status, jsonb) to service_role;

create or replace function ingest_federation_rank_feed(
  p_federation_code text,
  p_snapshot_day date default current_date,
  p_rows jsonb default '[]'::jsonb
)
returns table (imported_count int, updated_count int)
language plpgsql
security definer
set search_path = public
as $$
declare
  v_federation_id uuid;
  v_row jsonb;
  v_before_count bigint;
  v_after_count bigint;
  v_external_member_id text;
  v_athlete_name text;
  v_belt belt_rank;
  v_division text;
  v_rank_position int;
  v_ranking_points int;
  v_membership federation_membership_status;
  v_source_url text;
  v_meta jsonb;
  v_imported int := 0;
  v_updated int := 0;
begin
  if nullif(trim(coalesce(p_federation_code, '')), '') is null then
    raise exception 'federation_code_required';
  end if;

  select f.id
    into v_federation_id
  from federation_orgs f
  where lower(f.code) = lower(trim(p_federation_code))
    and f.is_active = true
  limit 1;

  if v_federation_id is null then
    raise exception 'federation_not_found_or_inactive';
  end if;

  if jsonb_typeof(coalesce(p_rows, '[]'::jsonb)) <> 'array' then
    raise exception 'rows_must_be_json_array';
  end if;

  for v_row in
    select value
    from jsonb_array_elements(coalesce(p_rows, '[]'::jsonb))
  loop
    v_external_member_id := nullif(trim(coalesce(v_row->>'external_member_id', '')), '');
    if v_external_member_id is null then
      continue;
    end if;

    v_athlete_name := nullif(trim(coalesce(v_row->>'athlete_name', '')), '');
    v_belt := case lower(coalesce(v_row->>'belt', ''))
      when 'white' then 'white'::belt_rank
      when 'blue' then 'blue'::belt_rank
      when 'purple' then 'purple'::belt_rank
      when 'brown' then 'brown'::belt_rank
      when 'black' then 'black'::belt_rank
      else null
    end;
    v_division := nullif(trim(coalesce(v_row->>'division', '')), '');
    v_rank_position := case when (v_row->>'rank_position') ~ '^[0-9]+$' then (v_row->>'rank_position')::int else null end;
    v_ranking_points := case when (v_row->>'ranking_points') ~ '^[0-9]+$' then (v_row->>'ranking_points')::int else null end;
    v_membership := case lower(coalesce(v_row->>'membership_status', 'active'))
      when 'linked' then 'linked'::federation_membership_status
      when 'active' then 'active'::federation_membership_status
      when 'inactive' then 'inactive'::federation_membership_status
      when 'suspended' then 'suspended'::federation_membership_status
      else 'active'::federation_membership_status
    end;
    v_source_url := nullif(trim(coalesce(v_row->>'source_url', '')), '');
    v_meta := coalesce(v_row->'meta', '{}'::jsonb);

    select count(*)
      into v_before_count
    from federation_rank_feed_entries e
    where e.federation_id = v_federation_id
      and e.external_member_id = v_external_member_id
      and e.snapshot_day = coalesce(p_snapshot_day, current_date)
      and coalesce(e.division, '') = coalesce(v_division, '');

    insert into federation_rank_feed_entries (
      federation_id,
      external_member_id,
      athlete_name,
      snapshot_day,
      belt,
      division,
      rank_position,
      ranking_points,
      membership_status,
      source_url,
      meta
    )
    values (
      v_federation_id,
      v_external_member_id,
      v_athlete_name,
      coalesce(p_snapshot_day, current_date),
      v_belt,
      v_division,
      case when v_rank_position is null then null else greatest(1, v_rank_position) end,
      case when v_ranking_points is null then null else greatest(0, v_ranking_points) end,
      v_membership,
      v_source_url,
      coalesce(v_meta, '{}'::jsonb)
    )
    on conflict (federation_id, external_member_id, snapshot_day, coalesce(division, '')) do update
    set
      athlete_name = excluded.athlete_name,
      belt = excluded.belt,
      rank_position = excluded.rank_position,
      ranking_points = excluded.ranking_points,
      membership_status = excluded.membership_status,
      source_url = excluded.source_url,
      meta = excluded.meta,
      ingested_at = now();

    select count(*)
      into v_after_count
    from federation_rank_feed_entries e
    where e.federation_id = v_federation_id
      and e.external_member_id = v_external_member_id
      and e.snapshot_day = coalesce(p_snapshot_day, current_date)
      and coalesce(e.division, '') = coalesce(v_division, '');

    if v_before_count = 0 and v_after_count = 1 then
      v_imported := v_imported + 1;
    else
      v_updated := v_updated + 1;
    end if;
  end loop;

  return query select v_imported, v_updated;
end;
$$;

revoke all on function ingest_federation_rank_feed(text, date, jsonb) from public;
grant execute on function ingest_federation_rank_feed(text, date, jsonb) to service_role;

create or replace function sync_federation_rankings_from_feed(
  p_federation_code text,
  p_snapshot_day date default current_date
)
returns int
language plpgsql
security definer
set search_path = public
as $$
declare
  v_federation_id uuid;
  v_row record;
  v_synced int := 0;
begin
  if nullif(trim(coalesce(p_federation_code, '')), '') is null then
    raise exception 'federation_code_required';
  end if;

  select f.id
    into v_federation_id
  from federation_orgs f
  where lower(f.code) = lower(trim(p_federation_code))
    and f.is_active = true
  limit 1;

  if v_federation_id is null then
    raise exception 'federation_not_found_or_inactive';
  end if;

  for v_row in
    select
      l.id as link_id,
      e.snapshot_day,
      e.belt,
      e.division,
      e.rank_position,
      e.ranking_points,
      e.source_url,
      e.membership_status,
      coalesce(e.meta, '{}'::jsonb) || jsonb_build_object(
        'athlete_name', e.athlete_name,
        'external_member_id', e.external_member_id,
        'source', 'federation_rank_feed'
      ) as meta
    from user_federation_links l
    join federation_rank_feed_entries e
      on e.federation_id = l.federation_id
     and lower(e.external_member_id) = lower(l.external_member_id)
    where l.federation_id = v_federation_id
      and e.snapshot_day = coalesce(p_snapshot_day, current_date)
  loop
    perform apply_federation_snapshot_to_link(
      v_row.link_id,
      v_row.snapshot_day,
      v_row.belt,
      v_row.division,
      v_row.rank_position,
      v_row.ranking_points,
      v_row.source_url,
      v_row.membership_status,
      v_row.meta
    );
    v_synced := v_synced + 1;
  end loop;

  return v_synced;
end;
$$;

revoke all on function sync_federation_rankings_from_feed(text, date) from public;
grant execute on function sync_federation_rankings_from_feed(text, date) to service_role;

create or replace function sync_my_federation_rank_by_member(
  p_federation_code text,
  p_external_member_id text,
  p_snapshot_day date default current_date
)
returns federation_rank_snapshots
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_link user_federation_links;
  v_feed federation_rank_feed_entries;
  v_snapshot federation_rank_snapshots;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  v_link := link_federation_profile(
    p_federation_code := p_federation_code,
    p_external_member_id := p_external_member_id,
    p_athlete_name := null,
    p_membership_status := 'linked'::federation_membership_status,
    p_meta := jsonb_build_object('auto_linked', true)
  );

  select *
    into v_feed
  from federation_rank_feed_entries e
  where e.federation_id = v_link.federation_id
    and lower(e.external_member_id) = lower(v_link.external_member_id)
    and e.snapshot_day = coalesce(p_snapshot_day, current_date)
  order by e.ingested_at desc
  limit 1;

  if v_feed.id is null then
    raise exception 'federation_feed_not_found_for_member';
  end if;

  v_snapshot := apply_federation_snapshot_to_link(
    p_link_id := v_link.id,
    p_snapshot_day := v_feed.snapshot_day,
    p_belt := v_feed.belt,
    p_division := v_feed.division,
    p_rank_position := v_feed.rank_position,
    p_ranking_points := v_feed.ranking_points,
    p_source_url := v_feed.source_url,
    p_membership_status := v_feed.membership_status,
    p_meta := coalesce(v_feed.meta, '{}'::jsonb) || jsonb_build_object(
      'athlete_name', v_feed.athlete_name,
      'external_member_id', v_feed.external_member_id,
      'source', 'federation_rank_feed',
      'synced_by', 'user'
    )
  );

  return v_snapshot;
end;
$$;

revoke all on function sync_my_federation_rank_by_member(text, text, date) from public;
grant execute on function sync_my_federation_rank_by_member(text, text, date) to authenticated;

create or replace function link_federation_profile(
  p_federation_code text,
  p_external_member_id text,
  p_athlete_name text default null,
  p_membership_status federation_membership_status default 'linked',
  p_meta jsonb default '{}'::jsonb
)
returns user_federation_links
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_federation_id uuid;
  v_link user_federation_links;
  v_source_id uuid;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  if nullif(trim(coalesce(p_federation_code, '')), '') is null then
    raise exception 'federation_code_required';
  end if;

  if nullif(trim(coalesce(p_external_member_id, '')), '') is null then
    raise exception 'external_member_id_required';
  end if;

  select f.id
    into v_federation_id
  from federation_orgs f
  where lower(f.code) = lower(trim(p_federation_code))
    and f.is_active = true
  limit 1;

  if v_federation_id is null then
    raise exception 'federation_not_found_or_inactive';
  end if;

  insert into user_federation_links (
    user_id,
    federation_id,
    external_member_id,
    athlete_name,
    membership_status,
    meta
  )
  values (
    v_user_id,
    v_federation_id,
    trim(p_external_member_id),
    nullif(trim(coalesce(p_athlete_name, '')), ''),
    coalesce(p_membership_status, 'linked'::federation_membership_status),
    coalesce(p_meta, '{}'::jsonb)
  )
  on conflict (user_id, federation_id, external_member_id) do update
  set
    athlete_name = coalesce(excluded.athlete_name, user_federation_links.athlete_name),
    membership_status = excluded.membership_status,
    meta = coalesce(excluded.meta, user_federation_links.meta),
    last_synced_at = now()
  returning * into v_link;

  perform grant_points(
    v_user_id,
    'manual_admin',
    uuid_from_text('federation_link_points:' || v_link.id::text),
    case when v_link.membership_status = 'active' then 35 else 20 end,
    case when v_link.membership_status = 'active' then 8 else 4 end,
    jsonb_build_object(
      'module', 'federation_link',
      'federation_id', v_link.federation_id,
      'membership_status', v_link.membership_status
    )
  );

  if v_link.membership_status = 'active' then
    v_source_id := uuid_from_text('federation_active_card:' || v_link.id::text);
    insert into collectible_cards (
      user_id,
      source_type,
      source_id,
      title,
      description,
      rarity,
      art_seed,
      meta
    )
    values (
      v_user_id,
      'federation_sync',
      v_source_id,
      'Federation Linked',
      'Perfil federativo activo vinculado y sincronizado.',
      'rare',
      'federation-active:' || v_link.id::text,
      jsonb_build_object(
        'federation_id', v_link.federation_id,
        'external_member_id', v_link.external_member_id
      )
    )
    on conflict (user_id, source_type, source_id) do nothing;
  end if;

  return v_link;
end;
$$;

revoke all on function link_federation_profile(text, text, text, federation_membership_status, jsonb) from public;
grant execute on function link_federation_profile(text, text, text, federation_membership_status, jsonb) to authenticated;

create or replace function submit_federation_rank_snapshot(
  p_link_id uuid,
  p_snapshot_day date default current_date,
  p_belt belt_rank default null,
  p_division text default null,
  p_rank_position int default null,
  p_ranking_points int default null,
  p_source_url text default null,
  p_membership_status federation_membership_status default null
)
returns federation_rank_snapshots
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_link user_federation_links;
  v_snapshot federation_rank_snapshots;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  select *
    into v_link
  from user_federation_links ufl
  where ufl.id = p_link_id
    and ufl.user_id = v_user_id
  for update;

  if v_link.id is null then
    raise exception 'federation_link_not_found';
  end if;

  v_snapshot := apply_federation_snapshot_to_link(
    p_link_id := p_link_id,
    p_snapshot_day := p_snapshot_day,
    p_belt := p_belt,
    p_division := p_division,
    p_rank_position := p_rank_position,
    p_ranking_points := p_ranking_points,
    p_source_url := p_source_url,
    p_membership_status := p_membership_status,
    p_meta := jsonb_build_object('source', 'manual_snapshot')
  );

  return v_snapshot;
end;
$$;

revoke all on function submit_federation_rank_snapshot(uuid, date, belt_rank, text, int, int, text, federation_membership_status) from public;
grant execute on function submit_federation_rank_snapshot(uuid, date, belt_rank, text, int, int, text, federation_membership_status) to authenticated;

create or replace function submit_training_title(
  p_title_name text,
  p_issuing_org text,
  p_level text default null,
  p_issued_at date default null,
  p_proof_url text default null,
  p_note text default null
)
returns user_training_titles
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_title user_training_titles;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  if nullif(trim(coalesce(p_title_name, '')), '') is null then
    raise exception 'title_name_required';
  end if;

  if nullif(trim(coalesce(p_issuing_org, '')), '') is null then
    raise exception 'issuing_org_required';
  end if;

  insert into user_training_titles (
    user_id,
    title_name,
    issuing_org,
    level,
    issued_at,
    proof_url,
    note
  )
  values (
    v_user_id,
    trim(p_title_name),
    trim(p_issuing_org),
    nullif(trim(coalesce(p_level, '')), ''),
    p_issued_at,
    nullif(trim(coalesce(p_proof_url, '')), ''),
    nullif(trim(coalesce(p_note, '')), '')
  )
  returning * into v_title;

  return v_title;
end;
$$;

revoke all on function submit_training_title(text, text, text, date, text, text) from public;
grant execute on function submit_training_title(text, text, text, date, text, text) to authenticated;

create or replace function verify_training_title(
  p_title_id uuid,
  p_validate boolean default true,
  p_note text default null
)
returns user_training_titles
language plpgsql
security definer
set search_path = public
as $$
declare
  v_teacher_id uuid;
  v_title user_training_titles;
  v_rarity card_rarity;
begin
  v_teacher_id := auth.uid();
  if v_teacher_id is null then
    raise exception 'not_authenticated';
  end if;

  if not is_teacher(v_teacher_id) then
    raise exception 'teacher_role_required';
  end if;

  update user_training_titles t
  set
    status = case when coalesce(p_validate, true) then 'verified' else 'rejected' end,
    verified_by = v_teacher_id,
    verified_at = now(),
    note = coalesce(p_note, t.note)
  where t.id = p_title_id
    and t.user_id <> v_teacher_id
  returning * into v_title;

  if v_title.id is null then
    raise exception 'training_title_not_found_or_self_validation_not_allowed';
  end if;

  if v_title.status = 'verified' then
    perform grant_points(
      v_title.user_id,
      'manual_admin',
      uuid_from_text('training_title_points:' || v_title.id::text),
      90,
      20,
      jsonb_build_object(
        'module', 'training_title_verified',
        'title_name', v_title.title_name,
        'issuing_org', v_title.issuing_org
      )
    );

    v_rarity := training_title_rarity(v_title.level);
    insert into collectible_cards (
      user_id,
      source_type,
      source_id,
      title,
      description,
      rarity,
      art_seed,
      meta
    )
    values (
      v_title.user_id,
      'training_title',
      v_title.id,
      'Training Title: ' || v_title.title_name,
      'Formacion verificada por ' || v_title.issuing_org,
      v_rarity,
      'training-title:' || v_title.id::text,
      jsonb_build_object(
        'level', v_title.level,
        'issuing_org', v_title.issuing_org,
        'issued_at', v_title.issued_at
      )
    )
    on conflict (user_id, source_type, source_id) do nothing;
  end if;

  return v_title;
end;
$$;

revoke all on function verify_training_title(uuid, boolean, text) from public;
grant execute on function verify_training_title(uuid, boolean, text) to authenticated;

create or replace function set_academy_quality_seal(
  p_academy_id uuid,
  p_quality_seal quality_seal_status default 'verified',
  p_note text default null
)
returns academies
language plpgsql
security definer
set search_path = public
as $$
declare
  v_academy academies;
begin
  update academies a
  set
    verified = case
      when coalesce(p_quality_seal, 'verified'::quality_seal_status) = 'verified' then true
      else a.verified
    end,
    quality_seal = coalesce(p_quality_seal, 'verified'::quality_seal_status),
    quality_seal_issued_at = case
      when coalesce(p_quality_seal, 'verified'::quality_seal_status) = 'verified' then now()
      else null
    end,
    quality_seal_note = nullif(trim(coalesce(p_note, a.quality_seal_note)), '')
  where a.id = p_academy_id
  returning * into v_academy;

  if v_academy.id is null then
    raise exception 'academy_not_found';
  end if;

  return v_academy;
end;
$$;

revoke all on function set_academy_quality_seal(uuid, quality_seal_status, text) from public;
grant execute on function set_academy_quality_seal(uuid, quality_seal_status, text) to service_role;

create or replace function create_checkin(
  p_academy_id uuid,
  p_user_lat double precision,
  p_user_lng double precision,
  p_checkin_time timestamptz default now()
)
returns checkins
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_checkin checkins;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  insert into checkins (user_id, academy_id, checkin_time, user_lat, user_lng)
  values (v_user_id, p_academy_id, coalesce(p_checkin_time, now()), p_user_lat, p_user_lng)
  returning * into v_checkin;

  return v_checkin;
end;
$$;

revoke all on function create_checkin(uuid, double precision, double precision, timestamptz) from public;
grant execute on function create_checkin(uuid, double precision, double precision, timestamptz) to authenticated;

create or replace function join_open_mat_session(
  p_session_id uuid
)
returns open_mat_attendees
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_capacity int;
  v_status open_mat_status;
  v_current_count int;
  v_attendee open_mat_attendees;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  select oms.capacity, oms.status
    into v_capacity, v_status
  from open_mat_sessions oms
  where oms.id = p_session_id
  for update;

  if v_capacity is null then
    raise exception 'session_not_found';
  end if;

  if v_status <> 'scheduled' then
    raise exception 'session_not_available';
  end if;

  select count(*)
    into v_current_count
  from open_mat_attendees oma
  where oma.session_id = p_session_id
    and oma.status in ('joined', 'attended');

  if v_current_count >= v_capacity then
    raise exception 'session_full';
  end if;

  insert into open_mat_attendees (session_id, user_id, status)
  values (p_session_id, v_user_id, 'joined')
  on conflict (session_id, user_id)
  do update set
    status = 'joined',
    joined_at = now()
  returning * into v_attendee;

  return v_attendee;
end;
$$;

revoke all on function join_open_mat_session(uuid) from public;
grant execute on function join_open_mat_session(uuid) to authenticated;

create or replace function leave_open_mat_session(
  p_session_id uuid
)
returns open_mat_attendees
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_attendee open_mat_attendees;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  update open_mat_attendees
  set status = 'cancelled'
  where session_id = p_session_id
    and user_id = v_user_id
  returning * into v_attendee;

  if v_attendee.id is null then
    raise exception 'attendance_not_found';
  end if;

  return v_attendee;
end;
$$;

revoke all on function leave_open_mat_session(uuid) from public;
grant execute on function leave_open_mat_session(uuid) to authenticated;

create or replace function host_mark_open_mat_attendance(
  p_session_id uuid,
  p_attendee_user_id uuid,
  p_attended boolean default true
)
returns open_mat_attendees
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_host_user_id uuid;
  v_attendee open_mat_attendees;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  select host_user_id
    into v_host_user_id
  from open_mat_sessions
  where id = p_session_id;

  if v_host_user_id is null then
    raise exception 'session_not_found';
  end if;

  if v_host_user_id <> v_user_id then
    raise exception 'only_host_can_mark_attendance';
  end if;

  update open_mat_attendees
  set status = case when p_attended then 'attended' else 'joined' end
  where session_id = p_session_id
    and user_id = p_attendee_user_id
  returning * into v_attendee;

  if v_attendee.id is null then
    raise exception 'attendance_not_found';
  end if;

  return v_attendee;
end;
$$;

revoke all on function host_mark_open_mat_attendance(uuid, uuid, boolean) from public;
grant execute on function host_mark_open_mat_attendance(uuid, uuid, boolean) to authenticated;

create or replace function progress_missions_for_event(
  p_user_id uuid,
  p_event text,
  p_event_time timestamptz default now()
)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  m record;
  v_period_start date;
  v_period_end date;
  v_user_mission_id uuid;
  v_progress_count int;
begin
  for m in
    select *
    from missions
    where is_active = true
      and (
        (p_event = 'checkin_valid' and code in ('daily_checkin', 'weekly_consistency'))
        or (p_event = 'openmat_attended' and code in ('daily_openmat_join'))
      )
  loop
    if m.frequency = 'daily' then
      v_period_start := (p_event_time at time zone 'utc')::date;
      v_period_end := v_period_start;
    else
      v_period_start := date_trunc('week', p_event_time at time zone 'utc')::date;
      v_period_end := v_period_start + 6;
    end if;

    insert into user_missions (user_id, mission_id, period_start, period_end, progress_count, is_completed)
    values (p_user_id, m.id, v_period_start, v_period_end, 0, false)
    on conflict (user_id, mission_id, period_start) do nothing;

    v_user_mission_id := null;
    v_progress_count := null;

    update user_missions
    set progress_count = progress_count + 1
    where user_id = p_user_id
      and mission_id = m.id
      and period_start = v_period_start
      and is_completed = false
    returning id, progress_count into v_user_mission_id, v_progress_count;

    if v_user_mission_id is not null and v_progress_count >= m.target_count then
      update user_missions
      set
        is_completed = true,
        completed_at = now()
      where id = v_user_mission_id
        and is_completed = false;
    end if;
  end loop;
end;
$$;

revoke all on function progress_missions_for_event(uuid, text, timestamptz) from public;
grant execute on function progress_missions_for_event(uuid, text, timestamptz) to service_role;

create or replace function checkin_after_insert_award_points()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if new.is_valid then
    perform grant_points(
      new.user_id,
      'checkin',
      new.id,
      20,
      5,
      jsonb_build_object('academy_id', new.academy_id, 'validation_reason', new.validation_reason)
    );

    perform progress_missions_for_event(new.user_id, 'checkin_valid', new.checkin_time);
  end if;

  return new;
end;
$$;

drop trigger if exists trg_checkin_after_insert_award_points on checkins;
create trigger trg_checkin_after_insert_award_points
after insert on checkins
for each row execute function checkin_after_insert_award_points();

create or replace function mission_after_update_award_points()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  mission_xp int;
  mission_coin int;
begin
  if old.is_completed = false and new.is_completed = true then
    select m.xp_reward, m.coin_reward
      into mission_xp, mission_coin
    from missions m
    where m.id = new.mission_id;

    if mission_xp is not null then
      perform grant_points(
        new.user_id,
        'mission',
        new.id,
        mission_xp,
        coalesce(mission_coin, 0),
        jsonb_build_object('mission_id', new.mission_id)
      );
    end if;
  end if;

  return new;
end;
$$;

drop trigger if exists trg_mission_after_update_award_points on user_missions;
create trigger trg_mission_after_update_award_points
after update on user_missions
for each row execute function mission_after_update_award_points();

create or replace function open_mat_attendance_award_points()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if tg_op = 'INSERT' then
    if new.status = 'attended' then
      perform grant_points(
        new.user_id,
        'open_mat_attendance',
        new.session_id,
        35,
        8,
        '{}'::jsonb
      );
      perform progress_missions_for_event(new.user_id, 'openmat_attended', now());
    end if;
  else
    if new.status = 'attended' and old.status <> 'attended' then
      perform grant_points(
        new.user_id,
        'open_mat_attendance',
        new.session_id,
        35,
        8,
        '{}'::jsonb
      );
      perform progress_missions_for_event(new.user_id, 'openmat_attended', now());
    end if;
  end if;

  return new;
end;
$$;

drop trigger if exists trg_open_mat_attendance_award_points on open_mat_attendees;
create trigger trg_open_mat_attendance_award_points
after insert or update on open_mat_attendees
for each row execute function open_mat_attendance_award_points();

create or replace function open_mat_host_bonus_award_points()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  attended_count int;
begin
  if old.status <> 'completed' and new.status = 'completed' then
    select count(*)
      into attended_count
    from open_mat_attendees oma
    where oma.session_id = new.id
      and oma.status = 'attended';

    if attended_count >= 3 then
      perform grant_points(
        new.host_user_id,
        'open_mat_host_bonus',
        new.id,
        60,
        12,
        jsonb_build_object('attended_count', attended_count)
      );
    end if;
  end if;

  return new;
end;
$$;

drop trigger if exists trg_open_mat_host_bonus_award_points on open_mat_sessions;
create trigger trg_open_mat_host_bonus_award_points
after update on open_mat_sessions
for each row execute function open_mat_host_bonus_award_points();

-- ---------- Ranking helper view ----------
create or replace view v_weekly_points as
select
  date_trunc('week', pl.created_at at time zone 'utc')::date as week_start,
  p.city,
  pl.user_id,
  sum(pl.xp_delta) as xp_points
from points_ledger pl
join profiles p on p.id = pl.user_id
group by 1, 2, 3;

create or replace function list_academies(
  p_city text default null
)
returns table (
  id uuid,
  name text,
  city text,
  country text,
  verified boolean,
  is_active boolean,
  quality_seal quality_seal_status,
  quality_seal_issued_at timestamptz,
  quality_seal_note text,
  lat double precision,
  lng double precision
)
language sql
security definer
set search_path = public
as $$
  select
    a.id,
    a.name,
    a.city,
    a.country,
    a.verified,
    a.is_active,
    a.quality_seal,
    a.quality_seal_issued_at,
    a.quality_seal_note,
    st_y(a.location::geometry)::double precision as lat,
    st_x(a.location::geometry)::double precision as lng
  from academies a
  where a.is_active = true
    and (p_city is null or lower(a.city) = lower(p_city))
  order by a.verified desc, a.name asc;
$$;

revoke all on function list_academies(text) from public;
grant execute on function list_academies(text) to authenticated;

create or replace function list_academies_nearby(
  p_lat double precision,
  p_lng double precision,
  p_radius_m int default 10000,
  p_limit int default 100
)
returns table (
  id uuid,
  name text,
  city text,
  country text,
  verified boolean,
  is_active boolean,
  quality_seal quality_seal_status,
  quality_seal_issued_at timestamptz,
  quality_seal_note text,
  lat double precision,
  lng double precision,
  distance_m int
)
language sql
security definer
set search_path = public
as $$
  with origin as (
    select st_setsrid(st_makepoint(p_lng, p_lat), 4326)::geography as geo
  )
  select
    a.id,
    a.name,
    a.city,
    a.country,
    a.verified,
    a.is_active,
    a.quality_seal,
    a.quality_seal_issued_at,
    a.quality_seal_note,
    st_y(a.location::geometry)::double precision as lat,
    st_x(a.location::geometry)::double precision as lng,
    round(st_distance(a.location, o.geo))::int as distance_m
  from academies a
  cross join origin o
  where a.is_active = true
    and st_dwithin(a.location, o.geo, greatest(100, p_radius_m))
  order by distance_m asc, a.verified desc, a.name asc
  limit least(greatest(1, p_limit), 300);
$$;

revoke all on function list_academies_nearby(double precision, double precision, int, int) from public;
grant execute on function list_academies_nearby(double precision, double precision, int, int) to authenticated;

create or replace function submit_kids_class_log(
  p_focus_minutes int default 5,
  p_warmup_completed boolean default true,
  p_teamwork_completed boolean default true,
  p_respect_completed boolean default true,
  p_note text default null,
  p_class_day date default (now() at time zone 'utc')::date
)
returns kids_class_logs
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_log kids_class_logs;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  insert into kids_class_logs (
    user_id,
    class_day,
    focus_minutes,
    warmup_completed,
    teamwork_completed,
    respect_completed,
    note,
    is_validated,
    validated_by,
    validated_at
  )
  values (
    v_user_id,
    coalesce(p_class_day, (now() at time zone 'utc')::date),
    greatest(0, least(p_focus_minutes, 120)),
    coalesce(p_warmup_completed, false),
    coalesce(p_teamwork_completed, false),
    coalesce(p_respect_completed, false),
    p_note,
    false,
    null,
    null
  )
  on conflict (user_id, class_day)
  do update set
    focus_minutes = greatest(0, least(excluded.focus_minutes, 120)),
    warmup_completed = excluded.warmup_completed,
    teamwork_completed = excluded.teamwork_completed,
    respect_completed = excluded.respect_completed,
    note = coalesce(excluded.note, kids_class_logs.note),
    is_validated = false,
    validated_by = null,
    validated_at = null
  returning * into v_log;

  if v_log.focus_minutes >= 5
     and v_log.warmup_completed
     and v_log.teamwork_completed
     and v_log.respect_completed
  then
    perform grant_points(
      v_log.user_id,
      'manual_admin',
      (
        substr(md5(v_log.id::text || ':kids_submit'), 1, 8) || '-' ||
        substr(md5(v_log.id::text || ':kids_submit'), 9, 4) || '-' ||
        substr(md5(v_log.id::text || ':kids_submit'), 13, 4) || '-' ||
        substr(md5(v_log.id::text || ':kids_submit'), 17, 4) || '-' ||
        substr(md5(v_log.id::text || ':kids_submit'), 21, 12)
      )::uuid,
      15,
      3,
      jsonb_build_object('module', 'kids_class_log')
    );
  end if;

  return v_log;
end;
$$;

revoke all on function submit_kids_class_log(int, boolean, boolean, boolean, text, date) from public;
grant execute on function submit_kids_class_log(int, boolean, boolean, boolean, text, date) to authenticated;

create or replace function coach_validate_kids_class_log(
  p_log_id uuid,
  p_validate boolean default true,
  p_note text default null
)
returns kids_class_logs
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_log kids_class_logs;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  if not is_teacher(v_user_id) then
    raise exception 'teacher_role_required';
  end if;

  update kids_class_logs
  set
    is_validated = coalesce(p_validate, true),
    validated_by = v_user_id,
    validated_at = case when coalesce(p_validate, true) then now() else null end,
    note = coalesce(p_note, note)
  where id = p_log_id
    and user_id <> v_user_id
  returning * into v_log;

  if v_log.id is null then
    raise exception 'log_not_found_or_self_validation_not_allowed';
  end if;

  if v_log.is_validated then
    perform grant_points(
      v_log.user_id,
      'manual_admin',
      (
        substr(md5(v_log.id::text || ':kids_validate'), 1, 8) || '-' ||
        substr(md5(v_log.id::text || ':kids_validate'), 9, 4) || '-' ||
        substr(md5(v_log.id::text || ':kids_validate'), 13, 4) || '-' ||
        substr(md5(v_log.id::text || ':kids_validate'), 17, 4) || '-' ||
        substr(md5(v_log.id::text || ':kids_validate'), 21, 12)
      )::uuid,
      30,
      8,
      jsonb_build_object('module', 'kids_coach_validation')
    );
  end if;

  return v_log;
end;
$$;

revoke all on function coach_validate_kids_class_log(uuid, boolean, text) from public;
grant execute on function coach_validate_kids_class_log(uuid, boolean, text) to authenticated;

create or replace function submit_training_class_log(
  p_academy_id uuid,
  p_class_type text default 'gi',
  p_duration_minutes int default 60,
  p_focus_score int default 7,
  p_effort_score int default 7,
  p_learning_note text default null,
  p_class_day date default (now() at time zone 'utc')::date
)
returns training_class_logs
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_log training_class_logs;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  if not exists (
    select 1
    from academies a
    where a.id = p_academy_id
      and a.is_active = true
  ) then
    raise exception 'academy_not_found_or_inactive';
  end if;

  insert into training_class_logs (
    user_id,
    academy_id,
    class_day,
    class_type,
    duration_minutes,
    focus_score,
    effort_score,
    learning_note
  )
  values (
    v_user_id,
    p_academy_id,
    coalesce(p_class_day, (now() at time zone 'utc')::date),
    lower(coalesce(p_class_type, 'gi')),
    greatest(15, least(coalesce(p_duration_minutes, 60), 240)),
    greatest(1, least(coalesce(p_focus_score, 7), 10)),
    greatest(1, least(coalesce(p_effort_score, 7), 10)),
    nullif(trim(coalesce(p_learning_note, '')), '')
  )
  returning * into v_log;

  perform grant_points(
    v_log.user_id,
    'manual_admin',
    uuid_from_text('training_class_log_points:' || v_log.id::text),
    20,
    4,
    jsonb_build_object(
      'module', 'training_class_log',
      'class_type', v_log.class_type,
      'duration_minutes', v_log.duration_minutes
    )
  );

  if v_log.focus_score >= 8 and v_log.effort_score >= 8 then
    perform grant_points(
      v_log.user_id,
      'manual_admin',
      uuid_from_text('training_class_quality_bonus:' || v_log.id::text),
      10,
      2,
      jsonb_build_object('module', 'training_class_quality_bonus')
    );
  end if;

  return v_log;
end;
$$;

revoke all on function submit_training_class_log(uuid, text, int, int, int, text, date) from public;
grant execute on function submit_training_class_log(uuid, text, int, int, int, text, date) to authenticated;

create or replace function coach_validate_training_class_log(
  p_log_id uuid,
  p_coach_score int default 8,
  p_coach_feedback text default null,
  p_validate boolean default true
)
returns training_class_logs
language plpgsql
security definer
set search_path = public
as $$
declare
  v_coach_id uuid;
  v_log training_class_logs;
begin
  v_coach_id := auth.uid();
  if v_coach_id is null then
    raise exception 'not_authenticated';
  end if;

  if not is_teacher(v_coach_id) then
    raise exception 'teacher_role_required';
  end if;

  update training_class_logs t
  set
    validated_by_coach = coalesce(p_validate, true),
    validated_by = v_coach_id,
    validated_at = case when coalesce(p_validate, true) then now() else null end,
    coach_score = greatest(1, least(coalesce(p_coach_score, 8), 10)),
    coach_feedback = nullif(trim(coalesce(p_coach_feedback, t.coach_feedback)), '')
  where t.id = p_log_id
    and t.user_id <> v_coach_id
  returning * into v_log;

  if v_log.id is null then
    raise exception 'training_log_not_found_or_self_validation_not_allowed';
  end if;

  if v_log.validated_by_coach then
    perform grant_points(
      v_log.user_id,
      'manual_admin',
      uuid_from_text('training_class_validation_points:' || v_log.id::text),
      25,
      6,
      jsonb_build_object('module', 'training_class_validation')
    );
  end if;

  return v_log;
end;
$$;

revoke all on function coach_validate_training_class_log(uuid, int, text, boolean) from public;
grant execute on function coach_validate_training_class_log(uuid, int, text, boolean) to authenticated;

create or replace function my_development_summary()
returns table (
  total_classes int,
  total_minutes int,
  avg_focus numeric(5,2),
  avg_effort numeric(5,2),
  validated_classes int,
  classes_last_30_days int,
  minutes_last_30_days int,
  active_days_last_28_days int,
  growth_score int
)
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  return query
  with base as (
    select
      count(*)::int as total_classes,
      coalesce(sum(t.duration_minutes), 0)::int as total_minutes,
      coalesce(avg(t.focus_score), 0)::numeric(5,2) as avg_focus,
      coalesce(avg(t.effort_score), 0)::numeric(5,2) as avg_effort,
      count(*) filter (where t.validated_by_coach)::int as validated_classes,
      count(*) filter (where t.class_day >= (current_date - 30))::int as classes_last_30_days,
      coalesce(sum(t.duration_minutes) filter (where t.class_day >= (current_date - 30)), 0)::int as minutes_last_30_days,
      count(distinct t.class_day) filter (where t.class_day >= (current_date - 28))::int as active_days_last_28_days
    from training_class_logs t
    where t.user_id = v_user_id
  )
  select
    b.total_classes,
    b.total_minutes,
    b.avg_focus,
    b.avg_effort,
    b.validated_classes,
    b.classes_last_30_days,
    b.minutes_last_30_days,
    b.active_days_last_28_days,
    least(
      100,
      greatest(
        0,
        round(
          (coalesce(b.avg_focus, 0) * 3.0) +
          (coalesce(b.avg_effort, 0) * 3.0) +
          (least(b.active_days_last_28_days, 20) * 2.0) +
          (least(b.validated_classes, 20) * 1.5)
        )::int
      )
    ) as growth_score
  from base b;
end;
$$;

revoke all on function my_development_summary() from public;
grant execute on function my_development_summary() to authenticated;

create or replace function championship_rarity_from_context(
  p_tier championship_tier,
  p_importance_score int
)
returns card_rarity
language plpgsql
immutable
as $$
declare
  v_importance int := greatest(1, least(coalesce(p_importance_score, 50), 100));
begin
  if p_tier = 'world' or v_importance >= 95 then
    return 'mythic';
  elsif p_tier = 'continental' or v_importance >= 85 then
    return 'legendary';
  elsif p_tier = 'national' or v_importance >= 70 then
    return 'epic';
  elsif p_tier = 'regional' or v_importance >= 55 then
    return 'rare';
  elsif p_tier = 'local' and v_importance >= 35 then
    return 'uncommon';
  else
    return 'common';
  end if;
end;
$$;

create or replace function mint_collectible_card(
  p_user_id uuid,
  p_source_type card_source,
  p_source_id uuid,
  p_title text,
  p_description text default null,
  p_rarity card_rarity default 'rare',
  p_meta jsonb default '{}'::jsonb
)
returns collectible_cards
language plpgsql
security definer
set search_path = public
as $$
declare
  v_card collectible_cards;
begin
  insert into collectible_cards (
    user_id,
    source_type,
    source_id,
    title,
    description,
    rarity,
    art_seed,
    meta
  )
  values (
    p_user_id,
    p_source_type,
    p_source_id,
    p_title,
    p_description,
    p_rarity,
    md5(p_user_id::text || ':' || p_source_type::text || ':' || p_source_id::text),
    coalesce(p_meta, '{}'::jsonb)
  )
  on conflict (user_id, source_type, source_id) do nothing
  returning * into v_card;

  if v_card.id is null then
    select *
      into v_card
    from collectible_cards c
    where c.user_id = p_user_id
      and c.source_type = p_source_type
      and c.source_id = p_source_id;
  end if;

  return v_card;
end;
$$;

revoke all on function mint_collectible_card(uuid, card_source, uuid, text, text, card_rarity, jsonb) from public;
grant execute on function mint_collectible_card(uuid, card_source, uuid, text, text, card_rarity, jsonb) to service_role;

create or replace function mint_limited_common_cards_for_user(
  p_user_id uuid,
  p_anchor_source_id uuid,
  p_title text,
  p_description text default null,
  p_units int default 3,
  p_meta jsonb default '{}'::jsonb
)
returns int
language plpgsql
security definer
set search_path = public
as $$
declare
  v_units int := greatest(1, least(coalesce(p_units, 3), 12));
  v_i int;
  v_inserted int := 0;
begin
  for v_i in 1..v_units loop
    insert into collectible_cards (
      user_id,
      source_type,
      source_id,
      title,
      description,
      rarity,
      art_seed,
      meta,
      is_transferable,
      max_units,
      unit_no
    )
    values (
      p_user_id,
      'achievement_pack',
      uuid_from_text('achievement_pack:' || p_anchor_source_id::text || ':' || v_i::text),
      p_title,
      p_description,
      'common',
      md5('achievement-pack:' || p_user_id::text || ':' || p_anchor_source_id::text || ':' || v_i::text),
      coalesce(p_meta, '{}'::jsonb) || jsonb_build_object('unit_no', v_i, 'max_units', v_units),
      true,
      v_units,
      v_i
    )
    on conflict (user_id, source_type, source_id) do nothing;

    if found then
      v_inserted := v_inserted + 1;
    end if;
  end loop;

  return v_inserted;
end;
$$;

revoke all on function mint_limited_common_cards_for_user(uuid, uuid, text, text, int, jsonb) from public;
grant execute on function mint_limited_common_cards_for_user(uuid, uuid, text, text, int, jsonb) to service_role;

create or replace function transfer_championship_rare_card(
  p_loser_user_id uuid,
  p_winner_user_id uuid,
  p_context_source_id uuid default null,
  p_reason text default 'championship_loss_transfer'
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_card collectible_cards;
begin
  if p_loser_user_id is null or p_winner_user_id is null or p_loser_user_id = p_winner_user_id then
    return null;
  end if;

  select *
    into v_card
  from collectible_cards c
  where c.user_id = p_loser_user_id
    and c.source_type = 'championship_win'
    and c.rarity in ('rare', 'epic', 'legendary', 'mythic')
    and c.is_transferable = true
    and (c.transfer_locked_until is null or c.transfer_locked_until <= now())
  order by c.created_at asc
  limit 1
  for update;

  if v_card.id is null then
    return null;
  end if;

  update collectible_cards c
  set
    user_id = p_winner_user_id,
    last_transferred_at = now(),
    meta = coalesce(c.meta, '{}'::jsonb) || jsonb_build_object(
      'last_transfer',
      jsonb_build_object(
        'from_user_id', p_loser_user_id,
        'to_user_id', p_winner_user_id,
        'at', now(),
        'reason', p_reason,
        'context_source_id', p_context_source_id
      )
    )
  where c.id = v_card.id;

  insert into card_transfer_events (
    card_id,
    action,
    from_user_id,
    to_user_id,
    context_source_id,
    reason
  )
  values (
    v_card.id,
    'transfer',
    p_loser_user_id,
    p_winner_user_id,
    p_context_source_id,
    p_reason
  );

  return v_card.id;
end;
$$;

revoke all on function transfer_championship_rare_card(uuid, uuid, uuid, text) from public;
grant execute on function transfer_championship_rare_card(uuid, uuid, uuid, text) to service_role;

create or replace function burn_one_championship_rare_card(
  p_user_id uuid,
  p_context_source_id uuid default null,
  p_reason text default 'federation_rank_update'
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_card collectible_cards;
begin
  select *
    into v_card
  from collectible_cards c
  where c.user_id = p_user_id
    and c.source_type = 'championship_win'
    and c.rarity in ('rare', 'epic', 'legendary', 'mythic')
  order by c.created_at asc
  limit 1
  for update;

  if v_card.id is null then
    return null;
  end if;

  insert into card_transfer_events (
    card_id,
    action,
    from_user_id,
    to_user_id,
    context_source_id,
    reason
  )
  values (
    v_card.id,
    'burn',
    p_user_id,
    null,
    p_context_source_id,
    p_reason
  );

  delete from collectible_cards
  where id = v_card.id;

  return v_card.id;
end;
$$;

revoke all on function burn_one_championship_rare_card(uuid, uuid, text) from public;
grant execute on function burn_one_championship_rare_card(uuid, uuid, text) to service_role;

create or replace function apply_open_mat_match_outcome(
  p_match_id uuid,
  p_winner_user_id uuid,
  p_loser_user_id uuid
)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_new_streak int;
  v_card_rarity card_rarity;
  v_card_source_id uuid;
begin
  insert into user_open_mat_streaks (user_id, current_win_streak, best_win_streak, last_win_match_id)
  values (p_winner_user_id, 1, 1, p_match_id)
  on conflict (user_id) do update set
    current_win_streak = user_open_mat_streaks.current_win_streak + 1,
    best_win_streak = greatest(
      user_open_mat_streaks.best_win_streak,
      user_open_mat_streaks.current_win_streak + 1
    ),
    last_win_match_id = excluded.last_win_match_id
  returning current_win_streak into v_new_streak;

  insert into user_open_mat_streaks (user_id, current_win_streak, best_win_streak, last_win_match_id)
  values (p_loser_user_id, 0, 0, null)
  on conflict (user_id) do update set
    current_win_streak = 0,
    last_win_match_id = null;

  if v_new_streak > 0 and mod(v_new_streak, 100) = 0 then
    v_card_source_id := uuid_from_text(
      'open_mat_streak_milestone:' || p_winner_user_id::text || ':' || v_new_streak::text
    );

    if v_new_streak >= 300 then
      v_card_rarity := 'mythic';
    elsif v_new_streak >= 200 then
      v_card_rarity := 'legendary';
    else
      v_card_rarity := 'epic';
    end if;

    perform mint_collectible_card(
      p_winner_user_id,
      'open_mat_streak_milestone',
      v_card_source_id,
      'Invicto ' || v_new_streak::text || ' Open Mats',
      'Racha invicta validada por confirmaciones NFC de oponentes.',
      v_card_rarity,
      jsonb_build_object(
        'match_id', p_match_id,
        'streak', v_new_streak
      )
    );

    perform mint_limited_common_cards_for_user(
      p_winner_user_id,
      v_card_source_id,
      'Pack de Victoria Open Mat',
      'Cartas comunes limitadas usadas para confirmar victorias.',
      3,
      jsonb_build_object(
        'module', 'open_mat_streak_milestone',
        'streak', v_new_streak
      )
    );

    perform grant_points(
      p_winner_user_id,
      'manual_admin',
      uuid_from_text('open_mat_streak_points:' || p_match_id::text || ':' || v_new_streak::text),
      200,
      40,
      jsonb_build_object('module', 'open_mat_streak_milestone', 'streak', v_new_streak)
    );
  end if;
end;
$$;

revoke all on function apply_open_mat_match_outcome(uuid, uuid, uuid) from public;
grant execute on function apply_open_mat_match_outcome(uuid, uuid, uuid) to service_role;

drop function if exists submit_open_mat_match_result(uuid, uuid, text, text, text);

create or replace function submit_open_mat_match_result(
  p_session_id uuid,
  p_loser_user_id uuid,
  p_winner_nfc_token text,
  p_loser_nfc_token text,
  p_winner_card_id uuid default null,
  p_note text default null
)
returns open_mat_matches
language plpgsql
security definer
set search_path = public
as $$
declare
  v_winner_user_id uuid;
  v_winner_nfc_hash text;
  v_loser_nfc_hash text;
  v_match open_mat_matches;
  v_card_owner uuid;
begin
  v_winner_user_id := auth.uid();
  if v_winner_user_id is null then
    raise exception 'not_authenticated';
  end if;

  if p_loser_user_id is null or p_loser_user_id = v_winner_user_id then
    raise exception 'invalid_loser_user';
  end if;

  if not exists (
    select 1
    from open_mat_attendees a
    where a.session_id = p_session_id
      and a.user_id = v_winner_user_id
      and a.status in ('joined', 'attended')
  ) then
    raise exception 'winner_not_in_session';
  end if;

  if not exists (
    select 1
    from open_mat_attendees a
    where a.session_id = p_session_id
      and a.user_id = p_loser_user_id
      and a.status in ('joined', 'attended')
  ) then
    raise exception 'loser_not_in_session';
  end if;

  v_winner_nfc_hash := encode(digest(trim(coalesce(p_winner_nfc_token, '')), 'sha256'), 'hex');
  v_loser_nfc_hash := encode(digest(trim(coalesce(p_loser_nfc_token, '')), 'sha256'), 'hex');

  if v_winner_nfc_hash = encode(digest('', 'sha256'), 'hex') then
    raise exception 'missing_winner_nfc_token';
  end if;

  if v_loser_nfc_hash = encode(digest('', 'sha256'), 'hex') then
    raise exception 'missing_loser_nfc_token';
  end if;

  if p_winner_card_id is not null then
    select c.user_id
      into v_card_owner
    from collectible_cards c
    where c.id = p_winner_card_id
      and c.user_id = v_winner_user_id
      and c.rarity in ('common', 'rare', 'epic', 'legendary', 'mythic')
      and (c.transfer_locked_until is null or c.transfer_locked_until <= now())
    limit 1;

    if v_card_owner is null then
      raise exception 'winner_confirmation_card_invalid';
    end if;
  end if;

  insert into open_mat_matches (
    session_id,
    winner_user_id,
    loser_user_id,
    winner_confirmation_card_id,
    winner_nfc_hash,
    loser_nfc_hash,
    status,
    note,
    created_by
  )
  values (
    p_session_id,
    v_winner_user_id,
    p_loser_user_id,
    p_winner_card_id,
    v_winner_nfc_hash,
    v_loser_nfc_hash,
    'pending_loser_confirmation',
    p_note,
    v_winner_user_id
  )
  returning * into v_match;

  return v_match;
end;
$$;

revoke all on function submit_open_mat_match_result(uuid, uuid, text, text, uuid, text) from public;
grant execute on function submit_open_mat_match_result(uuid, uuid, text, text, uuid, text) to authenticated;

drop function if exists confirm_open_mat_match_result(uuid, text, boolean);

create or replace function confirm_open_mat_match_result(
  p_match_id uuid,
  p_loser_nfc_token text,
  p_accept boolean default true,
  p_loser_card_id uuid default null
)
returns open_mat_matches
language plpgsql
security definer
set search_path = public
as $$
declare
  v_loser_user_id uuid;
  v_expected_nfc_hash text;
  v_provided_nfc_hash text;
  v_match open_mat_matches;
  v_card_owner uuid;
begin
  v_loser_user_id := auth.uid();
  if v_loser_user_id is null then
    raise exception 'not_authenticated';
  end if;

  select *
    into v_match
  from open_mat_matches m
  where m.id = p_match_id
  for update;

  if v_match.id is null then
    raise exception 'match_not_found';
  end if;

  if v_match.status <> 'pending_loser_confirmation' then
    raise exception 'match_not_pending';
  end if;

  if v_match.loser_user_id <> v_loser_user_id then
    raise exception 'only_loser_can_confirm';
  end if;

  v_expected_nfc_hash := v_match.loser_nfc_hash;
  v_provided_nfc_hash := encode(digest(trim(coalesce(p_loser_nfc_token, '')), 'sha256'), 'hex');

  if v_provided_nfc_hash <> v_expected_nfc_hash then
    raise exception 'invalid_nfc_token';
  end if;

  if coalesce(p_accept, true) and p_loser_card_id is not null then
    select c.user_id
      into v_card_owner
    from collectible_cards c
    where c.id = p_loser_card_id
      and c.user_id = v_loser_user_id
      and c.rarity in ('common', 'rare', 'epic', 'legendary', 'mythic')
      and (c.transfer_locked_until is null or c.transfer_locked_until <= now())
    limit 1;

    if v_card_owner is null then
      raise exception 'loser_confirmation_card_invalid';
    end if;
  end if;

  update open_mat_matches
  set
    status = case when coalesce(p_accept, true) then 'confirmed' else 'rejected' end,
    loser_confirmation_card_id = case
      when coalesce(p_accept, true) then coalesce(p_loser_card_id, loser_confirmation_card_id)
      else loser_confirmation_card_id
    end,
    confirmed_by = v_loser_user_id,
    confirmed_at = now()
  where id = p_match_id
  returning * into v_match;

  if v_match.status = 'confirmed' then
    update open_mat_attendees
    set status = 'attended'
    where session_id = v_match.session_id
      and user_id in (v_match.winner_user_id, v_match.loser_user_id)
      and status <> 'cancelled';

    perform apply_open_mat_match_outcome(v_match.id, v_match.winner_user_id, v_match.loser_user_id);
  end if;

  return v_match;
end;
$$;

revoke all on function confirm_open_mat_match_result(uuid, text, boolean, uuid) from public;
grant execute on function confirm_open_mat_match_result(uuid, text, boolean, uuid) to authenticated;

create or replace function submit_championship_result(
  p_championship_id uuid,
  p_position int default 1,
  p_division text default null,
  p_note text default null
)
returns user_championship_results
language plpgsql
security definer
set search_path = public
as $$
declare
  v_user_id uuid;
  v_result user_championship_results;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  if not exists (
    select 1
    from championships c
    where c.id = p_championship_id
      and c.is_active = true
  ) then
    raise exception 'championship_not_found_or_inactive';
  end if;

  insert into user_championship_results (
    championship_id,
    user_id,
    position,
    division,
    status,
    note
  )
  values (
    p_championship_id,
    v_user_id,
    greatest(1, coalesce(p_position, 1)),
    nullif(trim(coalesce(p_division, '')), ''),
    'reported',
    p_note
  )
  returning * into v_result;

  return v_result;
end;
$$;

revoke all on function submit_championship_result(uuid, int, text, text) from public;
grant execute on function submit_championship_result(uuid, int, text, text) to authenticated;

create or replace function verify_championship_result(
  p_result_id uuid,
  p_validate boolean default true,
  p_note text default null
)
returns user_championship_results
language plpgsql
security definer
set search_path = public
as $$
declare
  v_validator_id uuid;
  v_result user_championship_results;
  v_championship championships;
  v_rarity card_rarity;
begin
  v_validator_id := auth.uid();
  if v_validator_id is null then
    raise exception 'not_authenticated';
  end if;

  if not is_teacher(v_validator_id) then
    raise exception 'teacher_role_required';
  end if;

  update user_championship_results r
  set
    status = case when coalesce(p_validate, true) then 'verified' else 'rejected' end,
    verified_by = v_validator_id,
    verified_at = now(),
    note = coalesce(p_note, r.note)
  where r.id = p_result_id
    and r.user_id <> v_validator_id
  returning * into v_result;

  if v_result.id is null then
    raise exception 'result_not_found_or_self_verification_not_allowed';
  end if;

  if v_result.status = 'verified' and v_result.position = 1 then
    select *
      into v_championship
    from championships c
    where c.id = v_result.championship_id;

    if v_championship.id is not null then
      v_rarity := championship_rarity_from_context(v_championship.tier, v_championship.importance_score);

      perform mint_collectible_card(
        v_result.user_id,
        'championship_win',
        v_result.id,
        v_championship.name || ' Champion',
        'Victoria validada en ' || v_championship.organization || ' (' || v_championship.tier::text || ')',
        v_rarity,
        jsonb_build_object(
          'championship_id', v_championship.id,
          'tier', v_championship.tier,
          'importance_score', v_championship.importance_score,
          'event_date', v_championship.event_date,
          'division', v_result.division
        )
      );

      update collectible_cards c
      set
        is_transferable = true,
        transfer_locked_until = null
      where c.user_id = v_result.user_id
        and c.source_type = 'championship_win'
        and c.source_id = v_result.id;

      perform mint_limited_common_cards_for_user(
        v_result.user_id,
        v_result.id,
        'Pack de Campeon',
        'Cartas comunes limitadas para validar victorias y desafios.',
        5,
        jsonb_build_object(
          'module', 'championship_win',
          'championship_id', v_championship.id,
          'tier', v_championship.tier
        )
      );

      perform grant_points(
        v_result.user_id,
        'manual_admin',
        uuid_from_text('championship_win_points:' || v_result.id::text),
        250,
        60,
        jsonb_build_object(
          'module', 'championship_win',
          'tier', v_championship.tier,
          'importance_score', v_championship.importance_score
        )
      );
    end if;
  end if;

  return v_result;
end;
$$;

revoke all on function verify_championship_result(uuid, boolean, text) from public;
grant execute on function verify_championship_result(uuid, boolean, text) to authenticated;

create or replace function submit_championship_match(
  p_championship_id uuid,
  p_loser_user_id uuid,
  p_note text default null
)
returns championship_matches
language plpgsql
security definer
set search_path = public
as $$
declare
  v_winner_user_id uuid;
  v_match championship_matches;
begin
  v_winner_user_id := auth.uid();
  if v_winner_user_id is null then
    raise exception 'not_authenticated';
  end if;

  if p_loser_user_id is null or p_loser_user_id = v_winner_user_id then
    raise exception 'invalid_loser_user';
  end if;

  if not exists (
    select 1
    from championships c
    where c.id = p_championship_id
      and c.is_active = true
  ) then
    raise exception 'championship_not_found_or_inactive';
  end if;

  insert into championship_matches (
    championship_id,
    winner_user_id,
    loser_user_id,
    status,
    reported_by,
    note
  )
  values (
    p_championship_id,
    v_winner_user_id,
    p_loser_user_id,
    'reported',
    v_winner_user_id,
    nullif(trim(coalesce(p_note, '')), '')
  )
  returning * into v_match;

  return v_match;
end;
$$;

revoke all on function submit_championship_match(uuid, uuid, text) from public;
grant execute on function submit_championship_match(uuid, uuid, text) to authenticated;

create or replace function verify_championship_match(
  p_match_id uuid,
  p_validate boolean default true,
  p_note text default null
)
returns championship_matches
language plpgsql
security definer
set search_path = public
as $$
declare
  v_teacher_id uuid;
  v_match championship_matches;
  v_transferred_card_id uuid;
begin
  v_teacher_id := auth.uid();
  if v_teacher_id is null then
    raise exception 'not_authenticated';
  end if;

  if not is_teacher(v_teacher_id) then
    raise exception 'teacher_role_required';
  end if;

  update championship_matches m
  set
    status = case when coalesce(p_validate, true) then 'verified' else 'rejected' end,
    verified_by = v_teacher_id,
    verified_at = now(),
    note = coalesce(nullif(trim(coalesce(p_note, '')), ''), m.note)
  where m.id = p_match_id
    and m.winner_user_id <> v_teacher_id
    and m.loser_user_id <> v_teacher_id
  returning * into v_match;

  if v_match.id is null then
    raise exception 'championship_match_not_found_or_self_validation_not_allowed';
  end if;

  if v_match.status = 'verified' then
    v_transferred_card_id := transfer_championship_rare_card(
      v_match.loser_user_id,
      v_match.winner_user_id,
      v_match.id,
      'championship_match_loss'
    );

    perform grant_points(
      v_match.winner_user_id,
      'manual_admin',
      uuid_from_text('championship_duel_win:' || v_match.id::text),
      120,
      25,
      jsonb_build_object(
        'module', 'championship_duel',
        'championship_match_id', v_match.id,
        'transferred_card_id', v_transferred_card_id
      )
    );
  end if;

  return v_match;
end;
$$;

revoke all on function verify_championship_match(uuid, boolean, text) from public;
grant execute on function verify_championship_match(uuid, boolean, text) to authenticated;

create or replace function refresh_weekly_rankings(p_week_start date)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  delete from weekly_rankings where week_start = p_week_start;

  insert into weekly_rankings (week_start, scope, city, user_id, xp_points, position, generated_at)
  select
    p_week_start,
    'global'::text,
    ''::text,
    x.user_id,
    x.xp_points,
    dense_rank() over (order by x.xp_points desc, x.user_id) as position,
    now()
  from (
    select
      pl.user_id,
      coalesce(sum(pl.xp_delta), 0) as xp_points
    from points_ledger pl
    where date_trunc('week', pl.created_at at time zone 'utc')::date = p_week_start
    group by pl.user_id
  ) x;

  insert into weekly_rankings (week_start, scope, city, user_id, xp_points, position, generated_at)
  select
    p_week_start,
    'city'::text,
    coalesce(c.city, ''),
    c.user_id,
    c.xp_points,
    dense_rank() over (partition by c.city order by c.xp_points desc, c.user_id) as position,
    now()
  from (
    select
      coalesce(p.city, '') as city,
      pl.user_id,
      coalesce(sum(pl.xp_delta), 0) as xp_points
    from points_ledger pl
    join profiles p on p.id = pl.user_id
    where date_trunc('week', pl.created_at at time zone 'utc')::date = p_week_start
    group by 1, 2
  ) c;
end;
$$;

revoke all on function refresh_weekly_rankings(date) from public;
grant execute on function refresh_weekly_rankings(date) to service_role;

create or replace function points_after_insert_refresh_ranking()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  week_start_utc date;
begin
  week_start_utc := date_trunc('week', new.created_at at time zone 'utc')::date;
  perform refresh_weekly_rankings(week_start_utc);
  return new;
end;
$$;

drop trigger if exists trg_points_after_insert_refresh_ranking on points_ledger;
create trigger trg_points_after_insert_refresh_ranking
after insert on points_ledger
for each row execute function points_after_insert_refresh_ranking();

-- ---------- RLS ----------
alter table academies enable row level security;
alter table profiles enable row level security;
alter table missions enable row level security;
alter table user_missions enable row level security;
alter table checkins enable row level security;
alter table open_mat_sessions enable row level security;
alter table open_mat_attendees enable row level security;
alter table kids_class_logs enable row level security;
alter table training_class_logs enable row level security;
alter table class_sessions enable row level security;
alter table class_attendances enable row level security;
alter table skill_catalog enable row level security;
alter table user_skill_achievements enable row level security;
alter table graduation_requirements enable row level security;
alter table teaching_resources enable row level security;
alter table collaborator_profiles enable row level security;
alter table marketplace_listings enable row level security;
alter table marketplace_orders enable row level security;
alter table federation_orgs enable row level security;
alter table user_federation_links enable row level security;
alter table federation_rank_snapshots enable row level security;
alter table federation_rank_feed_entries enable row level security;
alter table user_training_titles enable row level security;
alter table championships enable row level security;
alter table bjj_events enable row level security;
alter table athlete_crowdfunding_campaigns enable row level security;
alter table athlete_crowdfunding_card_offers enable row level security;
alter table athlete_crowdfunding_contributions enable row level security;
alter table athlete_crowdfunding_disbursements enable row level security;
alter table safety_incident_reports enable row level security;
alter table women_support_groups enable row level security;
alter table women_support_group_members enable row level security;
alter table user_championship_results enable row level security;
alter table championship_matches enable row level security;
alter table open_mat_matches enable row level security;
alter table user_open_mat_streaks enable row level security;
alter table collectible_cards enable row level security;
alter table card_transfer_events enable row level security;
alter table academy_business_plans enable row level security;
alter table academy_student_enrollments enable row level security;
alter table school_finance_entries enable row level security;
alter table school_payroll_entries enable row level security;
alter table school_billing_documents enable row level security;
alter table school_inventory_items enable row level security;
alter table school_inventory_movements enable row level security;
alter table points_ledger enable row level security;
alter table weekly_rankings enable row level security;

-- academies
drop policy if exists "academies_select_all" on academies;
create policy "academies_select_all"
on academies for select
to authenticated
using (true);

drop policy if exists "academies_insert_authenticated" on academies;
create policy "academies_insert_authenticated"
on academies for insert
to authenticated
with check (created_by = auth.uid());

drop policy if exists "academies_update_creator" on academies;
create policy "academies_update_creator"
on academies for update
to authenticated
using (created_by = auth.uid())
with check (created_by = auth.uid());

-- profiles
drop policy if exists "profiles_select_all" on profiles;
create policy "profiles_select_all"
on profiles for select
to authenticated
using (true);

drop policy if exists "profiles_insert_own" on profiles;
create policy "profiles_insert_own"
on profiles for insert
to authenticated
with check (id = auth.uid());

drop policy if exists "profiles_update_own" on profiles;
create policy "profiles_update_own"
on profiles for update
to authenticated
using (id = auth.uid())
with check (id = auth.uid());

-- missions
drop policy if exists "missions_select_all" on missions;
create policy "missions_select_all"
on missions for select
to authenticated
using (is_active = true);

-- user_missions
drop policy if exists "user_missions_select_own" on user_missions;
create policy "user_missions_select_own"
on user_missions for select
to authenticated
using (user_id = auth.uid());

drop policy if exists "user_missions_insert_own" on user_missions;
create policy "user_missions_insert_own"
on user_missions for insert
to authenticated
with check (user_id = auth.uid());

drop policy if exists "user_missions_update_own" on user_missions;
create policy "user_missions_update_own"
on user_missions for update
to authenticated
using (user_id = auth.uid())
with check (user_id = auth.uid());

-- checkins
drop policy if exists "checkins_select_own" on checkins;
create policy "checkins_select_own"
on checkins for select
to authenticated
using (user_id = auth.uid());

drop policy if exists "checkins_insert_own" on checkins;
create policy "checkins_insert_own"
on checkins for insert
to authenticated
with check (user_id = auth.uid());

-- open mat sessions
drop policy if exists "open_mat_sessions_select_all" on open_mat_sessions;
create policy "open_mat_sessions_select_all"
on open_mat_sessions for select
to authenticated
using (true);

drop policy if exists "open_mat_sessions_insert_own" on open_mat_sessions;
create policy "open_mat_sessions_insert_own"
on open_mat_sessions for insert
to authenticated
with check (host_user_id = auth.uid());

drop policy if exists "open_mat_sessions_update_host" on open_mat_sessions;
create policy "open_mat_sessions_update_host"
on open_mat_sessions for update
to authenticated
using (host_user_id = auth.uid())
with check (host_user_id = auth.uid());

-- open mat attendees
drop policy if exists "open_mat_attendees_select_all" on open_mat_attendees;
create policy "open_mat_attendees_select_all"
on open_mat_attendees for select
to authenticated
using (true);

drop policy if exists "open_mat_attendees_insert_own" on open_mat_attendees;
create policy "open_mat_attendees_insert_own"
on open_mat_attendees for insert
to authenticated
with check (user_id = auth.uid());

drop policy if exists "open_mat_attendees_update_own" on open_mat_attendees;
create policy "open_mat_attendees_update_own"
on open_mat_attendees for update
to authenticated
using (user_id = auth.uid())
with check (user_id = auth.uid());

-- championships
drop policy if exists "championships_select_all" on championships;
create policy "championships_select_all"
on championships for select
to authenticated
using (is_active = true);

-- bjj events
drop policy if exists "bjj_events_select_active_or_owner" on bjj_events;
create policy "bjj_events_select_active_or_owner"
on bjj_events for select
to authenticated
using (is_active = true or created_by = auth.uid());

drop policy if exists "bjj_events_insert_teacher" on bjj_events;
create policy "bjj_events_insert_teacher"
on bjj_events for insert
to authenticated
with check (
  created_by = auth.uid()
  and exists (
    select 1
    from profiles p
    where p.id = auth.uid()
      and p.role = 'teacher'
  )
);

drop policy if exists "bjj_events_update_owner_teacher" on bjj_events;
create policy "bjj_events_update_owner_teacher"
on bjj_events for update
to authenticated
using (
  created_by = auth.uid()
  and exists (
    select 1
    from profiles p
    where p.id = auth.uid()
      and p.role = 'teacher'
  )
)
with check (
  created_by = auth.uid()
  and exists (
    select 1
    from profiles p
    where p.id = auth.uid()
      and p.role = 'teacher'
  )
);

-- crowdfunding campaigns
drop policy if exists "crowdfunding_campaigns_select_active_or_owner" on athlete_crowdfunding_campaigns;
create policy "crowdfunding_campaigns_select_active_or_owner"
on athlete_crowdfunding_campaigns for select
to authenticated
using (is_active = true or athlete_user_id = auth.uid() or created_by = auth.uid());

drop policy if exists "crowdfunding_campaigns_insert_owner" on athlete_crowdfunding_campaigns;
create policy "crowdfunding_campaigns_insert_owner"
on athlete_crowdfunding_campaigns for insert
to authenticated
with check (athlete_user_id = auth.uid() and created_by = auth.uid());

drop policy if exists "crowdfunding_campaigns_update_owner" on athlete_crowdfunding_campaigns;
create policy "crowdfunding_campaigns_update_owner"
on athlete_crowdfunding_campaigns for update
to authenticated
using (athlete_user_id = auth.uid())
with check (athlete_user_id = auth.uid());

-- crowdfunding contributions
drop policy if exists "crowdfunding_card_offers_select_related" on athlete_crowdfunding_card_offers;
create policy "crowdfunding_card_offers_select_related"
on athlete_crowdfunding_card_offers for select
to authenticated
using (
  exists (
    select 1
    from athlete_crowdfunding_campaigns c
    where c.id = athlete_crowdfunding_card_offers.campaign_id
      and (c.is_active = true or c.athlete_user_id = auth.uid())
  )
  or seller_user_id = auth.uid()
  or buyer_user_id = auth.uid()
);

drop policy if exists "crowdfunding_card_offers_insert_seller" on athlete_crowdfunding_card_offers;
create policy "crowdfunding_card_offers_insert_seller"
on athlete_crowdfunding_card_offers for insert
to authenticated
with check (seller_user_id = auth.uid());

drop policy if exists "crowdfunding_card_offers_update_seller" on athlete_crowdfunding_card_offers;
create policy "crowdfunding_card_offers_update_seller"
on athlete_crowdfunding_card_offers for update
to authenticated
using (seller_user_id = auth.uid())
with check (seller_user_id = auth.uid());

-- crowdfunding contributions
drop policy if exists "crowdfunding_contributions_select_related" on athlete_crowdfunding_contributions;
create policy "crowdfunding_contributions_select_related"
on athlete_crowdfunding_contributions for select
to authenticated
using (
  supporter_user_id = auth.uid()
  or exists (
    select 1
    from athlete_crowdfunding_campaigns c
    where c.id = athlete_crowdfunding_contributions.campaign_id
      and c.athlete_user_id = auth.uid()
  )
);

drop policy if exists "crowdfunding_contributions_insert_supporter" on athlete_crowdfunding_contributions;
create policy "crowdfunding_contributions_insert_supporter"
on athlete_crowdfunding_contributions for insert
to authenticated
with check (created_by = auth.uid() and supporter_user_id = auth.uid());

-- crowdfunding disbursements
drop policy if exists "crowdfunding_disbursements_select_related" on athlete_crowdfunding_disbursements;
create policy "crowdfunding_disbursements_select_related"
on athlete_crowdfunding_disbursements for select
to authenticated
using (
  requested_by = auth.uid()
  or exists (
    select 1
    from athlete_crowdfunding_campaigns c
    where c.id = athlete_crowdfunding_disbursements.campaign_id
      and c.athlete_user_id = auth.uid()
  )
);

drop policy if exists "crowdfunding_disbursements_insert_requester" on athlete_crowdfunding_disbursements;
create policy "crowdfunding_disbursements_insert_requester"
on athlete_crowdfunding_disbursements for insert
to authenticated
with check (requested_by = auth.uid());

-- safety incident reports
drop policy if exists "safety_reports_select_related" on safety_incident_reports;
create policy "safety_reports_select_related"
on safety_incident_reports for select
to authenticated
using (reporter_user_id = auth.uid() or accused_user_id = auth.uid());

drop policy if exists "safety_reports_insert_reporter" on safety_incident_reports;
create policy "safety_reports_insert_reporter"
on safety_incident_reports for insert
to authenticated
with check (reporter_user_id = auth.uid());

drop policy if exists "safety_reports_update_reporter_limited" on safety_incident_reports;
create policy "safety_reports_update_reporter_limited"
on safety_incident_reports for update
to authenticated
using (reporter_user_id = auth.uid() and status = 'submitted'::safety_report_status)
with check (
  reporter_user_id = auth.uid()
  and status = 'submitted'::safety_report_status
);

-- women support groups
drop policy if exists "women_support_groups_select_public_or_member" on women_support_groups;
create policy "women_support_groups_select_public_or_member"
on women_support_groups for select
to authenticated
using (
  is_active = true
  and (
    visibility = 'public'::women_group_visibility
    or created_by = auth.uid()
    or exists (
      select 1
      from women_support_group_members m
      where m.group_id = women_support_groups.id
        and m.user_id = auth.uid()
        and m.is_active = true
    )
  )
);

drop policy if exists "women_support_groups_insert_owner" on women_support_groups;
create policy "women_support_groups_insert_owner"
on women_support_groups for insert
to authenticated
with check (created_by = auth.uid());

drop policy if exists "women_support_groups_update_owner_or_moderator" on women_support_groups;
create policy "women_support_groups_update_owner_or_moderator"
on women_support_groups for update
to authenticated
using (
  created_by = auth.uid()
  or exists (
    select 1
    from women_support_group_members m
    where m.group_id = women_support_groups.id
      and m.user_id = auth.uid()
      and m.is_active = true
      and m.member_role in ('owner'::women_group_member_role, 'moderator'::women_group_member_role)
  )
)
with check (
  created_by = auth.uid()
  or exists (
    select 1
    from women_support_group_members m
    where m.group_id = women_support_groups.id
      and m.user_id = auth.uid()
      and m.is_active = true
      and m.member_role in ('owner'::women_group_member_role, 'moderator'::women_group_member_role)
  )
);

-- women support group members
drop policy if exists "women_group_members_select_member_related" on women_support_group_members;
create policy "women_group_members_select_member_related"
on women_support_group_members for select
to authenticated
using (
  user_id = auth.uid()
  or exists (
    select 1
    from women_support_groups g
    where g.id = women_support_group_members.group_id
      and g.created_by = auth.uid()
  )
  or exists (
    select 1
    from women_support_group_members mm
    where mm.group_id = women_support_group_members.group_id
      and mm.user_id = auth.uid()
      and mm.is_active = true
  )
);

drop policy if exists "women_group_members_insert_self_or_owner" on women_support_group_members;
create policy "women_group_members_insert_self_or_owner"
on women_support_group_members for insert
to authenticated
with check (
  user_id = auth.uid()
  or exists (
    select 1
    from women_support_groups g
    where g.id = women_support_group_members.group_id
      and g.created_by = auth.uid()
  )
);

drop policy if exists "women_group_members_update_self_or_owner" on women_support_group_members;
create policy "women_group_members_update_self_or_owner"
on women_support_group_members for update
to authenticated
using (
  user_id = auth.uid()
  or exists (
    select 1
    from women_support_groups g
    where g.id = women_support_group_members.group_id
      and g.created_by = auth.uid()
  )
)
with check (
  user_id = auth.uid()
  or exists (
    select 1
    from women_support_groups g
    where g.id = women_support_group_members.group_id
      and g.created_by = auth.uid()
  )
);

-- user championship results
drop policy if exists "user_championship_results_select_all" on user_championship_results;
create policy "user_championship_results_select_all"
on user_championship_results for select
to authenticated
using (true);

drop policy if exists "user_championship_results_insert_own" on user_championship_results;
create policy "user_championship_results_insert_own"
on user_championship_results for insert
to authenticated
with check (user_id = auth.uid());

-- championship matches
drop policy if exists "championship_matches_select_related" on championship_matches;
create policy "championship_matches_select_related"
on championship_matches for select
to authenticated
using (
  winner_user_id = auth.uid()
  or loser_user_id = auth.uid()
  or reported_by = auth.uid()
  or verified_by = auth.uid()
  or exists (
    select 1
    from profiles p
    where p.id = auth.uid()
      and p.role = 'teacher'
  )
);

drop policy if exists "championship_matches_insert_winner" on championship_matches;
create policy "championship_matches_insert_winner"
on championship_matches for insert
to authenticated
with check (
  winner_user_id = auth.uid()
  and reported_by = auth.uid()
  and status = 'reported'::championship_match_status
);

-- open mat matches
drop policy if exists "open_mat_matches_select_related" on open_mat_matches;
create policy "open_mat_matches_select_related"
on open_mat_matches for select
to authenticated
using (
  winner_user_id = auth.uid()
  or loser_user_id = auth.uid()
  or created_by = auth.uid()
  or exists (
    select 1
    from open_mat_sessions s
    where s.id = open_mat_matches.session_id
      and s.host_user_id = auth.uid()
  )
);

drop policy if exists "open_mat_matches_insert_winner" on open_mat_matches;
create policy "open_mat_matches_insert_winner"
on open_mat_matches for insert
to authenticated
with check (winner_user_id = auth.uid() and created_by = auth.uid());

-- open mat streaks
drop policy if exists "user_open_mat_streaks_select_all" on user_open_mat_streaks;
create policy "user_open_mat_streaks_select_all"
on user_open_mat_streaks for select
to authenticated
using (true);

-- collectible cards
drop policy if exists "collectible_cards_select_all" on collectible_cards;
create policy "collectible_cards_select_all"
on collectible_cards for select
to authenticated
using (true);

-- card transfer events
drop policy if exists "card_transfer_events_select_related" on card_transfer_events;
create policy "card_transfer_events_select_related"
on card_transfer_events for select
to authenticated
using (from_user_id = auth.uid() or to_user_id = auth.uid());

-- kids class logs
drop policy if exists "kids_class_logs_select_own_or_validator" on kids_class_logs;
create policy "kids_class_logs_select_own_or_validator"
on kids_class_logs for select
to authenticated
using (user_id = auth.uid() or validated_by = auth.uid());

drop policy if exists "kids_class_logs_insert_own" on kids_class_logs;
create policy "kids_class_logs_insert_own"
on kids_class_logs for insert
to authenticated
with check (user_id = auth.uid());

drop policy if exists "kids_class_logs_update_own_unvalidated" on kids_class_logs;
create policy "kids_class_logs_update_own_unvalidated"
on kids_class_logs for update
to authenticated
using (user_id = auth.uid() and is_validated = false)
with check (user_id = auth.uid());

-- training class logs
drop policy if exists "training_class_logs_select_own_or_validator" on training_class_logs;
create policy "training_class_logs_select_own_or_validator"
on training_class_logs for select
to authenticated
using (user_id = auth.uid() or validated_by = auth.uid());

drop policy if exists "training_class_logs_insert_own" on training_class_logs;
create policy "training_class_logs_insert_own"
on training_class_logs for insert
to authenticated
with check (user_id = auth.uid());

drop policy if exists "training_class_logs_update_own_unvalidated" on training_class_logs;
create policy "training_class_logs_update_own_unvalidated"
on training_class_logs for update
to authenticated
using (user_id = auth.uid() and validated_by_coach = false)
with check (user_id = auth.uid());

-- class sessions
drop policy if exists "class_sessions_select_scheduled_or_teacher" on class_sessions;
create policy "class_sessions_select_scheduled_or_teacher"
on class_sessions for select
to authenticated
using (status = 'scheduled'::class_session_status or teacher_user_id = auth.uid());

drop policy if exists "class_sessions_insert_teacher" on class_sessions;
create policy "class_sessions_insert_teacher"
on class_sessions for insert
to authenticated
with check (
  teacher_user_id = auth.uid()
  and exists (
    select 1
    from profiles p
    where p.id = auth.uid()
      and p.role = 'teacher'
  )
);

drop policy if exists "class_sessions_update_teacher" on class_sessions;
create policy "class_sessions_update_teacher"
on class_sessions for update
to authenticated
using (teacher_user_id = auth.uid())
with check (teacher_user_id = auth.uid());

drop policy if exists "class_sessions_delete_teacher" on class_sessions;
create policy "class_sessions_delete_teacher"
on class_sessions for delete
to authenticated
using (teacher_user_id = auth.uid());

-- class attendances
drop policy if exists "class_attendances_select_student_or_teacher" on class_attendances;
create policy "class_attendances_select_student_or_teacher"
on class_attendances for select
to authenticated
using (
  student_user_id = auth.uid()
  or exists (
    select 1
    from class_sessions s
    where s.id = class_attendances.session_id
      and s.teacher_user_id = auth.uid()
  )
);

drop policy if exists "class_attendances_insert_student_requested" on class_attendances;
create policy "class_attendances_insert_student_requested"
on class_attendances for insert
to authenticated
with check (
  student_user_id = auth.uid()
  and status = 'requested'::class_attendance_status
  and teacher_confirmed_by is null
  and teacher_confirmed_at is null
);

drop policy if exists "class_attendances_update_student_requested_only" on class_attendances;
create policy "class_attendances_update_student_requested_only"
on class_attendances for update
to authenticated
using (student_user_id = auth.uid() and status = 'requested'::class_attendance_status)
with check (
  student_user_id = auth.uid()
  and status = 'requested'::class_attendance_status
  and teacher_confirmed_by is null
  and teacher_confirmed_at is null
);

drop policy if exists "class_attendances_update_teacher_confirm" on class_attendances;
create policy "class_attendances_update_teacher_confirm"
on class_attendances for update
to authenticated
using (
  exists (
    select 1
    from class_sessions s
    where s.id = class_attendances.session_id
      and s.teacher_user_id = auth.uid()
  )
)
with check (
  exists (
    select 1
    from class_sessions s
    where s.id = class_attendances.session_id
      and s.teacher_user_id = auth.uid()
  )
  and teacher_confirmed_by = auth.uid()
  and status in ('confirmed'::class_attendance_status, 'rejected'::class_attendance_status)
);

-- skill catalog
drop policy if exists "skill_catalog_select_active" on skill_catalog;
create policy "skill_catalog_select_active"
on skill_catalog for select
to authenticated
using (is_active = true);

-- user skill achievements
drop policy if exists "user_skill_achievements_select_related" on user_skill_achievements;
create policy "user_skill_achievements_select_related"
on user_skill_achievements for select
to authenticated
using (
  user_id = auth.uid()
  or verified_by = auth.uid()
  or exists (
    select 1
    from profiles p
    where p.id = auth.uid()
      and p.role = 'teacher'
  )
);

drop policy if exists "user_skill_achievements_insert_own_reported" on user_skill_achievements;
create policy "user_skill_achievements_insert_own_reported"
on user_skill_achievements for insert
to authenticated
with check (
  user_id = auth.uid()
  and status = 'reported'::skill_status
  and verified_by is null
  and verified_at is null
);

drop policy if exists "user_skill_achievements_update_own_reported" on user_skill_achievements;
create policy "user_skill_achievements_update_own_reported"
on user_skill_achievements for update
to authenticated
using (user_id = auth.uid() and status = 'reported'::skill_status)
with check (
  user_id = auth.uid()
  and status = 'reported'::skill_status
  and verified_by is null
  and verified_at is null
);

drop policy if exists "user_skill_achievements_update_teacher_verify" on user_skill_achievements;
create policy "user_skill_achievements_update_teacher_verify"
on user_skill_achievements for update
to authenticated
using (
  exists (
    select 1
    from profiles p
    where p.id = auth.uid()
      and p.role = 'teacher'
  )
)
with check (
  exists (
    select 1
    from profiles p
    where p.id = auth.uid()
      and p.role = 'teacher'
  )
  and verified_by = auth.uid()
  and status in ('verified'::skill_status, 'rejected'::skill_status)
);

-- graduation requirements
drop policy if exists "graduation_requirements_select_active" on graduation_requirements;
create policy "graduation_requirements_select_active"
on graduation_requirements for select
to authenticated
using (is_active = true);

-- teaching resources
drop policy if exists "teaching_resources_select_own" on teaching_resources;
create policy "teaching_resources_select_own"
on teaching_resources for select
to authenticated
using (
  teacher_id = auth.uid()
  and exists (
    select 1
    from profiles p
    where p.id = auth.uid()
      and p.role = 'teacher'
  )
);

drop policy if exists "teaching_resources_insert_teacher" on teaching_resources;
create policy "teaching_resources_insert_teacher"
on teaching_resources for insert
to authenticated
with check (
  teacher_id = auth.uid()
  and exists (
    select 1
    from profiles p
    where p.id = auth.uid()
      and p.role = 'teacher'
  )
);

drop policy if exists "teaching_resources_update_teacher" on teaching_resources;
create policy "teaching_resources_update_teacher"
on teaching_resources for update
to authenticated
using (
  teacher_id = auth.uid()
  and exists (
    select 1
    from profiles p
    where p.id = auth.uid()
      and p.role = 'teacher'
  )
)
with check (
  teacher_id = auth.uid()
  and exists (
    select 1
    from profiles p
    where p.id = auth.uid()
      and p.role = 'teacher'
  )
);

drop policy if exists "teaching_resources_delete_teacher" on teaching_resources;
create policy "teaching_resources_delete_teacher"
on teaching_resources for delete
to authenticated
using (
  teacher_id = auth.uid()
  and exists (
    select 1
    from profiles p
    where p.id = auth.uid()
      and p.role = 'teacher'
  )
);

-- collaborator profiles
drop policy if exists "collaborator_profiles_select_active_or_owner" on collaborator_profiles;
create policy "collaborator_profiles_select_active_or_owner"
on collaborator_profiles for select
to authenticated
using (is_active = true or created_by = auth.uid());

drop policy if exists "collaborator_profiles_insert_teacher" on collaborator_profiles;
create policy "collaborator_profiles_insert_teacher"
on collaborator_profiles for insert
to authenticated
with check (
  created_by = auth.uid()
  and exists (
    select 1
    from profiles p
    where p.id = auth.uid()
      and p.role = 'teacher'
  )
);

drop policy if exists "collaborator_profiles_update_owner_teacher" on collaborator_profiles;
create policy "collaborator_profiles_update_owner_teacher"
on collaborator_profiles for update
to authenticated
using (
  created_by = auth.uid()
  and exists (
    select 1
    from profiles p
    where p.id = auth.uid()
      and p.role = 'teacher'
  )
)
with check (
  created_by = auth.uid()
  and exists (
    select 1
    from profiles p
    where p.id = auth.uid()
      and p.role = 'teacher'
  )
);

drop policy if exists "collaborator_profiles_delete_owner_teacher" on collaborator_profiles;
create policy "collaborator_profiles_delete_owner_teacher"
on collaborator_profiles for delete
to authenticated
using (
  created_by = auth.uid()
  and exists (
    select 1
    from profiles p
    where p.id = auth.uid()
      and p.role = 'teacher'
  )
);

-- marketplace listings
drop policy if exists "marketplace_listings_select_active_or_owner" on marketplace_listings;
create policy "marketplace_listings_select_active_or_owner"
on marketplace_listings for select
to authenticated
using (is_active = true or created_by = auth.uid());

drop policy if exists "marketplace_listings_insert_owner" on marketplace_listings;
create policy "marketplace_listings_insert_owner"
on marketplace_listings for insert
to authenticated
with check (created_by = auth.uid());

drop policy if exists "marketplace_listings_update_owner" on marketplace_listings;
create policy "marketplace_listings_update_owner"
on marketplace_listings for update
to authenticated
using (created_by = auth.uid())
with check (created_by = auth.uid());

drop policy if exists "marketplace_listings_delete_owner" on marketplace_listings;
create policy "marketplace_listings_delete_owner"
on marketplace_listings for delete
to authenticated
using (created_by = auth.uid());

-- marketplace orders
drop policy if exists "marketplace_orders_select_related" on marketplace_orders;
create policy "marketplace_orders_select_related"
on marketplace_orders for select
to authenticated
using (
  buyer_user_id = auth.uid()
  or created_by = auth.uid()
  or exists (
    select 1
    from marketplace_listings l
    where l.id = marketplace_orders.listing_id
      and l.created_by = auth.uid()
  )
);

drop policy if exists "marketplace_orders_insert_owner" on marketplace_orders;
drop policy if exists "marketplace_orders_insert_none" on marketplace_orders;
create policy "marketplace_orders_insert_none"
on marketplace_orders for insert
to authenticated
with check (false);

-- academy business plans
drop policy if exists "academy_business_plans_select_owner" on academy_business_plans;
create policy "academy_business_plans_select_owner"
on academy_business_plans for select
to authenticated
using (is_academy_owner(academy_id, auth.uid()));

drop policy if exists "academy_business_plans_insert_owner" on academy_business_plans;
create policy "academy_business_plans_insert_owner"
on academy_business_plans for insert
to authenticated
with check (
  is_academy_owner(academy_id, auth.uid())
  and created_by = auth.uid()
);

drop policy if exists "academy_business_plans_update_owner" on academy_business_plans;
create policy "academy_business_plans_update_owner"
on academy_business_plans for update
to authenticated
using (is_academy_owner(academy_id, auth.uid()))
with check (is_academy_owner(academy_id, auth.uid()));

-- academy student enrollments
drop policy if exists "academy_student_enrollments_select_related" on academy_student_enrollments;
create policy "academy_student_enrollments_select_related"
on academy_student_enrollments for select
to authenticated
using (
  is_academy_owner(academy_id, auth.uid())
  or student_user_id = auth.uid()
);

drop policy if exists "academy_student_enrollments_insert_owner" on academy_student_enrollments;
create policy "academy_student_enrollments_insert_owner"
on academy_student_enrollments for insert
to authenticated
with check (
  is_academy_owner(academy_id, auth.uid())
  and created_by = auth.uid()
);

drop policy if exists "academy_student_enrollments_update_owner" on academy_student_enrollments;
create policy "academy_student_enrollments_update_owner"
on academy_student_enrollments for update
to authenticated
using (is_academy_owner(academy_id, auth.uid()))
with check (is_academy_owner(academy_id, auth.uid()));

-- school finance entries
drop policy if exists "school_finance_entries_select_owner" on school_finance_entries;
create policy "school_finance_entries_select_owner"
on school_finance_entries for select
to authenticated
using (is_academy_owner(academy_id, auth.uid()));

drop policy if exists "school_finance_entries_insert_owner" on school_finance_entries;
create policy "school_finance_entries_insert_owner"
on school_finance_entries for insert
to authenticated
with check (
  is_academy_owner(academy_id, auth.uid())
  and created_by = auth.uid()
);

-- school payroll entries
drop policy if exists "school_payroll_entries_select_owner" on school_payroll_entries;
create policy "school_payroll_entries_select_owner"
on school_payroll_entries for select
to authenticated
using (is_academy_owner(academy_id, auth.uid()));

drop policy if exists "school_payroll_entries_insert_owner" on school_payroll_entries;
create policy "school_payroll_entries_insert_owner"
on school_payroll_entries for insert
to authenticated
with check (
  is_academy_owner(academy_id, auth.uid())
  and created_by = auth.uid()
);

-- school billing documents
drop policy if exists "school_billing_documents_select_owner_or_student" on school_billing_documents;
create policy "school_billing_documents_select_owner_or_student"
on school_billing_documents for select
to authenticated
using (
  is_academy_owner(academy_id, auth.uid())
  or student_user_id = auth.uid()
);

drop policy if exists "school_billing_documents_insert_owner" on school_billing_documents;
create policy "school_billing_documents_insert_owner"
on school_billing_documents for insert
to authenticated
with check (
  is_academy_owner(academy_id, auth.uid())
  and created_by = auth.uid()
);

drop policy if exists "school_billing_documents_update_owner" on school_billing_documents;
create policy "school_billing_documents_update_owner"
on school_billing_documents for update
to authenticated
using (is_academy_owner(academy_id, auth.uid()))
with check (is_academy_owner(academy_id, auth.uid()));

-- school inventory items
drop policy if exists "school_inventory_items_select_owner" on school_inventory_items;
create policy "school_inventory_items_select_owner"
on school_inventory_items for select
to authenticated
using (is_academy_owner(academy_id, auth.uid()));

drop policy if exists "school_inventory_items_insert_owner" on school_inventory_items;
create policy "school_inventory_items_insert_owner"
on school_inventory_items for insert
to authenticated
with check (
  is_academy_owner(academy_id, auth.uid())
  and created_by = auth.uid()
);

drop policy if exists "school_inventory_items_update_owner" on school_inventory_items;
create policy "school_inventory_items_update_owner"
on school_inventory_items for update
to authenticated
using (is_academy_owner(academy_id, auth.uid()))
with check (is_academy_owner(academy_id, auth.uid()));

-- school inventory movements
drop policy if exists "school_inventory_movements_select_owner" on school_inventory_movements;
create policy "school_inventory_movements_select_owner"
on school_inventory_movements for select
to authenticated
using (is_academy_owner(academy_id, auth.uid()));

drop policy if exists "school_inventory_movements_insert_owner" on school_inventory_movements;
create policy "school_inventory_movements_insert_owner"
on school_inventory_movements for insert
to authenticated
with check (
  is_academy_owner(academy_id, auth.uid())
  and created_by = auth.uid()
);

-- federation orgs
drop policy if exists "federation_orgs_select_active" on federation_orgs;
create policy "federation_orgs_select_active"
on federation_orgs for select
to authenticated
using (is_active = true);

-- user federation links
drop policy if exists "user_federation_links_select_own" on user_federation_links;
create policy "user_federation_links_select_own"
on user_federation_links for select
to authenticated
using (user_id = auth.uid());

drop policy if exists "user_federation_links_insert_own" on user_federation_links;
create policy "user_federation_links_insert_own"
on user_federation_links for insert
to authenticated
with check (user_id = auth.uid());

drop policy if exists "user_federation_links_update_own" on user_federation_links;
create policy "user_federation_links_update_own"
on user_federation_links for update
to authenticated
using (user_id = auth.uid())
with check (user_id = auth.uid());

-- federation snapshots
drop policy if exists "federation_rank_snapshots_select_own" on federation_rank_snapshots;
create policy "federation_rank_snapshots_select_own"
on federation_rank_snapshots for select
to authenticated
using (
  exists (
    select 1
    from user_federation_links l
    where l.id = federation_rank_snapshots.link_id
      and l.user_id = auth.uid()
  )
);

drop policy if exists "federation_rank_snapshots_insert_own" on federation_rank_snapshots;
create policy "federation_rank_snapshots_insert_own"
on federation_rank_snapshots for insert
to authenticated
with check (
  exists (
    select 1
    from user_federation_links l
    where l.id = federation_rank_snapshots.link_id
      and l.user_id = auth.uid()
  )
);

-- training titles
drop policy if exists "user_training_titles_select_own_or_verifier" on user_training_titles;
create policy "user_training_titles_select_own_or_verifier"
on user_training_titles for select
to authenticated
using (user_id = auth.uid() or verified_by = auth.uid());

drop policy if exists "user_training_titles_insert_own" on user_training_titles;
create policy "user_training_titles_insert_own"
on user_training_titles for insert
to authenticated
with check (
  user_id = auth.uid()
  and status = 'reported'
  and verified_by is null
  and verified_at is null
);

drop policy if exists "user_training_titles_update_own_reported" on user_training_titles;
create policy "user_training_titles_update_own_reported"
on user_training_titles for update
to authenticated
using (user_id = auth.uid() and status = 'reported')
with check (user_id = auth.uid() and status = 'reported');

-- points ledger
drop policy if exists "points_ledger_select_own" on points_ledger;
create policy "points_ledger_select_own"
on points_ledger for select
to authenticated
using (user_id = auth.uid());

-- weekly rankings
drop policy if exists "weekly_rankings_select_all" on weekly_rankings;
create policy "weekly_rankings_select_all"
on weekly_rankings for select
to authenticated
using (true);

-- ---------- Seed missions ----------
insert into missions (code, title, description, frequency, target_count, xp_reward, coin_reward)
values
  ('daily_checkin', 'Daily Check-in', 'Haz 1 check-in valido en una academia.', 'daily', 1, 40, 10),
  ('daily_openmat_join', 'Open Mat Diario', 'Unete a 1 sesion de Open Mat.', 'daily', 1, 40, 10),
  ('weekly_consistency', 'Constancia Semanal', 'Completa 3 check-ins validos en la semana.', 'weekly', 3, 120, 30)
on conflict (code) do nothing;

insert into skill_catalog (code, name, description, level, target_belt, is_active)
values
  ('shrimp_escape', 'Shrimp Escape', 'Ejecuta escape de cadera con control.', 'fundamentals', 'white', true),
  ('closed_guard_control', 'Closed Guard Control', 'Mantiene guardia cerrada con control postural.', 'fundamentals', 'white', true),
  ('single_leg_finish', 'Single Leg Finish', 'Finaliza derribo single leg con base estable.', 'intermediate', 'blue', true),
  ('knee_slice_pass', 'Knee Slice Pass', 'Pase de guardia knee slice con presion.', 'intermediate', 'blue', true),
  ('back_control_system', 'Back Control System', 'Control y transiciones desde espalda.', 'advanced', 'purple', true),
  ('leg_lock_defense', 'Leg Lock Defense', 'Defensa segura ante ataques de pierna.', 'advanced', 'brown', true),
  ('competition_strategy', 'Competition Strategy', 'Gestion de ritmo, puntos y ventaja.', 'expert', 'black', true)
on conflict (code) do nothing;

insert into graduation_requirements (target_belt, required_confirmed_attendances, required_verified_skills, is_active)
values
  ('blue', 40, 6, true),
  ('purple', 80, 12, true),
  ('brown', 140, 18, true),
  ('black', 220, 24, true)
on conflict (target_belt) do update
set
  required_confirmed_attendances = excluded.required_confirmed_attendances,
  required_verified_skills = excluded.required_verified_skills,
  is_active = excluded.is_active;

insert into championships (name, organization, tier, importance_score, event_date, city, country, is_active)
values
  ('San Diego Open', 'US BJJ Tour', 'regional', 60, current_date + 21, 'San Diego', 'US', true),
  ('Pan American Championship', 'IBJJF', 'continental', 88, current_date + 60, 'Kissimmee', 'US', true),
  ('World Championship', 'IBJJF', 'world', 99, current_date + 120, 'Long Beach', 'US', true)
on conflict do nothing;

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

create or replace function bootstrap_my_portal_workspace(
  p_make_teacher boolean default true,
  p_city text default 'San Diego',
  p_country text default 'US'
)
returns table (
  profile_id uuid,
  academy_id uuid,
  class_session_id uuid,
  campaign_id uuid,
  women_group_id uuid
)
language plpgsql
security definer
set search_path = public, auth
as $$
declare
  v_user_id uuid;
  v_display_name text;
  v_profile profiles;
  v_academy academies;
  v_session class_sessions;
  v_campaign athlete_crowdfunding_campaigns;
  v_group women_support_groups;
  v_slug text;
begin
  v_user_id := auth.uid();
  if v_user_id is null then
    raise exception 'not_authenticated';
  end if;

  select coalesce(nullif(split_part(u.email, '@', 1), ''), 'BJJ User')
    into v_display_name
  from auth.users u
  where u.id = v_user_id;

  insert into profiles (id, display_name, city, country, belt, role)
  values (
    v_user_id,
    coalesce(v_display_name, 'BJJ User'),
    coalesce(nullif(trim(coalesce(p_city, '')), ''), 'San Diego'),
    upper(left(coalesce(p_country, 'US'), 2)),
    'white'::belt_rank,
    case when coalesce(p_make_teacher, true) then 'teacher'::profile_role else 'student'::profile_role end
  )
  on conflict (id) do update
  set
    display_name = coalesce(profiles.display_name, excluded.display_name),
    city = coalesce(excluded.city, profiles.city),
    country = coalesce(excluded.country, profiles.country),
    role = case
      when coalesce(p_make_teacher, true) then 'teacher'::profile_role
      else profiles.role
    end
  returning * into v_profile;

  v_slug := 'my-academy-' || substr(v_user_id::text, 1, 8);

  insert into academies (
    name,
    slug,
    address,
    city,
    country,
    location,
    verified,
    created_by,
    is_active
  )
  values (
    'My Academy ' || upper(substr(v_user_id::text, 1, 4)),
    v_slug,
    'Portal HQ',
    coalesce(nullif(trim(coalesce(p_city, '')), ''), 'San Diego'),
    upper(left(coalesce(p_country, 'US'), 2)),
    st_setsrid(st_makepoint(-117.1611, 32.7157), 4326)::geography,
    true,
    v_user_id,
    true
  )
  on conflict (slug) do update
  set
    name = excluded.name,
    city = excluded.city,
    country = excluded.country,
    created_by = excluded.created_by,
    is_active = true
  returning * into v_academy;

  update profiles
  set home_academy_id = v_academy.id
  where id = v_user_id;

  select s.*
    into v_session
  from class_sessions s
  where s.teacher_user_id = v_user_id
    and s.academy_id = v_academy.id
    and s.status = 'scheduled'::class_session_status
    and s.starts_at >= now()
  order by s.starts_at asc
  limit 1;

  if v_session.id is null and coalesce(p_make_teacher, true) then
    insert into class_sessions (
      academy_id,
      teacher_user_id,
      title,
      class_type,
      starts_at,
      ends_at,
      capacity,
      status,
      notes
    )
    values (
      v_academy.id,
      v_user_id,
      'Clase Portal Demo',
      'gi',
      now() + interval '1 day',
      now() + interval '1 day 1 hour',
      30,
      'scheduled'::class_session_status,
      'Sesion creada por bootstrap'
    )
    returning * into v_session;
  end if;

  select c.*
    into v_campaign
  from athlete_crowdfunding_campaigns c
  where c.athlete_user_id = v_user_id
    and c.status in ('active', 'funded')
    and c.ends_at >= now()
  order by c.created_at desc
  limit 1;

  if v_campaign.id is null then
    insert into athlete_crowdfunding_campaigns (
      athlete_user_id,
      title,
      story,
      expense_breakdown,
      goal_amount_cents,
      funded_amount_cents,
      currency,
      status,
      starts_at,
      ends_at,
      city,
      country,
      is_featured,
      is_active,
      created_by
    )
    values (
      v_user_id,
      'Road to Championship',
      'Campana inicial creada por bootstrap.',
      '{"travel":120000,"lodging":90000,"registration":40000}'::jsonb,
      250000,
      0,
      'USD',
      'active'::crowdfunding_campaign_status,
      now(),
      now() + interval '45 days',
      coalesce(nullif(trim(coalesce(p_city, '')), ''), 'San Diego'),
      upper(left(coalesce(p_country, 'US'), 2)),
      false,
      true,
      v_user_id
    )
    returning * into v_campaign;
  end if;

  select g.*
    into v_group
  from women_support_groups g
  where g.created_by = v_user_id
    and g.is_active = true
  order by g.created_at desc
  limit 1;

  if v_group.id is null then
    insert into women_support_groups (
      name,
      description,
      academy_id,
      city,
      country,
      visibility,
      is_active,
      created_by
    )
    values (
      'Women Support ' || upper(substr(v_user_id::text, 1, 4)),
      'Grupo inicial creado por bootstrap.',
      v_academy.id,
      coalesce(nullif(trim(coalesce(p_city, '')), ''), 'San Diego'),
      upper(left(coalesce(p_country, 'US'), 2)),
      'private'::women_group_visibility,
      true,
      v_user_id
    )
    returning * into v_group;
  end if;

  insert into women_support_group_members (group_id, user_id, member_role, is_active)
  values (v_group.id, v_user_id, 'owner'::women_group_member_role, true)
  on conflict (group_id, user_id) do update
  set
    member_role = 'owner'::women_group_member_role,
    is_active = true,
    joined_at = now();

  return query
  select v_profile.id, v_academy.id, v_session.id, v_campaign.id, v_group.id;
end;
$$;

revoke all on function bootstrap_my_portal_workspace(boolean, text, text) from public;
grant execute on function bootstrap_my_portal_workspace(boolean, text, text) to authenticated;
