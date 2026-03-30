class ShopReviewsResponse {
  final int count;
  final int totalPages;
  final int currentPage;
  final int perPage;
  final List<ShopReview> results;

  ShopReviewsResponse({
    required this.count,
    required this.totalPages,
    required this.currentPage,
    required this.perPage,
    required this.results,
  });

  factory ShopReviewsResponse.fromJson(Map<String, dynamic> json) {
    return ShopReviewsResponse(
      count: json['count'] ?? 0,
      totalPages: json['total_pages'] ?? 0,
      currentPage: json['current_page'] ?? 1,
      perPage: json['per_page'] ?? 5,
      results: (json['results'] as List<dynamic>?)
          ?.map((review) => ShopReview.fromJson(review as Map<String, dynamic>))
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'count': count,
      'total_pages': totalPages,
      'current_page': currentPage,
      'per_page': perPage,
      'results': results.map((review) => review.toJson()).toList(),
    };
  }
}

class ShopReview {
  final String reviewId;
  final String reviewBody;
  final int reviewRating;

  ShopReview({
    required this.reviewId,
    required this.reviewBody,
    required this.reviewRating,
  });

  factory ShopReview.fromJson(Map<String, dynamic> json) {
    return ShopReview(
      reviewId: json['review_id'] ?? '',
      reviewBody: json['review_body'] ?? '',
      reviewRating: json['review_rating'] ?? 5,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'review_id': reviewId,
      'review_body': reviewBody,
      'review_rating': reviewRating,
    };
  }
}