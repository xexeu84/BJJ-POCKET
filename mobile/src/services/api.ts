import { PostgrestError } from '@supabase/supabase-js';

import { supabase } from '../lib/supabase';
import {
  ActiveCrowdfundingCampaign,
  Academy,
  AcademyBusinessPlan,
  AcademyMemberStatus,
  AcademyPlanStatus,
  AcademyPlanTier,
  AcademyStudentEnrollment,
  BjjEvent,
  BjjEventType,
  CampaignCardOfferView,
  Championship,
  ChampionshipMatch,
  ClassAttendance,
  ClassAttendanceSummary,
  ClassSession,
  CollaboratorProfile,
  CollaboratorSpecialty,
  CollectibleCard,
  CrowdfundingCampaign,
  CrowdfundingCardOffer,
  CrowdfundingContribution,
  CrowdfundingContributionKind,
  CrowdfundingDisbursement,
  DevelopmentSummary,
  FederationMembershipStatus,
  FederationOrg,
  FederationRankSnapshot,
  GraduationProgress,
  KidsClassLog,
  MarketplaceListing,
  MarketplaceOrder,
  MarketplaceSalesSummary,
  Mission,
  MyCrowdfundingSummary,
  MyProfile,
  OpenMatAttendee,
  OpenMatAttendanceStatus,
  OpenMatMatch,
  OpenMatSession,
  PastBjjEvent,
  PastChampionshipEvent,
  ProfileBasic,
  SafetyIncidentReport,
  SafetyIncidentType,
  SchoolBillingDocument,
  SchoolBusinessDashboardSummary,
  SchoolDocumentStatus,
  SchoolDocumentType,
  SchoolFinanceEntry,
  SchoolFinanceEntryCategory,
  SchoolFinanceEntryType,
  SchoolInventoryItem,
  SchoolInventoryMovement,
  InventoryMovementType,
  SchoolPayrollEntry,
  TeachingResource,
  SkillCatalogItem,
  UpcomingBjjEvent,
  UpcomingChampionshipEvent,
  UserFederationLink,
  UserChampionshipResult,
  UserOpenMatStreak,
  UserRole,
  UserSkillAchievement,
  UserTrainingTitle,
  UserMissionProgress,
  WeeklyRankingEntry,
  WomenSupportGroup,
  WomenSupportGroupMember,
  WomenSupportGroupView,
  WomenGroupVisibility,
  TrainingClassLog,
  TrainingClassType,
} from '../types/domain';

function assertClient() {
  if (!supabase) {
    throw new Error('Supabase client is not configured. Add EXPO_PUBLIC_SUPABASE_URL and ANON_KEY.');
  }
  return supabase;
}

function throwIfError(error: PostgrestError | null) {
  if (error) {
    throw error;
  }
}

export async function getAcademiesByCity(city?: string): Promise<Academy[]> {
  const client = assertClient();
  try {
    const { data, error } = await client.rpc('list_academies', {
      p_city: city ?? null,
    });
    throwIfError(error);
    return (data ?? []) as Academy[];
  } catch {
    let query = client
      .from('academies')
      .select('id, name, city, country, verified, is_active, quality_seal, quality_seal_issued_at, quality_seal_note')
      .eq('is_active', true)
      .order('verified', { ascending: false })
      .order('name', { ascending: true });

    if (city) {
      query = query.ilike('city', city);
    }

    const { data, error } = await query;
    throwIfError(error);
    return (data ?? []) as Academy[];
  }
}

export async function getAcademiesNearby(
  lat: number,
  lng: number,
  radiusM = 10000,
  limit = 100,
): Promise<Academy[]> {
  const client = assertClient();
  const { data, error } = await client.rpc('list_academies_nearby', {
    p_lat: lat,
    p_lng: lng,
    p_limit: limit,
    p_radius_m: radiusM,
  });
  throwIfError(error);
  return (data ?? []) as Academy[];
}

export async function getActiveMissions(): Promise<Mission[]> {
  const client = assertClient();
  const { data, error } = await client
    .from('missions')
    .select('id, code, title, description, frequency, target_count, xp_reward, coin_reward')
    .eq('is_active', true)
    .order('frequency', { ascending: true })
    .order('title', { ascending: true });

  throwIfError(error);
  return (data ?? []) as Mission[];
}

export async function getMyMissionProgress(): Promise<UserMissionProgress[]> {
  const client = assertClient();
  const { data, error } = await client
    .from('user_missions')
    .select(
      'id, period_start, period_end, progress_count, is_completed, mission:missions(id, code, title, description, frequency, target_count, xp_reward, coin_reward)',
    )
    .order('period_start', { ascending: false });

  throwIfError(error);

  return (data ?? [])
    .map((item) => {
      const mission = Array.isArray(item.mission) ? item.mission[0] : item.mission;
      if (!mission) {
        return null;
      }
      return {
        id: item.id,
        is_completed: item.is_completed,
        mission: mission as Mission,
        period_end: item.period_end,
        period_start: item.period_start,
        progress_count: item.progress_count,
      } satisfies UserMissionProgress;
    })
    .filter((item): item is UserMissionProgress => Boolean(item));
}

export async function getWeeklyRanking(
  scope: 'global' | 'city',
  city = '',
): Promise<WeeklyRankingEntry[]> {
  const client = assertClient();
  const weekStartUtc = weekStartDateUtc();
  let query = client
    .from('weekly_rankings')
    .select('week_start, scope, city, user_id, xp_points, position')
    .eq('week_start', weekStartUtc)
    .eq('scope', scope)
    .order('position', { ascending: true })
    .limit(50);

  if (scope === 'city') {
    query = query.eq('city', city);
  }

  const { data, error } = await query;
  throwIfError(error);
  return (data ?? []) as WeeklyRankingEntry[];
}

export async function getProfilesByIds(ids: string[]): Promise<ProfileBasic[]> {
  if (ids.length === 0) {
    return [];
  }

  const client = assertClient();
  const { data, error } = await client
    .from('profiles')
    .select('id, display_name')
    .in('id', ids);

  throwIfError(error);
  return (data ?? []) as ProfileBasic[];
}

export async function rpcCreateCheckin(academyId: string, lat: number, lng: number) {
  const client = assertClient();
  const { data, error } = await client.rpc('create_checkin', {
    p_academy_id: academyId,
    p_user_lat: lat,
    p_user_lng: lng,
  });
  throwIfError(error);
  return data;
}

export async function getUpcomingOpenMatSessions(limit = 20): Promise<OpenMatSession[]> {
  const client = assertClient();
  const { data, error } = await client
    .from('open_mat_sessions')
    .select('id, host_user_id, title, gi_mode, start_at, end_at, capacity, status, academy:academies(name, city)')
    .eq('status', 'scheduled')
    .gte('start_at', new Date().toISOString())
    .order('start_at', { ascending: true })
    .limit(limit);

  throwIfError(error);

  return (data ?? []).map((row) => {
    const academy = Array.isArray(row.academy) ? row.academy[0] : row.academy;
    return {
      academy_city: academy?.city ?? 'Unknown',
      academy_name: academy?.name ?? 'Academy',
      capacity: row.capacity,
      end_at: row.end_at,
      gi_mode: row.gi_mode,
      host_user_id: row.host_user_id,
      id: row.id,
      start_at: row.start_at,
      status: row.status,
      title: row.title,
    } satisfies OpenMatSession;
  });
}

