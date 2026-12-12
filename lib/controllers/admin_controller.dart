import 'package:get/get.dart';

import '../models/place_model.dart';
import '../models/profile_model.dart';
import '../models/review_model.dart';
import '../repo/admin_places_repo.dart';
import '../repo/auth_repo.dart';
import '../repo/profile_repo.dart';
import '../repo/reviews_repo.dart';
import '../repo/session_repo.dart';
import '../routes/app_routes.dart';
import '../utils/helpers/dialog_helper.dart';
import '../services/user_service.dart';
import '../utils/helpers/snackbar_helper.dart';
import '../utils/strings/app_strings.dart';
import '../widgets/bar_chart.dart';

enum ReviewFilter { all, visible, hidden }

/// Admin = management only: analytics, places, reviews, users.
class AdminController extends GetxController {
  AdminController(
    this._reviews,
    this._profiles,
    this._sessions,
    this._places,
    this._auth,
  );
  final ReviewsRepo _reviews;
  final ProfileRepo _profiles;
  final SessionRepo _sessions;
  final AdminPlacesRepo _places;
  // ignore: unused_field
  final AuthRepo _auth;

  final tab = 0.obs;
  final reviews = <ReviewModel>[].obs;
  final users = <ProfileModel>[].obs;
  final places = <PlaceModel>[].obs;
  final favourites = <Map<String, dynamic>>[].obs;
  final weekSessions = <Map<String, dynamic>>[].obs;
  final sessionsCount = 0.obs;
  final filter = ReviewFilter.all.obs;
  final userQuery = ''.obs;
  final isLoading = false.obs;
  final error = RxnString();

  int get hiddenCount => reviews.where((r) => r.isHidden).length;
  int get studentCount => users.where((u) => !u.isAdmin).length;

  List<ReviewModel> get filtered => switch (filter.value) {
    ReviewFilter.all => reviews,
    ReviewFilter.visible => reviews.where((r) => !r.isHidden).toList(),
    ReviewFilter.hidden => reviews.where((r) => r.isHidden).toList(),
  };

  List<ProfileModel> get filteredUsers {
    final q = userQuery.value.trim().toLowerCase();
    final students = users.where((u) => !u.isAdmin);
    if (q.isEmpty) return students.toList();
    return students
        .where(
          (u) =>
              u.email.toLowerCase().contains(q) ||
              u.displayName.toLowerCase().contains(q),
        )
        .toList();
  }

  String get adminName =>
      Get.find<UserService>().profile.value?.displayName ?? 'Admin';

  // ---- Chart data ----
  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  /// Completed focus minutes per day, last 7 days.
  List<BarData> get focusPerDay {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return List.generate(7, (i) {
      final day = today.subtract(Duration(days: 6 - i));
      final mins = weekSessions
          .where((s) {
            final t = DateTime.parse(s['started_at'] as String).toLocal();
            return s['status'] == 'completed' &&
                t.year == day.year &&
                t.month == day.month &&
                t.day == day.day;
          })
          .fold<int>(0, (sum, s) => sum + (s['duration_minutes'] as int));
      return BarData(_days[day.weekday - 1], mins.toDouble());
    });
  }

  /// Total students at the end of each of the last 7 days (cumulative).
  List<BarData> get studentGrowth {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final students = users.where((u) => !u.isAdmin).toList();
    return List.generate(7, (i) {
      final day = today.subtract(Duration(days: 6 - i));
      final end = day.add(const Duration(days: 1));
      final total = students
          .where((u) => u.createdAt == null || u.createdAt!.isBefore(end))
          .length;
      return BarData(_days[day.weekday - 1], total.toDouble());
    });
  }

  /// New students in the last 7 days.
  int get newThisWeek {
    final since = DateTime.now().subtract(const Duration(days: 7));
    return users
        .where(
          (u) =>
              !u.isAdmin && u.createdAt != null && u.createdAt!.isAfter(since),
        )
        .length;
  }

  /// How many reviews gave 1..5 stars.
  List<BarData> get ratingDistribution => List.generate(
    5,
    (i) => BarData(
      '${i + 1}★',
      reviews.where((r) => r.rating == i + 1).length.toDouble(),
    ),
  );

  /// Most favourited places (all places, Geoapify + ours).
  List<BarData> get topFavourited {
    final counts = <String, int>{};
    for (final f in favourites) {
      final name = (f['name'] as String?) ?? '?';
      counts[name] = (counts[name] ?? 0) + 1;
    }
    final list = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return list.take(5).map((e) => BarData(e.key, e.value.toDouble())).toList();
  }

  /// Best rated places (min 1 review).
  List<BarData> get topRated {
    final byPlace = <String, List<int>>{};
    final names = <String, String>{};
    for (final r in reviews.where((r) => !r.isHidden)) {
      byPlace.putIfAbsent(r.placeId, () => []).add(r.rating);
      names[r.placeId] = r.placeName;
    }
    final list =
        byPlace.entries
            .map(
              (e) => BarData(
                '${names[e.key]} (${e.value.length})',
                e.value.reduce((a, b) => a + b) / e.value.length,
              ),
            )
            .toList()
          ..sort((a, b) => b.value.compareTo(a.value));
    return list.take(5).toList();
  }

  /// Rating + favourites for one of our places.
  (double avg, int reviews, int favs) statsFor(PlaceModel p) {
    final rs = reviews.where((r) => r.placeId == p.id).toList();
    final avg = rs.isEmpty
        ? 0.0
        : rs.fold<int>(0, (s, r) => s + r.rating) / rs.length;
    final favs = favourites.where((f) => f['place_id'] == p.id).length;
    return (avg, rs.length, favs);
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
      final weekAgo = DateTime.now().subtract(const Duration(days: 7));
      final r = await Future.wait([
        _reviews.all(),
        _profiles.allProfiles(),
        _sessions.countAll(),
        _places.fetchAll(),
        _places.allFavourites(),
        _places.sessionsSince(weekAgo),
      ]);
      reviews.assignAll(r[0] as List<ReviewModel>);
      users.assignAll(r[1] as List<ProfileModel>);
      sessionsCount.value = r[2] as int;
      places.assignAll(r[3] as List<PlaceModel>);
      favourites.assignAll(r[4] as List<Map<String, dynamic>>);
      weekSessions.assignAll(r[5] as List<Map<String, dynamic>>);
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> toggleHidden(ReviewModel r) async {
    try {
      await _reviews.setHidden(r.id, !r.isHidden);
      await load();
    } catch (e) {
      AppSnackbar.error(e.toString());
    }
  }

  Future<void> deleteReview(ReviewModel r) async {
    try {
      await _reviews.delete(r.id);
      reviews.removeWhere((x) => x.id == r.id);
    } catch (e) {
      AppSnackbar.error(e.toString());
    }
  }

  Future<void> deletePlace(PlaceModel p) async {
    try {
      await _places.delete(p.adminId);
      places.removeWhere((x) => x.id == p.id);
      AppSnackbar.success(AppStrings.placeDeleted);
    } catch (e) {
      AppSnackbar.error(e.toString());
    }
  }

  Future<void> openPlaceForm([PlaceModel? p]) async {
    final saved = await Get.toNamed(Routes.adminPlaceForm, arguments: p);
    if (saved == true) load();
  }

  Future<void> logout() => DialogHelper.logout();
}
