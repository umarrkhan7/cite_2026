import '../models/place_model.dart';
import '../utils/api/api_keys.dart';
import 'base_repo.dart';

class FavouritesRepo extends BaseRepo {
  Future<List<PlaceModel>> fetch() => guard(() async {
    final rows = await db
        .from(Tables.favourites)
        .select()
        .eq('user_id', db.auth.currentUser!.id)
        .order('created_at', ascending: false);
    return rows.map(PlaceModel.fromJson).toList();
  });

  Future<void> add(PlaceModel p) => guard(
    () => db.from(Tables.favourites).upsert({
      'user_id': db.auth.currentUser!.id,
      'place_id': p.id,
      'name': p.name,
      'address': p.address,
      'category': p.category,
      'lat': p.lat,
      'lng': p.lng,
    }, onConflict: 'user_id,place_id'),
  );

  Future<void> remove(String placeId) => guard(
    () => db
        .from(Tables.favourites)
        .delete()
        .eq('user_id', db.auth.currentUser!.id)
        .eq('place_id', placeId),
  );
}
