import 'package:flutter/widgets.dart' show StringCharacters;
import 'package:get/get.dart';

import '../models/study_session_model.dart';
import '../repo/auth_repo.dart';
import '../repo/session_repo.dart';
import '../utils/helpers/dialog_helper.dart';
import '../services/user_service.dart';
import '../utils/strings/app_strings.dart';

class HomeController extends GetxController {
  HomeController(this._authRepo, this._sessionRepo);
  final AuthRepo _authRepo;
  final SessionRepo _sessionRepo;
  final UserService users = Get.find<UserService>();

  final todaySessions = <StudySessionModel>[].obs;
  final recentSessions = <StudySessionModel>[].obs;
  final isLoading = false.obs;
  final error = RxnString();

  int get sessionsToday => todaySessions.length;
  int get focusMinutesToday =>
      todaySessions.fold(0, (sum, s) => sum + s.durationMinutes);
  int get dailyGoal => users.profile.value?.dailyGoalMinutes ?? 120;
  int get streak => users.profile.value?.liveStreak ?? 0;
  int get points => users.profile.value?.points ?? 0;
  double get goalProgress =>
      dailyGoal <= 0 ? 0 : (focusMinutesToday / dailyGoal).clamp(0.0, 1.0);

  String get displayName {
    final p = users.profile.value;
    final name = (p?.displayName.isNotEmpty ?? false)
        ? p!.displayName
        : (_authRepo.currentUser?.email ?? '').split('@').first;
    if (name.isEmpty) return AppStrings.student;
    return name[0].toUpperCase() + name.substring(1);
  }

  String get initial => displayName.characters.first.toUpperCase();

  String get greeting {
    final h = DateTime.now().hour;
    if (h < 12) return AppStrings.goodMorning;
    if (h < 17) return AppStrings.goodAfternoon;
    return AppStrings.goodEvening;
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
      final results = await Future.wait([
        _sessionRepo.completedToday(),
        _sessionRepo.recent(limit: 5),
      ]);
      todaySessions.assignAll(results[0]);
      recentSessions.assignAll(results[1]);
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() => DialogHelper.logout();
}
