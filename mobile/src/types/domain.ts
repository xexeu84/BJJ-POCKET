export type Academy = {
  id: string;
  name: string;
  city: string;
  country: string;
  verified: boolean;
  is_active: boolean;
  quality_seal?: 'none' | 'verified' | 'revoked';
  quality_seal_issued_at?: string | null;
  quality_seal_note?: string | null;
  lat?: number;
  lng?: number;
  distance_m?: number;
};

export type Mission = {
  id: string;
  code: string;
  title: string;
  description: string | null;
  frequency: 'daily' | 'weekly';
  target_count: number;
  xp_reward: number;
  coin_reward: number;
};

export type UserMissionProgress = {
  id: string;
  period_start: string;
  period_end: string;
  progress_count: number;
  is_completed: boolean;
  mission: Mission;
};

export type WeeklyRankingEntry = {
  week_start: string;
  scope: 'global' | 'city';
  city: string;
  user_id: string;
  xp_points: number;
  position: number;
};

export type ProfileBasic = {
  id: string;
  display_name: string;
};

export type UserRole = 'student' | 'teacher';

export type OpenMatAttendanceStatus = 'joined' | 'cancelled' | 'attended';

export type OpenMatSession = {
  id: string;
  host_user_id: string;
  title: string;
  gi_mode: 'gi' | 'nogi' | 'both';
  start_at: string;
  end_at: string;
  capacity: number;
  status: 'scheduled' | 'cancelled' | 'completed';
  academy_name: string;
  academy_city: string;
};

export type OpenMatAttendee = {
  session_id: string;
  user_id: string;
  status: OpenMatAttendanceStatus;
  display_name: string;
};

export type OpenMatMatchStatus = 'pending_loser_confirmation' | 'confirmed' | 'rejected';

export type OpenMatMatch = {
  id: string;
  session_id: string;
  winner_user_id: string;
  loser_user_id: string;
  status: OpenMatMatchStatus;
  created_at: string;
  note: string | null;
};

export type MyProfile = {
  id: string;
  display_name: string;
  role: UserRole;
  belt: 'white' | 'blue' | 'purple' | 'brown' | 'black';
  city: string | null;
  country: string;
  level: number;
  xp_total: number;
  coins: number;
  streak_days: number;
  home_academy_id: string | null;
};

export type TeachingResourceType =
  | 'lesson_plan'
  | 'technique'
  | 'drill'
  | 'class_sequence'
  | 'assessment'
  | 'reflection';

export type TeachingResourceTargetGroup = 'kids' | 'adults' | 'all';

export type TeachingResource = {
  id: string;
  teacher_id: string;
  academy_id: string | null;
  resource_type: TeachingResourceType;
  title: string;
  target_group: TeachingResourceTargetGroup;
  belt_focus: 'white' | 'blue' | 'purple' | 'brown' | 'black' | null;
  duration_minutes: number | null;
  objective: string | null;
  content: string;
  tags: string[];
  is_archived: boolean;
  created_at: string;
  updated_at: string;
};

export type KidsClassLog = {
  id: string;
  user_id: string;
  class_day: string;
  focus_minutes: number;
  warmup_completed: boolean;
  teamwork_completed: boolean;
  respect_completed: boolean;
  note: string | null;
  is_validated: boolean;
  validated_by: string | null;
  validated_at: string | null;
  created_at: string;
};

export type CardRarity = 'common' | 'uncommon' | 'rare' | 'epic' | 'legendary' | 'mythic';

export type CollectibleCard = {
  id: string;
  user_id: string;
  source_type:
    | 'championship_win'
    | 'open_mat_streak_milestone'
    | 'federation_sync'
    | 'training_title'
    | 'skill_mastery'
    | 'graduation_milestone'
    | 'achievement_pack'
    | 'championship_duel';
  source_id: string;
  title: string;
  description: string | null;
  rarity: CardRarity;
  art_seed: string;
  meta: Record<string, unknown>;
  created_at: string;
};

export type UserOpenMatStreak = {
  user_id: string;
  current_win_streak: number;
  best_win_streak: number;
  last_win_match_id: string | null;
  updated_at: string;
};

export type Championship = {
  id: string;
  name: string;
  organization: string;
  tier: 'local' | 'regional' | 'national' | 'continental' | 'world';
  importance_score: number;
  event_date: string;
  city: string | null;
  country: string;
};

