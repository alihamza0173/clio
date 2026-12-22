import 'package:material_ui/material_ui.dart';

class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.surface,
    required this.border,
    required this.primary,
    required this.textPrimary,
    required this.textSecondary,
    required this.textSubtle,
    required this.textMuted,
    required this.accentGreen,
    required this.accentOrange,
    required this.warning,
  });

  static const dark = AppColors(
    background: Color(0xFF262624),
    surface: Color(0xFF1F1E1D),
    border: Color(0xFF3E3D39),
    primary: Color(0xFFD97757),
    textPrimary: Color(0xFFFAF9F5),
    textSecondary: Color(0xFF9C9A92),
    textSubtle: Color(0xFFC2C0B6),
    textMuted: Color(0xFF73726C),
    accentGreen: Color(0xFF7FB77E),
    accentOrange: Color(0xFFE5705F),
    warning: Color(0xFFE0AF52),
  );

  static const light = AppColors(
    background: Color(0xFFFAF9F5),
    surface: Color(0xFFF0EEE6),
    border: Color(0xFFE0DDD3),
    primary: Color(0xFFC6613F),
    textPrimary: Color(0xFF141413),
    textSecondary: Color(0xFF6B6A64),
    textSubtle: Color(0xFF3D3D3A),
    textMuted: Color(0xFF8F8D86),
    accentGreen: Color(0xFF3E7D41),
    accentOrange: Color(0xFFB3402F),
    warning: Color(0xFF9A6B00),
  );

  final Color background;
  final Color surface;
  final Color border;
  final Color primary;
  final Color textPrimary;
  final Color textSecondary;
  final Color textSubtle;
  final Color textMuted;
  final Color accentGreen;
  final Color accentOrange;
  final Color warning;

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      background: mix(background, other.background),
      surface: mix(surface, other.surface),
      border: mix(border, other.border),
      primary: mix(primary, other.primary),
      textPrimary: mix(textPrimary, other.textPrimary),
      textSecondary: mix(textSecondary, other.textSecondary),
      textSubtle: mix(textSubtle, other.textSubtle),
      textMuted: mix(textMuted, other.textMuted),
      accentGreen: mix(accentGreen, other.accentGreen),
      accentOrange: mix(accentOrange, other.accentOrange),
      warning: mix(warning, other.warning),
    );
  }
}
