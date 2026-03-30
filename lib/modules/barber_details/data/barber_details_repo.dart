import 'package:zkutz_customer/shared/services/api_service.dart';
import 'package:zkutz_customer/config/logger.dart';

class BarberDetailsRepo {
  Future<Map<String, dynamic>> fetchShopReviews({
    required String shopId,
    int page = 1,
    int perPage = 5,
  }) async {
    final api = ApiService();

    final response = await api.get(
      '/api/app/shop/$shopId/reviews',
      queryParameters: {
        'page': page,
        'per_page': perPage,
      },
    );

    if (response.statusCode == 200) {
      if (response.data is Map<String, dynamic>) {
        return response.data as Map<String, dynamic>;
      } else {
        AppLogger.warning('Fetch shop reviews response is not a Map: ${response.data}');
        return {'success': false, 'reviews': []};
      }
    } else {
      throw Exception('Failed to fetch shop reviews: ${response.statusCode}');
    }
  }
  Future<Map<String, dynamic>> addShopReview({
    required String shopId,
    required String userId,
    required String reviewBody,
    required int rating,
    required String token,
  }) async {
    final api = ApiService();
    api.setAuthToken(token);

    final data = {
      'user_id': userId,
      'review_body': reviewBody,
      'rating': rating,
    };

    final response = await api.post(
      '/api/shop/$shopId/add-review',
      data: data,
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      if (response.data is Map<String, dynamic>) {
        return response.data as Map<String, dynamic>;
      } else {
        AppLogger.warning('Add shop review response is not a Map: ${response.data}');
        return {'success': true};
      }
    } else {
      throw Exception('Failed to add shop review: ${response.statusCode}');
    }
  }

  Future<Map<String, dynamic>> addShopServiceReview({
    required String serviceId,
    required String userId,
    required String reviewBody,
    required int rating,
    required String token,
  }) async {
    final api = ApiService();
    api.setAuthToken(token);

    final data = {
      'user_id': userId,
      'review_body': reviewBody,
      'rating': rating,
    };

    final response = await api.post(
      '/api/shop/shop-service/$serviceId/add-shop-service-review',
      data: data,
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      if (response.data is Map<String, dynamic>) {
        return response.data as Map<String, dynamic>;
      } else {
        AppLogger.warning('Add shop service review response is not a Map: ${response.data}');
        return {'success': true};
      }
    } else {
      throw Exception('Failed to add shop service review: ${response.statusCode}');
    }
  }

  Future<Map<String, dynamic>> fetchShopServiceReviews({
    required String serviceId,
    int page = 1,
    int perPage = 5,
  }) async {
    final api = ApiService();

    final response = await api.get(
      '/api/shop/shop-service/$serviceId/reviews',
      queryParameters: {
        'page': page,
        'per_page': perPage,
      },
    );

    if (response.statusCode == 200) {
      if (response.data is Map<String, dynamic>) {
        return response.data as Map<String, dynamic>;
      } else {
        AppLogger.warning('Fetch shop service reviews response is not a Map: ${response.data}');
        return {'success': false, 'reviews': []};
      }
    } else {
      throw Exception('Failed to fetch shop service reviews: ${response.statusCode}');
    }
  }
}