import { useCallback, useEffect, useMemo, useState } from 'react';
import { ActivityIndicator, Pressable, StyleSheet, Text, TextInput, View } from 'react-native';

import { ScreenContainer } from '../components/ScreenContainer';
import { SectionCard } from '../components/SectionCard';
import {
  getChampionships,
  getMyCollectibleCards,
  getMyOpenMatStreak,
  getMyPendingOpenMatLosses,
  submitChampionshipResult,
} from '../services/api';
import { AppTheme } from '../theme/appTheme';
import { Championship, CollectibleCard } from '../types/domain';

export function CardsScreen() {
  const [loading, setLoading] = useState(true);
  const [submitting, setSubmitting] = useState(false);
  const [cards, setCards] = useState<CollectibleCard[]>([]);
  const [championships, setChampionships] = useState<Championship[]>([]);
  const [selectedChampionshipId, setSelectedChampionshipId] = useState<string | null>(null);
  const [division, setDivision] = useState('Adulto -76kg');
  const [championshipNote, setChampionshipNote] = useState('');
  const [currentStreak, setCurrentStreak] = useState(0);
  const [bestStreak, setBestStreak] = useState(0);
  const [pendingLosses, setPendingLosses] = useState(0);
  const [message, setMessage] = useState('');
  const [error, setError] = useState('');

  const loadCardsData = useCallback(async () => {
    try {
      setLoading(true);
      setError('');
      const [cardsData, streakData, championshipsData, pendingLossData] = await Promise.all([
        getMyCollectibleCards(),
        getMyOpenMatStreak(),
        getChampionships(),
        getMyPendingOpenMatLosses(),
      ]);

      setCards(cardsData);
      setCurrentStreak(streakData?.current_win_streak ?? 0);
      setBestStreak(streakData?.best_win_streak ?? 0);
      setChampionships(championshipsData);
      setSelectedChampionshipId((prev) => prev ?? championshipsData[0]?.id ?? null);
      setPendingLosses(pendingLossData.length);
    } catch (loadError) {
      setError(loadError instanceof Error ? loadError.message : 'No se pudo cargar el modo cartas.');
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    void loadCardsData();
  }, [loadCardsData]);

  const selectedChampionship = useMemo(
    () => championships.find((item) => item.id === selectedChampionshipId) ?? null,
    [championships, selectedChampionshipId],
  );

  const onSubmitChampionshipWin = useCallback(async () => {
    if (!selectedChampionshipId) {
      setError('Selecciona un campeonato.');
      return;
    }

    try {
      setSubmitting(true);
      setError('');
      setMessage('');
      await submitChampionshipResult({
        championshipId: selectedChampionshipId,
        division: division.trim() || undefined,
        note: championshipNote.trim() || undefined,
        position: 1,
      });
      setMessage('Resultado reportado. Espera validacion para mintear carta.');
      await loadCardsData();
    } catch (submitError) {
      setError(submitError instanceof Error ? submitError.message : 'No se pudo reportar resultado.');
    } finally {
      setSubmitting(false);
    }
  }, [selectedChampionshipId, division, championshipNote, loadCardsData]);

  return (
    <ScreenContainer
      title="Cartas"
      subtitle="Coleccionables unicos por logros grandes, rachas invictas y campeonatos."
    >
      <SectionCard title="Estado de Progreso" subtitle="Open Mat streak + validaciones NFC" rightLabel="Live">
        <Text style={styles.stat}>Racha actual: {currentStreak}</Text>
        <Text style={styles.stat}>Mejor racha: {bestStreak}</Text>
        <Text style={styles.stat}>Derrotas pendientes de confirmar: {pendingLosses}</Text>
        <Text style={styles.meta}>
          La carta invicta se activa al llegar a 100 victorias confirmadas por NFC del perdedor.
        </Text>
      </SectionCard>

      <SectionCard title="Reportar Campeonato Ganado" subtitle="Posicion #1">
        <View style={styles.chips}>
          {championships.map((championship) => {
            const active = selectedChampionshipId === championship.id;
            return (
              <Pressable
                key={championship.id}
                onPress={() => setSelectedChampionshipId(championship.id)}
                style={[styles.chip, active ? styles.chipActive : null]}
              >
                <Text style={[styles.chipLabel, active ? styles.chipLabelActive : null]}>
                  {championship.name}
                </Text>
              </Pressable>
            );
          })}
        </View>
        {selectedChampionship ? (
          <Text style={styles.meta}>
            {selectedChampionship.organization} | {selectedChampionship.tier} | importancia{' '}
            {selectedChampionship.importance_score}
          </Text>
        ) : null}
        <TextInput
          onChangeText={setDivision}
          placeholder="Division"
          placeholderTextColor={AppTheme.colors.textMuted}
          style={styles.input}
          value={division}
        />
        <TextInput
          multiline
          onChangeText={setChampionshipNote}
          placeholder="Nota opcional"
          placeholderTextColor={AppTheme.colors.textMuted}
          style={styles.input}
          value={championshipNote}
        />
        <Pressable disabled={submitting} onPress={() => void onSubmitChampionshipWin()} style={styles.primaryButton}>
          {submitting ? (
            <ActivityIndicator color="#111827" />
          ) : (
            <Text style={styles.primaryButtonLabel}>Reportar victoria</Text>
          )}
        </Pressable>
      </SectionCard>

      <SectionCard title="Coleccion" subtitle="Tus cartas personalizadas" rightLabel={loading ? 'Cargando' : `${cards.length}`}>
        {loading ? (
          <ActivityIndicator color={AppTheme.colors.primary} />
        ) : (
          <>
            <Pressable onPress={() => void loadCardsData()} style={styles.refreshButton}>
              <Text style={styles.refreshButtonLabel}>Refrescar</Text>
            </Pressable>
            {cards.map((card) => (
              <View key={card.id} style={[styles.cardRow, rarityStyle(card.rarity)]}>
                <Text style={styles.cardTitle}>{card.title}</Text>
                <Text style={styles.cardRarity}>{card.rarity.toUpperCase()}</Text>
                <Text style={styles.meta}>{card.description ?? 'Sin descripcion'}</Text>
              </View>
            ))}
            {cards.length === 0 ? <Text style={styles.meta}>Aun no tienes cartas minteadas.</Text> : null}
          </>
        )}
        {message ? <Text style={styles.success}>{message}</Text> : null}
        {error ? <Text style={styles.error}>{error}</Text> : null}
      </SectionCard>
    </ScreenContainer>
  );
}

function rarityStyle(rarity: CollectibleCard['rarity']) {
  switch (rarity) {
    case 'mythic':
      return { borderColor: '#F97316' };
    case 'legendary':
      return { borderColor: '#EAB308' };
    case 'epic':
      return { borderColor: '#A855F7' };
    case 'rare':
      return { borderColor: '#38BDF8' };
    case 'uncommon':
      return { borderColor: '#22C55E' };
    default:
      return { borderColor: AppTheme.colors.border };
  }
}

const styles = StyleSheet.create({
  stat: {
    color: AppTheme.colors.text,
    fontSize: 14,
    fontWeight: '700',
  },
  meta: {
    color: AppTheme.colors.textMuted,
    fontSize: 12,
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
    fontWeight: '600',
  },
  chipLabelActive: {
    color: '#111827',
  },
  input: {
    backgroundColor: AppTheme.colors.surfaceAlt,
    borderColor: AppTheme.colors.border,
    borderRadius: AppTheme.radius.md,
    borderWidth: 1,
    color: AppTheme.colors.text,
    fontSize: 14,
    minHeight: 42,
    paddingHorizontal: AppTheme.spacing.md,
    paddingVertical: 10,
  },
  primaryButton: {
    alignItems: 'center',
    backgroundColor: AppTheme.colors.primary,
    borderRadius: AppTheme.radius.md,
    justifyContent: 'center',
    minHeight: 40,
    paddingHorizontal: AppTheme.spacing.md,
  },
  primaryButtonLabel: {
    color: '#111827',
    fontSize: 13,
    fontWeight: '800',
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
  cardRow: {
    backgroundColor: AppTheme.colors.surfaceAlt,
    borderRadius: AppTheme.radius.md,
    borderWidth: 1,
    gap: 2,
    padding: AppTheme.spacing.sm,
  },
  cardTitle: {
    color: AppTheme.colors.text,
    fontSize: 14,
    fontWeight: '800',
  },
  cardRarity: {
    color: AppTheme.colors.accent,
    fontSize: 12,
    fontWeight: '700',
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