export async function getCurrentUserId(): Promise<string | null> {
  const client = assertClient();
  const {
    data: { user },
    error,
  } = await client.auth.getUser();

  if (error) {
    throw error;
  }
  return user?.id ?? null;
}

export async function getMyOpenMatStatuses(): Promise<Record<string, OpenMatAttendanceStatus>> {
  const client = assertClient();
  const {
    data: { user },
    error: userError,
  } = await client.auth.getUser();

  if (userError) {
    throw userError;
  }
  if (!user) {
    return {};
  }

  const { data, error } = await client
    .from('open_mat_attendees')
    .select('session_id, status')
    .eq('user_id', user.id);
  throwIfError(error);

  return (data ?? []).reduce<Record<string, OpenMatAttendanceStatus>>((acc, item) => {
    acc[item.session_id] = item.status as OpenMatAttendanceStatus;
    return acc;
  }, {});
}

export async function rpcJoinOpenMat(sessionId: string) {
  const client = assertClient();
  const { data, error } = await client.rpc('join_open_mat_session', {
    p_session_id: sessionId,
  });
  throwIfError(error);
  return data;
}

export async function rpcLeaveOpenMat(sessionId: string) {
  const client = assertClient();
  const { data, error } = await client.rpc('leave_open_mat_session', {
    p_session_id: sessionId,
  });
  throwIfError(error);
  return data;
}

export async function rpcHostMarkOpenMatAttendance(
  sessionId: string,
  attendeeUserId: string,
  attended: boolean,
) {
  const client = assertClient();
  const { data, error } = await client.rpc('host_mark_open_mat_attendance', {
    p_attended: attended,
    p_attendee_user_id: attendeeUserId,
    p_session_id: sessionId,
  });
  throwIfError(error);
  return data;
}

export async function submitOpenMatMatchResult(input: {
  sessionId: string;
  loserUserId: string;
  winnerNfcToken: string;
  loserNfcToken: string;
  note?: string;
}): Promise<OpenMatMatch> {
  const client = assertClient();
  const { data, error } = await client.rpc('submit_open_mat_match_result', {
    p_loser_nfc_token: input.loserNfcToken,
    p_loser_user_id: input.loserUserId,
    p_note: input.note ?? null,
    p_session_id: input.sessionId,
    p_winner_nfc_token: input.winnerNfcToken,
  });
  throwIfError(error);
  return (Array.isArray(data) ? data[0] : data) as OpenMatMatch;
}

export async function confirmOpenMatMatchResult(
  matchId: string,
  loserNfcToken: string,
  accept = true,
): Promise<OpenMatMatch> {
  const client = assertClient();
  const { data, error } = await client.rpc('confirm_open_mat_match_result', {
    p_accept: accept,
    p_loser_nfc_token: loserNfcToken,
    p_match_id: matchId,
  });
  throwIfError(error);
  return (Array.isArray(data) ? data[0] : data) as OpenMatMatch;
}

export async function getMyPendingOpenMatLosses(): Promise<OpenMatMatch[]> {
  const client = assertClient();
  const {
    data: { user },
    error: userError,
  } = await client.auth.getUser();
  if (userError) {
    throw userError;
  }
  if (!user) {
    return [];
  }

  const { data, error } = await client
    .from('open_mat_matches')
    .select('id, session_id, winner_user_id, loser_user_id, status, created_at, note')
    .eq('loser_user_id', user.id)
    .eq('status', 'pending_loser_confirmation')
    .order('created_at', { ascending: false });

  throwIfError(error);
  return (data ?? []) as OpenMatMatch[];
}

export async function getOpenMatAttendees(sessionId: string): Promise<OpenMatAttendee[]> {
  const client = assertClient();
  const { data, error } = await client
    .from('open_mat_attendees')
    .select('session_id, user_id, status, profile:profiles(display_name)')
    .eq('session_id', sessionId)
    .order('joined_at', { ascending: true });

  throwIfError(error);
  return (data ?? []).map((row) => {
    const profile = Array.isArray(row.profile) ? row.profile[0] : row.profile;
    return {
      display_name: profile?.display_name ?? `Athlete ${row.user_id.slice(0, 8)}`,
      session_id: row.session_id,
      status: row.status as OpenMatAttendanceStatus,
      user_id: row.user_id,
    } satisfies OpenMatAttendee;
  });
}

export async function createOpenMatSession(input: {
  academyId: string;
  title: string;
  giMode: 'gi' | 'nogi' | 'both';
  startAt: string;
  endAt: string;
  capacity: number;
  notes?: string;
}) {
  const client = assertClient();
  const {
    data: { user },
    error: userError,
  } = await client.auth.getUser();
  if (userError) {
    throw userError;
  }
  if (!user) {
    throw new Error('Debes iniciar sesion para crear Open Mat.');
  }

  const { data, error } = await client
    .from('open_mat_sessions')
    .insert({
      academy_id: input.academyId,
      capacity: input.capacity,
      end_at: input.endAt,
      gi_mode: input.giMode,
      host_user_id: user.id,
      notes: input.notes ?? null,
      start_at: input.startAt,
      title: input.title,
    })
    .select('id')
    .single();

  throwIfError(error);
  return data;
}

export async function rpcUpsertMyProfile(input: {
  displayName: string;
  belt?: 'white' | 'blue' | 'purple' | 'brown' | 'black';
  weightKg?: number;
  city?: string;
  country?: string;
  homeAcademyId?: string | null;
}) {
  const client = assertClient();
  const { data, error } = await client.rpc('upsert_my_profile', {
    p_display_name: input.displayName,
    p_belt: input.belt ?? 'white',
    p_weight_kg: input.weightKg ?? null,
    p_city: input.city ?? null,
    p_country: input.country ?? 'US',
    p_home_academy_id: input.homeAcademyId ?? null,
  });
  throwIfError(error);
  return data;
}

export async function getMyProfile(): Promise<MyProfile | null> {
  const client = assertClient();
  const {
    data: { user },
    error: userError,
  } = await client.auth.getUser();

  if (userError) {
    throw userError;
  }
  if (!user) {
    return null;
  }

  try {
    const { data, error } = await client
      .from('profiles')
      .select('id, display_name, role, belt, city, country, level, xp_total, coins, streak_days, home_academy_id')
      .eq('id', user.id)
      .maybeSingle();

    throwIfError(error);
    return (data as MyProfile | null) ?? null;
  } catch {
    const { data, error } = await client
      .from('profiles')
      .select('id, display_name, belt, city, country, level, xp_total, coins, streak_days, home_academy_id')
      .eq('id', user.id)
      .maybeSingle();

    throwIfError(error);
    if (!data) {
      return null;
    }
    return {
      ...data,
      role: 'student',
    } as MyProfile;
  }
}

export async function setMyProfileRole(role: UserRole) {
  const client = assertClient();
  const { data, error } = await client.rpc('set_my_profile_role', {
    p_role: role,
  });
  throwIfError(error);
  return data;
}

