import 'package:zkutz_barber/shared/models/booking_model.dart';
import 'package:zkutz_barber/shared/services/api_service.dart';
import 'package:zkutz_barber/shared/services/shared_prefs_service.dart';
import 'package:zkutz_barber/config/logger.dart';

class BookingService {
  /// Fetch bookings for a shop with optional status filter
  /// status: 1 = pending, 2 = accepted, 3 = rejected, etc.
  static Future<List<BookingModel>> getShopBookings({
    String? shopId,
    int? status,
    DateTime? date,
  }) async {
    try {
      // Get shop ID from stored data if not provided
      final currentShopId = shopId ?? SharedPrefsService.getShopId();
      if (currentShopId == null) {
        throw Exception('Shop ID not found');
      }

      // Get auth token
      final token = SharedPrefsService.getToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      // Format date as YYYY-MM-DD (today's date if not specified)
      final bookingDate = date ?? DateTime.now();
      final formattedDate =
          '${bookingDate.year}-${bookingDate.month.toString().padLeft(2, '0')}-${bookingDate.day.toString().padLeft(2, '0')}';

      // Build query parameters
      Map<String, dynamic> queryParams = {};

      if (status != null) {
        queryParams['status'] = status.toString();
      }

      AppLogger.info(
        'Fetching bookings for shop: $currentShopId, status: $status, date: $formattedDate',
      );

      // Set authorization header
      ApiService().setAuthToken(token);

      // Build query parameters (matching cURL --form as query params)
      Map<String, dynamic> allParams = {
        // 'shop_id': currentShopId,
        'date': formattedDate,
      };

      // Add status if provided
      if (status != null) {
        allParams['status'] = status.toString();
      }

      // // The API path relative to base URL
      // String apiPath = '/booking/shop/$currentShopId/get_bookings';

      // final response = await ApiService().get(
      //   apiPath,
      //   queryParameters: allParams,
      // );
      final response = await ApiService().get(
        '/booking/shop/$currentShopId/get_bookings', // shop_id already in path
        queryParameters: allParams,
      );

      AppLogger.info('Bookings API response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final responseData = response.data;
        AppLogger.info('Raw API response: $responseData');

        final List<dynamic> bookingsJson = responseData['bookings'] ?? [];

        AppLogger.info('Found ${bookingsJson.length} bookings in response');

        final bookings =
            bookingsJson.map((json) {
              // Transform the API response to match BookingModel expected format
              final bookingData = json as Map<String, dynamic>;
              AppLogger.info('Processing booking data: $bookingData');

              // Parse shop_service from string array format
              String services = '';
              if (bookingData['shop_service'] != null) {
                final serviceStr = bookingData['shop_service'].toString();
                if (serviceStr.startsWith('[') && serviceStr.endsWith(']')) {
                  // Remove brackets and quotes, then clean up
                  services = serviceStr
                      .substring(1, serviceStr.length - 1)
                      .replaceAll("'", "")
                      .replaceAll('"', "");
                } else {
                  services = serviceStr;
                }
              }

              // Parse price as double
              double price = 0.0;
              if (bookingData['total_price'] != null) {
                if (bookingData['total_price'] is num) {
                  price = bookingData['total_price'].toDouble();
                } else if (bookingData['total_price'] is String) {
                  price = double.tryParse(bookingData['total_price']) ?? 0.0;
                }
              }

              // Parse status as int
              int statusValue = 0;
              if (bookingData['status'] != null) {
                if (bookingData['status'] is int) {
                  statusValue = bookingData['status'];
                } else if (bookingData['status'] is String) {
                  statusValue = int.tryParse(bookingData['status']) ?? 0;
                }
              }

              // Create a formatted map for BookingModel
              final bookingModelData = {
                'id': bookingData['booking_id']?.toString() ?? '',
                'client_name':
                    'Customer', // API doesn't provide client name, using default
                'barber_name': null, // API doesn't provide barber name
                'service': services.isNotEmpty ? services : 'Service',
                'price': price,
                'date_time':
                    '${formattedDate}T${bookingData['booking_time'] ?? '10:00'}:00', // Combine date and time
                'status': statusValue,
              };

              AppLogger.info('Created booking model data: $bookingModelData');
              return BookingModel.fromJson(bookingModelData);
            }).toList();

        AppLogger.info('Successfully fetched ${bookings.length} bookings');
        return bookings;
      } else {
        throw Exception('Failed to fetch bookings: ${response.statusCode}');
      }
    } catch (e) {
      AppLogger.error('Error fetching bookings', e);
      rethrow;
    }
  }

