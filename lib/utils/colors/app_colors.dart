import 'package:flutter/material.dart';

/// Every colour in the app lives here. Widgets never write `Color(0x...)` or
/// `Colors.xxx`: they read the active palette with `context.colors`
/// (see utils/helpers/context_ext.dart), so light and dark mode just work.
///
/// Style: soft neumorphic blue / white.
class AppColors {
  AppColors._();

  // ---- Brand (same in both modes) ----
  static const Color blue = Color(0xFF1F7BFF);
  static const Color blueDeep = Color(0xFF0F5BE0);
  static const Color blueSoft = Color(0xFF5FA2FF);
  static const Color blueGlow = Color(0xFF9CC6FF);
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color transparent = Color(0x00000000);

  // ---- Status (same in both modes) ----
  static const Color success = Color(0xFF22B07D);
  static const Color warning = Color(0xFFF5A524);
  static const Color error = Color(0xFFE5484D);

  /// Accent colours the user can pick in Settings.
  static const List<Color> accents = [
    blue,
    Color(0xFF6C5CE7),
    Color(0xFF0FA3A3),
    Color(0xFF16A34A),
    Color(0xFFF97316),
    Color(0xFFE11D74),
  ];

  // ---- Light palette ----
  static const AppPalette light = AppPalette(
    primary: blue,
    primaryDark: blueDeep,
    primaryLight: blueSoft,
    onPrimary: white,
    gradientStart: Color(0xFF4A9BFF),
    gradientEnd: blueDeep,
    background: Color(0xFFEDF1F8),
    surface: Color(0xFFF5F8FD),
    card: white,
    cardAlt: Color(0xFFE6EEFB),
    textPrimary: Color(0xFF1A2440),
    textSecondary: Color(0xFF5E6A85),
    textMuted: Color(0xFF9AA5BD),
    border: Color(0xFFDCE4F2),
    divider: Color(0xFFE4EAF4),
    shadowDark: Color(0x141F4E9A),
    shadowLight: white,
    navBar: white,
    navInactive: Color(0xFFA3AEC6),
    accentSessions: Color(0xFF7C6CF2),
    accentFocus: blue,
    accentStreak: Color(0xFFFF7A45),
    accentSessionsBg: Color(0xFFECE9FE),
    accentFocusBg: Color(0xFFE2EEFF),
    accentStreakBg: Color(0xFFFFEDE4),
    progressTrack: Color(0x55FFFFFF),
    progressFill: white,
    success: success,
    warning: warning,
    error: error,
  );

  // ---- Dark palette ----
  static const AppPalette dark = AppPalette(
    primary: Color(0xFF3D8BFF),
    primaryDark: Color(0xFF1F6BE8),
    primaryLight: Color(0xFF7FB3FF),
    onPrimary: white,
    gradientStart: Color(0xFF3D8BFF),
    gradientEnd: Color(0xFF173F9E),
    background: Color(0xFF0E1525),
    surface: Color(0xFF141D31),
    card: Color(0xFF1A2540),
    cardAlt: Color(0xFF22304F),
    textPrimary: Color(0xFFEAF0FB),
    textSecondary: Color(0xFFA9B5CF),
    textMuted: Color(0xFF6C7A99),
    border: Color(0xFF2A3858),
    divider: Color(0xFF243150),
    shadowDark: Color(0x66000000),
    shadowLight: Color(0x0AFFFFFF),
    navBar: Color(0xFF172139),
    navInactive: Color(0xFF6C7A99),
    accentSessions: Color(0xFFA197FF),
    accentFocus: Color(0xFF6AA8FF),
    accentStreak: Color(0xFFFF9466),
    accentSessionsBg: Color(0xFF2B2A55),
    accentFocusBg: Color(0xFF1D3560),
    accentStreakBg: Color(0xFF45291F),
    progressTrack: Color(0x40FFFFFF),
    progressFill: white,
    success: Color(0xFF3CCB95),
    warning: Color(0xFFFFB84D),
    error: Color(0xFFFF6B6F),
  );
}

