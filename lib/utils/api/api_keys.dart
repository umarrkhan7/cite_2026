/// Names of the keys in `.env`, plus Supabase table / bucket / function names.
/// Never put real secrets in this file: they live in `.env` only.
class ApiKeys {
  ApiKeys._();

  // .env keys
  static const String supabaseUrl = 'SUPABASE_URL';
  static const String supabaseAnonKey = 'SUPABASE_ANON_KEY';

  static const List<String> requiredEnvKeys = [supabaseUrl, supabaseAnonKey];
}

/// Supabase table names. Add new tables here.
class Tables {
  Tables._();

  static const String profiles = 'profiles';
  static const String notes = 'notes';
}

/// Supabase storage bucket names.
class Buckets {
  Buckets._();

  static const String avatars = 'avatars';
}
