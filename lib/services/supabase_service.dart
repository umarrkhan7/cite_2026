import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_config.dart';

/// Single place that owns the Supabase client.
/// Repositories use [SupabaseService.client]; views and controllers never do.
class SupabaseService {
  SupabaseService._();

  static Future<void> init() async {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      anonKey: AppConfig.supabaseAnonKey,
    );
  }

  static SupabaseClient get client => Supabase.instance.client;
  static GoTrueClient get auth => client.auth;
  static User? get currentUser => auth.currentUser;
  static bool get isLoggedIn => auth.currentSession != null;
}
