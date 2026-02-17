import { getSupabaseClient } from './supabase';

function client() {
  const supabase = getSupabaseClient();
  if (!supabase) {
    throw new Error('Supabase is not configured. Set VITE_SUPABASE_URL and VITE_SUPABASE_ANON_KEY.');
  }
  return supabase;
}

function throwIfError(error: unknown) {
  if (error) {
    throw error;
  }
}

export async function getSessionUser() {
  const c = client();
  const {
    data: { user },
    error,
  } = await c.auth.getUser();
  throwIfError(error);
  return user ?? null;
}

export async function signIn(email: string, password: string) {
  const c = client();
  const { error } = await c.auth.signInWithPassword({ email, password });
  throwIfError(error);
}

export async function signUp(email: string, password: string) {
  const c = client();
  const { error } = await c.auth.signUp({ email, password });
  throwIfError(error);
}

export async function signOut() {
  const c = client();
  const { error } = await c.auth.signOut();
  throwIfError(error);
}

export async function getMyProfile() {
  const c = client();
  const { data, error } = await c
    .from('profiles')
    .select('id, display_name, role, belt, city, country, level, xp_total, coins, streak_days')
    .maybeSingle();
  throwIfError(error);
  return data;
}

export async function upsertMyProfile(input: {
  displayName: string;
  belt: 'white' | 'blue' | 'purple' | 'brown' | 'black';
  city?: string;
  country?: string;
  weightKg?: number;
  homeAcademyId?: string;
}) {
  const c = client();
  const { data, error } = await c.rpc('upsert_my_profile', {
    p_belt: input.belt,
    p_city: input.city ?? null,
    p_country: input.country ?? 'US',
    p_display_name: input.displayName,
    p_home_academy_id: input.homeAcademyId ?? null,
    p_weight_kg: input.weightKg ?? null,
  });
  throwIfError(error);
  return Array.isArray(data) ? data[0] : data;
}

export async function listAcademies(city?: string) {
  const c = client();
  const { data, error } = await c.rpc('list_academies', { p_city: city ?? null });
  throwIfError(error);
  return data ?? [];
}

export async function listUpcomingClassSessions(limit = 40) {
  const c = client();
  const { data, error } = await c
    .from('class_sessions')
    .select('id, academy_id, title, class_type, starts_at, ends_at, capacity, status')
    .eq('status', 'scheduled')
    .gte('starts_at', new Date().toISOString())
    .order('starts_at', { ascending: true })
    .limit(limit);
  throwIfError(error);
  return data ?? [];
}

export async function createClassSession(input: {
  academyId: string;
  title: string;
  classType: string;
  startsAt: string;
  endsAt: string;
  capacity?: number;
  notes?: string;
}) {
  const c = client();
  const { data, error } = await c.rpc('create_class_session', {
    p_academy_id: input.academyId,
    p_capacity: input.capacity ?? 30,
    p_class_type: input.classType,
    p_ends_at: input.endsAt,
    p_notes: input.notes ?? null,
    p_starts_at: input.startsAt,
    p_title: input.title,
  });
  throwIfError(error);
  return Array.isArray(data) ? data[0] : data;
}

export async function listUpcomingChampionshipEvents(limit = 50) {
  const c = client();
  const { data, error } = await c.rpc('list_upcoming_championship_events', { p_limit: limit });
  throwIfError(error);
  return data ?? [];
}

export async function listUpcomingBjjEvents(limit = 50) {
  const c = client();
  const { data, error } = await c.rpc('list_upcoming_bjj_events', { p_limit: limit });
  throwIfError(error);
  return data ?? [];
}

export async function listActiveCrowdfundingCampaigns(limit = 50) {
  const c = client();
  const { data, error } = await c.rpc('list_active_crowdfunding_campaigns', { p_limit: limit });
  throwIfError(error);
  return data ?? [];
}

export async function createCrowdfundingCampaign(input: {
  title: string;
  goalAmountCents: number;
  currency?: string;
  city?: string;
  country?: string;
  story?: string;
  endsAt?: string;
}) {
  const c = client();
  const { data, error } = await c.rpc('create_crowdfunding_campaign', {
    p_city: input.city ?? null,
    p_country: input.country ?? 'US',
    p_currency: input.currency ?? 'USD',
    p_ends_at: input.endsAt ?? null,
    p_goal_amount_cents: input.goalAmountCents,
    p_story: input.story ?? null,
    p_title: input.title,
  });
  throwIfError(error);
  return Array.isArray(data) ? data[0] : data;
}

export async function contributeToCampaign(input: {
  campaignId: string;
  amountCents: number;
  note?: string;
}) {
  const c = client();
  const { data, error } = await c.rpc('contribute_to_crowdfunding_campaign', {
    p_amount_cents: input.amountCents,
    p_campaign_id: input.campaignId,
    p_note: input.note ?? null,
  });
  throwIfError(error);
  return Array.isArray(data) ? data[0] : data;
}

export async function myCrowdfundingSummary() {
  const c = client();
  const { data, error } = await c.rpc('my_crowdfunding_summary');
  throwIfError(error);
  return Array.isArray(data) ? data[0] : data;
}

export async function submitSafetyReport(input: {
  incidentType: string;
  description: string;
  academyId?: string;
  incidentAt?: string;
}) {
  const c = client();
  const { data, error } = await c.rpc('submit_safety_incident_report', {
    p_academy_id: input.academyId ?? null,
    p_confidential: true,
    p_description: input.description,
    p_incident_at: input.incidentAt ?? null,
    p_incident_type: input.incidentType,
  });
  throwIfError(error);
  return Array.isArray(data) ? data[0] : data;
}

