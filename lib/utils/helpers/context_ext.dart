import 'package:flutter/material.dart';

import '../colors/app_colors.dart';

extension ContextX on BuildContext {
  /// Active palette (light or dark). Use this in every widget:
  /// `color: context.colors.textPrimary`
  AppPalette get colors =>
      Theme.of(this).extension<AppPalette>() ?? AppColors.light;

  TextTheme get text => Theme.of(this).textTheme;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}
