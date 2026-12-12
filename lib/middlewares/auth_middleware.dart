import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../routes/app_routes.dart';
import '../services/supabase_service.dart';
import '../services/user_service.dart';

/// Sends logged-out users to the login screen. Add to any protected GetPage.
class AuthMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    return SupabaseService.isLoggedIn
        ? null
        : const RouteSettings(name: Routes.login);
  }
}

/// Only admins (profiles.is_admin) may open admin routes.
/// Students are sent back to their home.
class AdminMiddleware extends GetMiddleware {
  @override
  int? get priority => 1;

  @override
  RouteSettings? redirect(String? route) {
    if (!SupabaseService.isLoggedIn) {
      return const RouteSettings(name: Routes.login);
    }
    return Get.find<UserService>().isAdmin
        ? null
        : const RouteSettings(name: Routes.home);
  }
}

/// Admins are management-only: keep them out of the student app.
class StudentMiddleware extends GetMiddleware {
  @override
  int? get priority => 2;

  @override
  RouteSettings? redirect(String? route) {
    return Get.find<UserService>().isAdmin
        ? const RouteSettings(name: Routes.admin)
        : null;
  }
}
