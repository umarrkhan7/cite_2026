import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/place_model.dart';
import '../repo/admin_places_repo.dart';

/// "New place added" feed built from admin places, with read state.
class NotificationsController extends GetxController {
  NotificationsController(this._repo);
  final AdminPlacesRepo _repo;
  static const _key = 'notif_last_read';

  final items = <PlaceModel>[].obs;
  final lastRead = Rxn<DateTime>();
  final isLoading = false.obs;
  final error = RxnString();

  bool isUnread(PlaceModel p) =>
      p.createdAt != null &&
      (lastRead.value == null || p.createdAt!.isAfter(lastRead.value!));

  int get unreadCount => items.where(isUnread).length;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    error.value = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      lastRead.value = raw == null ? null : DateTime.tryParse(raw);
      items.assignAll(await _repo.fetchAll());
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> markAllRead() async {
    final now = DateTime.now();
    lastRead.value = now;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, now.toIso8601String());
  }
}
