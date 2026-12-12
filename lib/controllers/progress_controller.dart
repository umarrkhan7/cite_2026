import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/profile_model.dart';
import '../models/study_session_model.dart';
import '../repo/profile_repo.dart';
import '../repo/session_repo.dart';
import '../services/user_service.dart';
import '../utils/helpers/snackbar_helper.dart';
import '../utils/strings/app_strings.dart';

class Badge {
  const Badge(this.title, this.icon, this.unlocked, this.how);
  final String title;
  final IconData icon;
  final bool unlocked;

  /// Shown when the badge is tapped.
  final String how;
}

class ProgressController extends GetxController {
  ProgressController(this._sessionRepo, this._profileRepo);
  final SessionRepo _sessionRepo;
  final ProfileRepo _profileRepo;
  final UserService users = Get.find<UserService>();

  final history = <StudySessionModel>[].obs;
  final today = <StudySessionModel>[].obs;
  final leaderboard = <LeaderboardEntry>[].obs;
  final isLoading = false.obs;
  final error = RxnString();
  final goalCtrl = TextEditingController();
  final goalFormKey = GlobalKey<FormState>();

  ProfileModel? get profile => users.profile.value;
  int get todayMinutes => today.fold(0, (s, e) => s + e.durationMinutes);
  int get goal => profile?.dailyGoalMinutes ?? 120;
  double get goalProgress =>
      goal == 0 ? 0 : (todayMinutes / goal).clamp(0.0, 1.0);

  /// Focus minutes for each of the last 7 days (oldest first).
  List<(String, int)> get week {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return List.generate(7, (i) {
      final d = today.subtract(Duration(days: 6 - i));
      final mins = history
          .where(
            (s) =>
                s.isCompleted &&
                s.startedAt.year == d.year &&
                s.startedAt.month == d.month &&
                s.startedAt.day == d.day,
          )
          .fold<int>(0, (sum, s) => sum + s.durationMinutes);
      return (names[d.weekday - 1], mins);
    });
  }

  int get totalCompleted => history.where((s) => s.isCompleted).length;

  List<Badge> get badges {
    final p = profile;
    final pts = p?.points ?? 0;
    final best = p?.bestStreak ?? 0;
    return [
      Badge(
        'First focus',
        Icons.emoji_events_rounded,
        totalCompleted >= 1 || pts > 0,
        'Complete your first focus session of any length.',
      ),
      Badge(
        'Goal crusher',
        Icons.flag_rounded,
        goalProgress >= 1,
        'Reach your daily focus goal (set it at the top of this screen).',
      ),
      Badge(
        '3-day streak',
        Icons.local_fire_department_rounded,
        best >= 3,
        'Finish at least one session on 3 days in a row.',
      ),
      Badge(
        '7-day streak',
        Icons.whatshot_rounded,
        best >= 7,
        'Finish at least one session every day for a full week.',
      ),
      Badge(
        '100 points',
        Icons.star_rounded,
        pts >= 100,
        'Collect 100 points: 1 point per focus minute, +10 for sessions of 45+ minutes.',
      ),
      Badge(
        '500 points',
        Icons.workspace_premium_rounded,
        pts >= 500,
        'Collect 500 points in total. Longer sessions get you there faster.',
      ),
    ];
  }

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    error.value = null;
    try {
      await users.load();
      final r = await Future.wait([
        _sessionRepo.recent(limit: 100),
        _sessionRepo.completedToday(),
      ]);
      history.assignAll(r[0]);
      today.assignAll(r[1]);
      leaderboard.assignAll(await _profileRepo.leaderboard(limit: 10));
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> saveGoal() async {
    if (!(goalFormKey.currentState?.validate() ?? false)) return false;
    // Close the dialog first: Get.back() after a snackbar would only
    // close the snackbar.
    Get.back();
    try {
      await _profileRepo.updateDailyGoal(int.parse(goalCtrl.text.trim()));
      await users.refreshProfile();
      AppSnackbar.success(AppStrings.goalSaved);
      return false;
    } catch (e) {
      AppSnackbar.error(e.toString());
      return false;
    }
  }

  @override
  void onClose() {
    goalCtrl.dispose();
    super.onClose();
  }
}