export type UserChampionshipResult = {
  id: string;
  championship_id: string;
  user_id: string;
  position: number;
  division: string | null;
  status: 'reported' | 'verified' | 'rejected';
  note: string | null;
  reported_at: string;
  verified_by: string | null;
  verified_at: string | null;
};

export type TrainingClassType =
  | 'gi'
  | 'nogi'
  | 'drills'
  | 'mobility'
  | 'strength'
  | 'kids'
  | 'openmat'
  | 'competition_class';

export type TrainingClassLog = {
  id: string;
  user_id: string;
  academy_id: string;
  class_day: string;
  class_type: TrainingClassType;
  duration_minutes: number;
  focus_score: number;
  effort_score: number;
  learning_note: string | null;
  coach_feedback: string | null;
  coach_score: number | null;
  validated_by_coach: boolean;
  validated_by: string | null;
  validated_at: string | null;
  created_at: string;
};

export type DevelopmentSummary = {
  total_classes: number;
  total_minutes: number;
  avg_focus: number;
  avg_effort: number;
  validated_classes: number;
  classes_last_30_days: number;
  minutes_last_30_days: number;
  active_days_last_28_days: number;
  growth_score: number;
};

export type ClassSessionStatus = 'scheduled' | 'completed' | 'cancelled';

export type ClassSession = {
  id: string;
  academy_id: string;
  teacher_user_id: string;
  title: string;
  class_type: TrainingClassType;
  starts_at: string;
  ends_at: string;
  capacity: number;
  status: ClassSessionStatus;
  notes: string | null;
  created_at: string;
  updated_at: string;
};

export type ClassAttendanceStatus = 'requested' | 'confirmed' | 'rejected';

export type ClassAttendance = {
  id: string;
  session_id: string;
  student_user_id: string;
  status: ClassAttendanceStatus;
  student_note: string | null;
  teacher_note: string | null;
  requested_at: string;
  teacher_confirmed_by: string | null;
  teacher_confirmed_at: string | null;
  created_at: string;
  updated_at: string;
};

export type ClassAttendanceSummary = {
  total_requested: number;
  total_confirmed: number;
  total_rejected: number;
  confirmed_last_window: number;
};

export type SkillLevel = 'fundamentals' | 'intermediate' | 'advanced' | 'expert';
export type SkillStatus = 'reported' | 'verified' | 'rejected';

export type SkillCatalogItem = {
  id: string;
  code: string;
  name: string;
  description: string | null;
  level: SkillLevel;
  target_belt: 'white' | 'blue' | 'purple' | 'brown' | 'black' | null;
  is_active: boolean;
  created_at: string;
};

export type UserSkillAchievement = {
  id: string;
  user_id: string;
  skill_id: string;
  status: SkillStatus;
  note: string | null;
  reported_at: string;
  verified_by: string | null;
  verified_at: string | null;
};

export type GraduationProgress = {
  current_belt: 'white' | 'blue' | 'purple' | 'brown' | 'black';
  target_belt: 'white' | 'blue' | 'purple' | 'brown' | 'black' | null;
  required_confirmed_attendances: number;
  required_verified_skills: number;
  confirmed_attendances: number;
  verified_skills: number;
  graduation_ready: boolean;
  progress_score: number;
};

export type CollaboratorSpecialty =
  | 'osteopath'
  | 'physiotherapist'
  | 'nutritionist'
  | 'sports_psychologist'
  | 'strength_conditioning'
  | 'sports_massage';

export type CollaboratorProfile = {
  id: string;
  display_name: string;
  specialty: CollaboratorSpecialty;
  academy_id: string | null;
  city: string | null;
  country: string;
  bio: string | null;
  contact_url: string | null;
  verified: boolean;
  is_active: boolean;
  created_by: string;
  created_at: string;
  updated_at: string;
};

export type MarketplaceSellerType = 'academy' | 'store' | 'collaborator';
export type MarketplaceListingType =
  | 'kimono'
  | 'equipment'
  | 'class_package'
  | 'private_class'
  | 'new_student_signup'
  | 'membership'
  | 'recovery_session';

export type MarketplaceListing = {
  id: string;
  seller_type: MarketplaceSellerType;
  seller_profile_id: string | null;
  academy_id: string | null;
  collaborator_id: string | null;
  listing_type: MarketplaceListingType;
  title: string;
  description: string | null;
  price_cents: number;
  currency: string;
  commission_bps: number;
  is_active: boolean;
  created_by: string;
  created_at: string;
  updated_at: string;
};

