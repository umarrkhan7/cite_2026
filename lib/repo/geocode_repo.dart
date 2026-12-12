import 'dart:convert';

import 'package:http/http.dart' as http;

import '../services/app_config.dart';
import '../utils/strings/app_strings.dart';
import 'base_repo.dart';

class GeoResult {
  const GeoResult(this.label, this.lat, this.lng);
  final String label;
  final double lat;
  final double lng;
}

/// Geoapify address / place-name search (for the admin map picker).
class GeocodeRepo {
  Future<List<GeoResult>> search(
    String text, {
    double? lat,
    double? lng,
  }) async {
    final key = AppConfig.geoapifyKey;
    if (key.isEmpty) throw AppException(AppStrings.missingApiKey);
    final uri = Uri.parse('https://api.geoapify.com/v1/geocode/autocomplete')
        .replace(
          queryParameters: {
            'text': text,
            'limit': '6',
            'apiKey': key,
            if (lat != null) 'bias': 'proximity:$lng,$lat',
          },
        );
    try {
      final res = await http.get(uri).timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) throw AppException(AppStrings.apiFailed);
      final features =
          (jsonDecode(res.body) as Map<String, dynamic>)['features'] as List? ??
          const [];
      return features.map((f) {
        final p = ((f as Map)['properties'] as Map).cast<String, dynamic>();
        return GeoResult(
          (p['formatted'] as String?) ?? '',
          (p['lat'] as num).toDouble(),
          (p['lon'] as num).toDouble(),
        );
      }).toList();
    } on AppException {
      rethrow;
    } catch (_) {
      throw AppException(AppStrings.noInternet);
    }
  }
}
