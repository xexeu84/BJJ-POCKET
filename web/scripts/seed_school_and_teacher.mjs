import { createClient } from '@supabase/supabase-js';

const SUPABASE_URL = process.env.SUPABASE_URL;
const SUPABASE_SERVICE_ROLE_KEY = process.env.SUPABASE_SERVICE_ROLE_KEY;
const SCHOOL_EMAIL = process.env.SEED_SCHOOL_EMAIL;
const SCHOOL_PASSWORD = process.env.SEED_SCHOOL_PASSWORD;
const TEACHER_EMAIL = process.env.SEED_TEACHER_EMAIL;
const TEACHER_PASSWORD = process.env.SEED_TEACHER_PASSWORD;
const TEACHER_FULL_NAME =
  process.env.SEED_TEACHER_FULL_NAME || 'MARCELO AUGUSTO BORGES GUIMARAES';

if (!SUPABASE_URL || !SUPABASE_SERVICE_ROLE_KEY) {
  console.error('Missing SUPABASE_URL or SUPABASE_SERVICE_ROLE_KEY');
  process.exit(1);
}

if (!SCHOOL_EMAIL || !SCHOOL_PASSWORD || !TEACHER_EMAIL || !TEACHER_PASSWORD) {
  console.error(
    'Missing seed user env vars. Required: SEED_SCHOOL_EMAIL, SEED_SCHOOL_PASSWORD, SEED_TEACHER_EMAIL, SEED_TEACHER_PASSWORD',
  );
  process.exit(1);
}

const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, {
  auth: { autoRefreshToken: false, persistSession: false },
});

async function findUserByEmail(email) {
  let page = 1;
  const perPage = 200;
  for (;;) {
    const { data, error } = await supabase.auth.admin.listUsers({ page, perPage });
    if (error) throw error;
    const users = data?.users ?? [];
    const found = users.find((u) => (u.email || '').toLowerCase() === email.toLowerCase());
    if (found) return found;
    if (users.length < perPage) return null;
    page += 1;
  }
}

async function ensureUser({ email, password, userMetadata }) {
  let user = await findUserByEmail(email);
  if (!user) {
    const { data, error } = await supabase.auth.admin.createUser({
      email,
      password,
      email_confirm: true,
      user_metadata: userMetadata,
    });
    if (error) throw error;
    user = data.user;
  } else {
    const mergedMetadata = { ...(user.user_metadata || {}), ...(userMetadata || {}) };
    const { data, error } = await supabase.auth.admin.updateUserById(user.id, {
      password,
      email_confirm: true,
      user_metadata: mergedMetadata,
    });
    if (error) throw error;
    user = data.user;
  }
  return user;
}

async function assertSchemaReady() {
  const { error } = await supabase.from('profiles').select('id').limit(1);
  if (!error) return;
  if (error.message?.includes("Could not find the table 'public.profiles'")) {
    throw new Error(
      "Schema is not deployed in remote Supabase yet. Run supabase/schema.sql first in SQL Editor.",
    );
  }
  throw error;
}

async function ensureAcademy(ownerId) {
  const academyName = 'Escuela de jiujitsu brasileño puerta del angel (frees tyle cd)';
  const slug = 'escuela-jiujitsu-brasileno-puerta-del-angel-frees-tyle-cd';

  const { data: owned, error: ownedError } = await supabase
    .from('academies')
    .select('id')
    .eq('created_by', ownerId)
    .order('created_at', { ascending: false })
    .limit(1);
  if (ownedError) throw ownedError;

  if (owned && owned.length > 0) {
    const academyId = owned[0].id;
    const { error } = await supabase
      .from('academies')
      .update({
        name: academyName,
        slug,
        city: 'Madrid',
        country: 'ES',
        verified: true,
        quality_seal: 'verified',
        quality_seal_issued_at: new Date().toISOString(),
        quality_seal_note: 'Escuela verificada por administracion BJJ Pocket',
        is_active: true,
      })
      .eq('id', academyId);
    if (error) throw error;
    return academyId;
  }

  const payload = {
    name: academyName,
    slug,
    address: 'Puerta del Angel',
    city: 'Madrid',
    country: 'ES',
    verified: true,
    quality_seal: 'verified',
    quality_seal_issued_at: new Date().toISOString(),
    quality_seal_note: 'Escuela verificada por administracion BJJ Pocket',
    created_by: ownerId,
    is_active: true,
  };

  let insert = await supabase
    .from('academies')
    .insert({ ...payload, location: 'SRID=4326;POINT(-3.7038 40.4168)' })
    .select('id')
    .single();

  if (insert.error) {
    insert = await supabase
      .from('academies')
      .insert({ ...payload, location: 'POINT(-3.7038 40.4168)' })
      .select('id')
      .single();
  }

  if (insert.error) throw insert.error;
  return insert.data.id;
}

async function upsertProfile({ id, displayName, role, belt, city, country, homeAcademyId }) {
  const { error } = await supabase.from('profiles').upsert(
    {
      id,
      display_name: displayName,
      role,
      belt,
      city,
      country,
      home_academy_id: homeAcademyId,
    },
    { onConflict: 'id' },
  );
  if (error) throw error;
}

async function main() {
  const schoolUser = await ensureUser({
    email: SCHOOL_EMAIL,
    password: SCHOOL_PASSWORD,
    userMetadata: {
      profile_type: 'school_account',
      school_name: 'Escuela de jiujitsu brasileño puerta del angel (frees tyle cd)',
    },
  });

  const marceloUser = await ensureUser({
    email: TEACHER_EMAIL,
    password: TEACHER_PASSWORD,
    userMetadata: {
      full_name: TEACHER_FULL_NAME,
      birth_date: '1984-05-15',
      gender: 'male',
      origin_country: 'BR',
      origin_state: 'Goias',
      origin_city: 'Goiania',
      residence_country: 'ES',
      residence_city: 'Madrid',
    },
  });

  await assertSchemaReady();

  const academyId = await ensureAcademy(schoolUser.id);

  await upsertProfile({
    id: schoolUser.id,
    displayName: 'Escuela de jiujitsu brasileño puerta del angel',
    role: 'teacher',
    belt: 'brown',
    city: 'Madrid',
    country: 'ES',
    homeAcademyId: academyId,
  });

  await upsertProfile({
    id: marceloUser.id,
    displayName: TEACHER_FULL_NAME,
    role: 'teacher',
    belt: 'brown',
    city: 'Madrid',
    country: 'ES',
    homeAcademyId: academyId,
  });

  console.log(
    JSON.stringify(
      {
        ok: true,
        academy_id: academyId,
        school_user_id: schoolUser.id,
        marcelo_user_id: marceloUser.id,
      },
      null,
      2,
    ),
  );
}

main().catch((error) => {
  console.error('SEED_FAILED', error.message || error);
  process.exit(1);
});
