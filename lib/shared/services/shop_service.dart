import 'dart:io';
import 'package:dio/dio.dart';
import 'package:zkutz_barber/config/logger.dart';
import 'package:zkutz_barber/shared/services/api_service.dart';
import 'package:zkutz_barber/shared/services/shared_prefs_service.dart';

/// Custom exception for shop service errors with user-friendly messages
class ShopServiceException implements Exception {
  final String message;
  final dynamic originalError;
  final int? statusCode;

  ShopServiceException(this.message, {this.originalError, this.statusCode});

  @override
  String toString() => message;
}

class ShopService {
  static final ApiService _api = ApiService();

  /// Extract a user-friendly error message from various error types
  static String getErrorMessage(dynamic error) {
    if (error is DioException) {
      // Handle different DioException types
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
          return 'Connection timed out. Please check your internet connection and try again.';
        case DioExceptionType.sendTimeout:
          return 'Request timed out while sending data. The file may be too large.';
        case DioExceptionType.receiveTimeout:
          return 'Server took too long to respond. Please try again later.';
        case DioExceptionType.connectionError:
          return 'Unable to connect to server. Please check your internet connection.';
        case DioExceptionType.cancel:
          return 'Request was cancelled.';
        case DioExceptionType.badResponse:
          final statusCode = error.response?.statusCode;
          final responseData = error.response?.data;

          // Try to extract server error message
          String? serverMessage;
          if (responseData is Map) {
            serverMessage =
                responseData['message'] as String? ??
                responseData['error'] as String? ??
                responseData['msg'] as String?;
          } else if (responseData is String &&
              !responseData.contains('<html')) {
            serverMessage = responseData;
          }

          switch (statusCode) {
            case 400:
              return serverMessage ??
                  'Invalid request. Please check your input and try again.';
            case 401:
              return 'Session expired. Please login again.';
            case 403:
              return 'You do not have permission to perform this action.';
            case 404:
              return 'The requested resource was not found.';
            case 413:
              return 'The uploaded files are too large. Please reduce image sizes and try again.';
            case 415:
              return 'Unsupported file format. Please use JPEG or PNG images.';
            case 422:
              return serverMessage ??
                  'Validation error. Please check your input.';
            case 500:
              return serverMessage ??
                  'Internal server error. Please try again later.';
            case 502:
              return 'Server is temporarily unavailable (502 Bad Gateway). This is a server-side issue. Please try again in a few minutes.';
            case 503:
              return 'Server is under maintenance. Please try again later.';
            case 504:
              return 'Server gateway timeout. Please try again later.';
            default:
              return serverMessage ??
                  'Server error ($statusCode). Please try again.';
          }
        case DioExceptionType.badCertificate:
          return 'Security certificate error. Please contact support.';
        case DioExceptionType.unknown:
          if (error.error.toString().contains('SocketException')) {
            return 'No internet connection. Please check your network.';
          }
          return 'An unexpected network error occurred. Please try again.';
      }
    }