export async function getMyTeachingResources(includeArchived = false): Promise<TeachingResource[]> {
  const client = assertClient();
  const { data, error } = await client.rpc('list_my_teaching_resources', {
    p_include_archived: includeArchived,
    p_target_group: null,
  });
  throwIfError(error);
  return (data ?? []) as TeachingResource[];
}

export async function upsertTeachingResource(input: {
  resourceId?: string;
  title: string;
  resourceType?: TeachingResource['resource_type'];
  targetGroup?: TeachingResource['target_group'];
  beltFocus?: TeachingResource['belt_focus'];
  durationMinutes?: number;
  objective?: string;
  content: string;
  tags?: string[];
  academyId?: string | null;
  isArchived?: boolean;
}): Promise<TeachingResource> {
  const client = assertClient();
  const { data, error } = await client.rpc('upsert_teaching_resource', {
    p_academy_id: input.academyId ?? null,
    p_belt_focus: input.beltFocus ?? null,
    p_content: input.content,
    p_duration_minutes: input.durationMinutes ?? null,
    p_is_archived: input.isArchived ?? false,
    p_objective: input.objective ?? null,
    p_resource_id: input.resourceId ?? null,
    p_resource_type: input.resourceType ?? 'lesson_plan',
    p_tags: input.tags ?? [],
    p_target_group: input.targetGroup ?? 'all',
    p_title: input.title,
  });
  throwIfError(error);
  return (Array.isArray(data) ? data[0] : data) as TeachingResource;
}

export async function listCollaborators(
  city?: string,
  specialty?: CollaboratorSpecialty,
  limit = 100,
): Promise<CollaboratorProfile[]> {
  const client = assertClient();
  const { data, error } = await client.rpc('list_collaborators', {
    p_city: city ?? null,
    p_limit: limit,
    p_specialty: specialty ?? null,
  });
  throwIfError(error);
  return (data ?? []) as CollaboratorProfile[];
}

export async function upsertCollaboratorProfile(input: {
  collaboratorId?: string;
  displayName: string;
  specialty: CollaboratorSpecialty;
  academyId?: string | null;
  city?: string;
  country?: string;
  bio?: string;
  contactUrl?: string;
  verified?: boolean;
  isActive?: boolean;
}): Promise<CollaboratorProfile> {
  const client = assertClient();
  const { data, error } = await client.rpc('upsert_collaborator_profile', {
    p_academy_id: input.academyId ?? null,
    p_bio: input.bio ?? null,
    p_city: input.city ?? null,
    p_collaborator_id: input.collaboratorId ?? null,
    p_contact_url: input.contactUrl ?? null,
    p_country: input.country ?? 'US',
    p_display_name: input.displayName,
    p_is_active: input.isActive ?? true,
    p_specialty: input.specialty,
    p_verified: input.verified ?? false,
  });
  throwIfError(error);
  return (Array.isArray(data) ? data[0] : data) as CollaboratorProfile;
}

export async function upsertMarketplaceListing(input: {
  listingId?: string;
  sellerType?: MarketplaceListing['seller_type'];
  sellerProfileId?: string | null;
  academyId?: string | null;
  collaboratorId?: string | null;
  listingType?: MarketplaceListing['listing_type'];
  title?: string;
  description?: string;
  priceCents?: number;
  currency?: string;
  commissionBps?: number;
  isActive?: boolean;
}): Promise<MarketplaceListing> {
  const client = assertClient();
  const { data, error } = await client.rpc('upsert_marketplace_listing', {
    p_academy_id: input.academyId ?? null,
    p_collaborator_id: input.collaboratorId ?? null,
    p_commission_bps: input.commissionBps ?? null,
    p_currency: input.currency ?? null,
    p_description: input.description ?? null,
    p_is_active: input.isActive ?? null,
    p_listing_id: input.listingId ?? null,
    p_listing_type: input.listingType ?? null,
    p_price_cents: input.priceCents ?? null,
    p_seller_profile_id: input.sellerProfileId ?? null,
    p_seller_type: input.sellerType ?? null,
    p_title: input.title ?? null,
  });
  throwIfError(error);
  return (Array.isArray(data) ? data[0] : data) as MarketplaceListing;
}

export async function recordMarketplaceSale(input: {
  listingId: string;
  quantity?: number;
  buyerUserId?: string | null;
  grossAmountCents?: number;
  externalReference?: string;
  note?: string;
}): Promise<MarketplaceOrder> {
  const client = assertClient();
  const { data, error } = await client.rpc('record_marketplace_sale', {
    p_buyer_user_id: input.buyerUserId ?? null,
    p_external_reference: input.externalReference ?? null,
    p_gross_amount_cents: input.grossAmountCents ?? null,
    p_listing_id: input.listingId,
    p_note: input.note ?? null,
    p_quantity: input.quantity ?? 1,
  });
  throwIfError(error);
  return (Array.isArray(data) ? data[0] : data) as MarketplaceOrder;
}

export async function getMyMarketplaceSalesSummary(days = 30): Promise<MarketplaceSalesSummary | null> {
  const client = assertClient();
  const { data, error } = await client.rpc('my_marketplace_sales_summary', {
    p_days: days,
  });
  throwIfError(error);
  const firstRow = Array.isArray(data) ? data[0] : data;
  return (firstRow as MarketplaceSalesSummary | null) ?? null;
}

export async function getFederationOrgs(limit = 100): Promise<FederationOrg[]> {
  const client = assertClient();
  const { data, error } = await client
    .from('federation_orgs')
    .select('id, code, name, country, website, is_active, created_at')
    .eq('is_active', true)
    .order('code', { ascending: true })
    .limit(limit);
  throwIfError(error);
  return (data ?? []) as FederationOrg[];
}

export async function getMyFederationLinks(limit = 50): Promise<UserFederationLink[]> {
  const client = assertClient();
  const { data, error } = await client
    .from('user_federation_links')
    .select(
      'id, user_id, federation_id, external_member_id, athlete_name, membership_status, current_rank_position, last_synced_at, linked_at, meta',
    )
    .order('linked_at', { ascending: false })
    .limit(limit);
  throwIfError(error);
  return (data ?? []) as UserFederationLink[];
}

export async function linkFederationProfile(input: {
  federationCode: string;
  externalMemberId: string;
  athleteName?: string;
  membershipStatus?: FederationMembershipStatus;
  meta?: Record<string, unknown>;
}): Promise<UserFederationLink> {
  const client = assertClient();
  const { data, error } = await client.rpc('link_federation_profile', {
    p_athlete_name: input.athleteName ?? null,
    p_external_member_id: input.externalMemberId,
    p_federation_code: input.federationCode,
    p_membership_status: input.membershipStatus ?? 'linked',
    p_meta: input.meta ?? {},
  });
  throwIfError(error);
  return (Array.isArray(data) ? data[0] : data) as UserFederationLink;
}

