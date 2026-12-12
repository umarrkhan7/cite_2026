import 'package:cite_2026_app/models/place_model.dart';
import 'package:cite_2026_app/models/profile_model.dart';
import 'package:cite_2026_app/utils/helpers/geo_helper.dart';
import 'package:cite_2026_app/utils/helpers/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('haversine: Islamabad to Rawalpindi is about 14 km', () {
    final d = GeoHelper.haversine(33.6844, 73.0479, 33.5651, 73.0169);
    expect(d, closeTo(13600, 600));
    expect(GeoHelper.format(850), '850 m');
    expect(GeoHelper.format(2345), '2.3 km');
  });

  test('parses a Geoapify feature', () {
    final p = PlaceModel.fromGeoapify({
      'properties': {
        'place_id': 'abc',
        'name': 'Central Library',
        'formatted': 'F-6, Islamabad',
        'lat': 33.7,
        'lon': 73.0,
        'categories': ['education', 'education.library'],
      },
    });
    expect(p!.name, 'Central Library');
    expect(p.category, 'Library');
    expect(PlaceModel.fromGeoapify({'properties': {}}), isNull);
  });

  test('review and goal validation', () {
    expect(Validators.review(''), isNotNull);
    expect(Validators.review('ok'), isNotNull);
    expect(Validators.review('Quiet and good wifi'), isNull);
    expect(Validators.goal('5'), isNotNull);
    expect(Validators.goal('120'), isNull);
    expect(Validators.confirm(() => 'abc123')('abc124'), isNotNull);
    expect(Validators.name('A'), isNotNull);
  });

  test('streak resets if a day is missed', () {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final fresh = ProfileModel(id: '1', streak: 4, lastStudyDate: today);
    final stale = ProfileModel(
      id: '1',
      streak: 4,
      lastStudyDate: today.subtract(const Duration(days: 3)),
    );
    expect(fresh.liveStreak, 4);
    expect(stale.liveStreak, 0);
  });
}
