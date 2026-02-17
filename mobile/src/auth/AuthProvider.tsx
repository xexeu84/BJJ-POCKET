import { Session } from '@supabase/supabase-js';
import {
  PropsWithChildren,
  createContext,
  useContext,
  useEffect,
  useMemo,
  useState,
} from 'react';

import { hasSupabaseEnv } from '../config/env';
import { supabase } from '../lib/supabase';
import { rpcUpsertMyProfile } from '../services/api';

type AuthContextValue = {
  loading: boolean;
  session: Session | null;
  authEnabled: boolean;
  signInWithEmailOtp: (email: string) => Promise<void>;
  signOut: () => Promise<void>;
};

const AuthContext = createContext<AuthContextValue | undefined>(undefined);

export function AuthProvider({ children }: PropsWithChildren) {
  const [loading, setLoading] = useState(true);
  const [session, setSession] = useState<Session | null>(null);

  useEffect(() => {
    if (!supabase || !hasSupabaseEnv) {
      setLoading(false);
      return;
    }

    supabase.auth
      .getSession()
      .then(({ data }) => {
        setSession(data.session);
      })
      .finally(() => {
        setLoading(false);
      });

    const {
      data: { subscription },
    } = supabase.auth.onAuthStateChange((_event, currentSession) => {
      setSession(currentSession);
    });

    return () => {
      subscription.unsubscribe();
    };
  }, []);

  useEffect(() => {
    if (!session || !hasSupabaseEnv) {
      return;
    }

    const email = session.user.email?.trim().toLowerCase() ?? '';
    const fallbackDisplayName = email ? email.split('@')[0] : `athlete-${session.user.id.slice(0, 8)}`;

    void rpcUpsertMyProfile({
      city: 'San Diego',
      country: 'US',
      displayName: fallbackDisplayName,
    }).catch(() => {
      // Silent fallback: profile can still be completed later from UI.
    });
  }, [session]);

  const value = useMemo<AuthContextValue>(
    () => ({
      loading,
      session,
      authEnabled: hasSupabaseEnv && Boolean(supabase),
      async signInWithEmailOtp(email: string) {
        if (!supabase) {
          return;
        }
        const { error } = await supabase.auth.signInWithOtp({ email });
        if (error) {
          throw error;
        }
      },
      async signOut() {
        if (!supabase) {
          return;
        }
        const { error } = await supabase.auth.signOut();
        if (error) {
          throw error;
        }
      },
    }),
    [loading, session],
  );

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}

export function useAuth(): AuthContextValue {
  const context = useContext(AuthContext);
  if (!context) {
    throw new Error('useAuth must be used within AuthProvider');
  }
  return context;
}
