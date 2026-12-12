/// Row of the `study_sessions` table.
class StudySessionModel {
  const StudySessionModel({
    required this.id,
    required this.title,
    required this.durationMinutes,
    required this.startedAt,
    this.completedAt,
    this.status = 'completed',
    this.points = 0,
  });

  final String id;
  final String title;
  final int durationMinutes;
  final DateTime startedAt;
  final DateTime? completedAt;

  /// 'running' | 'paused' | 'completed' | 'cancelled'
  final String status;
  final int points;

  bool get isCompleted => status == 'completed';

  factory StudySessionModel.fromJson(Map<String, dynamic> json) =>
      StudySessionModel(
        id: json['id'].toString(),
        title: (json['title'] as String?) ?? 'Focus session',
        durationMinutes: (json['duration_minutes'] as num?)?.toInt() ?? 0,
        startedAt: DateTime.parse(json['started_at'] as String).toLocal(),
        completedAt: json['completed_at'] == null
            ? null
            : DateTime.parse(json['completed_at'] as String).toLocal(),
        status: (json['status'] as String?) ?? 'completed',
        points: (json['points'] as num?)?.toInt() ?? 0,
      );
}
