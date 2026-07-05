import 'package:dio/dio.dart';
import 'package:zkutz_customer/shared/models/shop_model.dart';
import 'package:zkutz_customer/shared/services/api_service.dart';
import 'package:zkutz_customer/shared/services/shared_prefs_service.dart';
import 'package:zkutz_customer/config/logger.dart';

class ShopsService {
  final ApiService _apiService;

  ShopsService({required ApiService apiService}) : _apiService = apiService;

  /// Get nearby shops based on location
  // Future<NearbyShopsResponse> getNearbyShops(NearbyShopsRequest request) async {
  //   try {
  //     AppLogger.info(
  //       '🏪 Fetching nearby shops for location: ${request.latitude}, ${request.longitude}',
  //     );
  //     AppLogger.info('📋 Request data: ${request.toJson()}');

  //     // Get user ID from JWT claims
  //     final userId = SharedPrefsService.getUserIdFromClaims();
  //     if (userId == null) {
  //       AppLogger.error('User ID not found in JWT claims');
  //       return const NearbyShopsResponse(
  //         success: false,
  //         message: 'User not authenticated',
  //         shops: [],
  //       );
  //     }

  //     final response = await _apiService.get(
  //       '/api/app/user/$userId/get_shops_nearby',
  //       queryParameters: {
  //         'latitude': request.latitude,
  //         'longitude': request.longitude,
  //         'page': request.page,
  //         'per_page': request.perPage,
  //       },
  //     );

  //     AppLogger.info('✅ Raw API response: ${response.data}');

  //     final nearbyShopsResponse = NearbyShopsResponse.fromJson(response.data);

  //     AppLogger.info(
  //       '📋 Parsed response - Success: ${nearbyShopsResponse.success}, '
  //       'Shops count: ${nearbyShopsResponse.shops.length}',
  //     );

  //     return nearbyShopsResponse;
  //   } on DioException catch (e) {
  //     AppLogger.error('Get nearby shops error', e);
  //     return NearbyShopsResponse(
  //       success: false,
  //       message: _getErrorMessage(e),
  //       shops: const [],
  //     );
  //   } catch (e) {
  //     AppLogger.error('Unexpected get nearby shops error', e);
  //     return const NearbyShopsResponse(
  //       success: false,
  //       message: 'An unexpected error occurred',
  //       shops: [],
  //     );
  //   }
  // }

  // Future<NearbyShopsResponse> getNearbyShops(NearbyShopsRequest request) async {
  //   try {
  //     AppLogger.info(
  //       '🏪 Fetching nearby shops for location: ${request.latitude}, ${request.longitude}',
  //     );
  //     final userId = SharedPrefsService.getUserIdFromClaims();
  //     if (userId == null) {
  //       AppLogger.error('User ID not found in JWT claims');
  //       return const NearbyShopsResponse(
  //         success: false,
  //         message: 'User not authenticated',
  //         shops: [],
  //       );
  //     }

  //     // ✅ Use POST with JSON body instead of GET with query parameters
  //     // final response = await _apiService.post(
  //     //   '/api/app/user/$userId/get_shops_nearby',
  //     //   data: {
  //     //     'latitude': request.latitude,
  //     //     'longitude': request.longitude,
  //     //     'page': request.page,
  //     //     'per_page': request.perPage,
  //     //   },
  //     // );

  //     final response = await _apiService.request(
  //       '/api/app/user/$userId/get_shops_nearby',
  //       method: 'GET',
  //       data: {
  //         'latitude': request.latitude,
  //         'longitude': request.longitude,
  //         'page': request.page,
  //         'per_page': request.perPage,
  //       },
  //     );

  //     AppLogger.info('✅ Raw API response: ${response.data}');
  //     return NearbyShopsResponse.fromJson(response.data);
  //   } on DioException catch (e) {
  //     AppLogger.error('Get nearby shops error', e);
  //     return NearbyShopsResponse(
  //       success: false,
  //       message: _getErrorMessage(e),
  //       shops: const [],
  //     );
  //   } catch (e) {
  //     AppLogger.error('Unexpected get nearby shops error', e);
  //     return const NearbyShopsResponse(
  //       success: false,
  //       message: 'An unexpected error occurred',
  //       shops: [],
  //     );
  //   }
  // }