export async function submitFederationRankSnapshot(input: {
  linkId: string;
  snapshotDay?: string;
  belt?: 'white' | 'blue' | 'purple' | 'brown' | 'black';
  division?: string;
  rankPosition?: number;
  rankingPoints?: number;
  sourceUrl?: string;
  membershipStatus?: FederationMembershipStatus;
}): Promise<FederationRankSnapshot> {
  const client = assertClient();
  const { data, error } = await client.rpc('submit_federation_rank_snapshot', {
    p_belt: input.belt ?? null,
    p_division: input.division ?? null,
    p_link_id: input.linkId,
    p_membership_status: input.membershipStatus ?? null,
    p_rank_position: input.rankPosition ?? null,
    p_ranking_points: input.rankingPoints ?? null,
    p_snapshot_day: input.snapshotDay ?? null,
    p_source_url: input.sourceUrl ?? null,
  });
  throwIfError(error);
  return (Array.isArray(data) ? data[0] : data) as FederationRankSnapshot;
}

export async function getMyFederationRankSnapshots(
  linkId: string,
  limit = 90,
): Promise<FederationRankSnapshot[]> {
  const client = assertClient();
  const { data, error } = await client
    .from('federation_rank_snapshots')
    .select('id, link_id, snapshot_day, belt, division, rank_position, ranking_points, source_url, meta, created_at')
    .eq('link_id', linkId)
    .order('snapshot_day', { ascending: false })
    .limit(limit);
  throwIfError(error);
  return (data ?? []) as FederationRankSnapshot[];
}

export async function submitTrainingTitle(input: {
  titleName: string;
  issuingOrg: string;
  level?: string;
  issuedAt?: string;
  proofUrl?: string;
  note?: string;
}): Promise<UserTrainingTitle> {
  const client = assertClient();
  const { data, error } = await client.rpc('submit_training_title', {
    p_issued_at: input.issuedAt ?? null,
    p_issuing_org: input.issuingOrg,
    p_level: input.level ?? null,
    p_note: input.note ?? null,
    p_proof_url: input.proofUrl ?? null,
    p_title_name: input.titleName,
  });
  throwIfError(error);
  return (Array.isArray(data) ? data[0] : data) as UserTrainingTitle;
}

export async function verifyTrainingTitle(
  titleId: string,
  validate = true,
  note?: string,
): Promise<UserTrainingTitle> {
  const client = assertClient();
  const { data, error } = await client.rpc('verify_training_title', {
    p_note: note ?? null,
    p_title_id: titleId,
    p_validate: validate,
  });
  throwIfError(error);
  return (Array.isArray(data) ? data[0] : data) as UserTrainingTitle;
}

export async function getMyTrainingTitles(limit = 50): Promise<UserTrainingTitle[]> {
  const client = assertClient();
  const { data, error } = await client
    .from('user_training_titles')
    .select(
      'id, user_id, title_name, issuing_org, level, issued_at, status, proof_url, note, verified_by, verified_at, created_at',
    )
    .order('created_at', { ascending: false })
    .limit(limit);
  throwIfError(error);
  return (data ?? []) as UserTrainingTitle[];
}

export async function getMyCollectibleCards(limit = 120): Promise<CollectibleCard[]> {
  const client = assertClient();
  const {
    data: { user },
    error: userError,
  } = await client.auth.getUser();
  if (userError) {
    throw userError;
  }
  if (!user) {
    return [];
  }

  const { data, error } = await client
    .from('collectible_cards')
    .select('id, user_id, source_type, source_id, title, description, rarity, art_seed, meta, created_at')
    .eq('user_id', user.id)
    .order('created_at', { ascending: false })
    .limit(limit);

  throwIfError(error);
  return (data ?? []) as CollectibleCard[];
}

export async function getMyOpenMatStreak(): Promise<UserOpenMatStreak | null> {
  const client = assertClient();
  const {
    data: { user },
    error: userError,
  } = await client.auth.getUser();
  if (userError) {
    throw userError;
  }
  if (!user) {
    return null;
  }

  const { data, error } = await client
    .from('user_open_mat_streaks')
    .select('user_id, current_win_streak, best_win_streak, last_win_match_id, updated_at')
    .eq('user_id', user.id)
    .maybeSingle();

  throwIfError(error);
  return (data as UserOpenMatStreak | null) ?? null;
}

export async function getChampionships(limit = 50): Promise<Championship[]> {
  const client = assertClient();
  const { data, error } = await client
    .from('championships')
    .select('id, name, organization, tier, importance_score, event_date, city, country')
    .eq('is_active', true)
    .order('event_date', { ascending: true })
    .limit(limit);

  throwIfError(error);
  return (data ?? []) as Championship[];
}

export async function submitChampionshipResult(input: {
  championshipId: string;
  position?: number;
  division?: string;
  note?: string;
}): Promise<UserChampionshipResult> {
  const client = assertClient();
  const { data, error } = await client.rpc('submit_championship_result', {
    p_championship_id: input.championshipId,
    p_division: input.division ?? null,
    p_note: input.note ?? null,
    p_position: input.position ?? 1,
  });
  throwIfError(error);
  return (Array.isArray(data) ? data[0] : data) as UserChampionshipResult;
}

export async function verifyChampionshipResult(
  resultId: string,
  validate = true,
  note?: string,
): Promise<UserChampionshipResult> {
  const client = assertClient();
  const { data, error } = await client.rpc('verify_championship_result', {
    p_note: note ?? null,
    p_result_id: resultId,
    p_validate: validate,
  });
  throwIfError(error);
  return (Array.isArray(data) ? data[0] : data) as UserChampionshipResult;
}

export async function getMyKidsClassLogs(limit = 14): Promise<KidsClassLog[]> {
  const client = assertClient();
  const { data, error } = await client
    .from('kids_class_logs')
    .select(
      'id, user_id, class_day, focus_minutes, warmup_completed, teamwork_completed, respect_completed, note, is_validated, validated_by, validated_at, created_at',
    )
    .order('class_day', { ascending: false })
    .limit(limit);

  throwIfError(error);
  return (data ?? []) as KidsClassLog[];
}

export async function submitKidsClassLog(input: {
  focusMinutes: number;
  warmupCompleted: boolean;
  teamworkCompleted: boolean;
  respectCompleted: boolean;
  note?: string;
  classDay?: string;
}) {
  const client = assertClient();
  const { data, error } = await client.rpc('submit_kids_class_log', {
    p_class_day: input.classDay ?? null,
    p_focus_minutes: input.focusMinutes,
    p_note: input.note ?? null,
    p_respect_completed: input.respectCompleted,
    p_teamwork_completed: input.teamworkCompleted,
    p_warmup_completed: input.warmupCompleted,
  });
  throwIfError(error);
  return data;
}

export async function coachValidateKidsClassLog(logId: string, validate = true, note?: string) {
  const client = assertClient();
  const { data, error } = await client.rpc('coach_validate_kids_class_log', {
    p_log_id: logId,
    p_note: note ?? null,
    p_validate: validate,
  });
  throwIfError(error);
  return data;
}

export async function getMyTrainingClassLogs(limit = 40): Promise<TrainingClassLog[]> {
  const client = assertClient();
  const { data, error } = await client
    .from('training_class_logs')
    .select(
      'id, user_id, academy_id, class_day, class_type, duration_minutes, focus_score, effort_score, learning_note, coach_feedback, coach_score, validated_by_coach, validated_by, validated_at, created_at',
    )
    .order('class_day', { ascending: false })
    .order('created_at', { ascending: false })
    .limit(limit);

  throwIfError(error);
  return (data ?? []) as TrainingClassLog[];
}

