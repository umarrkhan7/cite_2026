import '../models/study_session_model.dart';
import '../utils/api/api_keys.dart';
import 'base_repo.dart';

/// Sessions are only written through server functions (anti-cheat):
/// the server stamps the times and awards the points.
class SessionRepo extends BaseRepo {
  Future<StudySessionModel> start(int minutes, String title) => guard(() async {
    final row = await db.rpc(
      Rpc.startSession,
      params: {'p_duration': minutes, 'p_title': title},
    );
    return StudySessionModel.fromJson(row as Map<String, dynamic>);
  });

  Future<StudySessionModel> complete(String id, int focusedSeconds) =>
      guard(() async {
        final row = await db.rpc(
          Rpc.completeSession,
          params: {'p_id': id, 'p_focused_seconds': focusedSeconds},
        );
        return StudySessionModel.fromJson(row as Map<String, dynamic>);
      });

  Future<void> cancel(String id) =>
      guard(() => db.rpc(Rpc.cancelSession, params: {'p_id': id}));

  Future<List<StudySessionModel>> recent({int limit = 20}) => guard(() async {
    final rows = await db
        .from(Tables.sessions)
        .select()
        .eq('user_id', db.auth.currentUser!.id)
        .neq('status', 'running')
        .order('started_at', ascending: false)
        .limit(limit);
    return rows.map(StudySessionModel.fromJson).toList();
  });

  /// Completed sessions since local midnight.
  Future<List<StudySessionModel>> completedToday() => guard(() async {
    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day).toUtc();
    final rows = await db
        .from(Tables.sessions)
        .select()
        .eq('user_id', db.auth.currentUser!.id)
        .eq('status', 'completed')
        .gte('completed_at', midnight.toIso8601String());
    return rows.map(StudySessionModel.fromJson).toList();
  });

  /// Admin only: one student's sessions.
  Future<List<StudySessionModel>> forUser(String userId) => guard(() async {
    final rows = await db
        .from(Tables.sessions)
        .select()
        .eq('user_id', userId)
        .order('started_at', ascending: false)
        .limit(50);
    return rows.map(StudySessionModel.fromJson).toList();
  });

  /// Admin only: total sessions count.
  Future<int> countAll() => guard(() async {
    final res = await db.from(Tables.sessions).select('id').count();
    return res.count;
  });
}