  // NEW IMPLEMENTATION – replace the old getNearbyShops
  Future<NearbyShopsResponse> getNearbyShops({
    required double latitude,
    required double longitude,
    int page = 1,
    int perPage = 10,
    String? distanceRange, // e.g. "0,2"
    String? costRange, // e.g. "0,20"
    String? sortType, // "distance" or "cost"
  }) async {
    try {
      final userId = SharedPrefsService.getUserIdFromClaims();
      if (userId == null) {
        return const NearbyShopsResponse(
          success: false,
          message: 'User not authenticated',
          shops: [],
        );
      }

      final queryParams = <String, dynamic>{
        'latitude': latitude,
        'longitude': longitude,
        'page': page,
        'per_page': perPage,
      };
      if (distanceRange != null) queryParams['distance_range'] = distanceRange;
      if (costRange != null) queryParams['cost_range'] = costRange;
      if (sortType != null) queryParams['sort_type'] = sortType;

      // ✅ CORRECT: GET with query parameters, no body
      final response = await _apiService.get(
        '/api/app/user/$userId/get_shops_nearby',
        queryParameters: queryParams,
      );

      return NearbyShopsResponse.fromJson(response.data);
    } on DioException catch (e) {
      AppLogger.error('Get nearby shops error', e);
      return NearbyShopsResponse(
        success: false,
        message: _getErrorMessage(e),
        shops: [],
      );
    }
  }

  /// Get shop details by ID
  Future<Shop?> getShopDetails(String shopId) async {
    try {
      AppLogger.info('🏪 Fetching shop details for ID: $shopId');

      final response = await _apiService.get('/shops/$shopId');

      AppLogger.info('✅ Shop details response: ${response.data}');

      if (response.data['success'] == true && response.data['data'] != null) {
        return Shop.fromJson(response.data['data']);
      }

      return null;
    } on DioException catch (e) {
      AppLogger.error('Get shop details error', e);
      return null;
    } catch (e) {
      AppLogger.error('Unexpected get shop details error', e);
      return null;
    }
  }

  /// Search shops by query
  Future<NearbyShopsResponse> searchShops({
    required String query,
    required double latitude,
    required double longitude,
    int page = 1,
    int perPage = 10,
  }) async {
    try {
      AppLogger.info('🔍 Searching shops with query: $query');

      final userId = SharedPrefsService.getUserIdFromClaims();
      if (userId == null) {
        AppLogger.error('User ID not found in JWT claims');
        return const NearbyShopsResponse(
          success: false,
          message: 'User not authenticated',
          shops: [],
        );
      }

      final response = await _apiService.get(
        '/api/app/user/$userId/search_shops',
        queryParameters: {
          'query': query,
          'latitude': latitude,
          'longitude': longitude,
          'page': page,
          'per_page': perPage,
        },
      );

      AppLogger.info('✅ Search shops response: ${response.data}');

      return NearbyShopsResponse.fromJson(response.data);
    } on DioException catch (e) {
      AppLogger.error('Search shops error', e);
      return NearbyShopsResponse(
        success: false,
        message: _getErrorMessage(e),
        shops: const [],
      );
    } catch (e) {
      AppLogger.error('Unexpected search shops error', e);
      return const NearbyShopsResponse(
        success: false,
        message: 'An unexpected error occurred',
        shops: [],
      );
    }
  }

  /// Get featured shops
  Future<NearbyShopsResponse> getFeaturedShops({
    required double latitude,
    required double longitude,
    int page = 1,
    int perPage = 10,
  }) async {
    try {
      AppLogger.info('⭐ Fetching featured shops');

      final userId = SharedPrefsService.getUserIdFromClaims();
      if (userId == null) {
        AppLogger.error('User ID not found in JWT claims');
        return const NearbyShopsResponse(
          success: false,
          message: 'User not authenticated',
          shops: [],
        );
      }

      final response = await _apiService.get(
        '/api/app/user/$userId/get_featured_shops',
        queryParameters: {
          'latitude': latitude,
          'longitude': longitude,
          'page': page,
          'per_page': perPage,
        },
      );

      AppLogger.info('✅ Featured shops response: ${response.data}');

      return NearbyShopsResponse.fromJson(response.data);
    } on DioException catch (e) {
      AppLogger.error('Get featured shops error', e);
      return NearbyShopsResponse(
        success: false,
        message: _getErrorMessage(e),
        shops: const [],
      );
    } catch (e) {
      AppLogger.error('Unexpected get featured shops error', e);
      return const NearbyShopsResponse(
        success: false,
        message: 'An unexpected error occurred',
        shops: [],
      );
    }
  }

