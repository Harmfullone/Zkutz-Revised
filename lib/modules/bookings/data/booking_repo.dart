import 'package:zkutz_customer/shared/services/api_service.dart';
import 'package:zkutz_customer/config/logger.dart';
import 'package:zkutz_customer/shared/models/booking_model.dart';

class BookingRepo {
  Future<List<BookingModel>> getBookings({
    required String userId,
    required String token,
  }) async {
    final api = ApiService();
    api.setAuthToken(token);
    try {
      final response = await api.get('/api/user/$userId/get-bookings');
      AppLogger.info('Bookings API response: ${response.data}');
      // Adjust parsing as per actual API response structure
      final bookingsData = response.data['bookings'] ?? [];
      return bookingsData
          .map<BookingModel>((json) => BookingModel.fromJson(json))
          .toList();
    } catch (e, st) {
      AppLogger.error('Failed to fetch bookings', e, st);
      rethrow;
    }
  }

  Future<Map<String, dynamic>> createBooking({
    required String shopId,
    required List<String> serviceIds,
    required String date,
    required String time,
    required String userId,
    required double totalPrice,
    required String token,
  }) async {
    final api = ApiService();
    api.setAuthToken(token);

    try {
      final requestBody = {
        'service_ids': serviceIds,
        'date': date,
        'time': time,
        'user_id': userId,
        'total_price': totalPrice,
      };

      AppLogger.info('Creating booking with data: $requestBody');

      final response = await api.post(
        '/api/booking/shop/$shopId/create',
        data: requestBody,
      );

      AppLogger.info('Booking API response: ${response.data}');
      AppLogger.info('Token: $token');
      AppLogger.info('User ID: $userId');
      return response.data as Map<String, dynamic>;
    } catch (e, st) {
      AppLogger.error('Failed to create booking', e, st);
      rethrow;
    }
  }
}