export async function submitTrainingClassLog(input: {
  academyId: string;
  classType: TrainingClassType;
  durationMinutes: number;
  focusScore: number;
  effortScore: number;
  learningNote?: string;
  classDay?: string;
}): Promise<TrainingClassLog> {
  const client = assertClient();
  const { data, error } = await client.rpc('submit_training_class_log', {
    p_academy_id: input.academyId,
    p_class_day: input.classDay ?? null,
    p_class_type: input.classType,
    p_duration_minutes: input.durationMinutes,
    p_effort_score: input.effortScore,
    p_focus_score: input.focusScore,
    p_learning_note: input.learningNote ?? null,
  });
  throwIfError(error);
  return (Array.isArray(data) ? data[0] : data) as TrainingClassLog;
}

export async function coachValidateTrainingClassLog(input: {
  logId: string;
  coachScore: number;
  coachFeedback?: string;
  validate?: boolean;
}): Promise<TrainingClassLog> {
  const client = assertClient();
  const { data, error } = await client.rpc('coach_validate_training_class_log', {
    p_coach_feedback: input.coachFeedback ?? null,
    p_coach_score: input.coachScore,
    p_log_id: input.logId,
    p_validate: input.validate ?? true,
  });
  throwIfError(error);
  return (Array.isArray(data) ? data[0] : data) as TrainingClassLog;
}

export async function getMyDevelopmentSummary(): Promise<DevelopmentSummary | null> {
  const client = assertClient();
  const { data, error } = await client.rpc('my_development_summary');
  throwIfError(error);
  const firstRow = Array.isArray(data) ? data[0] : data;
  return (firstRow as DevelopmentSummary | null) ?? null;
}

export async function getUpcomingClassSessions(limit = 30): Promise<ClassSession[]> {
  const client = assertClient();
  const { data, error } = await client
    .from('class_sessions')
    .select('id, academy_id, teacher_user_id, title, class_type, starts_at, ends_at, capacity, status, notes, created_at, updated_at')
    .eq('status', 'scheduled')
    .gte('starts_at', new Date().toISOString())
    .order('starts_at', { ascending: true })
    .limit(limit);

  throwIfError(error);
  return (data ?? []) as ClassSession[];
}

export async function createClassSession(input: {
  academyId: string;
  title: string;
  classType?: TrainingClassType;
  startsAt: string;
  endsAt: string;
  capacity?: number;
  notes?: string;
}): Promise<ClassSession> {
  const client = assertClient();
  const { data, error } = await client.rpc('create_class_session', {
    p_academy_id: input.academyId,
    p_capacity: input.capacity ?? 40,
    p_class_type: input.classType ?? 'gi',
    p_ends_at: input.endsAt,
    p_notes: input.notes ?? null,
    p_starts_at: input.startsAt,
    p_title: input.title,
  });
  throwIfError(error);
  return (Array.isArray(data) ? data[0] : data) as ClassSession;
}

export async function requestClassAttendance(
  sessionId: string,
  studentNote?: string,
): Promise<ClassAttendance> {
  const client = assertClient();
  const { data, error } = await client.rpc('request_class_attendance', {
    p_session_id: sessionId,
    p_student_note: studentNote ?? null,
  });
  throwIfError(error);
  return (Array.isArray(data) ? data[0] : data) as ClassAttendance;
}

export async function teacherConfirmClassAttendance(
  attendanceId: string,
  confirm = true,
  teacherNote?: string,
): Promise<ClassAttendance> {
  const client = assertClient();
  const { data, error } = await client.rpc('teacher_confirm_class_attendance', {
    p_attendance_id: attendanceId,
    p_confirm: confirm,
    p_teacher_note: teacherNote ?? null,
  });
  throwIfError(error);
  return (Array.isArray(data) ? data[0] : data) as ClassAttendance;
}

export async function getMyClassAttendances(limit = 60): Promise<ClassAttendance[]> {
  const client = assertClient();
  const { data, error } = await client
    .from('class_attendances')
    .select(
      'id, session_id, student_user_id, status, student_note, teacher_note, requested_at, teacher_confirmed_by, teacher_confirmed_at, created_at, updated_at',
    )
    .order('requested_at', { ascending: false })
    .limit(limit);

  throwIfError(error);
  return (data ?? []) as ClassAttendance[];
}

export async function getMyClassAttendanceSummary(days = 30): Promise<ClassAttendanceSummary | null> {
  const client = assertClient();
  const { data, error } = await client.rpc('my_class_attendance_summary', {
    p_days: days,
  });
  throwIfError(error);
  const firstRow = Array.isArray(data) ? data[0] : data;
  return (firstRow as ClassAttendanceSummary | null) ?? null;
}

export async function getSkillCatalog(limit = 200): Promise<SkillCatalogItem[]> {
  const client = assertClient();
  const { data, error } = await client
    .from('skill_catalog')
    .select('id, code, name, description, level, target_belt, is_active, created_at')
    .eq('is_active', true)
    .order('level', { ascending: true })
    .order('name', { ascending: true })
    .limit(limit);
  throwIfError(error);
  return (data ?? []) as SkillCatalogItem[];
}

export async function getMySkillAchievements(limit = 120): Promise<UserSkillAchievement[]> {
  const client = assertClient();
  const { data, error } = await client
    .from('user_skill_achievements')
    .select('id, user_id, skill_id, status, note, reported_at, verified_by, verified_at')
    .order('reported_at', { ascending: false })
    .limit(limit);
  throwIfError(error);
  return (data ?? []) as UserSkillAchievement[];
}

export async function submitSkillAchievement(skillId: string, note?: string): Promise<UserSkillAchievement> {
  const client = assertClient();
  const { data, error } = await client.rpc('submit_skill_achievement', {
    p_note: note ?? null,
    p_skill_id: skillId,
  });
  throwIfError(error);
  return (Array.isArray(data) ? data[0] : data) as UserSkillAchievement;
}

export async function teacherVerifySkillAchievement(
  achievementId: string,
  validate = true,
  note?: string,
): Promise<UserSkillAchievement> {
  const client = assertClient();
  const { data, error } = await client.rpc('teacher_verify_skill_achievement', {
    p_achievement_id: achievementId,
    p_note: note ?? null,
    p_validate: validate,
  });
  throwIfError(error);
  return (Array.isArray(data) ? data[0] : data) as UserSkillAchievement;
}

export async function getMyGraduationProgress(): Promise<GraduationProgress | null> {
  const client = assertClient();
  const { data, error } = await client.rpc('my_graduation_progress');
  throwIfError(error);
  const firstRow = Array.isArray(data) ? data[0] : data;
  return (firstRow as GraduationProgress | null) ?? null;
}

export async function claimGraduationReward(): Promise<Record<string, unknown>> {
  const client = assertClient();
  const { data, error } = await client.rpc('claim_graduation_reward');
  throwIfError(error);
  const firstRow = Array.isArray(data) ? data[0] : data;
  return (firstRow as Record<string, unknown>) ?? {};
}

