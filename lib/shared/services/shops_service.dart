import 'package:dio/dio.dart';
import 'package:zkutz_barber/shared/models/shop_model.dart';
import 'package:zkutz_barber/shared/services/api_service.dart';
import 'package:zkutz_barber/shared/services/shared_prefs_service.dart';
import 'package:zkutz_barber/config/logger.dart';

class ShopsService {
  final ApiService _apiService;

  ShopsService({required ApiService apiService}) : _apiService = apiService;

  /// Get nearby shops based on location
  Future<NearbyShopsResponse> getNearbyShops(NearbyShopsRequest request) async {
    try {
      AppLogger.info(
        '🏪 Fetching nearby shops for location: ${request.latitude}, ${request.longitude}',
      );
      AppLogger.info('📋 Request data: ${request.toJson()}');

      // Get merchant ID from JWT claims
      final userId = SharedPrefsService.getUserIdFromClaims();
      if (userId == null) {
        AppLogger.error('Merchant ID not found in JWT claims');
        return const NearbyShopsResponse(
          success: false,
          message: 'Merchant not authenticated',
          shops: [],
        );
      }

      final response = await _apiService.get(
        'app/user/$userId/get_shops_nearby',
        queryParameters: request.toJson(),
      );

      AppLogger.info('✅ Raw API response: ${response.data}');

      final nearbyShopsResponse = NearbyShopsResponse.fromJson(response.data);

      AppLogger.info(
        '📋 Parsed response - Success: ${nearbyShopsResponse.success}, '
        'Shops count: ${nearbyShopsResponse.shops.length}',
      );

      return nearbyShopsResponse;
    } on DioException catch (e) {
      AppLogger.error('Get nearby shops error', e);
      return NearbyShopsResponse(
        success: false,
        message: _getErrorMessage(e),
        shops: const [],
      );
    } catch (e) {
      AppLogger.error('Unexpected get nearby shops error', e);
      return const NearbyShopsResponse(
        success: false,
        message: 'An unexpected error occurred',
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
        AppLogger.error('Merchant ID not found in JWT claims');
        return const NearbyShopsResponse(
          success: false,
          message: 'Merchant not authenticated',
          shops: [],
        );
      }

      final response = await _apiService.get(
        'app/user/$userId/search_shops',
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
        AppLogger.error('Merchant ID not found in JWT claims');
        return const NearbyShopsResponse(
          success: false,
          message: 'Merchant not authenticated',
          shops: [],
        );
      }

      final response = await _apiService.get(
        'app/user/$userId/get_featured_shops',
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
            return 'Authentication failed. Please login again as merchant.';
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
