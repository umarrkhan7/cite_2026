import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/place_model.dart';
import '../repo/geocode_repo.dart';
import '../repo/places_repo.dart';
import '../repo/reviews_repo.dart';
import '../services/location_service.dart';
import '../utils/helpers/geo_helper.dart';

enum PlacesIssue { none, location, network, other }

enum PlaceSort { nearest, topRated, mostReviewed }

class PlacesController extends GetxController {
  PlacesController(this._repo);
  final PlacesRepo _repo;
  final LocationService _location = Get.find<LocationService>();

  final all = <PlaceModel>[].obs;
  final category = PlaceCategory.all.obs;
  final query = ''.obs;
  final showMap = false.obs;
  final isLoading = false.obs;
  final loadingLocation = false.obs;
  final error = RxnString();
  final issue = PlacesIssue.none.obs;
  final locationIssue = Rxn<LocationIssue>();
  final cachedAt = Rxn<DateTime>();

  /// Geoapify failed but our own places are still shown.
  final warning = RxnString();
  final userLat = RxnDouble();
  final userLng = RxnDouble();
  final searchCtrl = TextEditingController();

  // ---- Filters ----
  final sort = PlaceSort.nearest.obs;
  final minRating = 0.obs;

  /// When set, search around this city/area instead of GPS.
  final customCenter = Rxn<GeoResult>();
  final ratings = <String, (double, int)>{}.obs;
  final ReviewsRepo _reviews = ReviewsRepo();

  bool get hasFilters =>
      sort.value != PlaceSort.nearest ||
      minRating.value > 0 ||
      customCenter.value != null;

  (double, int)? ratingOf(String id) => ratings[id];

  void applyFilters({
    required PlaceSort sortBy,
    required int min,
    required GeoResult? center,
  }) {
    final centerChanged = center?.label != customCenter.value?.label;
    sort.value = sortBy;
    minRating.value = min;
    customCenter.value = center;
    if (centerChanged) load();
  }

  bool _loadedOnce = false;

  /// Filtered by search text, already sorted by distance.
  List<PlaceModel> get visible {
    final q = query.value.trim().toLowerCase();
    var list = all.where(
      (p) =>
          q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.address.toLowerCase().contains(q),
    );
    if (minRating.value > 0) {
      list = list.where((p) => (ratings[p.id]?.$1 ?? 0) >= minRating.value);
    }
    final out = list.toList();
    switch (sort.value) {
      case PlaceSort.nearest:
        break; // already sorted by distance
      case PlaceSort.topRated:
        out.sort(
          (a, b) => (ratings[b.id]?.$1 ?? 0).compareTo(ratings[a.id]?.$1 ?? 0),
        );
      case PlaceSort.mostReviewed:
        out.sort(
          (a, b) => (ratings[b.id]?.$2 ?? 0).compareTo(ratings[a.id]?.$2 ?? 0),
        );
    }
    return out;
  }

  /// Called when the Places tab is first opened.
  void ensureLoaded() {
    if (_loadedOnce) return;
    _loadedOnce = true;
    load();
  }

  void setCategory(PlaceCategory c) {
    if (category.value == c) return;
    category.value = c;
    load(reuseLocation: true);
  }

  void onSearch(String v) => query.value = v;

  Future<void> load({bool reuseLocation = false}) async {
    isLoading.value = true;
    error.value = null;
    issue.value = PlacesIssue.none;
    locationIssue.value = null;
    warning.value = null;
    try {
      double lat, lng;
      if (customCenter.value != null) {
        lat = customCenter.value!.lat;
        lng = customCenter.value!.lng;
        userLat.value = lat;
        userLng.value = lng;
      } else if (reuseLocation && userLat.value != null) {
        lat = userLat.value!;
        lng = userLng.value!;
      } else {
        loadingLocation.value = true;
        final pos = await _location.currentPosition();
        lat = pos.latitude;
        lng = pos.longitude;
        userLat.value = lat;
        userLng.value = lng;
        loadingLocation.value = false;
      }
      // Our admin-listed places + live Geoapify places, fetched together.
      final adminFuture = _repo
          .adminPlaces(category.value)
          .catchError((_) => <PlaceModel>[]);
      PlacesResult? result;
      Object? apiError;
      try {
        result = await _repo.nearby(
          lat: lat,
          lng: lng,
          category: category.value,
        );
      } catch (e) {
        apiError = e;
      }
      final admin = await adminFuture;
      if (result == null && admin.isEmpty) throw apiError!;
      warning.value = apiError?.toString();
      cachedAt.value = result?.cachedAt;
      // Haversine distance from the user, then sort nearest first.
      final withDistance =
          [...admin, ...?result?.places]
              .map(
                (p) =>
                    p.withDistance(GeoHelper.haversine(lat, lng, p.lat, p.lng)),
              )
              .where((p) => !p.isFeatured || p.distanceMeters! <= 10000)
              .toList()
            ..sort((a, b) => a.distanceMeters!.compareTo(b.distanceMeters!));
      all.assignAll(withDistance);
      // Ratings for sorting / filtering (ignore failures).
      try {
        ratings.assignAll(
          await _reviews.ratingsFor(withDistance.map((p) => p.id).toList()),
        );
      } catch (_) {}
    } on LocationException catch (e) {
      issue.value = PlacesIssue.location;
      locationIssue.value = e.issue;
      error.value = e.message;
    } on NoInternetException catch (e) {
      issue.value = PlacesIssue.network;
      error.value = e.message;
    } catch (e) {
      issue.value = PlacesIssue.other;
      error.value = e.toString();
    } finally {
      isLoading.value = false;
      loadingLocation.value = false;
    }
  }

  Future<void> fixLocation() async {
    switch (locationIssue.value) {
      case LocationIssue.serviceOff:
        await _location.openLocationSettings();
      case LocationIssue.deniedForever:
        await _location.openAppSettings();
      case LocationIssue.denied:
      case null:
        break;
    }
    await load();
  }

  @override
  void onClose() {
    searchCtrl.dispose();
    super.onClose();
  }
}
