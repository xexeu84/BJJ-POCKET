import { useCallback, useEffect, useState } from 'react';
import { ActivityIndicator, Pressable, StyleSheet, Text, TextInput, View } from 'react-native';

import { ScreenContainer } from '../components/ScreenContainer';
import { SectionCard } from '../components/SectionCard';
import {
  coachValidateKidsClassLog,
  getMyKidsClassLogs,
  submitKidsClassLog,
} from '../services/api';
import { AppTheme } from '../theme/appTheme';
import { KidsClassLog } from '../types/domain';

export function KidsScreen() {
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [validating, setValidating] = useState(false);
  const [focusMinutes, setFocusMinutes] = useState(5);
  const [warmupCompleted, setWarmupCompleted] = useState(true);
  const [teamworkCompleted, setTeamworkCompleted] = useState(true);
  const [respectCompleted, setRespectCompleted] = useState(true);
  const [note, setNote] = useState('');
  const [coachLogId, setCoachLogId] = useState('');
  const [logs, setLogs] = useState<KidsClassLog[]>([]);
  const [message, setMessage] = useState('');
  const [error, setError] = useState('');

  const loadKidsLogs = useCallback(async () => {
    try {
      setLoading(true);
      setError('');
      const rows = await getMyKidsClassLogs();
      setLogs(rows);
    } catch (loadError) {
      setError(loadError instanceof Error ? loadError.message : 'No se pudo cargar el historial kids.');
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    void loadKidsLogs();
  }, [loadKidsLogs]);

  const onSubmitClassLog = useCallback(async () => {
    try {
      setSaving(true);
      setError('');
      setMessage('');
      await submitKidsClassLog({
        focusMinutes,
        note: note.trim() || undefined,
        respectCompleted,
        teamworkCompleted,
        warmupCompleted,
      });
      setMessage('Clase kids registrada. Sigue con constancia.');
      await loadKidsLogs();
    } catch (submitError) {
      setError(submitError instanceof Error ? submitError.message : 'No se pudo registrar la clase kids.');
    } finally {
      setSaving(false);
    }
  }, [focusMinutes, loadKidsLogs, note, respectCompleted, teamworkCompleted, warmupCompleted]);

  const onCoachValidate = useCallback(
    async (validate: boolean) => {
      const logId = coachLogId.trim();
      if (!logId) {
        setError('Ingresa un log id para validar.');
        return;
      }

      try {
        setValidating(true);
        setError('');
        setMessage('');
        await coachValidateKidsClassLog(logId, validate, validate ? 'Coach validation' : 'Coach reset');
        setMessage(validate ? 'Log validado por coach.' : 'Log marcado como no validado.');
        await loadKidsLogs();
      } catch (validationError) {
        setError(validationError instanceof Error ? validationError.message : 'No se pudo actualizar validacion.');
      } finally {
        setValidating(false);
      }
    },
    [coachLogId, loadKidsLogs],
  );

  return (
    <ScreenContainer
      title="Kids Mode"
      subtitle="Modo de clase infantil para foco, disciplina y trabajo en equipo."
    >
      <SectionCard title="Clase de Hoy" subtitle="Registrar progreso kids" rightLabel="+XP">
        <View style={styles.counterRow}>
          <Text style={styles.label}>Foco (minutos)</Text>
          <View style={styles.counterActions}>
            <Pressable onPress={() => setFocusMinutes((prev) => Math.max(0, prev - 1))} style={styles.counterButton}>
              <Text style={styles.counterButtonLabel}>-</Text>
            </Pressable>
            <Text style={styles.counterValue}>{focusMinutes}</Text>
            <Pressable onPress={() => setFocusMinutes((prev) => Math.min(120, prev + 1))} style={styles.counterButton}>
              <Text style={styles.counterButtonLabel}>+</Text>
            </Pressable>
          </View>
        </View>

        <View style={styles.chips}>
          <ToggleChip
            active={warmupCompleted}
            label="Warmup"
            onPress={() => setWarmupCompleted((prev) => !prev)}
          />
          <ToggleChip
            active={teamworkCompleted}
            label="Teamwork"
            onPress={() => setTeamworkCompleted((prev) => !prev)}
          />
          <ToggleChip
            active={respectCompleted}
            label="Respect"
            onPress={() => setRespectCompleted((prev) => !prev)}
          />
        </View>

        <TextInput
          multiline
          onChangeText={setNote}
          placeholder="Nota breve de clase"
          placeholderTextColor={AppTheme.colors.textMuted}
          style={styles.input}
          value={note}
        />

        <Pressable disabled={saving} onPress={() => void onSubmitClassLog()} style={styles.primaryButton}>
          {saving ? (
            <ActivityIndicator color="#111827" />
          ) : (
            <Text style={styles.primaryButtonLabel}>Registrar clase kids</Text>
          )}
        </Pressable>
      </SectionCard>

      <SectionCard title="Coach Tools (beta)" subtitle="Validacion manual por log id">
        <TextInput
          autoCapitalize="none"
          onChangeText={setCoachLogId}
          placeholder="Pega log id"
          placeholderTextColor={AppTheme.colors.textMuted}
          style={styles.input}
          value={coachLogId}
        />
        <View style={styles.toolbar}>
          <Pressable disabled={validating} onPress={() => void onCoachValidate(true)} style={styles.secondaryButton}>
            <Text style={styles.secondaryButtonLabel}>Validar</Text>
          </Pressable>
          <Pressable disabled={validating} onPress={() => void onCoachValidate(false)} style={styles.secondaryButton}>
            <Text style={styles.secondaryButtonLabel}>No validar</Text>
          </Pressable>
        </View>
      </SectionCard>

      <SectionCard title="Historial Kids" subtitle="Ultimas clases registradas" rightLabel={loading ? 'Cargando' : `${logs.length}`}>
        {loading ? (
          <ActivityIndicator color={AppTheme.colors.primary} />
        ) : (
          <>
            <Pressable onPress={() => void loadKidsLogs()} style={styles.refreshButton}>
              <Text style={styles.refreshButtonLabel}>Refrescar</Text>
            </Pressable>
            {logs.map((log) => (
              <View key={log.id} style={styles.logRow}>
                <Text style={styles.logTitle}>
                  {log.class_day} | foco {log.focus_minutes} min | {log.is_validated ? 'validada' : 'pendiente'}
                </Text>
                <Text style={styles.logMeta}>
                  Warmup {boolToYesNo(log.warmup_completed)} | Teamwork {boolToYesNo(log.teamwork_completed)} |
                  Respect {boolToYesNo(log.respect_completed)}
                </Text>
                <Text style={styles.logMeta}>log id: {log.id}</Text>
              </View>
            ))}
            {logs.length === 0 ? <Text style={styles.logMeta}>Sin logs kids registrados.</Text> : null}
          </>
        )}
        {message ? <Text style={styles.success}>{message}</Text> : null}
        {error ? <Text style={styles.error}>{error}</Text> : null}
      </SectionCard>
    </ScreenContainer>
  );
}

function ToggleChip({ label, active, onPress }: { label: string; active: boolean; onPress: () => void }) {
  return (
    <Pressable onPress={onPress} style={[styles.chip, active ? styles.chipActive : null]}>
      <Text style={[styles.chipLabel, active ? styles.chipLabelActive : null]}>
        {label}: {active ? 'OK' : 'No'}
      </Text>
    </Pressable>
  );
}

function boolToYesNo(value: boolean): string {
  return value ? 'si' : 'no';
}

const styles = StyleSheet.create({
  label: {
    color: AppTheme.colors.text,
    fontSize: 14,
    fontWeight: '700',
  },
  counterRow: {
    alignItems: 'center',
    flexDirection: 'row',
    justifyContent: 'space-between',
  },
  counterActions: {
    alignItems: 'center',
    flexDirection: 'row',
    gap: AppTheme.spacing.sm,
  },
  counterButton: {
    alignItems: 'center',
    borderColor: AppTheme.colors.border,
    borderRadius: AppTheme.radius.sm,
    borderWidth: 1,
    justifyContent: 'center',
    minHeight: 30,
    minWidth: 30,
  },
  counterButtonLabel: {
    color: AppTheme.colors.text,
    fontSize: 18,
    fontWeight: '700',
  },
  counterValue: {
    color: AppTheme.colors.primary,
    fontSize: 16,
    fontWeight: '800',
    minWidth: 28,
    textAlign: 'center',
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
  toolbar: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    gap: AppTheme.spacing.xs,
  },
  secondaryButton: {
    alignItems: 'center',
    backgroundColor: AppTheme.colors.surfaceAlt,
    borderColor: AppTheme.colors.border,
    borderRadius: AppTheme.radius.md,
    borderWidth: 1,
    justifyContent: 'center',
    minHeight: 36,
    paddingHorizontal: AppTheme.spacing.md,
  },
  secondaryButtonLabel: {
    color: AppTheme.colors.text,
    fontSize: 12,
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
  logRow: {
    borderBottomColor: AppTheme.colors.border,
    borderBottomWidth: 1,
    gap: 2,
    paddingVertical: AppTheme.spacing.xs,
  },
  logTitle: {
    color: AppTheme.colors.text,
    fontSize: 13,
    fontWeight: '700',
  },
  logMeta: {
    color: AppTheme.colors.textMuted,
    fontSize: 12,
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
