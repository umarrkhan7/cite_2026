import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../routes/app_routes.dart';
import '../services/supabase_service.dart';

/// Sends logged-out users to the login screen. Add to any protected GetPage.
class AuthMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    return SupabaseService.isLoggedIn
        ? null
        : const RouteSettings(name: Routes.login);
  }
}
