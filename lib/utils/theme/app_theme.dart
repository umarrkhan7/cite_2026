import 'package:flutter/material.dart';

import '../colors/app_colors.dart';

/// Light and dark ThemeData, both built from the palettes in AppColors.
class AppTheme {
  AppTheme._();

  static ThemeData get light => _build(AppColors.light, Brightness.light);
  static ThemeData get dark => _build(AppColors.dark, Brightness.dark);

  /// Themes with the user's chosen accent colour.
  static ThemeData lightWith(Color accent) =>
      _build(AppColors.light.withAccent(accent, dark: false), Brightness.light);
  static ThemeData darkWith(Color accent) =>
      _build(AppColors.dark.withAccent(accent, dark: true), Brightness.dark);

  static ThemeData _build(AppPalette c, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.primary,
      onPrimary: c.onPrimary,
      primaryContainer: c.cardAlt,
      onPrimaryContainer: c.textPrimary,
      secondary: c.primaryLight,
      onSecondary: c.onPrimary,
      error: c.error,
      onError: AppColors.white,
      surface: c.surface,
      onSurface: c.textPrimary,
      onSurfaceVariant: c.textSecondary,
      outline: c.border,
      outlineVariant: c.divider,
      shadow: c.shadowDark,
    );

    final radius = BorderRadius.circular(16);
    OutlineInputBorder border(Color color, [double w = 1]) =>
        OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: color, width: w),
        );

    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
    );

    return base.copyWith(
      extensions: [c],
      scaffoldBackgroundColor: c.background,
      dividerColor: c.divider,
      textTheme: base.textTheme.apply(
        bodyColor: c.textPrimary,
        displayColor: c.textPrimary,
      ),
      iconTheme: IconThemeData(color: c.textSecondary),
      appBarTheme: AppBarTheme(
        centerTitle: true,
        backgroundColor: c.background,
        foregroundColor: c.textPrimary,
        surfaceTintColor: AppColors.transparent,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: c.card,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.card,
        labelStyle: TextStyle(color: c.textSecondary),
        hintStyle: TextStyle(color: c.textMuted),
        prefixIconColor: c.textMuted,
        suffixIconColor: c.textMuted,
        border: border(c.border),
        enabledBorder: border(c.border),
        focusedBorder: border(c.primary, 1.6),
        errorBorder: border(c.error),
        focusedErrorBorder: border(c.error, 1.6),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: c.primary,
          foregroundColor: c.onPrimary,
          minimumSize: const Size.fromHeight(54),
          elevation: 0,
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: c.primary),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: c.primary),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: c.card,
        contentTextStyle: TextStyle(color: c.textPrimary),
      ),
      dialogTheme: DialogThemeData(backgroundColor: c.card),
      bottomSheetTheme: BottomSheetThemeData(backgroundColor: c.card),
    );
  }
}
