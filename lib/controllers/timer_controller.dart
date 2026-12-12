import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../repo/session_repo.dart';
import '../services/notification_service.dart';
import '../services/user_service.dart';
import '../utils/helpers/snackbar_helper.dart';
import '../utils/strings/app_strings.dart';

enum TimerStatus { idle, running, paused, finishing }

/// Focus timer with anti-cheat:
/// - the server stamps start/finish times and decides the points;
/// - leaving the app pauses the timer (time away never counts);
/// - an unfinished session survives an app restart (restored as paused);
/// - starting on another device cancels this one server-side.
class TimerController extends GetxController with WidgetsBindingObserver {
  TimerController(this._repo);
  final SessionRepo _repo;

  static const _prefsKey = 'active_session';
  static const List<int> durations = [25, 45, 60];
  static const int demoDuration = 1;

  final selectedMinutes = 25.obs;
  final remaining = (25 * 60).obs;
  final status = TimerStatus.idle.obs;
  final isBusy = false.obs;
  final titleCtrl = TextEditingController();

  String? _sessionId;
  int _totalSeconds = 25 * 60;
  Timer? _ticker;

  /// Called after a session is completed (e.g. to refresh the dashboard).
  final completedCount = 0.obs;

  double get progress =>
      _totalSeconds == 0 ? 0 : 1 - remaining.value / _totalSeconds;

  String get clock {
    final m = (remaining.value ~/ 60).toString().padLeft(2, '0');
    final s = (remaining.value % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  bool get isActive => status.value != TimerStatus.idle;

  /// Halfway study check-in, only for sessions of 25+ minutes.
  bool _checkInShown = false;
  static const _questions = [
    'What is one key idea you have learned so far in this session?',
    'Explain the topic you are studying in one sentence.',
    'What is the hardest part of this topic for you?',
    'Name one question you still have about this topic.',
    'How will you use what you are studying today?',
    'Which technique are you using: notes, practice, or reading?',
    'What is the next small step after this session?',
    'Summarise the last page or problem you finished.',
  ];

  void _maybeCheckIn() {
    if (_checkInShown || selectedMinutes.value < 25) return;
    final elapsed = _totalSeconds - remaining.value;
    if (elapsed < _totalSeconds / 2) return;
    _checkInShown = true;
    final q = _questions[Random().nextInt(_questions.length)];
    final answer = TextEditingController();
    Get.dialog(
      AlertDialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 32),
        title: const Text(AppStrings.checkInTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(q),
            const SizedBox(height: 12),
            TextField(
              controller: answer,
              maxLines: 2,
              decoration: const InputDecoration(
                hintText: AppStrings.yourAnswer,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: Get.back, child: const Text(AppStrings.skip)),
          ElevatedButton(
            style: ElevatedButton.styleFrom(minimumSize: const Size(120, 44)),
            onPressed: () {
              Get.back();
              if (answer.text.trim().isNotEmpty) {
                AppSnackbar.success(AppStrings.thanksAnswer);
              }
            },
            child: const Text(AppStrings.sendAnswer),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  /// Custom duration 1-240 minutes.
  void setCustom(int minutes) {
    if (isActive || minutes < 1 || minutes > 240) return;
    selectDuration(minutes);
  }

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    Get.find<NotificationService>().requestPermission();
    _restore();
  }

  void selectDuration(int minutes) {
    if (isActive) return;
    selectedMinutes.value = minutes;
    _totalSeconds = minutes * 60;
    remaining.value = _totalSeconds;
  }

  Future<void> start() async {
    if (isBusy.value) return;
    isBusy.value = true;
    try {
      final s = await _repo.start(selectedMinutes.value, titleCtrl.text);
      _sessionId = s.id;
      _totalSeconds = selectedMinutes.value * 60;
      remaining.value = _totalSeconds;
      _checkInShown = false;
      status.value = TimerStatus.running;
      _startTicker();
      await _persist();
    } catch (e) {
      AppSnackbar.error(e.toString());
    } finally {
      isBusy.value = false;
    }
  }

  void pause() {
    if (status.value != TimerStatus.running) return;
    _ticker?.cancel();
    status.value = TimerStatus.paused;
    _persist();
  }

  void resume() {
    if (status.value != TimerStatus.paused) return;
    status.value = TimerStatus.running;
    _startTicker();
  }

  Future<void> giveUp() async {
    final id = _sessionId;
    _reset();
    if (id != null) {
      try {
        await _repo.cancel(id);
      } catch (_) {}
    }
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (remaining.value <= 1) {
        remaining.value = 0;
        _ticker?.cancel();
        _complete();
      } else {
        remaining.value--;
        _maybeCheckIn();
        if (remaining.value % 5 == 0) _persist();
      }
    });
  }

  Future<void> _complete() async {
    final id = _sessionId;
    if (id == null || status.value == TimerStatus.finishing) return;
    status.value = TimerStatus.finishing;
    try {
      final s = await _repo.complete(id, _totalSeconds);
      _reset();
      completedCount.value++;
      Get.find<NotificationService>().sessionComplete(s.points);
      await Get.find<UserService>().refreshProfile();
      Get.dialog(
        AlertDialog(
          title: const Text(AppStrings.sessionComplete),
          content: Text(
            '${AppStrings.youEarned} +${s.points} ${AppStrings.points} 🎉',
          ),
          actions: [
            TextButton(onPressed: Get.back, child: const Text(AppStrings.ok)),
          ],
        ),
      );
    } catch (e) {
      // Server refused (too early / already done / cancelled elsewhere).
      _reset();
      AppSnackbar.error(e.toString());
    }
  }

  void _reset() {
    _ticker?.cancel();
    _sessionId = null;
    status.value = TimerStatus.idle;
    _totalSeconds = selectedMinutes.value * 60;
    remaining.value = _totalSeconds;
    _clearPersisted();
  }

  // ---- App switching ----
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      if (status.value == TimerStatus.running) {
        pause();
        _pausedByLeaving = true;
        Get.find<NotificationService>().focusPaused();
      }
    } else if (state == AppLifecycleState.resumed && _pausedByLeaving) {
      _pausedByLeaving = false;
      AppSnackbar.info(AppStrings.pausedLeftApp);
    }
  }

  bool _pausedByLeaving = false;

  // ---- Restart handling ----
  Future<void> _persist() async {
    if (_sessionId == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _prefsKey,
      jsonEncode({
        'id': _sessionId,
        'minutes': selectedMinutes.value,
        'remaining': remaining.value,
      }),
    );
  }

  Future<void> _clearPersisted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefsKey);
  }

  Future<void> _restore() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    if (raw == null) return;
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      _sessionId = j['id'] as String;
      selectedMinutes.value = j['minutes'] as int;
      _totalSeconds = selectedMinutes.value * 60;
      remaining.value = (j['remaining'] as int).clamp(1, _totalSeconds);
      status.value = TimerStatus.paused;
      AppSnackbar.info(AppStrings.sessionRestored);
    } catch (_) {
      await _clearPersisted();
    }
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    titleCtrl.dispose();
    super.onClose();
  }
}
