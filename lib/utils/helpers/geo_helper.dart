import 'dart:math' as math;

/// Distance helpers.
class GeoHelper {
  GeoHelper._();

  static const double _earthRadiusM = 6371000;

  /// Great-circle distance in metres between two lat/lng points (Haversine).
  static double haversine(double lat1, double lng1, double lat2, double lng2) {
    double rad(double d) => d * math.pi / 180;
    final dLat = rad(lat2 - lat1);
    final dLng = rad(lng2 - lng1);
    final a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(rad(lat1)) *
            math.cos(rad(lat2)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    return 2 * _earthRadiusM * math.asin(math.sqrt(a));
  }

  /// 850 -> "850 m", 2345 -> "2.3 km"
  static String format(double? meters) {
    if (meters == null) return '';
    if (meters < 1000) return '${meters.round()} m';
    return '${(meters / 1000).toStringAsFixed(1)} km';
  }
}