export type MarketplaceOrderStatus = 'pending' | 'completed' | 'cancelled' | 'refunded';

export type MarketplaceOrder = {
  id: string;
  listing_id: string;
  buyer_user_id: string | null;
  quantity: number;
  gross_amount_cents: number;
  commission_bps: number;
  platform_fee_cents: number;
  seller_amount_cents: number;
  status: MarketplaceOrderStatus;
  external_reference: string | null;
  note: string | null;
  created_by: string;
  created_at: string;
};

export type MarketplaceSalesSummary = {
  total_orders: number;
  gross_amount_cents: number;
  platform_fee_cents: number;
  seller_amount_cents: number;
};

export type FederationOrg = {
  id: string;
  code: string;
  name: string;
  country: string;
  website: string | null;
  is_active: boolean;
  created_at: string;
};

export type FederationMembershipStatus = 'linked' | 'active' | 'inactive' | 'suspended';

export type UserFederationLink = {
  id: string;
  user_id: string;
  federation_id: string;
  external_member_id: string;
  athlete_name: string | null;
  membership_status: FederationMembershipStatus;
  current_rank_position: number | null;
  last_synced_at: string | null;
  linked_at: string;
  meta: Record<string, unknown>;
};

export type FederationRankSnapshot = {
  id: string;
  link_id: string;
  snapshot_day: string;
  belt: 'white' | 'blue' | 'purple' | 'brown' | 'black' | null;
  division: string | null;
  rank_position: number | null;
  ranking_points: number | null;
  source_url: string | null;
  meta: Record<string, unknown>;
  created_at: string;
};

export type UserTrainingTitle = {
  id: string;
  user_id: string;
  title_name: string;
  issuing_org: string;
  level: string | null;
  issued_at: string | null;
  status: 'reported' | 'verified' | 'rejected';
  proof_url: string | null;
  note: string | null;
  verified_by: string | null;
  verified_at: string | null;
  created_at: string;
};

export type EventStatus = 'scheduled' | 'completed' | 'cancelled';
export type BjjEventType =
  | 'championship'
  | 'seminar'
  | 'camp'
  | 'open_mat'
  | 'workshop'
  | 'superfight'
  | 'other';

export type UpcomingChampionshipEvent = {
  championship_id: string;
  name: string;
  organization: string;
  tier: Championship['tier'];
  status: EventStatus;
  event_date: string;
  event_end_date: string | null;
  registration_deadline: string | null;
  city: string | null;
  country: string;
  venue_name: string | null;
  source_url: string | null;
  is_featured: boolean;
};

export type PastChampionshipEvent = {
  championship_id: string;
  name: string;
  organization: string;
  tier: Championship['tier'];
  status: EventStatus;
  event_date: string;
  event_end_date: string | null;
  city: string | null;
  country: string;
  venue_name: string | null;
  source_url: string | null;
  is_featured: boolean;
};

export type UpcomingBjjEvent = {
  event_id: string;
  event_type: BjjEventType;
  status: EventStatus;
  title: string;
  organizer: string | null;
  starts_at: string;
  ends_at: string | null;
  registration_deadline: string | null;
  city: string | null;
  country: string;
  venue_name: string | null;
  source_url: string | null;
  is_featured: boolean;
};

export type PastBjjEvent = {
  event_id: string;
  event_type: BjjEventType;
  status: EventStatus;
  title: string;
  organizer: string | null;
  starts_at: string;
  ends_at: string | null;
  city: string | null;
  country: string;
  venue_name: string | null;
  source_url: string | null;
  is_featured: boolean;
};

export type ChampionshipMatch = {
  id: string;
  championship_id: string;
  winner_user_id: string;
  loser_user_id: string;
  status: 'reported' | 'verified' | 'rejected';
  reported_by: string;
  reported_at: string;
  verified_by: string | null;
  verified_at: string | null;
  note: string | null;
  created_at: string;
  updated_at: string;
};

export type CrowdfundingCampaignStatus = 'draft' | 'active' | 'funded' | 'closed' | 'cancelled';
export type CrowdfundingContributionStatus = 'pledged' | 'confirmed' | 'cancelled' | 'refunded';
export type CrowdfundingContributionKind = 'altruistic_donation' | 'card_purchase';
export type CrowdfundingCardOfferStatus = 'active' | 'sold' | 'cancelled';
export type CrowdfundingDisbursementStatus = 'requested' | 'approved' | 'paid' | 'rejected';