export async function syncMyFederationRankByMember(input: {
  federationCode: string;
  externalMemberId: string;
  snapshotDay?: string;
}): Promise<FederationRankSnapshot> {
  const client = assertClient();
  const { data, error } = await client.rpc('sync_my_federation_rank_by_member', {
    p_external_member_id: input.externalMemberId,
    p_federation_code: input.federationCode,
    p_snapshot_day: input.snapshotDay ?? null,
  });
  throwIfError(error);
  return (Array.isArray(data) ? data[0] : data) as FederationRankSnapshot;
}

export async function listUpcomingChampionshipEvents(input?: {
  fromDay?: string;
  daysAhead?: number;
  federationCode?: string;
  city?: string;
  limit?: number;
}): Promise<UpcomingChampionshipEvent[]> {
  const client = assertClient();
  const { data, error } = await client.rpc('list_upcoming_championship_events', {
    p_city: input?.city ?? null,
    p_days_ahead: input?.daysAhead ?? 180,
    p_federation_code: input?.federationCode ?? null,
    p_from_day: input?.fromDay ?? null,
    p_limit: input?.limit ?? 100,
  });
  throwIfError(error);
  return (data ?? []) as UpcomingChampionshipEvent[];
}

export async function listPastChampionshipEvents(input?: {
  toDay?: string;
  daysBack?: number;
  federationCode?: string;
  city?: string;
  limit?: number;
}): Promise<PastChampionshipEvent[]> {
  const client = assertClient();
  const { data, error } = await client.rpc('list_past_championship_events', {
    p_city: input?.city ?? null,
    p_days_back: input?.daysBack ?? 365,
    p_federation_code: input?.federationCode ?? null,
    p_limit: input?.limit ?? 100,
    p_to_day: input?.toDay ?? null,
  });
  throwIfError(error);
  return (data ?? []) as PastChampionshipEvent[];
}

export async function listUpcomingBjjEvents(input?: {
  fromAt?: string;
  daysAhead?: number;
  eventType?: BjjEventType;
  federationCode?: string;
  city?: string;
  limit?: number;
}): Promise<UpcomingBjjEvent[]> {
  const client = assertClient();
  const { data, error } = await client.rpc('list_upcoming_bjj_events', {
    p_city: input?.city ?? null,
    p_days_ahead: input?.daysAhead ?? 180,
    p_event_type: input?.eventType ?? null,
    p_federation_code: input?.federationCode ?? null,
    p_from_at: input?.fromAt ?? null,
    p_limit: input?.limit ?? 100,
  });
  throwIfError(error);
  return (data ?? []) as UpcomingBjjEvent[];
}

export async function listPastBjjEvents(input?: {
  toAt?: string;
  daysBack?: number;
  eventType?: BjjEventType;
  federationCode?: string;
  city?: string;
  limit?: number;
}): Promise<PastBjjEvent[]> {
  const client = assertClient();
  const { data, error } = await client.rpc('list_past_bjj_events', {
    p_city: input?.city ?? null,
    p_days_back: input?.daysBack ?? 365,
    p_event_type: input?.eventType ?? null,
    p_federation_code: input?.federationCode ?? null,
    p_limit: input?.limit ?? 100,
    p_to_at: input?.toAt ?? null,
  });
  throwIfError(error);
  return (data ?? []) as PastBjjEvent[];
}

export async function submitChampionshipMatch(input: {
  championshipId: string;
  loserUserId: string;
  note?: string;
}): Promise<ChampionshipMatch> {
  const client = assertClient();
  const { data, error } = await client.rpc('submit_championship_match', {
    p_championship_id: input.championshipId,
    p_loser_user_id: input.loserUserId,
    p_note: input.note ?? null,
  });
  throwIfError(error);
  return (Array.isArray(data) ? data[0] : data) as ChampionshipMatch;
}

export async function verifyChampionshipMatch(
  matchId: string,
  validate = true,
  note?: string,
): Promise<ChampionshipMatch> {
  const client = assertClient();
  const { data, error } = await client.rpc('verify_championship_match', {
    p_match_id: matchId,
    p_note: note ?? null,
    p_validate: validate,
  });
  throwIfError(error);
  return (Array.isArray(data) ? data[0] : data) as ChampionshipMatch;
}

export async function createCrowdfundingCampaign(input: {
  title: string;
  story?: string;
  goalAmountCents: number;
  currency?: string;
  startsAt?: string;
  endsAt?: string;
  championshipId?: string;
  bjjEventId?: string;
  city?: string;
  country?: string;
  expenseBreakdown?: Record<string, unknown>;
}): Promise<CrowdfundingCampaign> {
  const client = assertClient();
  const { data, error } = await client.rpc('create_crowdfunding_campaign', {
    p_bjj_event_id: input.bjjEventId ?? null,
    p_championship_id: input.championshipId ?? null,
    p_city: input.city ?? null,
    p_country: input.country ?? 'US',
    p_currency: input.currency ?? 'USD',
    p_ends_at: input.endsAt ?? null,
    p_expense_breakdown: input.expenseBreakdown ?? {},
    p_goal_amount_cents: input.goalAmountCents,
    p_starts_at: input.startsAt ?? null,
    p_story: input.story ?? null,
    p_title: input.title,
  });
  throwIfError(error);
  return (Array.isArray(data) ? data[0] : data) as CrowdfundingCampaign;
}

export async function contributeToCrowdfundingCampaign(input: {
  campaignId: string;
  amountCents: number;
  isAnonymous?: boolean;
  note?: string;
  externalReference?: string;
  contributionKind?: CrowdfundingContributionKind;
}): Promise<CrowdfundingContribution> {
  const client = assertClient();
  const { data, error } = await client.rpc('contribute_to_crowdfunding_campaign', {
    p_amount_cents: input.amountCents,
    p_campaign_id: input.campaignId,
    p_contribution_kind: input.contributionKind ?? 'altruistic_donation',
    p_external_reference: input.externalReference ?? null,
    p_is_anonymous: input.isAnonymous ?? false,
    p_note: input.note ?? null,
  });
  throwIfError(error);
  return (Array.isArray(data) ? data[0] : data) as CrowdfundingContribution;
}

export async function createCrowdfundingCardOffer(input: {
  campaignId: string;
  cardId: string;
  askAmountCents: number;
  note?: string;
}): Promise<CrowdfundingCardOffer> {
  const client = assertClient();
  const { data, error } = await client.rpc('create_crowdfunding_card_offer', {
    p_ask_amount_cents: input.askAmountCents,
    p_campaign_id: input.campaignId,
    p_card_id: input.cardId,
    p_note: input.note ?? null,
  });
  throwIfError(error);
  return (Array.isArray(data) ? data[0] : data) as CrowdfundingCardOffer;
}

export async function buyCrowdfundingRewardCard(input: {
  offerId: string;
  isAnonymous?: boolean;
  note?: string;
  externalReference?: string;
}): Promise<CrowdfundingContribution> {
  const client = assertClient();
  const { data, error } = await client.rpc('buy_crowdfunding_reward_card', {
    p_external_reference: input.externalReference ?? null,
    p_is_anonymous: input.isAnonymous ?? false,
    p_note: input.note ?? null,
    p_offer_id: input.offerId,
  });
  throwIfError(error);
  return (Array.isArray(data) ? data[0] : data) as CrowdfundingContribution;
}