export async function mySafetyReports(limit = 100) {
  const c = client();
  const { data, error } = await c.rpc('my_safety_incident_reports', { p_limit: limit });
  throwIfError(error);
  return data ?? [];
}

export async function listWomenSupportGroups(limit = 100) {
  const c = client();
  const { data, error } = await c.rpc('list_women_support_groups', { p_limit: limit });
  throwIfError(error);
  return data ?? [];
}

export async function createWomenSupportGroup(input: {
  name: string;
  city?: string;
  country?: string;
  description?: string;
  visibility?: 'public' | 'private';
}) {
  const c = client();
  const { data, error } = await c.rpc('create_women_support_group', {
    p_city: input.city ?? null,
    p_country: input.country ?? 'US',
    p_description: input.description ?? null,
    p_name: input.name,
    p_visibility: input.visibility ?? 'private',
  });
  throwIfError(error);
  return Array.isArray(data) ? data[0] : data;
}

export async function joinWomenSupportGroup(groupId: string) {
  const c = client();
  const { data, error } = await c.rpc('join_women_support_group', { p_group_id: groupId });
  throwIfError(error);
  return Array.isArray(data) ? data[0] : data;
}

export async function getMyCollectibleCards(limit = 120) {
  const c = client();
  const user = await getSessionUser();
  if (!user) return [];
  const { data, error } = await c
    .from('collectible_cards')
    .select('id, title, rarity, source_type, created_at')
    .eq('user_id', user.id)
    .order('created_at', { ascending: false })
    .limit(limit);
  throwIfError(error);
  return data ?? [];
}

export async function getMyFederationLinks(limit = 50) {
  const c = client();
  const { data, error } = await c
    .from('user_federation_links')
    .select('id, federation_id, external_member_id, membership_status, current_rank_position, linked_at')
    .order('linked_at', { ascending: false })
    .limit(limit);
  throwIfError(error);
  return data ?? [];
}

export async function syncFederationByMember(input: {
  federationCode: string;
  externalMemberId: string;
  snapshotDay?: string;
}) {
  const c = client();
  const { data, error } = await c.rpc('sync_my_federation_rank_by_member', {
    p_external_member_id: input.externalMemberId,
    p_federation_code: input.federationCode,
    p_snapshot_day: input.snapshotDay ?? null,
  });
  throwIfError(error);
  return Array.isArray(data) ? data[0] : data;
}

export async function upsertAcademyBusinessPlan(input: {
  academyId: string;
  planTier?: 'free' | 'school_os_lite' | 'school_os_pro';
  status?: 'trialing' | 'active' | 'past_due' | 'cancelled';
  monthlyPriceCents?: number;
  maxActiveStudents?: number;
}) {
  const c = client();
  const { data, error } = await c.rpc('upsert_academy_business_plan', {
    p_academy_id: input.academyId,
    p_max_active_students: input.maxActiveStudents ?? 200,
    p_monthly_price_cents: input.monthlyPriceCents ?? 9900,
    p_plan_tier: input.planTier ?? 'school_os_lite',
    p_status: input.status ?? 'trialing',
  });
  throwIfError(error);
  return Array.isArray(data) ? data[0] : data;
}

export async function upsertAcademyStudentEnrollment(input: {
  academyId: string;
  studentUserId: string;
  status?: 'active' | 'paused' | 'inactive';
  monthlyFeeCents?: number;
  note?: string;
}) {
  const c = client();
  const { data, error } = await c.rpc('upsert_academy_student_enrollment', {
    p_academy_id: input.academyId,
    p_monthly_fee_cents: input.monthlyFeeCents ?? null,
    p_note: input.note ?? null,
    p_status: input.status ?? 'active',
    p_student_user_id: input.studentUserId,
  });
  throwIfError(error);
  return Array.isArray(data) ? data[0] : data;
}

export async function schoolBusinessDashboardSummary(academyId: string, days = 30) {
  const c = client();
  const { data, error } = await c.rpc('school_business_dashboard_summary', {
    p_academy_id: academyId,
    p_days: days,
  });
  throwIfError(error);
  return Array.isArray(data) ? data[0] : data;
}

export async function recordSchoolFinanceEntry(input: {
  academyId: string;
  entryType: 'income' | 'expense';
  category:
    | 'membership'
    | 'private_class'
    | 'dropin'
    | 'product_sale'
    | 'service_sale'
    | 'payroll'
    | 'rent'
    | 'utilities'
    | 'equipment'
    | 'tax'
    | 'other';
  amountCents: number;
  description?: string;
}) {
  const c = client();
  const { data, error } = await c.rpc('record_school_finance_entry', {
    p_academy_id: input.academyId,
    p_amount_cents: input.amountCents,
    p_category: input.category,
    p_description: input.description ?? null,
    p_entry_type: input.entryType,
  });
  throwIfError(error);
  return Array.isArray(data) ? data[0] : data;
}

export async function bootstrapMyPortalWorkspace() {
  const c = client();
  const { data, error } = await c.rpc('bootstrap_my_portal_workspace', {
    p_make_teacher: true,
  });
  throwIfError(error);
  return Array.isArray(data) ? data[0] : data;
}

export async function listMyOwnedAcademies(limit = 20) {
  const c = client();
  const user = await getSessionUser();
  if (!user) return [];
  const { data, error } = await c
    .from('academies')
    .select('id, name, city, country, created_by')
    .eq('created_by', user.id)
    .order('created_at', { ascending: false })
    .limit(limit);
  throwIfError(error);
  return data ?? [];
}
