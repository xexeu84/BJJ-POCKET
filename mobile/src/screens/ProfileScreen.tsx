import { useCallback, useEffect, useState } from 'react';
import { ActivityIndicator, Pressable, StyleSheet, Text, TextInput, View } from 'react-native';

import { useAuth } from '../auth/AuthProvider';
import { ScreenContainer } from '../components/ScreenContainer';
import { SectionCard } from '../components/SectionCard';
import { getMyProfile, getMyTeachingResources, rpcUpsertMyProfile, setMyProfileRole } from '../services/api';
import { checkSupabaseConnectivity } from '../services/healthcheck';
import { AppTheme } from '../theme/appTheme';
import { UserRole } from '../types/domain';

type ConnectivityState = 'loading' | 'ok' | 'missing_env' | 'error';
type SaveState = 'idle' | 'saving' | 'saved' | 'error';

export function ProfileScreen() {
  const { authEnabled, signOut } = useAuth();
  const [connectivity, setConnectivity] = useState<ConnectivityState>('loading');
  const [loadingProfile, setLoadingProfile] = useState(true);
  const [saveState, setSaveState] = useState<SaveState>('idle');
  const [profileStatus, setProfileStatus] = useState('');
  const [displayName, setDisplayName] = useState('');
  const [city, setCity] = useState('San Diego');
  const [belt, setBelt] = useState<'white' | 'blue' | 'purple' | 'brown' | 'black'>('white');
  const [role, setRole] = useState<UserRole>('student');
  const [level, setLevel] = useState(1);
  const [xpTotal, setXpTotal] = useState(0);
  const [coins, setCoins] = useState(0);
  const [streak, setStreak] = useState(0);
  const [teacherResourcesCount, setTeacherResourcesCount] = useState(0);

  const refreshConnectivity = useCallback(async () => {
    setConnectivity('loading');
    const result = await checkSupabaseConnectivity();
    setConnectivity(result);
  }, []);

  useEffect(() => {
    refreshConnectivity().catch(() => {
      setConnectivity('error');
    });
  }, [refreshConnectivity]);

  const loadProfile = useCallback(async () => {
    try {
      setLoadingProfile(true);
      const profile = await getMyProfile();
      if (!profile) {
        setProfileStatus('Perfil no encontrado todavia.');
        return;
      }
      setDisplayName(profile.display_name ?? '');
      setCity(profile.city ?? 'San Diego');
      setBelt(profile.belt);
      setRole(profile.role ?? 'student');
      setLevel(profile.level);
      setXpTotal(profile.xp_total);
      setCoins(profile.coins);
      setStreak(profile.streak_days);

      if (profile.role === 'teacher') {
        const resources = await getMyTeachingResources(false);
        setTeacherResourcesCount(resources.length);
      } else {
        setTeacherResourcesCount(0);
      }
      setProfileStatus('');
    } catch (error) {
      setProfileStatus(error instanceof Error ? error.message : 'No se pudo cargar perfil.');
    } finally {
      setLoadingProfile(false);
    }
  }, []);

  useEffect(() => {
    void loadProfile();
  }, [loadProfile]);

  const saveProfile = useCallback(async () => {
    try {
      setSaveState('saving');
      setProfileStatus('');
      await rpcUpsertMyProfile({
        belt,
        city,
        country: 'US',
        displayName: displayName.trim() || 'athlete',
      });
      await setMyProfileRole(role);
      setSaveState('saved');
      await loadProfile();
    } catch (error) {
      setSaveState('error');
      setProfileStatus(error instanceof Error ? error.message : 'No se pudo guardar perfil.');
    }
  }, [belt, city, displayName, loadProfile, role]);

  return (
    <ScreenContainer
      title="Perfil"
      subtitle="Estado de cuenta, progreso y conexion con backend."
    >
      <SectionCard title="Atleta" subtitle="Perfil real" rightLabel={`Nivel ${level}`}>
        {loadingProfile ? (
          <ActivityIndicator color={AppTheme.colors.primary} />
        ) : (
          <>
            <TextInput
              onChangeText={setDisplayName}
              placeholder="Nombre atleta"
              placeholderTextColor={AppTheme.colors.textMuted}
              style={styles.input}
              value={displayName}
            />
            <TextInput
              onChangeText={setCity}
              placeholder="Ciudad"
              placeholderTextColor={AppTheme.colors.textMuted}
              style={styles.input}
              value={city}
            />
            <View style={styles.chips}>
              {(
                [
                  { value: 'student' as const, label: 'ALUMNO' },
                  { value: 'teacher' as const, label: 'PROFESOR' },
                ] as const
              ).map((roleOption) => {
                const active = role === roleOption.value;
                return (
                  <Pressable
                    key={roleOption.value}
                    onPress={() => setRole(roleOption.value)}
                    style={[styles.chip, active ? styles.chipActive : null]}
                  >
                    <Text style={[styles.chipLabel, active ? styles.chipLabelActive : null]}>
                      {roleOption.label}
                    </Text>
                  </Pressable>
                );
              })}
            </View>
            <View style={styles.chips}>
              {(['white', 'blue', 'purple', 'brown', 'black'] as const).map((beltValue) => {
                const active = belt === beltValue;
                return (
                  <Pressable
                    key={beltValue}
                    onPress={() => setBelt(beltValue)}
                    style={[styles.chip, active ? styles.chipActive : null]}
                  >
                    <Text style={[styles.chipLabel, active ? styles.chipLabelActive : null]}>
                      {beltValue.toUpperCase()}
                    </Text>
                  </Pressable>
                );
              })}
            </View>
            <Text style={styles.item}>XP total: {xpTotal}</Text>
            <Text style={styles.item}>Coins: {coins}</Text>
            <Text style={styles.item}>Streak: {streak} dias</Text>
            <Text style={styles.item}>Tipo de usuario: {role === 'teacher' ? 'Profesor' : 'Alumno'}</Text>
            <Pressable disabled={saveState === 'saving'} onPress={() => void saveProfile()} style={styles.button}>
              {saveState === 'saving' ? (
                <ActivityIndicator color="#111827" />
              ) : (
                <Text style={styles.buttonLabel}>Guardar perfil</Text>
              )}
            </Pressable>
            {saveState === 'saved' ? <Text style={styles.success}>Perfil actualizado.</Text> : null}
          </>
        )}
        {profileStatus ? <Text style={styles.error}>{profileStatus}</Text> : null}
      </SectionCard>

      <SectionCard title="Kids Area" subtitle="Educacion y habitos" rightLabel="Activo">
        <Text style={styles.item}>Modo clase: objetivos cortos y foco</Text>
        <Text style={styles.item}>Validacion de progreso por coach</Text>
        <Text style={styles.item}>Privacidad reforzada para menores</Text>
      </SectionCard>

      {role === 'teacher' ? (
        <SectionCard title="Base de Ensenanza" subtitle="Herramienta de profesor" rightLabel="Profesor">
          <Text style={styles.item}>Recursos activos: {teacherResourcesCount}</Text>
          <Text style={styles.item}>Puedes guardar planes, tecnicas y secuencias por clase.</Text>
          <Text style={styles.item}>La validacion de logs y resultados requiere rol profesor.</Text>
        </SectionCard>
      ) : null}

      <SectionCard title="Backend Status" subtitle="Supabase connectivity">
        <View style={styles.statusRow}>
          <View style={[styles.dot, dotStyle(connectivity)]} />
          <Text style={styles.item}>{connectivityLabel(connectivity)}</Text>
        </View>
        <Pressable style={styles.button} onPress={() => void refreshConnectivity()}>
          <Text style={styles.buttonLabel}>Reintentar</Text>
        </Pressable>
        {authEnabled ? (
          <Pressable
            style={[styles.button, styles.secondaryButton]}
            onPress={() => {
              void signOut();
            }}
          >
            <Text style={[styles.buttonLabel, styles.secondaryButtonLabel]}>Cerrar sesion</Text>
          </Pressable>
        ) : null}
      </SectionCard>
    </ScreenContainer>
  );
}

