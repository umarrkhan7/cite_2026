class NoteModel {
  NoteModel({
    required this.id,
    required this.title,
    required this.userId,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String userId;
  final DateTime createdAt;

  factory NoteModel.fromJson(Map<String, dynamic> json) => NoteModel(
    id: json['id'].toString(),
    title: json['title'] as String? ?? '',
    userId: json['user_id'] as String? ?? '',
    createdAt:
        DateTime.tryParse(json['created_at']?.toString() ?? '') ??
        DateTime.now(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'user_id': userId,
    'created_at': createdAt.toIso8601String(),
  };
}
