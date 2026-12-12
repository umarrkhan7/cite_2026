import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';

import '../utils/strings/app_strings.dart';

/// Local notifications. Every call is wrapped so a notification problem
/// can never crash the app.
class NotificationService extends GetxService {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const _channel = AndroidNotificationDetails(
    'focus_channel',
    'Focus sessions',
    channelDescription: 'Focus timer updates',
    importance: Importance.high,
    priority: Priority.high,
  );
  static const _details = NotificationDetails(
    android: _channel,
    iOS: DarwinNotificationDetails(),
  );

  Future<NotificationService> init() async {
    try {
      _ready =
          await _plugin.initialize(
            settings: const InitializationSettings(
              android: AndroidInitializationSettings('@mipmap/ic_launcher'),
              iOS: DarwinInitializationSettings(),
            ),
          ) ??
          false;
    } catch (e) {
      debugPrint('Notifications disabled: $e');
    }
    return this;
  }

  /// Android 13+ asks the user once.
  Future<void> requestPermission() async {
    if (!_ready) return;
    try {
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
    } catch (_) {}
  }

  Future<void> _show(int id, String title, String body) async {
    if (!_ready) return;
    try {
      await _plugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: _details,
      );
    } catch (_) {}
  }

  /// Sent when the user leaves the app mid-session.
  Future<void> focusPaused() =>
      _show(1, AppStrings.notifPausedTitle, AppStrings.notifPausedBody);

  Future<void> sessionComplete(int points) => _show(
    2,
    AppStrings.sessionComplete,
    '${AppStrings.youEarned} +$points ${AppStrings.points}',
  );
}
