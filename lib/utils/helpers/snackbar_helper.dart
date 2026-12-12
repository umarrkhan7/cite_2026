import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../colors/app_colors.dart';
import '../strings/app_strings.dart';

class AppSnackbar {
  AppSnackbar._();

  static void success(String message) =>
      _show(AppStrings.success, message, AppColors.success);

  static void error(String message) =>
      _show(AppStrings.error, message, AppColors.error);

  static void info(String message) =>
      _show(AppStrings.appName, message, AppColors.blue);

  static void _show(String title, String message, Color color) {
    if (Get.isSnackbarOpen) Get.closeCurrentSnackbar();
    Get.snackbar(
      title,
      message,
      backgroundColor: color,
      colorText: AppColors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
    );
  }
}
