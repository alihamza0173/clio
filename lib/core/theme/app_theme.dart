import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_typography.dart';

abstract final class AppTheme {
  const AppTheme._();

  static ThemeData get dark => of(Brightness.dark);

  static ThemeData of(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final colors = isDark ? AppColors.dark : AppColors.light;
    final base = isDark
        ? ThemeData.dark(useMaterial3: true)
        : ThemeData.light(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: colors.background,
      extensions: [colors],
      colorScheme:
          (isDark ? const ColorScheme.dark() : const ColorScheme.light())
              .copyWith(
                primary: colors.primary,
                onPrimary: isDark ? colors.background : Colors.white,
                surface: colors.surface,
                onSurface: colors.textPrimary,
                outline: colors.border,
              ),
      dividerColor: colors.border,
      dividerTheme: DividerThemeData(thickness: 0.5, color: colors.border),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        constraints: BoxConstraints(minWidth: 18, minHeight: 18),
        strokeWidth: 2,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colors.border),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: _controlShape,
          textStyle: AppTypography.tab,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: _controlShape,
          textStyle: AppTypography.tab,
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: colors.surface,
        shape: _controlShape.copyWith(side: BorderSide(color: colors.border)),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: colors.textPrimary,
          borderRadius: BorderRadius.circular(6),
        ),
        textStyle: AppTypography.label.copyWith(color: colors.background),
      ),
      inputDecorationTheme: InputDecorationTheme(
        isDense: true,
        filled: true,
        fillColor: colors.background,
        hintStyle: AppTypography.tab.copyWith(color: colors.textMuted),
        contentPadding: const .symmetric(horizontal: 10, vertical: 10),
        border: _inputBorder(colors.border),
        enabledBorder: _inputBorder(colors.border),
        focusedBorder: _inputBorder(colors.primary),
      ),
    );
  }

  static final RoundedRectangleBorder _controlShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(10),
  );

  static OutlineInputBorder _inputBorder(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: BorderSide(color: color),
  );
}
