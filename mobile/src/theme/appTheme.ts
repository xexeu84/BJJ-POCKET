export const AppTheme = {
  colors: {
    background: '#08131F',
    surface: '#13253A',
    surfaceAlt: '#1A3550',
    primary: '#FFCC00',
    accent: '#38BDF8',
    text: '#F8FAFC',
    textMuted: '#9CAFC4',
    success: '#22C55E',
    warning: '#FB923C',
    danger: '#EF4444',
    border: '#274560',
  },
  spacing: {
    xs: 6,
    sm: 10,
    md: 16,
    lg: 24,
    xl: 32,
  },
  radius: {
    sm: 8,
    md: 12,
    lg: 18,
  },
};

export type ThemeType = typeof AppTheme;
