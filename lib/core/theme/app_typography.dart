import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

abstract final class AppTypography {
  const AppTypography._();

  static const String fontFamily = 'JetBrains Mono';

  static const TextStyle path = TextStyle(fontFamily: fontFamily, fontSize: 11);

  static const TextStyle label = TextStyle(fontSize: 12);

  static const TextStyle tab = TextStyle(fontSize: 13);

  static const TextStyle heading = TextStyle(
    fontFamily: 'Georgia',
    fontFamilyFallback: ['serif'],
    fontSize: 18,
  );
}

extension AppThemeContext on BuildContext {
  AppColors get colors =>
      Theme.of(this).extension<AppColors>() ?? AppColors.dark;

  TextStyle get pathStyle =>
      AppTypography.path.copyWith(color: colors.textMuted);

  TextStyle get labelStyle =>
      AppTypography.label.copyWith(color: colors.textSecondary);

  TextStyle get headingStyle =>
      AppTypography.heading.copyWith(color: colors.textPrimary);
}