  /// Get pending bookings (status = 0) for today
  static Future<List<BookingModel>> getTodaysPendingBookings({
    String? shopId,
  }) async {
    return getShopBookings(
      shopId: shopId,
      status: 0, // pending status is 0, not 1
      date: DateTime.now(),
    );
  }

  /// Get all bookings for today (all statuses)
  static Future<List<BookingModel>> getTodaysAllBookings({
    String? shopId,
  }) async {
    // Since API requires status, we'll get all by calling multiple times
    try {
      final pendingBookings = await getShopBookings(
        shopId: shopId,
        status: 0, // pending
        date: DateTime.now(),
      );

      final acceptedBookings = await getShopBookings(
        shopId: shopId,
        status: 1, // accepted
        date: DateTime.now(),
      );

      final rejectedBookings = await getShopBookings(
        shopId: shopId,
        status: 2, // rejected
        date: DateTime.now(),
      );

      // Combine all bookings
      final allBookings = [
        ...pendingBookings,
        ...acceptedBookings,
        ...rejectedBookings,
      ];

      AppLogger.info(
        'Fetched total ${allBookings.length} bookings (${pendingBookings.length} pending, ${acceptedBookings.length} accepted, ${rejectedBookings.length} rejected)',
      );
      return allBookings;
    } catch (e) {
      // If any status fails, try to return at least the pending ones
      AppLogger.error('Error fetching all bookings, trying pending only', e);
      return getShopBookings(
        shopId: shopId,
        status: 0, // at least get pending
        date: DateTime.now(),
      );
    }
  }

  /// Accept a booking
  static Future<bool> acceptBooking(String bookingId) async {
    try {
      final token = SharedPrefsService.getToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      AppLogger.info('Accepting booking: $bookingId');

      // Set authorization header
      ApiService().setAuthToken(token);

      final response = await ApiService().post(
        '/booking/update_booking_status',
        data: {'booking_id': bookingId, 'new_status': '1'},
      );

      if (response.statusCode == 200) {
        AppLogger.info('Successfully accepted booking: $bookingId');
        return true;
      } else {
        throw Exception('Failed to accept booking: ${response.statusCode}');
      }
    } catch (e) {
      AppLogger.error('Error accepting booking', e);
      return false;
    }
  }

  /// Reject a booking
  static Future<bool> rejectBooking(String bookingId) async {
    try {
      final token = SharedPrefsService.getToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      AppLogger.info('Rejecting booking: $bookingId');

      // Set authorization header
      ApiService().setAuthToken(token);

      final response = await ApiService().post(
        '/booking/update_booking_status',
        data: {'booking_id': bookingId, 'new_status': '2'},
      );

      if (response.statusCode == 200) {
        AppLogger.info('Successfully rejected booking: $bookingId');
        return true;
      } else {
        throw Exception('Failed to reject booking: ${response.statusCode}');
      }
    } catch (e) {
      AppLogger.error('Error rejecting booking', e);
      return false;
    }
  }

  static Future<List<BookingModel>> getAllBookingsForShop({
    String? shopId,
  }) async {
    final currentShopId = shopId ?? SharedPrefsService.getShopId();
    final token = SharedPrefsService.getToken();
    if (currentShopId == null || token == null) {
      throw Exception('Missing shop/token');
    }
    ApiService().setAuthToken(token);
    final response = await ApiService().get(
      '/booking/shop/$currentShopId/get_all_bookings',
    );
    if (response.statusCode == 200) {
      final List<dynamic> bookingsJson = response.data['bookings'] ?? [];
      return bookingsJson.map((json) => BookingModel.fromJson(json)).toList();
    }
    return [];
  }
}
