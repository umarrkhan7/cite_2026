import '../models/review_model.dart';
import '../utils/api/api_keys.dart';
import 'base_repo.dart';

class ReviewsRepo extends BaseRepo {
  Future<List<ReviewModel>> forPlace(String placeId) => guard(() async {
    final rows = await db
        .from(Tables.reviews)
        .select()
        .eq('place_id', placeId)
        .eq('is_hidden', false)
        .order('created_at', ascending: false);
    return rows.map(ReviewModel.fromJson).toList();
  });

  /// Average rating + count for many places at once.
  Future<Map<String, (double, int)>> ratingsFor(List<String> placeIds) =>
      guard(() async {
        if (placeIds.isEmpty) return {};
        final rows = await db
            .from(Tables.reviews)
            .select('place_id, rating')
            .inFilter('place_id', placeIds)
            .eq('is_hidden', false);
        final sums = <String, List<int>>{};
        for (final r in rows) {
          sums
              .putIfAbsent(r['place_id'] as String, () => [])
              .add((r['rating'] as num).toInt());
        }
        return sums.map(
          (k, v) =>
              MapEntry(k, (v.reduce((a, b) => a + b) / v.length, v.length)),
        );
      });

  /// One review per user per place: saving again updates it.
  Future<void> save({
    required String placeId,
    required String placeName,
    required int rating,
    required String comment,
    required String userName,
  }) => guard(
    () => db.from(Tables.reviews).upsert({
      'user_id': db.auth.currentUser!.id,
      'user_name': userName,
      'place_id': placeId,
      'place_name': placeName,
      'rating': rating,
      'comment': comment.trim(),
    }, onConflict: 'user_id,place_id'),
  );

  // ---- Admin ----
  Future<List<ReviewModel>> all() => guard(() async {
    final rows = await db
        .from(Tables.reviews)
        .select()
        .order('created_at', ascending: false);
    return rows.map(ReviewModel.fromJson).toList();
  });

  Future<void> setHidden(String id, bool hidden) => guard(
    () => db.from(Tables.reviews).update({'is_hidden': hidden}).eq('id', id),
  );

  Future<void> delete(String id) =>
      guard(() => db.from(Tables.reviews).delete().eq('id', id));
}
