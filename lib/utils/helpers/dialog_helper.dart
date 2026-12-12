import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../repo/auth_repo.dart';
import '../../routes/app_routes.dart';
import '../../services/user_service.dart';
import '../strings/app_strings.dart';

/// Shared confirm dialogs.
class DialogHelper {
  DialogHelper._();

  static Future<bool> confirm(
    String title,
    String message, {
    String yes = AppStrings.yes,
    String no = AppStrings.no,
    bool danger = false,
  }) async {
    final ok = await Get.dialog<bool>(
      AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Get.back(result: false), child: Text(no)),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(96, 44),
              backgroundColor: danger
                  ? Theme.of(Get.context!).colorScheme.error
                  : null,
            ),
            onPressed: () => Get.back(result: true),
            child: Text(yes),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  /// Asks, then signs out (students and admins).
  static Future<void> logout() async {
    final ok = await confirm(
      AppStrings.logout,
      AppStrings.logoutConfirm,
      yes: AppStrings.logout,
      danger: true,
    );
    if (!ok) return;
    try {
      await Get.find<AuthRepo>().signOut();
    } catch (_) {}
    Get.find<UserService>().clear();
    Get.offAllNamed(Routes.login);
  }

  /// Used by the root screens' back button.
  static Future<void> confirmExit() async {
    final ok = await confirm(
      AppStrings.exitTitle,
      AppStrings.exitConfirm,
      yes: AppStrings.exit,
    );
    if (ok) SystemNavigator.pop();
  }
}