export type CrowdfundingCampaign = {
  id: string;
  athlete_user_id: string;
  championship_id: string | null;
  bjj_event_id: string | null;
  title: string;
  story: string | null;
  expense_breakdown: Record<string, unknown>;
  goal_amount_cents: number;
  funded_amount_cents: number;
  currency: string;
  status: CrowdfundingCampaignStatus;
  starts_at: string;
  ends_at: string;
  city: string | null;
  country: string;
  is_featured: boolean;
  is_active: boolean;
  created_by: string;
  created_at: string;
  updated_at: string;
};

export type CrowdfundingContribution = {
  id: string;
  campaign_id: string;
  supporter_user_id: string | null;
  amount_cents: number;
  currency: string;
  status: CrowdfundingContributionStatus;
  contribution_kind: CrowdfundingContributionKind;
  reward_card_offer_id: string | null;
  is_anonymous: boolean;
  external_reference: string | null;
  note: string | null;
  created_by: string;
  created_at: string;
  confirmed_at: string | null;
};

export type CrowdfundingCardOffer = {
  id: string;
  campaign_id: string;
  card_id: string;
  seller_user_id: string;
  ask_amount_cents: number;
  currency: string;
  status: CrowdfundingCardOfferStatus;
  note: string | null;
  listed_at: string;
  sold_at: string | null;
  buyer_user_id: string | null;
};

export type CampaignCardOfferView = {
  offer_id: string;
  campaign_id: string;
  card_id: string;
  seller_user_id: string;
  ask_amount_cents: number;
  currency: string;
  status: CrowdfundingCardOfferStatus;
  note: string | null;
  listed_at: string;
  sold_at: string | null;
  buyer_user_id: string | null;
  card_title: string;
  card_rarity: CardRarity;
};

export type CrowdfundingDisbursement = {
  id: string;
  campaign_id: string;
  amount_cents: number;
  category: 'travel' | 'lodging' | 'registration' | 'nutrition' | 'equipment' | 'other';
  description: string | null;
  proof_url: string | null;
  status: CrowdfundingDisbursementStatus;
  requested_by: string;
  approved_by: string | null;
  requested_at: string;
  resolved_at: string | null;
};

export type ActiveCrowdfundingCampaign = {
  campaign_id: string;
  athlete_user_id: string;
  athlete_name: string;
  title: string;
  story: string | null;
  goal_amount_cents: number;
  funded_amount_cents: number;
  funding_ratio: number;
  currency: string;
  starts_at: string;
  ends_at: string;
  city: string | null;
  country: string;
  championship_id: string | null;
  bjj_event_id: string | null;
  is_featured: boolean;
};

export type MyCrowdfundingSummary = {
  campaigns_created: number;
  active_campaigns: number;
  total_raised_cents: number;
  total_supported_campaigns: number;
  total_contributed_cents: number;
};

export type SafetyIncidentType =
  | 'harassment'
  | 'sexual_assault'
  | 'sexual_harassment'
  | 'stalking'
  | 'violence'
  | 'discrimination'
  | 'other';

export type SafetyReportStatus = 'submitted' | 'in_review' | 'escalated' | 'resolved' | 'dismissed';

export type SafetyIncidentReport = {
  id: string;
  reporter_user_id: string;
  accused_user_id: string | null;
  academy_id: string | null;
  class_session_id: string | null;
  open_mat_session_id: string | null;
  incident_type: SafetyIncidentType;
  description: string;
  evidence_url: string | null;
  incident_at: string | null;
  location_note: string | null;
  status: SafetyReportStatus;
  priority: number;
  confidential: boolean;
  assigned_to: string | null;
  resolution_note: string | null;
  resolved_at: string | null;
  created_at: string;
  updated_at: string;
};

export type WomenGroupVisibility = 'public' | 'private';
export type WomenGroupMemberRole = 'owner' | 'moderator' | 'member';

export type WomenSupportGroup = {
  id: string;
  name: string;
  description: string | null;
  academy_id: string | null;
  city: string | null;
  country: string;
  visibility: WomenGroupVisibility;
  is_active: boolean;
  created_by: string;
  created_at: string;
  updated_at: string;
};

