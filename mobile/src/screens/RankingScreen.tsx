import { useCallback, useEffect, useMemo, useState } from 'react';
import { ActivityIndicator, Pressable, StyleSheet, Text, View } from 'react-native';

import { ScreenContainer } from '../components/ScreenContainer';
import { SectionCard } from '../components/SectionCard';
import { getProfilesByIds, getWeeklyRanking } from '../services/api';
import { AppTheme } from '../theme/appTheme';
import { WeeklyRankingEntry } from '../types/domain';

export function RankingScreen() {
  const [loading, setLoading] = useState(true);
  const [cityRanking, setCityRanking] = useState<WeeklyRankingEntry[]>([]);
  const [globalRanking, setGlobalRanking] = useState<WeeklyRankingEntry[]>([]);
  const [nameByUserId, setNameByUserId] = useState<Record<string, string>>({});
  const [error, setError] = useState('');

  const cityFilter = 'San Diego';

  const loadRanking = useCallback(async () => {
    try {
      setLoading(true);
      setError('');

      const [cityData, globalData] = await Promise.all([
        getWeeklyRanking('city', cityFilter),
        getWeeklyRanking('global'),
      ]);

      setCityRanking(cityData);
      setGlobalRanking(globalData);

      const userIds = Array.from(new Set([...cityData, ...globalData].map((entry) => entry.user_id)));
      const profiles = await getProfilesByIds(userIds);
      const nextNameMap = profiles.reduce<Record<string, string>>((acc, item) => {
        acc[item.id] = item.display_name;
        return acc;
      }, {});
      setNameByUserId(nextNameMap);
    } catch (loadError) {
      setError(loadError instanceof Error ? loadError.message : 'No se pudo cargar el ranking.');
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    void loadRanking();
  }, [loadRanking]);

  const topCity = useMemo(() => cityRanking.slice(0, 10), [cityRanking]);
  const topGlobal = useMemo(() => globalRanking.slice(0, 10), [globalRanking]);

  return (
    <ScreenContainer
      title="Ranking Semanal"
      subtitle="Compite por ciudad y global. Reinicio cada semana."
    >
      <SectionCard title={`Ciudad: ${cityFilter}`} subtitle="Top" rightLabel={loading ? 'Cargando' : `${topCity.length}`}>
        {loading ? (
          <ActivityIndicator color={AppTheme.colors.primary} />
        ) : (
          <>
            <Pressable style={styles.refreshButton} onPress={() => void loadRanking()}>
              <Text style={styles.refreshButtonLabel}>Refrescar</Text>
            </Pressable>
            {topCity.map((entry) => (
              <RankRow
                key={`${entry.scope}-${entry.user_id}`}
                name={nameByUserId[entry.user_id] ?? `Athlete ${entry.user_id.slice(0, 8)}`}
                points={entry.xp_points}
                position={entry.position}
              />
            ))}
            {topCity.length === 0 ? <Text style={styles.emptyText}>Sin datos de ranking en ciudad.</Text> : null}
          </>
        )}
      </SectionCard>

      <SectionCard title="Global" subtitle="Top" rightLabel={loading ? 'Cargando' : `${topGlobal.length}`}>
        {loading ? (
          <ActivityIndicator color={AppTheme.colors.primary} />
        ) : (
          <>
            {topGlobal.map((entry) => (
              <RankRow
                key={`${entry.scope}-${entry.user_id}`}
                name={nameByUserId[entry.user_id] ?? `Athlete ${entry.user_id.slice(0, 8)}`}
                points={entry.xp_points}
                position={entry.position}
              />
            ))}
            {topGlobal.length === 0 ? <Text style={styles.emptyText}>Sin datos de ranking global.</Text> : null}
            {error ? <Text style={styles.errorText}>{error}</Text> : null}
          </>
        )}
      </SectionCard>
    </ScreenContainer>
  );
}

function RankRow({ position, name, points }: { position: number; name: string; points: number }) {
  return (
    <View style={styles.row}>
      <Text style={styles.position}>#{position}</Text>
      <Text style={styles.name}>{name}</Text>
      <Text style={styles.points}>{points} XP</Text>
    </View>
  );
}

const styles = StyleSheet.create({
  row: {
    alignItems: 'center',
    flexDirection: 'row',
    gap: AppTheme.spacing.sm,
    paddingVertical: 4,
  },
  position: {
    color: AppTheme.colors.primary,
    fontSize: 14,
    fontWeight: '800',
    width: 28,
  },
  name: {
    color: AppTheme.colors.text,
    flex: 1,
    fontSize: 14,
    fontWeight: '600',
  },
  points: {
    color: AppTheme.colors.accent,
    fontSize: 13,
    fontWeight: '700',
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
  emptyText: {
    color: AppTheme.colors.textMuted,
    fontSize: 13,
  },
  errorText: {
    color: AppTheme.colors.danger,
    fontSize: 13,
    marginTop: AppTheme.spacing.xs,
  },
});
