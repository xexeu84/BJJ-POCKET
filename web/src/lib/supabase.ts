import { createClient, type SupabaseClient } from '@supabase/supabase-js';

const STORAGE_KEY = 'bjjpocket.supabase.runtime';

type RuntimeConfig = {
  url: string;
  anonKey: string;
};

let cachedClient: SupabaseClient | null = null;
let cachedConfigKey = '';

function readRuntimeConfig(): RuntimeConfig | null {
  try {
    const raw = window.localStorage.getItem(STORAGE_KEY);
    if (!raw) return null;
    const parsed = JSON.parse(raw) as RuntimeConfig;
    if (!parsed?.url || !parsed?.anonKey) return null;
    return parsed;
  } catch {
    return null;
  }
}

function readEnvConfig(): RuntimeConfig | null {
  const url = (import.meta.env.VITE_SUPABASE_URL as string | undefined) ?? '';
  const anonKey = (import.meta.env.VITE_SUPABASE_ANON_KEY as string | undefined) ?? '';
  if (!url || !anonKey) return null;
  return { url, anonKey };
}

export function getSupabaseConfig(): RuntimeConfig | null {
  return readEnvConfig() ?? readRuntimeConfig();
}

export function saveRuntimeSupabaseConfig(url: string, anonKey: string) {
  const next = { url: url.trim(), anonKey: anonKey.trim() };
  window.localStorage.setItem(STORAGE_KEY, JSON.stringify(next));
}

export function clearRuntimeSupabaseConfig() {
  window.localStorage.removeItem(STORAGE_KEY);
}

export function hasSupabaseConfigured() {
  return Boolean(getSupabaseConfig());
}

export function getSupabaseClient(): SupabaseClient | null {
  const config = getSupabaseConfig();
  if (!config) return null;
  const configKey = `${config.url}|${config.anonKey}`;
  if (!cachedClient || cachedConfigKey !== configKey) {
    cachedClient = createClient(config.url, config.anonKey, {
      auth: {
        autoRefreshToken: true,
        persistSession: true,
      },
    });
    cachedConfigKey = configKey;
  }
  return cachedClient;
}
