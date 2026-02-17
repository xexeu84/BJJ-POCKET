import { useState } from 'react';
import { ActivityIndicator, Pressable, StyleSheet, Text, TextInput, View } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';

import { useAuth } from '../auth/AuthProvider';
import { AppTheme } from '../theme/appTheme';

export function AuthScreen() {
  const { signInWithEmailOtp } = useAuth();
  const [email, setEmail] = useState('');
  const [status, setStatus] = useState('');
  const [submitting, setSubmitting] = useState(false);

  async function onSubmit() {
    const normalizedEmail = email.trim().toLowerCase();
    if (!normalizedEmail) {
      setStatus('Ingresa un email valido.');
      return;
    }

    try {
      setSubmitting(true);
      setStatus('');
      await signInWithEmailOtp(normalizedEmail);
      setStatus('Revisa tu correo para iniciar sesion.');
    } catch {
      setStatus('No se pudo enviar el enlace de acceso.');
    } finally {
      setSubmitting(false);
    }
  }

  return (
    <SafeAreaView style={styles.safeArea}>
      <View style={styles.card}>
        <Text style={styles.title}>BJJ Pocket</Text>
        <Text style={styles.subtitle}>
          Inicia sesion para desbloquear mapa, ranking y progreso real.
        </Text>

        <TextInput
          autoCapitalize="none"
          autoCorrect={false}
          keyboardType="email-address"
          onChangeText={setEmail}
          placeholder="tu@email.com"
          placeholderTextColor={AppTheme.colors.textMuted}
          style={styles.input}
          value={email}
        />

        <Pressable disabled={submitting} onPress={() => void onSubmit()} style={styles.button}>
          {submitting ? (
            <ActivityIndicator color="#111827" />
          ) : (
            <Text style={styles.buttonLabel}>Enviar enlace</Text>
          )}
        </Pressable>

        {status ? <Text style={styles.status}>{status}</Text> : null}
      </View>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  safeArea: {
    alignItems: 'center',
    backgroundColor: AppTheme.colors.background,
    flex: 1,
    justifyContent: 'center',
    padding: AppTheme.spacing.md,
  },
  card: {
    backgroundColor: AppTheme.colors.surface,
    borderColor: AppTheme.colors.border,
    borderRadius: AppTheme.radius.lg,
    borderWidth: 1,
    gap: AppTheme.spacing.md,
    padding: AppTheme.spacing.lg,
    width: '100%',
  },
  title: {
    color: AppTheme.colors.text,
    fontSize: 28,
    fontWeight: '800',
  },
  subtitle: {
    color: AppTheme.colors.textMuted,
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
    paddingVertical: 12,
  },
  button: {
    alignItems: 'center',
    backgroundColor: AppTheme.colors.primary,
    borderRadius: AppTheme.radius.md,
    justifyContent: 'center',
    minHeight: 44,
    paddingHorizontal: AppTheme.spacing.md,
  },
  buttonLabel: {
    color: '#111827',
    fontSize: 14,
    fontWeight: '800',
  },
  status: {
    color: AppTheme.colors.accent,
    fontSize: 13,
  },
});
