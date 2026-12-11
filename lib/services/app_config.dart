import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../utils/api/api_keys.dart';

/// Reads all environment values from the `.env` file (see `.env.example`).
/// Add any new key here so the rest of the app never touches `dotenv` directly.
class AppConfig {
  AppConfig._();

  static Future<void> load() async {
    await dotenv.load(fileName: '.env');
    final missing = ApiKeys.requiredEnvKeys
        .where((k) => (dotenv.maybeGet(k) ?? '').trim().isEmpty)
        .toList();
    if (missing.isNotEmpty) {
      throw StateError(
        'Missing values in .env: ${missing.join(', ')}. '
        'Copy .env.example to .env and fill them in.',
      );
    }
  }

  static String get supabaseUrl => dotenv.get(ApiKeys.supabaseUrl);
  static String get supabaseAnonKey => dotenv.get(ApiKeys.supabaseAnonKey);
}
