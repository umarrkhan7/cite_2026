import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/place_model.dart';
import '../utils/api/api_keys.dart';
import 'base_repo.dart';

/// CRUD for admin-listed places + photo upload to Storage.
class AdminPlacesRepo extends BaseRepo {
  Future<List<PlaceModel>> fetchAll() => guard(() async {
    final rows = await db
        .from(Tables.places)
        .select()
        .order('created_at', ascending: false);
    return rows.map(PlaceModel.fromAdminRow).toList();
  });

  Map<String, dynamic> _row({
    required String name,
    required String address,
    required String category,
    required double lat,
    required double lng,
    String? description,
    String? photoUrl,
  }) => {
    'name': name.trim(),
    'address': address.trim(),
    'category': category,
    'lat': lat,
    'lng': lng,
    'description': (description ?? '').trim().isEmpty
        ? null
        : description!.trim(),
    'photo_url': photoUrl,
  };

  Future<void> create({
    required String name,
    required String address,
    required String category,
    required double lat,
    required double lng,
    String? description,
    String? photoUrl,
  }) => guard(
    () => db
        .from(Tables.places)
        .insert(
          _row(
            name: name,
            address: address,
            category: category,
            lat: lat,
            lng: lng,
            description: description,
            photoUrl: photoUrl,
          ),
        ),
  );

  Future<void> update(
    String id, {
    required String name,
    required String address,
    required String category,
    required double lat,
    required double lng,
    String? description,
    String? photoUrl,
  }) => guard(
    () => db
        .from(Tables.places)
        .update(
          _row(
            name: name,
            address: address,
            category: category,
            lat: lat,
            lng: lng,
            description: description,
            photoUrl: photoUrl,
          ),
        )
        .eq('id', id),
  );

  Future<void> delete(String id) =>
      guard(() => db.from(Tables.places).delete().eq('id', id));

  /// Uploads bytes to the public `place-photos` bucket, returns the URL.
  Future<String> uploadPhoto(Uint8List bytes, String extension) =>
      guard(() async {
        final ext = extension.toLowerCase().replaceAll('.', '');
        final path = 'places/${DateTime.now().millisecondsSinceEpoch}.$ext';
        await db.storage
            .from(Buckets.placePhotos)
            .uploadBinary(
              path,
              bytes,
              fileOptions: FileOptions(
                contentType: 'image/${ext == 'jpg' ? 'jpeg' : ext}',
                upsert: true,
              ),
            );
        return db.storage.from(Buckets.placePhotos).getPublicUrl(path);
      });

  // ---- Analytics ----
  Future<List<Map<String, dynamic>>> allFavourites() => guard(
    () async => List<Map<String, dynamic>>.from(
      await db.from(Tables.favourites).select('place_id, name'),
    ),
  );

  Future<List<Map<String, dynamic>>> sessionsSince(DateTime since) => guard(
    () async => List<Map<String, dynamic>>.from(
      await db
          .from(Tables.sessions)
          .select('started_at, status, duration_minutes')
          .gte('started_at', since.toUtc().toIso8601String()),
    ),
  );
}