    // Generic error
    final msg = error.toString();
    if (msg.contains('User ID is required')) {
      return 'Unable to identify user. Please login again.';
    }
    return 'Something went wrong. Please try again.';
  }

  /// Check if user has shops and handle the flow
  /// Returns: { hasShops: bool, shops: List<Map>? }
  // static Future<Map<String, dynamic>> checkUserShopsAndHandle({
  //   String? userId,
  //   String? token,
  // }) async {
  //   try {
  //     final shops = await getUserShops(userId: userId, token: token);
  //     return {'hasShops': shops.isNotEmpty, 'shops': shops};
  //   } catch (e) {
  //     AppLogger.error('Error checking user shops', e);
  //     return {'hasShops': false, 'shops': <Map<String, dynamic>>[]};
  //   }
  // }

  static Future<Map<String, dynamic>> checkUserShopsAndHandle({
    String? userId,
    String? token,
  }) async {
    // 1️⃣ Try to use stored shop ID first
    final storedShopId = SharedPrefsService.getShopId();
    final authToken = token ?? SharedPrefsService.getToken();

    if (storedShopId != null && authToken != null) {
      try {
        final shopDetails = await getShopDetails(
          shopId: storedShopId,
          token: authToken,
        );
        if (shopDetails != null) {
          return {
            'hasShops': true,
            'shops': [
              {'shop_id': storedShopId},
            ],
          };
        }
      } catch (e) {
        AppLogger.error('Error fetching stored shop details', e);
        // Fallback to list endpoint if fetch fails
      }
    }

    //   // 2️⃣ Fallback to the old list endpoint (if it ever works)
    //   try {
    //     final shops = await getUserShops(userId: userId, token: authToken);
    //     return {'hasShops': shops.isNotEmpty, 'shops': shops};
    //   } catch (e) {
    //     AppLogger.error('Error checking user shops', e);
    //     return {'hasShops': false, 'shops': <Map<String, dynamic>>[]};
    //   }
    // }

    // Try to fetch shops from API
    try {
      final shops = await getUserShops(userId: userId, token: authToken);
      if (shops.isNotEmpty && shops.first['shop_id'] != null) {
        await SharedPrefsService.saveShopId(shops.first['shop_id']);
        return {'hasShops': true, 'shops': shops};
      }
      return {'hasShops': false, 'shops': []};
    } catch (e) {
      return {'hasShops': false, 'shops': []};
    }
  }

  /// Check if current user needs to create a shop profile
  /// Returns true if user should be directed to create shop profile
  static Future<bool> shouldCreateShopProfile() async {
    try {
      final result = await checkUserShopsAndHandle();
      return !(result['hasShops'] as bool);
    } catch (e) {
      AppLogger.error('Error checking if should create shop profile', e);
      return true; // Default to showing create shop if we can't determine
    }
  }

  /// Check if user has any shops
  static Future<List<Map<String, dynamic>>> getUserShops({
    String? userId,
    String? token,
  }) async {
    try {
      final id = userId ?? SharedPrefsService.getUserIdFromClaims();
      final authToken = token ?? SharedPrefsService.getToken();

      if (id == null || authToken == null) {
        AppLogger.error('Cannot get user shops – missing id or token');
        return [];
      }

      _api.setAuthToken(authToken);
      final path = '/shop/user/$id/get_shops';
      final response = await _api.get(path);

      if (response.statusCode == 200) {
        final data = response.data;
        AppLogger.info('User shops API response: $data');

        // Handle the actual API response format: {"shop_ids": ["id1", "id2"]}
        if (data is Map && data['shop_ids'] is List) {
          final shopIds = List<String>.from(data['shop_ids']);
          AppLogger.info('Found ${shopIds.length} shop ID(s): $shopIds');

          // Convert shop IDs to map format for compatibility
          return shopIds.map((id) => {'shop_id': id}).toList();
        }

        // Fallback: handle if the format is different
        if (data is Map && data['shops'] is List) {
          return List<Map<String, dynamic>>.from(data['shops']);
        }

        AppLogger.info('No shops found in response');
        return [];
      } else {
        throw Exception('Failed to get user shops: ${response.statusCode}');
      }
    } catch (e) {
      AppLogger.error('Error getting user shops', e);
      return [];
    }
  }

  /// Create shop profile with user_id
  static Future<Map<String, dynamic>> createShopProfile({
    required String token,
    required String shopName,
    required String aboutUs,
    required String email,
    required String phoneNumber,
    required String address,
    required double latitude,
    required double longitude,
    required List<File> images,
    required List<String> venueAmenities,
    String? userId,
    String? country,
    String? state,
    String? pincode,
    String? landmark,
    String? shopnumber,
  }) async {
    try {
      final id = userId ?? SharedPrefsService.getUserIdFromClaims();
      if (id == null) {
        throw Exception('User ID is required for shop creation');
      }

      _api.setAuthToken(token);

      // Build the form data map first, then use FormData.fromMap()
      final Map<String, dynamic> formDataMap = {
        'shop_name': shopName,
        'about_us': aboutUs,
        'email': email,
        'phone_number': phoneNumber,
        'address': address,
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'user_id': id,
      };

      // Add optional fields
      if (country != null && country.isNotEmpty) {
        formDataMap['country'] = country;
      }
      if (state != null && state.isNotEmpty) {
        formDataMap['state'] = state;
      }
      if (pincode != null && pincode.isNotEmpty) {
        formDataMap['pincode'] = pincode;
      }
      if (landmark != null && landmark.isNotEmpty) {
        formDataMap['landmark'] = landmark;
      }
      if (shopnumber != null && shopnumber.isNotEmpty) {
        formDataMap['shopnumber'] = shopnumber;
      }

      // Add venue amenities as an array (not individual entries)
      if (venueAmenities.isNotEmpty) {
        formDataMap['venue_amenities'] =
            venueAmenities.where((a) => a.isNotEmpty).toList();
      }

      // // Add images using 'files' field name (NOT 'images')
      // if (images.isNotEmpty) {
      //   final List<MultipartFile> filesList = [];
      //   for (File image in images) {
      //     filesList.add(
      //       await MultipartFile.fromFile(
      //         image.path,
      //         filename: image.path.split('/').last,
      //       ),
      //     );
      //   }
      //   formDataMap['files'] = filesList;
      // }
      // In createShopProfile:
      if (images.isNotEmpty) {
        final List<MultipartFile> filesList = [];
        for (File image in images) {
          filesList.add(
            await MultipartFile.fromFile(
              image.path,
              filename: image.path.split('/').last,
            ),
          );
        }
        formDataMap['images'] = filesList; // ← change from 'files'
      }

      // Create FormData from map (handles content-type and boundaries correctly)
      final formData = FormData.fromMap(formDataMap);

      AppLogger.info('Creating shop profile with user_id: $id');
      AppLogger.info('FormData fields (${formData.fields.length}):');
      for (final field in formData.fields) {
        AppLogger.info('  ${field.key}: ${field.value}');
      }
      AppLogger.info('FormData files (${formData.files.length}):');
      for (final file in formData.files) {
        AppLogger.info(
          '  ${file.key}: ${file.value.filename} (${file.value.length} bytes)',
        );
      }

      final response = await _api.postMultipart(
        '/shop/create-profile',
        data: formData,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return response.data as Map<String, dynamic>;
      } else {
        throw Exception(
          'Failed to create shop profile: ${response.statusCode}',
        );
      }
    } catch (e) {
      if (e is DioException) {
        AppLogger.error('DioException creating shop profile:');
        AppLogger.error('Type: ${e.type}');
        AppLogger.error('Status: ${e.response?.statusCode}');
        AppLogger.error('Response data: ${e.response?.data}');
        AppLogger.error('Response headers: ${e.response?.headers}');
        AppLogger.error('Message: ${e.message}');
        if (e.error != null) {
          AppLogger.error('Underlying error: ${e.error}');
        }
        // Rethrow with user-friendly message wrapped in a ShopServiceException
        throw ShopServiceException(
          getErrorMessage(e),
          originalError: e,
          statusCode: e.response?.statusCode,
        );
      } else {
        AppLogger.error('Error creating shop profile', e);
        throw ShopServiceException(getErrorMessage(e), originalError: e);
      }
    }
  }

  /// Get shop details
  static Future<Map<String, dynamic>?> getShopDetails({
    required String shopId,
    required String token,
  }) async {
    try {
      _api.setAuthToken(token);
      final path = '/app/shop/$shopId/get_shop_details';
      AppLogger.info('Getting shop details from: $path');
      final response = await _api.get(path);

      if (response.statusCode == 200) {
        final shopData = response.data as Map<String, dynamic>;

        // Debug logging for phone number issue
        AppLogger.info('📱 Shop details API response:');
        AppLogger.info(
          'Phone number in response: "${shopData['phone_number']}"',
        );
        AppLogger.info('All keys in response: ${shopData.keys.toList()}');

        return shopData;
      } else if (response.statusCode == 404) {
        // Shop profile not found
        return null;
      } else {
        throw Exception('Failed to get shop details: ${response.statusCode}');
      }
    } catch (e) {
      AppLogger.error('Error getting shop details', e);
      return null;
    }
  }

  static Future<Map<String, dynamic>> updateShopProfile({
    required String token,
    required String shopId,
    required String userId,
    required String shopName,
    required String aboutUs,
    required String email,
    required String phoneNumber,
    required String address,
    String? country,
    String? state,
    String? pincode,
    required double latitude,
    required double longitude,
    required List<File> newImages,
    required List<String> existingImageUrls,
    required List<String> venueAmenities,
    String? landmark,
    String? shopnumber,
  }) async {
    try {
      _api.setAuthToken(token);

      // Build the form data map first, then use FormData.fromMap()
      final Map<String, dynamic> formDataMap = {
        'shop_name': shopName,
        'about_us': aboutUs,
        'email': email,
        'phone_number': phoneNumber,
        'address': address,
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'user_id': userId,
      };

      // Add optional fields
      if (country != null && country.isNotEmpty) {
        formDataMap['country'] = country;
      }
      if (state != null && state.isNotEmpty) {
        formDataMap['state'] = state;
      }
      if (pincode != null && pincode.isNotEmpty) {
        formDataMap['pincode'] = pincode;
      }
      if (landmark != null && landmark.isNotEmpty) {
        formDataMap['landmark'] = landmark;
      }
      if (shopnumber != null && shopnumber.isNotEmpty) {
        formDataMap['shopnumber'] = shopnumber;
      }

      // Add venue amenities as an array (not individual entries)
      if (venueAmenities.isNotEmpty) {
        formDataMap['venue_amenities'] =
            venueAmenities.where((a) => a.isNotEmpty).toList();
      }

      // Collect all files (both existing downloaded images and new images) using 'files' field name
      final List<MultipartFile> filesList = [];

      // Handle existing images - download and re-upload
      if (existingImageUrls.isNotEmpty) {
        for (int i = 0; i < existingImageUrls.length; i++) {
          String url = existingImageUrls[i];
          try {
            final dio = Dio();
            final response = await dio.get(
              url,
              options: Options(responseType: ResponseType.bytes),
            );

            if (response.statusCode == 200) {
              final bytes = response.data as List<int>;
              final filename =
                  url.split('/').last.isNotEmpty
                      ? url.split('/').last
                      : 'existing_image_$i.jpg';

              filesList.add(MultipartFile.fromBytes(bytes, filename: filename));
              AppLogger.info('Added existing image as file: $filename');
            }
          } catch (e) {
            AppLogger.error('Failed to download existing image: $url', e);
          }
        }
      }

      // Add new images
      if (newImages.isNotEmpty) {
        for (File image in newImages) {
          filesList.add(
            await MultipartFile.fromFile(
              image.path,
              filename: image.path.split('/').last,
            ),
          );
        }
      }

      // Ensure at least one image is present
      // if (existingImageUrls.isEmpty && newImages.isEmpty) {
      //   throw ShopServiceException(
      //     'At least one image is required for shop profile update',
      //   );
      // }

      // Add files to map using 'files' key (NOT 'images')
      if (filesList.isNotEmpty) {
        formDataMap['images'] = filesList;
      }

      // Create FormData from map
      final formData = FormData.fromMap(formDataMap);

      // Debug logging for update
      AppLogger.info('📝 Updating shop profile with data:');
      AppLogger.info('Shop ID: $shopId');
      AppLogger.info('Phone number being sent: "$phoneNumber"');
      AppLogger.info('Existing images count: ${existingImageUrls.length}');
      AppLogger.info('New images count: ${newImages.length}');
      AppLogger.info('Total fields in FormData: ${formData.fields.length}');
      AppLogger.info('Total files in FormData: ${formData.files.length}');
      AppLogger.info(
        'Field keys: ${formData.fields.map((f) => f.key).toList()}',
      );
      AppLogger.info('File keys: ${formData.files.map((f) => f.key).toList()}');

      final response = await _api.putMultipart(
        '/shop/$shopId/update-profile',
        data: formData,
      );

      if (response.statusCode == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        throw Exception('Failed: ${response.statusCode}');
      }
    } catch (e) {
      if (e is ShopServiceException) {
        rethrow;
      }
      if (e is DioException) {
        AppLogger.error('DioException updating shop profile:');
        AppLogger.error('Type: ${e.type}');
        AppLogger.error('Status: ${e.response?.statusCode}');
        AppLogger.error('Response data: ${e.response?.data}');
        AppLogger.error('Message: ${e.message}');
        throw ShopServiceException(
          getErrorMessage(e),
          originalError: e,
          statusCode: e.response?.statusCode,
        );
      }
      AppLogger.error('Error updating shop profile', e);
      throw ShopServiceException(getErrorMessage(e), originalError: e);
    }
  }

  /// Get shop earnings for a specific date range
  /// Returns earnings data including total_earnings
  static Future<Map<String, dynamic>> getShopEarnings({
    required String shopId,
    required String token,
    String? startDate,
    String? endDate,
  }) async {
    try {
      // Use today's date if no dates provided
      final now = DateTime.now();
      final defaultDate =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

      final queryParams = {
        'start_date': startDate ?? defaultDate,
        'end_date': endDate ?? defaultDate,
      };

      AppLogger.info('Fetching shop earnings for shop: $shopId');

      _api.setAuthToken(token);
      final response = await _api.get(
        '/shop/$shopId/earnings',
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        AppLogger.info('Shop earnings fetched successfully');
        return response.data as Map<String, dynamic>;
      } else {
        throw Exception(
          'Failed to fetch shop earnings: ${response.statusCode}',
        );
      }
    } catch (e) {
      AppLogger.error('Error fetching shop earnings', e);
      rethrow;
    }
  }

  /// Get today's shop earnings
  static Future<double> getTodaysEarnings({
    required String shopId,
    required String token,
  }) async {
    try {
      final earningsData = await getShopEarnings(shopId: shopId, token: token);

      return (earningsData['total_earnings'] ?? 0.0).toDouble();
    } catch (e) {
      AppLogger.error('Error fetching today\'s earnings', e);
      return 0.0;
    }
  }

  /// Get shop services with pagination
  /// Returns services data including count, results, pagination info
  static Future<Map<String, dynamic>> getShopServices({
    required String shopId,
    required String token,
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      final queryParams = {
        'page': page.toString(),
        'per_page': perPage.toString(),
      };

      AppLogger.info('Fetching shop services for shop: $shopId');

      _api.setAuthToken(token);
      final response = await _api.get(
        '/app/shop/$shopId/services',
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        AppLogger.info('Shop services fetched successfully');
        return response.data as Map<String, dynamic>;
      } else {
        throw Exception(
          'Failed to fetch shop services: ${response.statusCode}',
        );
      }
    } catch (e) {
      AppLogger.error('Error fetching shop services', e);
      rethrow;
    }
  }

  /// Get all shop services (convenience method)
  static Future<List<Map<String, dynamic>>> getAllShopServices({
    required String shopId,
    required String token,
  }) async {
    try {
      final servicesData = await getShopServices(
        shopId: shopId,
        token: token,
        page: 1,
        perPage: 100, // Get more items to avoid pagination for now
      );

      final results = servicesData['results'] as List?;
      return results?.cast<Map<String, dynamic>>() ?? [];
    } catch (e) {
      AppLogger.error('Error fetching all shop services', e);
      return [];
    }
  }

  /// Add a new service to the shop
  static Future<Map<String, dynamic>> addShopService({
    required String shopId,
    required String token,
    required String name,
    required String description,
    required String price,
    required String duration, // duration in minutes
    File? image,
  }) async {
    try {
      _api.setAuthToken(token);

      // Prepare form data
      final formData = FormData();

      // Add text fields
      formData.fields.addAll([
        MapEntry('name', name),
        MapEntry('description', description),
        MapEntry('price', price),
        MapEntry('duration', duration),
      ]);

      // Add image if provided
      if (image != null) {
        formData.files.add(
          MapEntry(
            'images',
            await MultipartFile.fromFile(
              image.path,
              filename: image.path.split('/').last,
            ),
          ),
        );
      }

      AppLogger.info('Adding service to shop: $shopId');
      final response = await _api.postMultipart(
        '/shop/$shopId/add-service',
        data: formData,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        AppLogger.info('Service added successfully');
        return response.data as Map<String, dynamic>;
      } else {
        throw Exception('Failed to add service: ${response.statusCode}');
      }
    } catch (e) {
      AppLogger.error('Error adding shop service', e);
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> updateShopService({
    required String shopId,
    required String serviceId,
    required String token,
    required String name,
    required String description,
    required double price,
    required int duration,
    File? newImage,
  }) async {
    try {
      _api.setAuthToken(token);
      final formData = FormData.fromMap({
        'name': name,
        'description': description,
        'price': price.toString(),
        'duration': duration.toString(),
      });
      if (newImage != null) {
        formData.files.add(
          MapEntry(
            'images',
            await MultipartFile.fromFile(
              newImage.path,
              filename: newImage.path.split('/').last,
            ),
          ),
        );
      }
      final response = await _api.putMultipart(
        '/shop/$shopId/service/$serviceId/update-service',
        data: formData,
      );
      if (response.statusCode == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        throw Exception('Failed to update service');
      }
    } catch (e) {
      AppLogger.error('Error updating service', e);
      rethrow;
    }
  }

  /// Delete a shop service
  static Future<bool> deleteShopService({
    required String shopId,
    required String serviceId,
    required String token,
  }) async {
    try {
      _api.setAuthToken(token);
      final response = await _api.delete(
        '/shop/$shopId/service/$serviceId/delete-service',
      );
      return response.statusCode == 200;
    } catch (e) {
      AppLogger.error('Error deleting service', e);
      return false;
    }
  }

  /// Get all shop barbers
  static Future<List<Map<String, dynamic>>> getShopBarbers({
    required String shopId,
    required String token,
  }) async {
    try {
      AppLogger.info('Fetching shop barbers for shop: $shopId');

      _api.setAuthToken(token);
      final response = await _api.get('/shop/$shopId/get-barbers');

      if (response.statusCode == 200) {
        AppLogger.info('Shop barbers fetched successfully');
        final List<dynamic> barbersJson = response.data;
        return barbersJson.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Failed to fetch shop barbers: ${response.statusCode}');
      }
    } catch (e) {
      AppLogger.error('Error fetching shop barbers', e);
      rethrow;
    }
  }

  /// Add a new barber to the shop
  static Future<Map<String, dynamic>> addShopBarber({
    required String shopId,
    required String token,
    required String barberName,
    required String phoneNumber,
  }) async {
    try {
      _api.setAuthToken(token);

      final data = {'barber_name': barberName, 'phone_number': phoneNumber};

      AppLogger.info('Adding barber to shop: $shopId');
      final response = await _api.post(
        '/shop/$shopId/create-barber-details',
        data: data,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        AppLogger.info('Barber added successfully');
        return response.data as Map<String, dynamic>;
      } else {
        throw Exception('Failed to add barber: ${response.statusCode}');
      }
    } catch (e) {
      AppLogger.error('Error adding shop barber', e);
      rethrow;
    }
  }

  /// Create shop business hours and preferences (for new shops)
  static Future<Map<String, dynamic>> createShopPreferences({
    required String shopId,
    required String token,
    required bool bookingEnable,
    required bool confirmationRequired,
    required bool disableWeekend,
    required int availableBookingMonths,
    required int maxBookingPerDay,
    required int periodOfEachBooking,
    required int maxBookingPerTime,
    required List<Map<String, dynamic>> businessHours,
  }) async {
    try {
      _api.setAuthToken(token);

      final data = {
        'booking_enable': bookingEnable,
        'confirmation_required': confirmationRequired,
        'disable_weekend': disableWeekend,
        'available_booking_months': availableBookingMonths,
        'max_booking_per_day': maxBookingPerDay,
        'period_of_each_booking': periodOfEachBooking,
        'max_booking_per_time': maxBookingPerTime,
        'business_hours': businessHours,
      };

      AppLogger.info('Creating shop preferences for shop: $shopId');
      AppLogger.info('Data: $data');
      final response = await _api.post(
        '/shop/$shopId/create-preferences',
        data: data,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        AppLogger.info('Shop preferences created successfully');
        return response.data as Map<String, dynamic>;
      } else {
        throw Exception(
          'Failed to create shop preferences: ${response.statusCode}',
        );
      }
    } catch (e) {
      AppLogger.error('Error creating shop preferences', e);
      rethrow;
    }
  }

  /// Update shop business hours and preferences
  static Future<Map<String, dynamic>> updateShopPreferences({
    required String shopId,
    required String token,
    required bool bookingEnable,
    required bool confirmationRequired,
    required int maxBookingPerDay,
    required String periodOfEachBooking,
    required List<Map<String, dynamic>> businessHours,
    bool? disableWeekend,
    int? availableBookingMonths,
    String? startTime,
    String? endTime,
    int? maxBookingPerTime,
  }) async {
    try {
      _api.setAuthToken(token);

      final data = {
        'booking_enable': bookingEnable,
        'confirmation_required': confirmationRequired,
        'max_booking_per_day': maxBookingPerDay,
        'period_of_each_booking': periodOfEachBooking,
        'business_hours': businessHours,
      };

      // Add optional fields if provided
      if (disableWeekend != null) {
        data['disable_weekend'] = disableWeekend;
      }
      if (availableBookingMonths != null) {
        data['available_booking_months'] = availableBookingMonths;
      }
      if (startTime != null) {
        data['start_time'] = startTime;
      }
      if (endTime != null) {
        data['end_time'] = endTime;
      }
      if (maxBookingPerTime != null) {
        data['max_booking_per_time'] = maxBookingPerTime;
      }

      AppLogger.info('Updating shop preferences for shop: $shopId');
      AppLogger.info('Data: $data');
      final response = await _api.put(
        '/shop/$shopId/update-preferences',
        data: data,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        AppLogger.info('Shop preferences updated successfully');
        return response.data as Map<String, dynamic>;
      } else {
        throw Exception(
          'Failed to update shop preferences: ${response.statusCode}',
        );
      }
    } catch (e) {
      AppLogger.error('Error updating shop preferences', e);
      rethrow;
    }
  }

  /// Get shop reviews with pagination
  static Future<Map<String, dynamic>> getShopReviews({
    required String shopId,
    required String token,
    int page = 1,
    int perPage = 10,
  }) async {
    try {
      _api.setAuthToken(token);
      final response = await _api.get(
        '/app/shop/$shopId/reviews',
        queryParameters: {'page': page, 'per_page': perPage},
      );
      if (response.statusCode == 200) {
        AppLogger.info('✅ Reviews API response: ${response.data}');
        return response.data as Map<String, dynamic>;
      }
      throw Exception('Failed to fetch reviews: ${response.statusCode}');
    } catch (e) {
      AppLogger.error('Error fetching shop reviews', e);
      rethrow;
    }
  }
}
