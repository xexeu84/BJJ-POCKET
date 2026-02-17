import { supabase } from '../lib/supabase';

export async function checkSupabaseConnectivity(): Promise<'ok' | 'missing_env' | 'error'> {
  if (!supabase) {
    return 'missing_env';
  }

  const { error } = await supabase.from('missions').select('id', { count: 'exact', head: true });
  if (error) {
    return 'error';
  }

  return 'ok';
}
