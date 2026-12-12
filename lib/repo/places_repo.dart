import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/place_model.dart';
import '../services/app_config.dart';
import '../utils/api/api_keys.dart';
import '../utils/strings/app_strings.dart';
import 'base_repo.dart';

enum PlaceCategory { all, library, cafe, studyCentre }

extension PlaceCategoryX on PlaceCategory {
  String get label => switch (this) {
    PlaceCategory.all => AppStrings.all,
    PlaceCategory.library => AppStrings.library,
    PlaceCategory.cafe => AppStrings.cafe,
    PlaceCategory.studyCentre => AppStrings.studyCentre,
  };

  /// Geoapify category codes.
  String get apiCategories => switch (this) {
    PlaceCategory.all =>
      'education.library,catering.cafe,education.college,education.university',
    PlaceCategory.library => 'education.library',
    PlaceCategory.cafe => 'catering.cafe',
    PlaceCategory.studyCentre => 'education.college,education.university',
  };
}

class NoInternetException extends AppException {
  NoInternetException() : super(AppStrings.noInternet);
}

/// Result plus where it came from (network or offline cache).
class PlacesResult {
  PlacesResult(this.places, {this.cachedAt});
  final List<PlaceModel> places;
  final DateTime? cachedAt;
  bool get fromCache => cachedAt != null;
}

class PlacesRepo extends BaseRepo {
  static const _radiusMeters = 10000;
  static String _cacheKey(PlaceCategory c) => 'places_cache_${c.name}';

  /// Calls Geoapify. On no internet, falls back to the last cached list.
  Future<PlacesResult> nearby({
    required double lat,
    required double lng,
    required PlaceCategory category,
  }) async {
    final key = AppConfig.geoapifyKey;
    if (key.isEmpty) throw AppException(AppStrings.missingApiKey);

    final uri = Uri.parse(ApiKeys.geoapifyBase).replace(
      queryParameters: {
        'categories': category.apiCategories,
        'filter': 'circle:$lng,$lat,$_radiusMeters',
        'bias': 'proximity:$lng,$lat',
        'limit': '40',
        'apiKey': key,
      },
    );

    try {
      final res = await http.get(uri).timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) {
        throw AppException('${AppStrings.apiFailed} (${res.statusCode})');
      }
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      final features = (body['features'] as List?) ?? const [];
      final places = features
          .map((f) => PlaceModel.fromGeoapify(f as Map<String, dynamic>))
          .whereType<PlaceModel>()
          .toList();
      await _saveCache(category, places);
      return PlacesResult(places);
    } on SocketException {
      return _fromCacheOr(category, NoInternetException());
    } on http.ClientException {
      return _fromCacheOr(category, NoInternetException());
    } on TimeoutException {
      return _fromCacheOr(category, NoInternetException());
    } on FormatException {
      throw AppException(AppStrings.apiFailed);
    }
  }

  /// Places that admins listed (any distance; the controller sorts them).
  Future<List<PlaceModel>> adminPlaces(PlaceCategory category) =>
      guard(() async {
        var q = db.from(Tables.places).select();
        if (category != PlaceCategory.all) {
          q = q.eq('category', category.label);
        }
        final rows = await q;
        return rows.map(PlaceModel.fromAdminRow).toList();
      });

  Future<void> _saveCache(PlaceCategory c, List<PlaceModel> places) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _cacheKey(c),
      jsonEncode({
        'at': DateTime.now().toIso8601String(),
        'places': places.map((p) => p.toJson()).toList(),
      }),
    );
  }

  Future<PlacesResult> _fromCacheOr(PlaceCategory c, AppException e) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_cacheKey(c));
    if (raw == null) throw e;
    final data = jsonDecode(raw) as Map<String, dynamic>;
    final places = (data['places'] as List)
        .map((p) => PlaceModel.fromJson(p as Map<String, dynamic>))
        .toList();
    return PlacesResult(places, cachedAt: DateTime.parse(data['at'] as String));
  }
}
