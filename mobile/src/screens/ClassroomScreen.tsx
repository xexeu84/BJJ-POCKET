import { useCallback, useEffect, useMemo, useState } from 'react';
import { ActivityIndicator, Pressable, StyleSheet, Text, TextInput, View } from 'react-native';

import { ScreenContainer } from '../components/ScreenContainer';
import { SectionCard } from '../components/SectionCard';
import {
  coachValidateTrainingClassLog,
  getAcademiesByCity,
  getMyDevelopmentSummary,
  getMyTrainingClassLogs,
  submitTrainingClassLog,
} from '../services/api';
import { AppTheme } from '../theme/appTheme';
import { Academy, DevelopmentSummary, TrainingClassLog, TrainingClassType } from '../types/domain';

const classTypes: TrainingClassType[] = [
  'gi',
  'nogi',
  'drills',
  'mobility',
  'strength',
  'kids',
  'openmat',
  'competition_class',
];

export function ClassroomScreen() {
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [validating, setValidating] = useState(false);
  const [academies, setAcademies] = useState<Academy[]>([]);
  const [selectedAcademyId, setSelectedAcademyId] = useState<string | null>(null);
  const [selectedClassType, setSelectedClassType] = useState<TrainingClassType>('gi');
  const [durationMinutes, setDurationMinutes] = useState(60);
  const [focusScore, setFocusScore] = useState(7);
  const [effortScore, setEffortScore] = useState(7);
  const [learningNote, setLearningNote] = useState('');
  const [coachLogId, setCoachLogId] = useState('');
  const [coachScore, setCoachScore] = useState(8);
  const [coachFeedback, setCoachFeedback] = useState('');
  const [logs, setLogs] = useState<TrainingClassLog[]>([]);
  const [summary, setSummary] = useState<DevelopmentSummary | null>(null);
  const [message, setMessage] = useState('');
  const [error, setError] = useState('');

  const loadClassroomData = useCallback(async () => {
    try {
      setLoading(true);
      setError('');
      const [academyRows, logRows, summaryRow] = await Promise.all([
        getAcademiesByCity('San Diego'),
        getMyTrainingClassLogs(),
        getMyDevelopmentSummary(),
      ]);
      setAcademies(academyRows);
      setSelectedAcademyId((prev) => prev ?? academyRows[0]?.id ?? null);
      setLogs(logRows);
      setSummary(summaryRow);
    } catch (loadError) {
      setError(loadError instanceof Error ? loadError.message : 'No se pudo cargar seguimiento de clases.');
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    void loadClassroomData();
  }, [loadClassroomData]);

  const qualityBadge = useMemo(() => {
    if (!summary) {
      return 'Sin datos';
    }
    if (summary.growth_score >= 85) {
      return 'Elite';
    }
    if (summary.growth_score >= 70) {
      return 'Avanzado';
    }
    if (summary.growth_score >= 50) {
      return 'Consistente';
    }
    return 'En desarrollo';
  }, [summary]);

  const onSubmitClassLog = useCallback(async () => {
    if (!selectedAcademyId) {
      setError('Selecciona academia para registrar clase.');
      return;
    }

    try {
      setSaving(true);
      setError('');
      setMessage('');
      await submitTrainingClassLog({
        academyId: selectedAcademyId,
        classType: selectedClassType,
        durationMinutes,
        effortScore,
        focusScore,
        learningNote: learningNote.trim() || undefined,
      });
      setMessage('Clase registrada. El seguimiento de desarrollo fue actualizado.');
      setLearningNote('');
      await loadClassroomData();
    } catch (submitError) {
      setError(submitError instanceof Error ? submitError.message : 'No se pudo registrar clase.');
    } finally {
      setSaving(false);
    }
  }, [
    durationMinutes,
    effortScore,
    focusScore,
    learningNote,
    loadClassroomData,
    selectedAcademyId,
    selectedClassType,
  ]);

  const onCoachValidate = useCallback(async () => {
    if (!coachLogId.trim()) {
      setError('Ingresa log id para validar.');
      return;
    }

    try {
      setValidating(true);
      setError('');
      setMessage('');
      await coachValidateTrainingClassLog({
        coachFeedback: coachFeedback.trim() || undefined,
        coachScore,
        logId: coachLogId.trim(),
        validate: true,
      });
      setMessage('Log de clase validado por coach.');
      setCoachLogId('');
      setCoachFeedback('');
      await loadClassroomData();
    } catch (validateError) {
      setError(validateError instanceof Error ? validateError.message : 'No se pudo validar log de clase.');
    } finally {
      setValidating(false);
    }
  }, [coachFeedback, coachLogId, coachScore, loadClassroomData]);

  return (
    <ScreenContainer
      title="Clase"
      subtitle="Seguimiento de clases y educacion para impulsar desarrollo real del usuario."
    >
      <SectionCard title="Desarrollo" subtitle="Resumen de progreso" rightLabel={qualityBadge}>
        {loading ? (
          <ActivityIndicator color={AppTheme.colors.primary} />
        ) : (
          <>
            <Text style={styles.stat}>Clases totales: {summary?.total_classes ?? 0}</Text>
            <Text style={styles.stat}>Minutos totales: {summary?.total_minutes ?? 0}</Text>
            <Text style={styles.stat}>Foco promedio: {summary?.avg_focus ?? 0}</Text>
            <Text style={styles.stat}>Esfuerzo promedio: {summary?.avg_effort ?? 0}</Text>
            <Text style={styles.stat}>Clases validadas coach: {summary?.validated_classes ?? 0}</Text>
            <Text style={styles.stat}>Score de desarrollo: {summary?.growth_score ?? 0}</Text>
          </>
        )}
      </SectionCard>

      <SectionCard title="Registrar Clase" subtitle="Autoseguimiento del atleta" rightLabel="Educacion">
        <View style={styles.chips}>
          {academies.map((academy) => {
            const active = selectedAcademyId === academy.id;
            return (
              <Pressable
                key={academy.id}
                onPress={() => setSelectedAcademyId(academy.id)}
                style={[styles.chip, active ? styles.chipActive : null]}
              >
                <Text style={[styles.chipLabel, active ? styles.chipLabelActive : null]}>{academy.name}</Text>
              </Pressable>
            );
          })}
        </View>

        <View style={styles.chips}>
          {classTypes.map((classType) => {
            const active = selectedClassType === classType;
            return (
              <Pressable
                key={classType}
                onPress={() => setSelectedClassType(classType)}
                style={[styles.chip, active ? styles.chipActive : null]}
              >
                <Text style={[styles.chipLabel, active ? styles.chipLabelActive : null]}>{classType}</Text>
              </Pressable>
            );
          })}
        </View>

        <CounterRow label="Duracion (min)" onDecrease={() => setDurationMinutes((v) => Math.max(15, v - 5))} onIncrease={() => setDurationMinutes((v) => Math.min(240, v + 5))} value={durationMinutes} />
        <CounterRow label="Foco (1-10)" onDecrease={() => setFocusScore((v) => Math.max(1, v - 1))} onIncrease={() => setFocusScore((v) => Math.min(10, v + 1))} value={focusScore} />
        <CounterRow label="Esfuerzo (1-10)" onDecrease={() => setEffortScore((v) => Math.max(1, v - 1))} onIncrease={() => setEffortScore((v) => Math.min(10, v + 1))} value={effortScore} />

        <TextInput
          multiline
          onChangeText={setLearningNote}
          placeholder="Aprendizaje principal de hoy"
          placeholderTextColor={AppTheme.colors.textMuted}
          style={styles.input}
          value={learningNote}
        />
        <Pressable disabled={saving} onPress={() => void onSubmitClassLog()} style={styles.primaryButton}>
          {saving ? (
            <ActivityIndicator color="#111827" />
          ) : (
            <Text style={styles.primaryButtonLabel}>Guardar seguimiento</Text>
          )}
        </Pressable>
      </SectionCard>

      <SectionCard title="Coach Feedback" subtitle="Validacion educativa">
        <TextInput
          autoCapitalize="none"
          onChangeText={setCoachLogId}
          placeholder="log id de clase"
          placeholderTextColor={AppTheme.colors.textMuted}
          style={styles.input}
          value={coachLogId}
        />
        <CounterRow label="Coach score" onDecrease={() => setCoachScore((v) => Math.max(1, v - 1))} onIncrease={() => setCoachScore((v) => Math.min(10, v + 1))} value={coachScore} />
        <TextInput
          multiline
          onChangeText={setCoachFeedback}
          placeholder="Feedback educativo del coach"
          placeholderTextColor={AppTheme.colors.textMuted}
          style={styles.input}
          value={coachFeedback}
        />
        <Pressable disabled={validating} onPress={() => void onCoachValidate()} style={styles.secondaryButton}>
          {validating ? (
            <ActivityIndicator color={AppTheme.colors.text} />
          ) : (
            <Text style={styles.secondaryButtonLabel}>Validar clase</Text>
          )}
        </Pressable>
      </SectionCard>

      <SectionCard title="Historial de Clases" subtitle="Evolucion reciente" rightLabel={loading ? 'Cargando' : `${logs.length}`}>
        <Pressable onPress={() => void loadClassroomData()} style={styles.refreshButton}>
          <Text style={styles.refreshButtonLabel}>Refrescar</Text>
        </Pressable>
        {loading ? (
          <ActivityIndicator color={AppTheme.colors.primary} />
        ) : (
          <>
            {logs.map((log) => (
              <View key={log.id} style={styles.logRow}>
                <Text style={styles.logTitle}>
                  {log.class_day} | {log.class_type} | {log.duration_minutes} min
                </Text>
                <Text style={styles.logMeta}>
                  foco {log.focus_score} | esfuerzo {log.effort_score} |{' '}
                  {log.validated_by_coach ? 'validada' : 'pendiente'}
                </Text>
                {log.learning_note ? <Text style={styles.logMeta}>aprendizaje: {log.learning_note}</Text> : null}
                {log.coach_feedback ? <Text style={styles.logMeta}>coach: {log.coach_feedback}</Text> : null}
                <Text style={styles.logMeta}>id: {log.id}</Text>
              </View>
            ))}
            {logs.length === 0 ? <Text style={styles.logMeta}>Aun no hay clases registradas.</Text> : null}
          </>
        )}
        {message ? <Text style={styles.success}>{message}</Text> : null}
        {error ? <Text style={styles.error}>{error}</Text> : null}
      </SectionCard>
    </ScreenContainer>
  );
}

function CounterRow({
  label,
  value,
  onDecrease,
  onIncrease,
}: {
  label: string;
  value: number;
  onDecrease: () => void;
  onIncrease: () => void;
}) {
  return (
    <View style={styles.counterRow}>
      <Text style={styles.label}>{label}</Text>
      <View style={styles.counterActions}>
        <Pressable onPress={onDecrease} style={styles.counterButton}>
          <Text style={styles.counterButtonLabel}>-</Text>
        </Pressable>
        <Text style={styles.counterValue}>{value}</Text>
        <Pressable onPress={onIncrease} style={styles.counterButton}>
          <Text style={styles.counterButtonLabel}>+</Text>
        </Pressable>
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  stat: {
    color: AppTheme.colors.text,
    fontSize: 14,
    fontWeight: '700',
  },
  label: {
    color: AppTheme.colors.text,
    fontSize: 13,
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
    minHeight: 28,
    minWidth: 28,
  },
  counterButtonLabel: {
    color: AppTheme.colors.text,
    fontSize: 16,
    fontWeight: '700',
  },
  counterValue: {
    color: AppTheme.colors.primary,
    fontSize: 16,
    fontWeight: '800',
    minWidth: 24,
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
  secondaryButton: {
    alignItems: 'center',
    backgroundColor: AppTheme.colors.surfaceAlt,
    borderColor: AppTheme.colors.border,
    borderRadius: AppTheme.radius.md,
    borderWidth: 1,
    justifyContent: 'center',
    minHeight: 40,
    paddingHorizontal: AppTheme.spacing.md,
  },
  secondaryButtonLabel: {
    color: AppTheme.colors.text,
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
