/// Row of `profiles`.
class ProfileModel {
  const ProfileModel({
    required this.id,
    this.email = '',
    this.displayName = '',
    this.points = 0,
    this.streak = 0,
    this.bestStreak = 0,
    this.lastStudyDate,
    this.dailyGoalMinutes = 120,
    this.isAdmin = false,
    this.isActive = true,
    this.avatarUrl,
    this.accent = 0,
    this.createdAt,
  });

  final DateTime? createdAt;

  final String? avatarUrl;
  final int accent;

  final bool isActive;

  final String id;
  final String email;
  final String displayName;
  final int points;
  final int streak;
  final int bestStreak;
  final DateTime? lastStudyDate;
  final int dailyGoalMinutes;
  final bool isAdmin;

  /// Streak only counts if the user studied today or yesterday.
  int get liveStreak {
    if (lastStudyDate == null) return 0;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final diff = today.difference(lastStudyDate!).inDays;
    return diff <= 1 ? streak : 0;
  }

  factory ProfileModel.fromJson(Map<String, dynamic> j) => ProfileModel(
    id: j['id'] as String,
    email: (j['email'] as String?) ?? '',
    displayName: (j['display_name'] as String?) ?? '',
    points: (j['points'] as num?)?.toInt() ?? 0,
    streak: (j['streak'] as num?)?.toInt() ?? 0,
    bestStreak: (j['best_streak'] as num?)?.toInt() ?? 0,
    lastStudyDate: j['last_study_date'] == null
        ? null
        : DateTime.parse(j['last_study_date'] as String),
    dailyGoalMinutes: (j['daily_goal_minutes'] as num?)?.toInt() ?? 120,
    isAdmin: (j['is_admin'] as bool?) ?? false,
    isActive: (j['is_active'] as bool?) ?? true,
    avatarUrl: j['avatar_url'] as String?,
    accent: (j['accent'] as num?)?.toInt() ?? 0,
    createdAt: j['created_at'] == null
        ? null
        : DateTime.parse(j['created_at'] as String).toLocal(),
  );
}

class LeaderboardEntry {
  const LeaderboardEntry(this.userId, this.name, this.points, this.streak);
  final String userId;
  final String name;
  final int points;
  final int streak;

  factory LeaderboardEntry.fromJson(Map<String, dynamic> j) => LeaderboardEntry(
    j['user_id'] as String,
    (j['display_name'] as String?) ?? '',
    (j['points'] as num?)?.toInt() ?? 0,
    (j['streak'] as num?)?.toInt() ?? 0,
  );
}
