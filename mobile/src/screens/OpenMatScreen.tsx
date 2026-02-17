import { useCallback, useEffect, useState } from 'react';
import { ActivityIndicator, Pressable, StyleSheet, Text, TextInput, View } from 'react-native';

import { ScreenContainer } from '../components/ScreenContainer';
import { SectionCard } from '../components/SectionCard';
import {
  confirmOpenMatMatchResult,
  createOpenMatSession,
  getAcademiesByCity,
  getCurrentUserId,
  getMyPendingOpenMatLosses,
  getOpenMatAttendees,
  getMyOpenMatStatuses,
  getUpcomingOpenMatSessions,
  rpcHostMarkOpenMatAttendance,
  rpcJoinOpenMat,
  rpcLeaveOpenMat,
  submitOpenMatMatchResult,
} from '../services/api';
import { AppTheme } from '../theme/appTheme';
import {
  Academy,
  OpenMatAttendanceStatus,
  OpenMatAttendee,
  OpenMatMatch,
  OpenMatSession,
} from '../types/domain';

export function OpenMatScreen() {
  const [loading, setLoading] = useState(true);
  const [busySessionId, setBusySessionId] = useState<string | null>(null);
  const [creating, setCreating] = useState(false);
  const [submittingMatch, setSubmittingMatch] = useState(false);
  const [confirmingMatchId, setConfirmingMatchId] = useState<string | null>(null);
  const [busyAttendanceKey, setBusyAttendanceKey] = useState<string | null>(null);
  const [loadingAttendeesSessionId, setLoadingAttendeesSessionId] = useState<string | null>(null);
  const [expandedSessionId, setExpandedSessionId] = useState<string | null>(null);
  const [currentUserId, setCurrentUserId] = useState<string | null>(null);
  const [sessions, setSessions] = useState<OpenMatSession[]>([]);
  const [pendingLosses, setPendingLosses] = useState<OpenMatMatch[]>([]);
  const [academies, setAcademies] = useState<Academy[]>([]);
  const [attendeesBySession, setAttendeesBySession] = useState<Record<string, OpenMatAttendee[]>>({});
  const [confirmNfcByMatchId, setConfirmNfcByMatchId] = useState<Record<string, string>>({});
  const [selectedAcademyId, setSelectedAcademyId] = useState<string | null>(null);
  const [matchSessionId, setMatchSessionId] = useState<string | null>(null);
  const [matchLoserUserId, setMatchLoserUserId] = useState('');
  const [winnerNfcToken, setWinnerNfcToken] = useState('');
  const [loserNfcToken, setLoserNfcToken] = useState('');
  const [matchNote, setMatchNote] = useState('');
  const [title, setTitle] = useState('Open Mat Comunitario');
  const [statusBySession, setStatusBySession] = useState<Record<string, OpenMatAttendanceStatus>>({});
  const [message, setMessage] = useState('');
  const [error, setError] = useState('');

  const loadOpenMat = useCallback(async () => {
    try {
      setLoading(true);
      setError('');
      const [sessionData, myStatuses, academyData, userId, pendingLossData] = await Promise.all([
        getUpcomingOpenMatSessions(),
        getMyOpenMatStatuses(),
        getAcademiesByCity('San Diego'),
        getCurrentUserId(),
        getMyPendingOpenMatLosses(),
      ]);
      setSessions(sessionData);
      setStatusBySession(myStatuses);
      setAcademies(academyData);
      setSelectedAcademyId((prev) => prev ?? academyData[0]?.id ?? null);
      setMatchSessionId((prev) => prev ?? sessionData[0]?.id ?? null);
      setCurrentUserId(userId);
      setPendingLosses(pendingLossData);
    } catch (loadError) {
      setError(loadError instanceof Error ? loadError.message : 'No se pudo cargar Open Mat.');
    } finally {
      setLoading(false);
    }
  }, []);

  const loadAttendees = useCallback(async (sessionId: string) => {
    try {
      setLoadingAttendeesSessionId(sessionId);
      const rows = await getOpenMatAttendees(sessionId);
      setAttendeesBySession((prev) => ({ ...prev, [sessionId]: rows }));
    } catch (loadError) {
      setError(loadError instanceof Error ? loadError.message : 'No se pudo cargar asistentes.');
    } finally {
      setLoadingAttendeesSessionId(null);
    }
  }, []);

  const onJoin = useCallback(async (sessionId: string) => {
    try {
      setBusySessionId(sessionId);
      setMessage('');
      await rpcJoinOpenMat(sessionId);
      setStatusBySession((prev) => ({ ...prev, [sessionId]: 'joined' }));
      setMessage('Te uniste a la sesion.');
      if (expandedSessionId === sessionId) {
        await loadAttendees(sessionId);
      }
    } catch (joinError) {
      setError(joinError instanceof Error ? joinError.message : 'No se pudo unir a la sesion.');
    } finally {
      setBusySessionId(null);
    }
  }, [expandedSessionId, loadAttendees]);

  const onLeave = useCallback(async (sessionId: string) => {
    try {
      setBusySessionId(sessionId);
      setMessage('');
      await rpcLeaveOpenMat(sessionId);
      setStatusBySession((prev) => ({ ...prev, [sessionId]: 'cancelled' }));
      setMessage('Saliste de la sesion.');
      if (expandedSessionId === sessionId) {
        await loadAttendees(sessionId);
      }
    } catch (leaveError) {
      setError(leaveError instanceof Error ? leaveError.message : 'No se pudo salir de la sesion.');
    } finally {
      setBusySessionId(null);
    }
  }, [expandedSessionId, loadAttendees]);

  const onCreate = useCallback(async () => {
    if (!selectedAcademyId) {
      setError('Selecciona una academia para crear la sesion.');
      return;
    }

    const now = new Date();
    const start = new Date(now.getTime() + 60 * 60 * 1000);
    const end = new Date(start.getTime() + 2 * 60 * 60 * 1000);

    try {
      setCreating(true);
      setError('');
      setMessage('');
      await createOpenMatSession({
        academyId: selectedAcademyId,
        capacity: 20,
        endAt: end.toISOString(),
        giMode: 'both',
        startAt: start.toISOString(),
        title: title.trim() || 'Open Mat Comunitario',
      });
      setMessage('Sesion Open Mat creada con exito.');
      await loadOpenMat();
    } catch (createError) {
      setError(createError instanceof Error ? createError.message : 'No se pudo crear Open Mat.');
    } finally {
      setCreating(false);
    }
  }, [loadOpenMat, selectedAcademyId, title]);

  const onSubmitMatch = useCallback(async () => {
    if (!matchSessionId) {
      setError('Selecciona sesion para registrar resultado.');
      return;
    }
    if (!matchLoserUserId.trim()) {
      setError('Ingresa el user id del perdedor.');
      return;
    }
    if (!winnerNfcToken.trim() || !loserNfcToken.trim()) {
      setError('Se requieren ambos tokens NFC.');
      return;
    }

    try {
      setSubmittingMatch(true);
      setError('');
      setMessage('');
      await submitOpenMatMatchResult({
        sessionId: matchSessionId,
        loserNfcToken: loserNfcToken.trim(),
        loserUserId: matchLoserUserId.trim(),
        note: matchNote.trim() || undefined,
        winnerNfcToken: winnerNfcToken.trim(),
      });
      setMessage('Resultado enviado. Esperando confirmacion NFC del perdedor.');
      setMatchLoserUserId('');
      setWinnerNfcToken('');
      setLoserNfcToken('');
      setMatchNote('');
      await loadOpenMat();
    } catch (submitError) {
      setError(submitError instanceof Error ? submitError.message : 'No se pudo registrar el resultado.');
    } finally {
      setSubmittingMatch(false);
    }
  }, [loadOpenMat, loserNfcToken, matchLoserUserId, matchNote, matchSessionId, winnerNfcToken]);

  const onConfirmLoss = useCallback(
    async (matchId: string, accept: boolean) => {
      const token = (confirmNfcByMatchId[matchId] ?? '').trim();
      if (!token) {
        setError('Ingresa tu token NFC para confirmar o rechazar.');
        return;
      }

      try {
        setConfirmingMatchId(matchId);
        setError('');
        setMessage('');
        await confirmOpenMatMatchResult(matchId, token, accept);
        setMessage(accept ? 'Derrota confirmada. Resultado validado.' : 'Resultado rechazado por el perdedor.');
        setConfirmNfcByMatchId((prev) => ({ ...prev, [matchId]: '' }));
        await loadOpenMat();
      } catch (confirmError) {
        setError(confirmError instanceof Error ? confirmError.message : 'No se pudo confirmar la derrota.');
      } finally {
        setConfirmingMatchId(null);
      }
    },
    [confirmNfcByMatchId, loadOpenMat],
  );

  const toggleAttendeeManager = useCallback(
    async (sessionId: string) => {
      if (expandedSessionId === sessionId) {
        setExpandedSessionId(null);
        return;
      }

      setExpandedSessionId(sessionId);
      await loadAttendees(sessionId);
    },
    [expandedSessionId, loadAttendees],
  );

  const onMarkAttendance = useCallback(
    async (sessionId: string, attendeeUserId: string, attended: boolean) => {
      const key = `${sessionId}:${attendeeUserId}`;
      try {
        setBusyAttendanceKey(key);
        setError('');
        await rpcHostMarkOpenMatAttendance(sessionId, attendeeUserId, attended);
        setAttendeesBySession((prev) => ({
          ...prev,
          [sessionId]: (prev[sessionId] ?? []).map((row) =>
            row.user_id === attendeeUserId ? { ...row, status: attended ? 'attended' : 'joined' } : row,
          ),
        }));
        if (currentUserId === attendeeUserId) {
          setStatusBySession((prev) => ({
            ...prev,
            [sessionId]: attended ? 'attended' : 'joined',
          }));
        }
      } catch (markError) {
        setError(markError instanceof Error ? markError.message : 'No se pudo actualizar asistencia.');
      } finally {
        setBusyAttendanceKey(null);
      }
    },
    [currentUserId],
  );

  useEffect(() => {
    void loadOpenMat();
  }, [loadOpenMat]);

  return (
    <ScreenContainer
      title="Open Mat"
      subtitle="Crea sesiones, unete y acumula XP por asistencia real."
    >
      <SectionCard title="Crear Open Mat" subtitle="Host mode" rightLabel="Nuevo">
        <TextInput
          onChangeText={setTitle}
          placeholder="Titulo de la sesion"
          placeholderTextColor={AppTheme.colors.textMuted}
          style={styles.input}
          value={title}
        />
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
        <Pressable disabled={creating} onPress={() => void onCreate()} style={styles.createButton}>
          {creating ? (
            <ActivityIndicator color="#111827" />
          ) : (
            <Text style={styles.createButtonLabel}>Crear sesion (+1h)</Text>
          )}
        </Pressable>
      </SectionCard>

      <SectionCard title="Resultado NFC" subtitle="Ganador reporta, perdedor confirma" rightLabel="Anti-cheat">
        <View style={styles.chips}>
          {sessions.map((session) => {
            const active = matchSessionId === session.id;
            return (
              <Pressable
                key={session.id}
                onPress={() => setMatchSessionId(session.id)}
                style={[styles.chip, active ? styles.chipActive : null]}
              >
                <Text style={[styles.chipLabel, active ? styles.chipLabelActive : null]}>{session.title}</Text>
              </Pressable>
            );
          })}
        </View>
        <TextInput
          autoCapitalize="none"
          onChangeText={setMatchLoserUserId}
          placeholder="user_id del perdedor"
          placeholderTextColor={AppTheme.colors.textMuted}
          style={styles.input}
          value={matchLoserUserId}
        />
        <TextInput
          autoCapitalize="none"
          onChangeText={setWinnerNfcToken}
          placeholder="Token NFC ganador"
          placeholderTextColor={AppTheme.colors.textMuted}
          style={styles.input}
          value={winnerNfcToken}
        />
        <TextInput
          autoCapitalize="none"
          onChangeText={setLoserNfcToken}
          placeholder="Token NFC perdedor"
          placeholderTextColor={AppTheme.colors.textMuted}
          style={styles.input}
          value={loserNfcToken}
        />
        <TextInput
          onChangeText={setMatchNote}
          placeholder="Nota opcional del combate"
          placeholderTextColor={AppTheme.colors.textMuted}
          style={styles.input}
          value={matchNote}
        />
        <Pressable disabled={submittingMatch} onPress={() => void onSubmitMatch()} style={styles.createButton}>
          {submittingMatch ? (
            <ActivityIndicator color="#111827" />
          ) : (
            <Text style={styles.createButtonLabel}>Enviar resultado NFC</Text>
          )}
        </Pressable>
      </SectionCard>

      <SectionCard title="Confirmar Derrotas Pendientes" subtitle="El perdedor valida por NFC" rightLabel={`${pendingLosses.length}`}>
        {pendingLosses.map((loss) => {
          const busy = confirmingMatchId === loss.id;
          return (
            <View key={loss.id} style={styles.pendingRow}>
              <Text style={styles.item}>
                Match {loss.id.slice(0, 8)} | Session {loss.session_id.slice(0, 8)}
              </Text>
              <Text style={styles.item}>Winner {loss.winner_user_id.slice(0, 8)}...</Text>
              <TextInput
                autoCapitalize="none"
                onChangeText={(value) =>
                  setConfirmNfcByMatchId((prev) => ({
                    ...prev,
                    [loss.id]: value,
                  }))
                }
                placeholder="Token NFC del perdedor"
                placeholderTextColor={AppTheme.colors.textMuted}
                style={styles.input}
                value={confirmNfcByMatchId[loss.id] ?? ''}
              />
              <View style={styles.attendeeActions}>
                <Pressable
                  disabled={busy}
                  onPress={() => void onConfirmLoss(loss.id, true)}
                  style={[styles.smallButton, styles.attendedButton]}
                >
                  <Text style={styles.smallButtonLabel}>Confirmar derrota</Text>
                </Pressable>
                <Pressable
                  disabled={busy}
                  onPress={() => void onConfirmLoss(loss.id, false)}
                  style={[styles.smallButton, styles.joinedButton]}
                >
                  <Text style={styles.smallButtonLabel}>Rechazar</Text>
                </Pressable>
              </View>
            </View>
          );
        })}
        {pendingLosses.length === 0 ? (
          <Text style={styles.item}>No tienes derrotas pendientes de confirmacion.</Text>
        ) : null}
      </SectionCard>

      <SectionCard title="Sesiones Activas" subtitle="Fuente live de Supabase" rightLabel={loading ? 'Cargando' : `${sessions.length}`}>
        {loading ? (
          <ActivityIndicator color={AppTheme.colors.primary} />
        ) : (
          <>
            <Pressable style={styles.refreshButton} onPress={() => void loadOpenMat()}>
              <Text style={styles.refreshButtonLabel}>Refrescar</Text>
            </Pressable>
            {sessions.map((session) => {
              const attendanceStatus = statusBySession[session.id];
              const joined = attendanceStatus === 'joined' || attendanceStatus === 'attended';
              const busy = busySessionId === session.id;
              const isHost = currentUserId === session.host_user_id;
              const attendees = attendeesBySession[session.id] ?? [];
              const isExpanded = expandedSessionId === session.id;
              return (
                <View key={session.id} style={styles.sessionRow}>
                  <View style={styles.sessionInfo}>
                    <Text style={styles.title}>{session.title}</Text>
                    <Text style={styles.item}>
                      {session.academy_name} ({session.academy_city})
                    </Text>
                    <Text style={styles.item}>
                      {formatDateRange(session.start_at, session.end_at)} | {session.gi_mode.toUpperCase()}
                    </Text>
                    <Text style={styles.item}>Capacidad: {session.capacity}</Text>
                    <Text style={styles.status}>Estado: {attendanceStatus ?? 'not_joined'}</Text>
                  </View>
                  <View style={styles.sessionActions}>
                    {joined ? (
                      <Pressable
                        disabled={busy}
                        onPress={() => void onLeave(session.id)}
                        style={[styles.actionButton, styles.leaveButton]}
                      >
                        {busy ? (
                          <ActivityIndicator color={AppTheme.colors.text} />
                        ) : (
                          <Text style={[styles.actionButtonLabel, styles.leaveButtonLabel]}>Salir</Text>
                        )}
                      </Pressable>
                    ) : (
                      <Pressable disabled={busy} onPress={() => void onJoin(session.id)} style={styles.actionButton}>
                        {busy ? (
                          <ActivityIndicator color="#111827" />
                        ) : (
                          <Text style={styles.actionButtonLabel}>Unirme</Text>
                        )}
                      </Pressable>
                    )}

                    {isHost ? (
                      <Pressable
                        onPress={() => void toggleAttendeeManager(session.id)}
                        style={[styles.actionButton, styles.manageButton]}
                      >
                        <Text style={[styles.actionButtonLabel, styles.manageButtonLabel]}>
                          {isExpanded ? 'Ocultar asistencia' : 'Gestionar asistencia'}
                        </Text>
                      </Pressable>
                    ) : null}
                  </View>

                  {isHost && isExpanded ? (
                    <View style={styles.attendeePanel}>
                      {loadingAttendeesSessionId === session.id ? (
                        <ActivityIndicator color={AppTheme.colors.primary} />
                      ) : (
                        <>
                          {attendees.map((attendee) => {
                            const busyMark = busyAttendanceKey === `${session.id}:${attendee.user_id}`;
                            return (
                              <View key={attendee.user_id} style={styles.attendeeRow}>
                                <View style={styles.attendeeInfo}>
                                  <Text style={styles.attendeeName}>{attendee.display_name}</Text>
                                  <Text style={styles.attendeeStatus}>Estado: {attendee.status}</Text>
                                </View>
                                <View style={styles.attendeeActions}>
                                  <Pressable
                                    disabled={busyMark}
                                    onPress={() => void onMarkAttendance(session.id, attendee.user_id, true)}
                                    style={[styles.smallButton, styles.attendedButton]}
                                  >
                                    <Text style={styles.smallButtonLabel}>Asistio</Text>
                                  </Pressable>
                                  <Pressable
                                    disabled={busyMark}
                                    onPress={() => void onMarkAttendance(session.id, attendee.user_id, false)}
                                    style={[styles.smallButton, styles.joinedButton]}
                                  >
                                    <Text style={styles.smallButtonLabel}>Pendiente</Text>
                                  </Pressable>
                                </View>
                              </View>
                            );
                          })}
                          {attendees.length === 0 ? (
                            <Text style={styles.item}>No hay asistentes registrados.</Text>
                          ) : null}
                        </>
                      )}
                    </View>
                  ) : null}
                </View>
              );
            })}
            {sessions.length === 0 ? <Text style={styles.item}>No hay sesiones programadas.</Text> : null}
          </>
        )}
      </SectionCard>

      <SectionCard title="Reglas de participacion" subtitle="MVP v1">
        <Text style={styles.item}>Unirse por RPC `join_open_mat_session`</Text>
        <Text style={styles.item}>Salir por RPC `leave_open_mat_session`</Text>
        <Text style={styles.item}>Host marca asistencia real al cierre</Text>
        {message ? <Text style={styles.status}>{message}</Text> : null}
        {error ? <Text style={styles.error}>{error}</Text> : null}
      </SectionCard>
    </ScreenContainer>
  );
}