/// One full set of colours. Registered on ThemeData as a ThemeExtension,
/// so `context.colors` returns the light or dark one automatically.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.primary,
    required this.primaryDark,
    required this.primaryLight,
    required this.onPrimary,
    required this.gradientStart,
    required this.gradientEnd,
    required this.background,
    required this.surface,
    required this.card,
    required this.cardAlt,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.border,
    required this.divider,
    required this.shadowDark,
    required this.shadowLight,
    required this.navBar,
    required this.navInactive,
    required this.accentSessions,
    required this.accentFocus,
    required this.accentStreak,
    required this.accentSessionsBg,
    required this.accentFocusBg,
    required this.accentStreakBg,
    required this.progressTrack,
    required this.progressFill,
    required this.success,
    required this.warning,
    required this.error,
  });

  final Color primary;
  final Color primaryDark;
  final Color primaryLight;
  final Color onPrimary;
  final Color gradientStart;
  final Color gradientEnd;
  final Color background;
  final Color surface;
  final Color card;
  final Color cardAlt;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color border;
  final Color divider;
  final Color shadowDark;
  final Color shadowLight;
  final Color navBar;
  final Color navInactive;
  final Color accentSessions;
  final Color accentFocus;
  final Color accentStreak;
  final Color accentSessionsBg;
  final Color accentFocusBg;
  final Color accentStreakBg;
  final Color progressTrack;
  final Color progressFill;
  final Color success;
  final Color warning;
  final Color error;

  /// Brand gradient used on the splash, goal card and the centre button.
  LinearGradient get primaryGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [gradientStart, gradientEnd],
  );

  /// Simple soft card shadow.
  List<BoxShadow> get softShadow => [
    BoxShadow(color: shadowDark, blurRadius: 14, offset: const Offset(0, 4)),
  ];

  /// Glow under blue elements (buttons, centre nav button).
  List<BoxShadow> get primaryGlow => [
    BoxShadow(
      color: primary.withValues(alpha: 0.45),
      blurRadius: 20,
      offset: const Offset(0, 8),
    ),
  ];

  /// Same palette with a different accent (primary + gradient + nav tints).
  AppPalette withAccent(Color a, {required bool dark}) {
    final hsl = HSLColor.fromColor(a);
    Color shade(double dl) =>
        hsl.withLightness((hsl.lightness + dl).clamp(0.0, 1.0)).toColor();
    return AppPalette(
      primary: dark ? shade(0.08) : a,
      primaryDark: shade(-0.12),
      primaryLight: shade(0.15),
      onPrimary: onPrimary,
      gradientStart: shade(0.10),
      gradientEnd: shade(-0.14),
      background: background,
      surface: surface,
      card: card,
      cardAlt: cardAlt,
      textPrimary: textPrimary,
      textSecondary: textSecondary,
      textMuted: textMuted,
      border: border,
      divider: divider,
      shadowDark: shadowDark,
      shadowLight: shadowLight,
      navBar: navBar,
      navInactive: navInactive,
      accentSessions: accentSessions,
      accentFocus: dark ? shade(0.18) : a,
      accentStreak: accentStreak,
      accentSessionsBg: accentSessionsBg,
      accentFocusBg: dark
          ? shade(-0.25).withValues(alpha: 0.6)
          : a.withValues(alpha: 0.12),
      accentStreakBg: accentStreakBg,
      progressTrack: progressTrack,
      progressFill: progressFill,
      success: success,
      warning: warning,
      error: error,
    );
  }

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      primary: l(primary, other.primary),
      primaryDark: l(primaryDark, other.primaryDark),
      primaryLight: l(primaryLight, other.primaryLight),
      onPrimary: l(onPrimary, other.onPrimary),
      gradientStart: l(gradientStart, other.gradientStart),
      gradientEnd: l(gradientEnd, other.gradientEnd),
      background: l(background, other.background),
      surface: l(surface, other.surface),
      card: l(card, other.card),
      cardAlt: l(cardAlt, other.cardAlt),
      textPrimary: l(textPrimary, other.textPrimary),
      textSecondary: l(textSecondary, other.textSecondary),
      textMuted: l(textMuted, other.textMuted),
      border: l(border, other.border),
      divider: l(divider, other.divider),
      shadowDark: l(shadowDark, other.shadowDark),
      shadowLight: l(shadowLight, other.shadowLight),
      navBar: l(navBar, other.navBar),
      navInactive: l(navInactive, other.navInactive),
      accentSessions: l(accentSessions, other.accentSessions),
      accentFocus: l(accentFocus, other.accentFocus),
      accentStreak: l(accentStreak, other.accentStreak),
      accentSessionsBg: l(accentSessionsBg, other.accentSessionsBg),
      accentFocusBg: l(accentFocusBg, other.accentFocusBg),
      accentStreakBg: l(accentStreakBg, other.accentStreakBg),
      progressTrack: l(progressTrack, other.progressTrack),
      progressFill: l(progressFill, other.progressFill),
      success: l(success, other.success),
      warning: l(warning, other.warning),
      error: l(error, other.error),
    );
  }
}