  /// Create or update shop bookmark
  Future<bool> createBookmark({
    required String shopId,
    required bool bookmarkFlag,
  }) async {
    try {
      AppLogger.info(
        '🔖 Creating bookmark for shop: $shopId, flag: $bookmarkFlag',
      );

      // Get user ID from JWT claims
      final userId = SharedPrefsService.getUserIdFromClaims();
      if (userId == null) {
        AppLogger.error('User ID not found in JWT claims');
        return false;
      }

      final response = await _apiService.post(
        '/api/user/$userId/create-bookmark',
        data: {'shop_id': shopId, 'bookmark_flag': bookmarkFlag},
      );

      AppLogger.info('✅ Bookmark response: ${response.data}');

      // Check if the response indicates success
      if (response.statusCode == 200 || response.statusCode == 201) {
        if (response.data is Map<String, dynamic>) {
          final data = response.data as Map<String, dynamic>;
          return data['success'] ?? true;
        }
        return true;
      }

      return false;
    } on DioException catch (e) {
      AppLogger.error('Create bookmark error', e);
      return false;
    } catch (e) {
      AppLogger.error('Unexpected create bookmark error', e);
      return false;
    }
  }

  /// Get user's bookmarked shops
  Future<NearbyShopsResponse> getBookmarkedShops({
    int page = 1,
    int perPage = 10,
  }) async {
    try {
      AppLogger.info('📚 Fetching bookmarked shops');

      // Get user ID from JWT claims
      final userId = SharedPrefsService.getUserIdFromClaims();
      if (userId == null) {
        AppLogger.error('User ID not found in JWT claims');
        return const NearbyShopsResponse(
          success: false,
          message: 'User not authenticated',
          shops: [],
        );
      }

      final response = await _apiService.get(
        '/api/user/$userId/bookmarks',
        queryParameters: {'page': page, 'per_page': perPage},
      );

      AppLogger.info('✅ Bookmarked shops response: ${response.data}');

      return NearbyShopsResponse.fromJson(response.data);
    } on DioException catch (e) {
      AppLogger.error('Get bookmarked shops error', e);
      return NearbyShopsResponse(
        success: false,
        message: _getErrorMessage(e),
        shops: const [],
      );
    } catch (e) {
      AppLogger.error('Unexpected get bookmarked shops error', e);
      return const NearbyShopsResponse(
        success: false,
        message: 'An unexpected error occurred',
        shops: [],
      );
    }
  }

  /// Get shop services by shop ID
  Future<ServicesResponse?> getShopServices(String shopId) async {
    try {
      AppLogger.info('🛠️ Fetching services for shop: $shopId');

      final response = await _apiService.get('/api/app/shop/$shopId/services');

      AppLogger.info('✅ Shop services response: ${response.data}');

      if (response.data is! Map<String, dynamic>) {
        AppLogger.error(
          'Invalid response data type: ${response.data.runtimeType}',
        );
        return null;
      }

      return ServicesResponse.fromJson(response.data);
    } on DioException catch (e) {
      AppLogger.error('Get shop services error', e);
      return null;
    } catch (e) {
      AppLogger.error('Unexpected get shop services error', e);
      return null;
    }
  }

