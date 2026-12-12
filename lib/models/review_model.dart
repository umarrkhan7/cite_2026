/// Row of `reviews`.
class ReviewModel {
  const ReviewModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.placeId,
    required this.placeName,
    required this.rating,
    required this.comment,
    required this.createdAt,
    this.isHidden = false,
  });

  final String id;
  final String userId;
  final String userName;
  final String placeId;
  final String placeName;
  final int rating;
  final String comment;
  final DateTime createdAt;
  final bool isHidden;

  factory ReviewModel.fromJson(Map<String, dynamic> j) => ReviewModel(
    id: j['id'] as String,
    userId: j['user_id'] as String,
    userName: (j['user_name'] as String?) ?? 'Student',
    placeId: j['place_id'] as String,
    placeName: (j['place_name'] as String?) ?? '',
    rating: (j['rating'] as num).toInt(),
    comment: (j['comment'] as String?) ?? '',
    createdAt: DateTime.parse(j['created_at'] as String).toLocal(),
    isHidden: (j['is_hidden'] as bool?) ?? false,
  );
}