export type WomenSupportGroupMember = {
  group_id: string;
  user_id: string;
  member_role: WomenGroupMemberRole;
  joined_at: string;
  is_active: boolean;
};

export type WomenSupportGroupView = {
  group_id: string;
  name: string;
  description: string | null;
  city: string | null;
  country: string;
  visibility: WomenGroupVisibility;
  academy_id: string | null;
  created_by: string;
  member_count: number;
  is_member: boolean;
};

export type AcademyPlanTier = 'free' | 'school_os_lite' | 'school_os_pro';
export type AcademyPlanStatus = 'trialing' | 'active' | 'past_due' | 'cancelled';
export type AcademyMemberStatus = 'active' | 'paused' | 'inactive';

export type AcademyBusinessPlan = {
  id: string;
  academy_id: string;
  plan_tier: AcademyPlanTier;
  status: AcademyPlanStatus;
  monthly_price_cents: number;
  max_active_students: number;
  modules: Record<string, unknown>;
  trial_ends_at: string | null;
  current_period_ends_at: string | null;
  created_by: string;
  created_at: string;
  updated_at: string;
};

export type AcademyStudentEnrollment = {
  id: string;
  academy_id: string;
  student_user_id: string;
  status: AcademyMemberStatus;
  monthly_fee_cents: number | null;
  joined_on: string;
  left_on: string | null;
  note: string | null;
  created_by: string;
  created_at: string;
  updated_at: string;
};

export type SchoolFinanceEntryType = 'income' | 'expense';
export type SchoolFinanceEntryCategory =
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

export type SchoolFinanceEntry = {
  id: string;
  academy_id: string;
  entry_type: SchoolFinanceEntryType;
  category: SchoolFinanceEntryCategory;
  amount_cents: number;
  occurred_on: string;
  description: string | null;
  related_enrollment_id: string | null;
  related_marketplace_order_id: string | null;
  created_by: string;
  created_at: string;
};

export type SchoolPayrollEntry = {
  id: string;
  academy_id: string;
  staff_user_id: string | null;
  staff_name: string;
  gross_amount_cents: number;
  tax_withholding_cents: number;
  net_amount_cents: number;
  pay_date: string;
  note: string | null;
  created_by: string;
  created_at: string;
};

export type SchoolDocumentType = 'invoice' | 'receipt';
export type SchoolDocumentStatus = 'draft' | 'issued' | 'paid' | 'void';

export type SchoolBillingDocument = {
  id: string;
  academy_id: string;
  document_type: SchoolDocumentType;
  status: SchoolDocumentStatus;
  document_number: string;
  student_user_id: string | null;
  enrollment_id: string | null;
  issue_date: string;
  due_date: string | null;
  amount_cents: number;
  currency: string;
  note: string | null;
  meta: Record<string, unknown>;
  created_by: string;
  created_at: string;
  updated_at: string;
};

export type InventoryMovementType = 'in' | 'out' | 'adjustment';

export type SchoolInventoryItem = {
  id: string;
  academy_id: string;
  sku: string;
  title: string;
  stock_qty: number;
  reorder_threshold: number;
  cost_cents: number | null;
  price_cents: number | null;
  is_active: boolean;
  created_by: string;
  created_at: string;
  updated_at: string;
};

export type SchoolInventoryMovement = {
  id: string;
  academy_id: string;
  item_id: string;
  movement_type: InventoryMovementType;
  quantity: number;
  unit_cost_cents: number | null;
  note: string | null;
  created_by: string;
  created_at: string;
};

export type SchoolBusinessDashboardSummary = {
  academy_id: string;
  period_days: number;
  total_income_cents: number;
  total_expense_cents: number;
  net_cashflow_cents: number;
  active_students: number;
  pending_documents: number;
  low_stock_items: number;
};

export type BjjEvent = {
  id: string;
  federation_id: string | null;
  external_event_id: string | null;
  event_type: BjjEventType;
  status: EventStatus;
  title: string;
  organizer: string | null;
  description: string | null;
  starts_at: string;
  ends_at: string | null;
  registration_deadline: string | null;
  city: string | null;
  country: string;
  venue_name: string | null;
  source_url: string | null;
  is_featured: boolean;
  is_active: boolean;
  meta: Record<string, unknown>;
  created_by: string | null;
  created_at: string;
  updated_at: string;
};
