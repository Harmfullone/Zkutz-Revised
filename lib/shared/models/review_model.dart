class Review {
  final String id;
  final String userId;
  final String userName;
  final String? userAvatar;
  final String reviewBody;
  final int rating;
  final int likes;
  final bool isVerified;
  final DateTime? createdAt;

  Review({
    required this.id,
    required this.userId,
    required this.userName,
    this.userAvatar,
    required this.reviewBody,
    required this.rating,
    required this.likes,
    this.isVerified = false,
    this.createdAt,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'] ?? '',
      userId: json['user_id'] ?? '',
      userName: json['user_name'] ?? json['name'] ?? 'Anonymous',
      userAvatar: json['user_avatar'] ?? json['avatar'],
      reviewBody: json['review_body'] ?? json['review'] ?? '',
      rating: json['rating'] ?? 5,
      likes: json['likes'] ?? 0,
      isVerified: json['is_verified'] ?? false,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'user_name': userName,
      'user_avatar': userAvatar,
      'review_body': reviewBody,
      'rating': rating,
      'likes': likes,
      'is_verified': isVerified,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}