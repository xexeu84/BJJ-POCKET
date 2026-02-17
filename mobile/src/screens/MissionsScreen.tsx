import { useCallback, useEffect, useMemo, useState } from 'react';
import { ActivityIndicator, Pressable, StyleSheet, Text } from 'react-native';

import { ScreenContainer } from '../components/ScreenContainer';
import { SectionCard } from '../components/SectionCard';
import { getActiveMissions, getMyMissionProgress } from '../services/api';
import { AppTheme } from '../theme/appTheme';
import { Mission, UserMissionProgress } from '../types/domain';

export function MissionsScreen() {
  const [loading, setLoading] = useState(true);
  const [missions, setMissions] = useState<Mission[]>([]);
  const [progressRows, setProgressRows] = useState<UserMissionProgress[]>([]);
  const [error, setError] = useState('');

  const daily = useMemo(
    () => missions.filter((mission) => mission.frequency === 'daily'),
    [missions],
  );
  const weekly = useMemo(
    () => missions.filter((mission) => mission.frequency === 'weekly'),
    [missions],
  );

  const loadMissions = useCallback(async () => {
    try {
      setLoading(true);
      setError('');
      const [missionData, progressData] = await Promise.all([getActiveMissions(), getMyMissionProgress()]);
      setMissions(missionData);
      setProgressRows(progressData);
    } catch (loadError) {
      setError(loadError instanceof Error ? loadError.message : 'No se pudieron cargar las misiones.');
    } finally {
      setLoading(false);
    }
  }, []);

  const progressByMissionId = useMemo(
    () =>
      progressRows.reduce<Record<string, UserMissionProgress>>((acc, row) => {
        const existing = acc[row.mission.id];
        if (!existing || existing.period_start < row.period_start) {
          acc[row.mission.id] = row;
        }
        return acc;
      }, {}),
    [progressRows],
  );

  useEffect(() => {
    void loadMissions();
  }, [loadMissions]);

  return (
    <ScreenContainer
      title="Misiones"
      subtitle="Completalas cada dia para subir nivel y sostener tu racha."
    >
      <SectionCard title="Misiones Diarias" subtitle="Hoy" rightLabel={loading ? 'Cargando' : `${daily.length}`}>
        {loading ? (
          <ActivityIndicator color={AppTheme.colors.primary} />
        ) : (
          <>
            <Pressable style={styles.refreshButton} onPress={() => void loadMissions()}>
              <Text style={styles.refreshButtonLabel}>Refrescar</Text>
            </Pressable>
            {daily.map((mission) => (
              <MissionLine key={mission.id} mission={mission} progress={progressByMissionId[mission.id]} />
            ))}
            {daily.length === 0 ? <Text style={styles.item}>No hay misiones diarias activas.</Text> : null}
          </>
        )}
      </SectionCard>

      <SectionCard title="Misiones Kids" subtitle="Area educativa infantil" rightLabel="Core">
        <Text style={styles.item}>[ ] 5 minutos de foco en instrucciones</Text>
        <Text style={styles.item}>[ ] Completar calentamiento sin distracciones</Text>
        <Text style={styles.item}>[ ] Demostrar respeto y trabajo en equipo</Text>
      </SectionCard>

      <SectionCard title="Mision Semanal" subtitle="Constancia" rightLabel={loading ? 'Cargando' : `${weekly.length}`}>
        {loading ? (
          <ActivityIndicator color={AppTheme.colors.primary} />
        ) : (
          <>
            {weekly.map((mission) => (
              <MissionLine key={mission.id} mission={mission} progress={progressByMissionId[mission.id]} />
            ))}
            {weekly.length === 0 ? <Text style={styles.item}>No hay misiones semanales activas.</Text> : null}
          </>
        )}
        {error ? <Text style={styles.errorText}>{error}</Text> : null}
      </SectionCard>
    </ScreenContainer>
  );
}

function MissionLine({ mission, progress }: { mission: Mission; progress?: UserMissionProgress }) {
  const progressValue = progress?.progress_count ?? 0;
  const progressLabel = `${Math.min(progressValue, mission.target_count)}/${mission.target_count}`;
  const stateLabel = progress?.is_completed ? 'completada' : 'en progreso';

  return (
    <>
      <Text style={styles.item}>
        {mission.title} | Progreso: {progressLabel} | Estado: {stateLabel}
      </Text>
      <Text style={styles.itemSub}>
        Recompensa: +{mission.xp_reward} XP | +{mission.coin_reward} coins
      </Text>
    </>
  );
}

const styles = StyleSheet.create({
  item: {
    color: AppTheme.colors.text,
    fontSize: 14,
    lineHeight: 20,
  },
  itemSub: {
    color: AppTheme.colors.textMuted,
    fontSize: 12,
    marginBottom: AppTheme.spacing.xs,
  },
  errorText: {
    color: AppTheme.colors.danger,
    fontSize: 13,
    marginTop: AppTheme.spacing.xs,
  },
  refreshButton: {
    alignSelf: 'flex-start',
    borderColor: AppTheme.colors.border,
    borderRadius: AppTheme.radius.md,
    borderWidth: 1,
    marginBottom: AppTheme.spacing.xs,
    paddingHorizontal: AppTheme.spacing.md,
    paddingVertical: 8,
  },
  refreshButtonLabel: {
    color: AppTheme.colors.text,
    fontSize: 12,
    fontWeight: '700',
  },
});
