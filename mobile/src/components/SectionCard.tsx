import { PropsWithChildren } from 'react';
import { StyleSheet, Text, View } from 'react-native';

import { AppTheme } from '../theme/appTheme';

type SectionCardProps = PropsWithChildren<{
  title: string;
  subtitle?: string;
  rightLabel?: string;
}>;

export function SectionCard({ title, subtitle, rightLabel, children }: SectionCardProps) {
  return (
    <View style={styles.card}>
      <View style={styles.headerRow}>
        <View style={styles.headerText}>
          <Text style={styles.title}>{title}</Text>
          {subtitle ? <Text style={styles.subtitle}>{subtitle}</Text> : null}
        </View>
        {rightLabel ? <Text style={styles.rightLabel}>{rightLabel}</Text> : null}
      </View>
      <View style={styles.body}>{children}</View>
    </View>
  );
}

const styles = StyleSheet.create({
  card: {
    backgroundColor: AppTheme.colors.surface,
    borderColor: AppTheme.colors.border,
    borderRadius: AppTheme.radius.lg,
    borderWidth: 1,
    gap: AppTheme.spacing.sm,
    padding: AppTheme.spacing.md,
  },
  headerRow: {
    alignItems: 'center',
    flexDirection: 'row',
    justifyContent: 'space-between',
  },
  headerText: {
    flex: 1,
    gap: 2,
  },
  title: {
    color: AppTheme.colors.text,
    fontSize: 16,
    fontWeight: '700',
  },
  subtitle: {
    color: AppTheme.colors.textMuted,
    fontSize: 12,
  },
  rightLabel: {
    color: AppTheme.colors.accent,
    fontSize: 12,
    fontWeight: '700',
  },
  body: {
    gap: AppTheme.spacing.xs,
  },
});
