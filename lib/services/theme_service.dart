import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/colors/app_colors.dart';
import '../utils/theme/app_theme.dart';

/// Holds the theme mode (system by default) and remembers the user's choice.
class ThemeService extends GetxService {
  static const _key = 'theme_mode';
  final mode = ThemeMode.system.obs;
  final accent = 0.obs;

  Color get accentColor => AppColors.accents[accent.value];
  ThemeData get lightTheme => AppTheme.lightWith(accentColor);
  ThemeData get darkTheme => AppTheme.darkWith(accentColor);

  /// Applies a user's saved accent (from their profile). Not stored on the
  /// device, so splash / login always use the default brand colour.
  void applyAccent(int i) =>
      accent.value = i.clamp(0, AppColors.accents.length - 1);

  void resetAccent() => accent.value = 0;

  late SharedPreferences _prefs;

  Future<ThemeService> init() async {
    _prefs = await SharedPreferences.getInstance();
    final saved = _prefs.getString(_key);
    mode.value = ThemeMode.values.firstWhere(
      (m) => m.name == saved,
      orElse: () => ThemeMode.system,
    );

    return this;
  }

  bool get isDark {
    if (mode.value == ThemeMode.system) {
      return WidgetsBinding.instance.platformDispatcher.platformBrightness ==
          Brightness.dark;
    }
    return mode.value == ThemeMode.dark;
  }

  /// Flips between light and dark (leaves "system" once the user picks).
  void toggle() => setMode(isDark ? ThemeMode.light : ThemeMode.dark);

  void setMode(ThemeMode m) {
    mode.value = m;
    Get.changeThemeMode(m);
    _prefs.setString(_key, m.name);
  }
}
