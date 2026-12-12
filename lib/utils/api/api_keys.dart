/// Names of the keys in `.env`, plus Supabase table / bucket / function names.
/// Never put real secrets in this file: they live in `.env` only.
class ApiKeys {
  ApiKeys._();

  // .env keys
  static const String supabaseUrl = 'SUPABASE_URL';
  static const String supabaseAnonKey = 'SUPABASE_ANON_KEY';

  static const String geoapifyKey = 'GEOAPIFY_KEY';

  static const String groqKey = 'GROQ_API_KEY';
  static const String groqModel = 'GROQ_MODEL';
  static const String groqUrl =
      'https://api.groq.com/openai/v1/chat/completions';

  static const String geoapifyBase = 'https://api.geoapify.com/v2/places';

  static const List<String> requiredEnvKeys = [supabaseUrl, supabaseAnonKey];
}

/// Supabase table names. Add new tables here.
class Tables {
  Tables._();

  static const String profiles = 'profiles';
  static const String sessions = 'study_sessions';
  static const String favourites = 'favourites';
  static const String reviews = 'reviews';
  static const String places = 'places';
}

/// Supabase RPC (database function) names. See supabase/schema.sql.
class Rpc {
  Rpc._();

  static const String startSession = 'start_session';
  static const String completeSession = 'complete_session';
  static const String cancelSession = 'cancel_session';
  static const String leaderboard = 'leaderboard';
}

/// Supabase storage bucket names.
class Buckets {
  Buckets._();

  static const String avatars = 'avatars';
  static const String placePhotos = 'place-photos';
}