export async function listCampaignCardOffers(
  campaignId: string,
  onlyActive = true,
): Promise<CampaignCardOfferView[]> {
  const client = assertClient();
  const { data, error } = await client.rpc('list_campaign_card_offers', {
    p_campaign_id: campaignId,
    p_only_active: onlyActive,
  });
  throwIfError(error);
  return (data ?? []) as CampaignCardOfferView[];
}

export async function requestCrowdfundingDisbursement(input: {
  campaignId: string;
  amountCents: number;
  category: 'travel' | 'lodging' | 'registration' | 'nutrition' | 'equipment' | 'other';
  description?: string;
  proofUrl?: string;
}): Promise<CrowdfundingDisbursement> {
  const client = assertClient();
  const { data, error } = await client.rpc('request_crowdfunding_disbursement', {
    p_amount_cents: input.amountCents,
    p_campaign_id: input.campaignId,
    p_category: input.category,
    p_description: input.description ?? null,
    p_proof_url: input.proofUrl ?? null,
  });
  throwIfError(error);
  return (Array.isArray(data) ? data[0] : data) as CrowdfundingDisbursement;
}

export async function listActiveCrowdfundingCampaigns(input?: {
  city?: string;
  country?: string;
  limit?: number;
}): Promise<ActiveCrowdfundingCampaign[]> {
  const client = assertClient();
  const { data, error } = await client.rpc('list_active_crowdfunding_campaigns', {
    p_city: input?.city ?? null,
    p_country: input?.country ?? null,
    p_limit: input?.limit ?? 100,
  });
  throwIfError(error);
  return (data ?? []) as ActiveCrowdfundingCampaign[];
}

export async function getMyCrowdfundingSummary(): Promise<MyCrowdfundingSummary | null> {
  const client = assertClient();
  const { data, error } = await client.rpc('my_crowdfunding_summary');
  throwIfError(error);
  const firstRow = Array.isArray(data) ? data[0] : data;
  return (firstRow as MyCrowdfundingSummary | null) ?? null;
}

export async function submitSafetyIncidentReport(input: {
  incidentType: SafetyIncidentType;
  description: string;
  accusedUserId?: string;
  academyId?: string;
  classSessionId?: string;
  openMatSessionId?: string;
  incidentAt?: string;
  locationNote?: string;
  evidenceUrl?: string;
  confidential?: boolean;
}): Promise<SafetyIncidentReport> {
  const client = assertClient();
  const { data, error } = await client.rpc('submit_safety_incident_report', {
    p_academy_id: input.academyId ?? null,
    p_accused_user_id: input.accusedUserId ?? null,
    p_class_session_id: input.classSessionId ?? null,
    p_confidential: input.confidential ?? true,
    p_description: input.description,
    p_evidence_url: input.evidenceUrl ?? null,
    p_incident_at: input.incidentAt ?? null,
    p_incident_type: input.incidentType,
    p_location_note: input.locationNote ?? null,
    p_open_mat_session_id: input.openMatSessionId ?? null,
  });
  throwIfError(error);
  return (Array.isArray(data) ? data[0] : data) as SafetyIncidentReport;
}

export async function getMySafetyIncidentReports(limit = 100): Promise<SafetyIncidentReport[]> {
  const client = assertClient();
  const { data, error } = await client.rpc('my_safety_incident_reports', {
    p_limit: limit,
  });
  throwIfError(error);
  return (data ?? []) as SafetyIncidentReport[];
}

export async function createWomenSupportGroup(input: {
  name: string;
  description?: string;
  academyId?: string;
  city?: string;
  country?: string;
  visibility?: WomenGroupVisibility;
}): Promise<WomenSupportGroup> {
  const client = assertClient();
  const { data, error } = await client.rpc('create_women_support_group', {
    p_academy_id: input.academyId ?? null,
    p_city: input.city ?? null,
    p_country: input.country ?? 'US',
    p_description: input.description ?? null,
    p_name: input.name,
    p_visibility: input.visibility ?? 'private',
  });
  throwIfError(error);
  return (Array.isArray(data) ? data[0] : data) as WomenSupportGroup;
}

export async function joinWomenSupportGroup(groupId: string): Promise<WomenSupportGroupMember> {
  const client = assertClient();
  const { data, error } = await client.rpc('join_women_support_group', {
    p_group_id: groupId,
  });
  throwIfError(error);
  return (Array.isArray(data) ? data[0] : data) as WomenSupportGroupMember;
}

export async function leaveWomenSupportGroup(groupId: string): Promise<WomenSupportGroupMember> {
  const client = assertClient();
  const { data, error } = await client.rpc('leave_women_support_group', {
    p_group_id: groupId,
  });
  throwIfError(error);
  return (Array.isArray(data) ? data[0] : data) as WomenSupportGroupMember;
}

export async function listWomenSupportGroups(input?: {
  city?: string;
  country?: string;
  limit?: number;
}): Promise<WomenSupportGroupView[]> {
  const client = assertClient();
  const { data, error } = await client.rpc('list_women_support_groups', {
    p_city: input?.city ?? null,
    p_country: input?.country ?? null,
    p_limit: input?.limit ?? 100,
  });
  throwIfError(error);
  return (data ?? []) as WomenSupportGroupView[];
}

export async function upsertBjjEvent(input: {
  eventId?: string;
  federationCode?: string;
  externalEventId?: string;
  eventType?: BjjEventType;
  status?: 'scheduled' | 'completed' | 'cancelled';
  title?: string;
  organizer?: string;
  description?: string;
  startsAt?: string;
  endsAt?: string;
  registrationDeadline?: string;
  city?: string;
  country?: string;
  venueName?: string;
  sourceUrl?: string;
  isFeatured?: boolean;
  isActive?: boolean;
  meta?: Record<string, unknown>;
}): Promise<BjjEvent> {
  const client = assertClient();
  const { data, error } = await client.rpc('upsert_bjj_event', {
    p_city: input.city ?? null,
    p_country: input.country ?? 'US',
    p_description: input.description ?? null,
    p_ends_at: input.endsAt ?? null,
    p_event_id: input.eventId ?? null,
    p_event_type: input.eventType ?? 'other',
    p_external_event_id: input.externalEventId ?? null,
    p_federation_code: input.federationCode ?? null,
    p_is_active: input.isActive ?? true,
    p_is_featured: input.isFeatured ?? false,
    p_meta: input.meta ?? {},
    p_organizer: input.organizer ?? null,
    p_registration_deadline: input.registrationDeadline ?? null,
    p_source_url: input.sourceUrl ?? null,
    p_starts_at: input.startsAt ?? null,
    p_status: input.status ?? 'scheduled',
    p_title: input.title ?? null,
    p_venue_name: input.venueName ?? null,
  });
  throwIfError(error);
  return (Array.isArray(data) ? data[0] : data) as BjjEvent;
}