function formatDateRange(startAt: string, endAt: string): string {
  const start = new Date(startAt);
  const end = new Date(endAt);
  return `${start.toLocaleDateString()} ${start.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })} - ${end.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}`;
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
  title: {
    color: AppTheme.colors.text,
    fontSize: 15,
    fontWeight: '700',
  },
  status: {
    color: AppTheme.colors.accent,
    fontSize: 13,
  },
  error: {
    color: AppTheme.colors.danger,
    fontSize: 13,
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
  sessionRow: {
    borderBottomColor: AppTheme.colors.border,
    borderBottomWidth: 1,
    gap: AppTheme.spacing.sm,
    paddingVertical: AppTheme.spacing.sm,
  },
  sessionInfo: {
    gap: 2,
  },
  sessionActions: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    gap: AppTheme.spacing.xs,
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
  createButton: {
    alignItems: 'center',
    backgroundColor: AppTheme.colors.primary,
    borderRadius: AppTheme.radius.md,
    justifyContent: 'center',
    minHeight: 40,
    paddingHorizontal: AppTheme.spacing.md,
  },
  createButtonLabel: {
    color: '#111827',
    fontSize: 13,
    fontWeight: '800',
  },
  actionButton: {
    alignItems: 'center',
    alignSelf: 'flex-start',
    backgroundColor: AppTheme.colors.primary,
    borderRadius: AppTheme.radius.md,
    justifyContent: 'center',
    minHeight: 36,
    paddingHorizontal: AppTheme.spacing.md,
  },
  actionButtonLabel: {
    color: '#111827',
    fontSize: 13,
    fontWeight: '800',
  },
  leaveButton: {
    backgroundColor: AppTheme.colors.surfaceAlt,
    borderColor: AppTheme.colors.border,
    borderWidth: 1,
  },
  leaveButtonLabel: {
    color: AppTheme.colors.text,
  },
  manageButton: {
    backgroundColor: AppTheme.colors.accent,
  },
  manageButtonLabel: {
    color: '#082032',
  },
  attendeePanel: {
    backgroundColor: AppTheme.colors.surfaceAlt,
    borderColor: AppTheme.colors.border,
    borderRadius: AppTheme.radius.md,
    borderWidth: 1,
    gap: AppTheme.spacing.xs,
    marginTop: AppTheme.spacing.xs,
    padding: AppTheme.spacing.sm,
  },
  attendeeRow: {
    borderBottomColor: AppTheme.colors.border,
    borderBottomWidth: 1,
    gap: AppTheme.spacing.xs,
    paddingVertical: AppTheme.spacing.xs,
  },
  attendeeInfo: {
    gap: 2,
  },
  attendeeName: {
    color: AppTheme.colors.text,
    fontSize: 13,
    fontWeight: '700',
  },
  attendeeStatus: {
    color: AppTheme.colors.textMuted,
    fontSize: 12,
  },
  attendeeActions: {
    flexDirection: 'row',
    gap: AppTheme.spacing.xs,
  },
  pendingRow: {
    borderBottomColor: AppTheme.colors.border,
    borderBottomWidth: 1,
    gap: AppTheme.spacing.xs,
    paddingVertical: AppTheme.spacing.xs,
  },
  smallButton: {
    alignItems: 'center',
    borderRadius: AppTheme.radius.sm,
    justifyContent: 'center',
    minHeight: 30,
    paddingHorizontal: AppTheme.spacing.sm,
  },
  attendedButton: {
    backgroundColor: AppTheme.colors.success,
  },
  joinedButton: {
    backgroundColor: AppTheme.colors.warning,
  },
  smallButtonLabel: {
    color: '#111827',
    fontSize: 12,
    fontWeight: '700',
  },
});