function connectivityLabel(state: ConnectivityState): string {
  switch (state) {
    case 'loading':
      return 'Comprobando conexion...';
    case 'ok':
      return 'Supabase conectado';
    case 'missing_env':
      return 'Falta configurar EXPO_PUBLIC_SUPABASE_URL/ANON_KEY';
    default:
      return 'Error al conectar con Supabase';
  }
}

function dotStyle(state: ConnectivityState) {
  if (state === 'ok') {
    return { backgroundColor: AppTheme.colors.success };
  }
  if (state === 'loading') {
    return { backgroundColor: AppTheme.colors.warning };
  }
  return { backgroundColor: AppTheme.colors.danger };
}

const styles = StyleSheet.create({
  item: {
    color: AppTheme.colors.text,
    fontSize: 14,
    lineHeight: 20,
  },
  input: {
    backgroundColor: AppTheme.colors.surfaceAlt,
    borderColor: AppTheme.colors.border,
    borderRadius: AppTheme.radius.md,
    borderWidth: 1,
    color: AppTheme.colors.text,
    fontSize: 14,
    paddingHorizontal: AppTheme.spacing.md,
    paddingVertical: 10,
  },
  chips: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    gap: AppTheme.spacing.xs,
  },
  chip: {
    borderColor: AppTheme.colors.border,
    borderRadius: 999,
    borderWidth: 1,
    paddingHorizontal: AppTheme.spacing.sm,
    paddingVertical: 6,
  },
  chipActive: {
    backgroundColor: AppTheme.colors.primary,
    borderColor: AppTheme.colors.primary,
  },
  chipLabel: {
    color: AppTheme.colors.text,
    fontSize: 12,
    fontWeight: '700',
  },
  chipLabelActive: {
    color: '#111827',
  },
  statusRow: {
    alignItems: 'center',
    flexDirection: 'row',
    gap: AppTheme.spacing.sm,
  },
  dot: {
    borderRadius: 999,
    height: 10,
    width: 10,
  },
  button: {
    alignSelf: 'flex-start',
    backgroundColor: AppTheme.colors.primary,
    borderRadius: AppTheme.radius.md,
    marginTop: AppTheme.spacing.sm,
    paddingHorizontal: AppTheme.spacing.md,
    paddingVertical: AppTheme.spacing.sm,
  },
  buttonLabel: {
    color: '#111827',
    fontSize: 13,
    fontWeight: '700',
  },
  secondaryButton: {
    backgroundColor: AppTheme.colors.surfaceAlt,
    borderColor: AppTheme.colors.border,
    borderWidth: 1,
  },
  secondaryButtonLabel: {
    color: AppTheme.colors.text,
  },
  success: {
    color: AppTheme.colors.success,
    fontSize: 13,
  },
  error: {
    color: AppTheme.colors.danger,
    fontSize: 13,
  },
});