export async function upsertAcademyBusinessPlan(input: {
  academyId: string;
  planTier?: AcademyPlanTier;
  status?: AcademyPlanStatus;
  monthlyPriceCents?: number;
  maxActiveStudents?: number;
  trialDays?: number;
  modules?: Record<string, unknown>;
}): Promise<AcademyBusinessPlan> {
  const client = assertClient();
  const { data, error } = await client.rpc('upsert_academy_business_plan', {
    p_academy_id: input.academyId,
    p_max_active_students: input.maxActiveStudents ?? 200,
    p_modules: input.modules ?? {},
    p_monthly_price_cents: input.monthlyPriceCents ?? 9900,
    p_plan_tier: input.planTier ?? 'school_os_lite',
    p_status: input.status ?? 'trialing',
    p_trial_days: input.trialDays ?? 14,
  });
  throwIfError(error);
  return (Array.isArray(data) ? data[0] : data) as AcademyBusinessPlan;
}

export async function upsertAcademyStudentEnrollment(input: {
  enrollmentId?: string;
  academyId?: string;
  studentUserId?: string;
  status?: AcademyMemberStatus;
  monthlyFeeCents?: number;
  joinedOn?: string;
  leftOn?: string;
  note?: string;
}): Promise<AcademyStudentEnrollment> {
  const client = assertClient();
  const { data, error } = await client.rpc('upsert_academy_student_enrollment', {
    p_academy_id: input.academyId ?? null,
    p_enrollment_id: input.enrollmentId ?? null,
    p_joined_on: input.joinedOn ?? null,
    p_left_on: input.leftOn ?? null,
    p_monthly_fee_cents: input.monthlyFeeCents ?? null,
    p_note: input.note ?? null,
    p_status: input.status ?? 'active',
    p_student_user_id: input.studentUserId ?? null,
  });
  throwIfError(error);
  return (Array.isArray(data) ? data[0] : data) as AcademyStudentEnrollment;
}

export async function recordSchoolFinanceEntry(input: {
  academyId: string;
  entryType: SchoolFinanceEntryType;
  category: SchoolFinanceEntryCategory;
  amountCents: number;
  occurredOn?: string;
  description?: string;
  relatedEnrollmentId?: string;
  relatedMarketplaceOrderId?: string;
}): Promise<SchoolFinanceEntry> {
  const client = assertClient();
  const { data, error } = await client.rpc('record_school_finance_entry', {
    p_academy_id: input.academyId,
    p_amount_cents: input.amountCents,
    p_category: input.category,
    p_description: input.description ?? null,
    p_entry_type: input.entryType,
    p_occurred_on: input.occurredOn ?? null,
    p_related_enrollment_id: input.relatedEnrollmentId ?? null,
    p_related_marketplace_order_id: input.relatedMarketplaceOrderId ?? null,
  });
  throwIfError(error);
  return (Array.isArray(data) ? data[0] : data) as SchoolFinanceEntry;
}

export async function recordSchoolPayrollEntry(input: {
  academyId: string;
  staffName: string;
  grossAmountCents: number;
  taxWithholdingCents?: number;
  payDate?: string;
  staffUserId?: string;
  note?: string;
}): Promise<SchoolPayrollEntry> {
  const client = assertClient();
  const { data, error } = await client.rpc('record_school_payroll_entry', {
    p_academy_id: input.academyId,
    p_gross_amount_cents: input.grossAmountCents,
    p_note: input.note ?? null,
    p_pay_date: input.payDate ?? null,
    p_staff_name: input.staffName,
    p_staff_user_id: input.staffUserId ?? null,
    p_tax_withholding_cents: input.taxWithholdingCents ?? 0,
  });
  throwIfError(error);
  return (Array.isArray(data) ? data[0] : data) as SchoolPayrollEntry;
}

export async function issueSchoolBillingDocument(input: {
  academyId: string;
  documentType: SchoolDocumentType;
  documentNumber: string;
  amountCents: number;
  studentUserId?: string;
  enrollmentId?: string;
  issueDate?: string;
  dueDate?: string;
  currency?: string;
  status?: SchoolDocumentStatus;
  note?: string;
}): Promise<SchoolBillingDocument> {
  const client = assertClient();
  const { data, error } = await client.rpc('issue_school_billing_document', {
    p_academy_id: input.academyId,
    p_amount_cents: input.amountCents,
    p_currency: input.currency ?? 'USD',
    p_document_number: input.documentNumber,
    p_document_type: input.documentType,
    p_due_date: input.dueDate ?? null,
    p_enrollment_id: input.enrollmentId ?? null,
    p_issue_date: input.issueDate ?? null,
    p_note: input.note ?? null,
    p_status: input.status ?? 'issued',
    p_student_user_id: input.studentUserId ?? null,
  });
  throwIfError(error);
  return (Array.isArray(data) ? data[0] : data) as SchoolBillingDocument;
}

export async function upsertSchoolInventoryItem(input: {
  itemId?: string;
  academyId?: string;
  sku?: string;
  title?: string;
  stockQty?: number;
  reorderThreshold?: number;
  costCents?: number;
  priceCents?: number;
  isActive?: boolean;
}): Promise<SchoolInventoryItem> {
  const client = assertClient();
  const { data, error } = await client.rpc('upsert_school_inventory_item', {
    p_academy_id: input.academyId ?? null,
    p_cost_cents: input.costCents ?? null,
    p_is_active: input.isActive ?? true,
    p_item_id: input.itemId ?? null,
    p_price_cents: input.priceCents ?? null,
    p_reorder_threshold: input.reorderThreshold ?? 0,
    p_sku: input.sku ?? null,
    p_stock_qty: input.stockQty ?? 0,
    p_title: input.title ?? null,
  });
  throwIfError(error);
  return (Array.isArray(data) ? data[0] : data) as SchoolInventoryItem;
}

export async function recordSchoolInventoryMovement(input: {
  itemId: string;
  movementType: InventoryMovementType;
  quantity: number;
  unitCostCents?: number;
  note?: string;
}): Promise<SchoolInventoryMovement> {
  const client = assertClient();
  const { data, error } = await client.rpc('record_school_inventory_movement', {
    p_item_id: input.itemId,
    p_movement_type: input.movementType,
    p_note: input.note ?? null,
    p_quantity: input.quantity,
    p_unit_cost_cents: input.unitCostCents ?? null,
  });
  throwIfError(error);
  return (Array.isArray(data) ? data[0] : data) as SchoolInventoryMovement;
}

export async function getSchoolBusinessDashboardSummary(
  academyId: string,
  days = 30,
): Promise<SchoolBusinessDashboardSummary | null> {
  const client = assertClient();
  const { data, error } = await client.rpc('school_business_dashboard_summary', {
    p_academy_id: academyId,
    p_days: days,
  });
  throwIfError(error);
  const firstRow = Array.isArray(data) ? data[0] : data;
  return (firstRow as SchoolBusinessDashboardSummary | null) ?? null;
}

function weekStartDateUtc(): string {
  const now = new Date();
  const day = now.getUTCDay();
  const diffToMonday = day === 0 ? -6 : 1 - day;
  now.setUTCDate(now.getUTCDate() + diffToMonday);
  now.setUTCHours(0, 0, 0, 0);
  return now.toISOString().slice(0, 10);
}
