import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/profile_model.dart';
import '../utils/api/api_keys.dart';
import '../utils/strings/app_strings.dart';
import 'base_repo.dart';

class ProfileRepo extends BaseRepo {
  String? get _uid => db.auth.currentUser?.id;

  Future<ProfileModel?> fetchMine() => guard(() async {
    final uid = _uid;
    if (uid == null) return null;
    final row = await db
        .from(Tables.profiles)
        .select()
        .eq('id', uid)
        .maybeSingle();
    return row == null ? null : ProfileModel.fromJson(row);
  });

  Future<void> updateDailyGoal(int minutes) => guard(
    () => db
        .from(Tables.profiles)
        .update({'daily_goal_minutes': minutes})
        .eq('id', _uid!),
  );

  Future<void> updateName(String name) => guard(
    () => db
        .from(Tables.profiles)
        .update({'display_name': name.trim()})
        .eq('id', _uid!),
  );

  Future<void> updateAccent(int accent) => guard(
    () => db.from(Tables.profiles).update({'accent': accent}).eq('id', _uid!),
  );

  /// Uploads to `avatars/{uid}/...` and saves the public URL on the profile.
  Future<String> uploadAvatar(
    Uint8List bytes,
    String extension,
  ) => guard(() async {
    final ext = extension.toLowerCase().replaceAll('.', '');
    final path = '$_uid/avatar_${DateTime.now().millisecondsSinceEpoch}.$ext';
    await db.storage
        .from(Buckets.avatars)
        .uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(
            contentType: 'image/${ext == 'jpg' ? 'jpeg' : ext}',
            upsert: true,
          ),
        );
    final url = db.storage.from(Buckets.avatars).getPublicUrl(path);
    await db.from(Tables.profiles).update({'avatar_url': url}).eq('id', _uid!);
    return url;
  });

  /// Verifies the current password by signing in again, then updates it.
  Future<void> changePassword(String oldPassword, String password) =>
      guard(() async {
        final email = db.auth.currentUser?.email ?? '';
        try {
          await db.auth.signInWithPassword(email: email, password: oldPassword);
        } on AuthException {
          throw AppException(AppStrings.wrongOldPassword);
        }
        await db.auth.updateUser(UserAttributes(password: password));
      });

  /// Admin only.
  Future<void> setActive(String userId, bool active) => guard(
    () =>
        db.from(Tables.profiles).update({'is_active': active}).eq('id', userId),
  );

  Future<List<LeaderboardEntry>> leaderboard({int limit = 20}) =>
      guard(() async {
        final rows = await db.rpc(Rpc.leaderboard, params: {'p_limit': limit});
        return (rows as List)
            .map((r) => LeaderboardEntry.fromJson(r as Map<String, dynamic>))
            .toList();
      });

  /// Admin only (RLS lets admins read all profiles).
  Future<List<ProfileModel>> allProfiles() => guard(() async {
    final rows = await db
        .from(Tables.profiles)
        .select()
        .order('points', ascending: false);
    return rows.map(ProfileModel.fromJson).toList();
  });
}