  /// Get shop reviews by shop ID
  Future<Map<String, dynamic>?> getShopReviews({
    required String shopId,
    int page = 1,
    int perPage = 5,
  }) async {
    try {
      AppLogger.info('📝 Fetching reviews for shop: $shopId');
      final response = await _apiService.get(
        '/api/app/shop/$shopId/reviews',
        queryParameters: {'page': page, 'per_page': perPage},
      );
      AppLogger.info('✅ Shop reviews response: ${response.data}');
      if (response.data is Map<String, dynamic>) {
        return response.data as Map<String, dynamic>;
      }
      return null;
    } on DioException catch (e) {
      AppLogger.error('Get shop reviews error', e);
      return null;
    } catch (e) {
      AppLogger.error('Unexpected get shop reviews error', e);
      return null;
    }
  }

  /// Get detailed shop information by ID
  Future<ShopDetails?> getDetailedShopInfo(String shopId) async {
    try {
      AppLogger.info('🏪 Fetching detailed shop info for ID: $shopId');

      final response = await _apiService.get(
        '/api/app/shop/$shopId/get_shop_details',
      );

      AppLogger.info('✅ Detailed shop info response: ${response.data}');

      if (response.data is Map<String, dynamic>) {
        return ShopDetails.fromJson(response.data);
      }

      return null;
    } on DioException catch (e) {
      AppLogger.error('Get detailed shop info error', e);
      return null;
    } catch (e) {
      AppLogger.error('Unexpected get detailed shop info error', e);
      return null;
    }
  }

  Future<NearbyShopsResponse> sortShops({
    required double latitude,
    required double longitude,
    required String sortType,
    int page = 1,
    int perPage = 10,
  }) async {
    final userId = SharedPrefsService.getUserIdFromClaims();
    if (userId == null) throw Exception('User not authenticated');
    final response = await _apiService.get(
      '/api/app/sort_shops',
      queryParameters: {
        'latitude': latitude,
        'longitude': longitude,
        'sort_type': sortType,
        'page': page,
        'page_size': perPage,
      },
    );
    return NearbyShopsResponse.fromJson(response.data);
  }

  Future<NearbyShopsResponse> filterShops({
    required double latitude,
    required double longitude,
    String? distanceRange,
    String? costRange,
    String? shopName,
    int page = 1,
    int perPage = 10,
  }) async {
    final userId = SharedPrefsService.getUserIdFromClaims();
    if (userId == null) throw Exception('User not authenticated');
    final params = <String, dynamic>{
      'latitude': latitude,
      'longitude': longitude,
      'page': page,
      'page_size': perPage,
    };
    if (distanceRange != null) params['distance_range'] = distanceRange;
    if (costRange != null) params['cost_range'] = costRange;
    if (shopName != null && shopName.isNotEmpty) params['shop_name'] = shopName;
    final response = await _apiService.get(
      '/api/app/filter_shops',
      queryParameters: params,
    );
    return NearbyShopsResponse.fromJson(response.data);
  }

  /// Helper method to extract error message from DioException
  String _getErrorMessage(DioException error) {
    AppLogger.error('DioException details: ${error.toString()}');
    AppLogger.error('Response data: ${error.response?.data}');
    AppLogger.error('Status code: ${error.response?.statusCode}');

    if (error.response?.data != null) {
      if (error.response!.data is Map<String, dynamic>) {
        final data = error.response!.data as Map<String, dynamic>;
        return data['message'] ?? data['error'] ?? 'Unknown error occurred';
      } else if (error.response!.data is String) {
        return error.response!.data as String;
      }
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return 'Connection timeout. Please check your internet connection.';
      case DioExceptionType.sendTimeout:
        return 'Request timeout. Please try again.';
      case DioExceptionType.receiveTimeout:
        return 'Server response timeout. Please try again.';
      case DioExceptionType.connectionError:
        return 'No internet connection. Please check your network.';
      case DioExceptionType.cancel:
        return 'Request was cancelled.';
      case DioExceptionType.badResponse:
        switch (error.response?.statusCode) {
          case 400:
            return 'Invalid request. Please check your input.';
          case 401:
            return 'Authentication failed. Please login again.';
          case 403:
            return 'Access denied.';
          case 404:
            return 'Shops not found.';
          case 422:
            return 'Validation error. Please check your input.';
          case 500:
            return 'Server error. Please try again later.';
          default:
            return 'Server error (${error.response?.statusCode}).';
        }
      default:
        return 'Network error occurred. Please try again.';
    }
  }
}
