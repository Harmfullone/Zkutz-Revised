import 'package:zkutz_barber/config/logger.dart';
import 'package:zkutz_barber/shared/models/user_model.dart';
import 'package:zkutz_barber/shared/services/api_service.dart';
import 'package:zkutz_barber/shared/services/shared_prefs_service.dart';
import 'package:dio/dio.dart';

class UserService {
  static final ApiService _api = ApiService();

  // /// Fetch latest user details and persist locally.
  // static Future<UserModel?> fetchAndStoreUserDetails({
  //   String? userId,
  //   String? token,
  // }) async {
  //   try {
  //     AppLogger.info('🔄 UserService.fetchAndStoreUserDetails() called');

  //     final id = userId ?? SharedPrefsService.getUserIdFromClaims();
  //     final authToken = token ?? SharedPrefsService.getToken();

  //     AppLogger.info('📋 User ID: $id');
  //     AppLogger.info('📋 Auth Token exists: ${authToken != null}');

  //     if (id == null || authToken == null) {
  //       AppLogger.error('Cannot fetch user details – missing id or token');
  //       return null;
  //     }

  //     // Ensure auth header
  //     _api.setAuthToken(authToken);
  //     final path = '/user/$id/get-details';

  //     AppLogger.info('🚀 Making API call to: $path');

  //     final response = await _api.get(path);
  //     if (response.statusCode == 200) {
  //       final data = response.data;
  //       AppLogger.info('Raw API response data: $data');

  //       if (data is Map && data['Details'] is Map) {
  //         final userMap = Map<String, dynamic>.from(data['Details']);
  //         AppLogger.info('User details from API: $userMap');
  //         AppLogger.info('Email from API: "${userMap['email']}"');
  //         AppLogger.info('Mobile from API: "${userMap['mobile_number']}"');

  //         // Merge existing stored data (e.g., token) if present
  //         final existing = SharedPrefsService.getUser();
  //         AppLogger.info('Existing user before merge: ${existing?.toJson()}');

  //         // Create user model from API data, preserving token from existing data
  //         final merged = UserModel.fromJson(
  //           userMap,
  //         ).copyWith(token: existing?.token ?? authToken);

  //         AppLogger.info('Merged user data: ${merged.toJson()}');
  //         AppLogger.info('Final merged email: "${merged.email}"');
  //         AppLogger.info('Final merged mobile: "${merged.mobileNumber}"');

  //         await SharedPrefsService.saveUser(merged);
  //         AppLogger.info('User data saved to SharedPrefs');

  //         // Verify what was actually saved
  //         final savedUser = SharedPrefsService.getUser();
  //         AppLogger.info(
  //           'Verification - Retrieved after save: ${savedUser?.toJson()}',
  //         );

  //         return merged;
  //       }
  //     }
  //     return null;
  //   } on DioException catch (e) {
  //     AppLogger.error('Fetch user details Dio error', e);
  //     return null;
  //   } catch (e) {
  //     AppLogger.error('Fetch user details error', e);
  //     return null;
  //   }
  // }

  /// Update user profile (first_name, last_name, profile_picture)
  static Future<UserModel?> updateUserProfile({
    String? userId,
    String? token,
    String? firstName,
    String? lastName,
    MultipartFile? profilePicture,
  }) async {
    try {
      final id = userId ?? SharedPrefsService.getUserIdFromClaims();
      final authToken = token ?? SharedPrefsService.getToken();
      if (id == null || authToken == null) {
        AppLogger.error('Cannot update user – missing id or token');
        return null;
      }
      _api.setAuthToken(authToken);

      final formMap = <String, dynamic>{};
      if (firstName != null) formMap['first_name'] = firstName;
      if (lastName != null) formMap['last_name'] = lastName;
      if (profilePicture != null) formMap['profile_picture'] = profilePicture;

      final formData = FormData.fromMap(formMap);
      // ✅ IMPORTANT: No 'api/' prefix
      final path = '/user/$id/profile/update';
      final response = await _api.putMultipart(path, data: formData);

      if (response.statusCode == 200) {
        _updateUserFromResponse(response.data);
        return SharedPrefsService.getUser();
      }
      return null;
    } on DioException catch (e) {
      AppLogger.error('Update user profile Dio error', e);
      return null;
    } catch (e) {
      AppLogger.error('Update user profile error', e);
      return null;
    }
  }

  /// Parse API response and update local storage
  static void _updateUserFromResponse(Map<String, dynamic> responseData) {
    Map<String, dynamic>? userData;
    if (responseData.containsKey('Details') && responseData['Details'] is Map) {
      userData = Map<String, dynamic>.from(responseData['Details']);
    } else if (responseData.containsKey('data') &&
        responseData['data'] is Map) {
      userData = Map<String, dynamic>.from(responseData['data']);
    } else {
      userData = responseData;
    }

    final existingUser = SharedPrefsService.getUser();
    if (existingUser != null) {
      final updatedUser = existingUser.copyWith(
        firstName: userData['first_name'] ?? existingUser.firstName,
        lastName: userData['last_name'] ?? existingUser.lastName,
        profilePictureUrl:
            userData['profile_picture_url'] ?? existingUser.profilePictureUrl,
      );
      SharedPrefsService.saveUser(updatedUser);
    } else {
      // Should never happen – but just in case
      final newUser = UserModel(
        id: userData['user_id']?.toString() ?? userData['id']?.toString(),
        email: userData['email'] ?? '',
        mobileNumber: userData['mobile_number'],
        userRole: userData['user_role'] ?? 'merchant',
        firstName: userData['first_name'],
        lastName: userData['last_name'],
        profilePictureUrl: userData['profile_picture_url'],
        token: SharedPrefsService.getToken(),
      );
      SharedPrefsService.saveUser(newUser);
    }
  }

  /// Create user profile (first_name, last_name, profile_picture)
  /// Create user profile (first_name, last_name, profile_picture)
  static Future<UserModel?> createUserProfile({
    String? userId,
    String? token,
    String? firstName,
    String? lastName,
    MultipartFile? profilePicture,
  }) async {
    try {
      final id = userId ?? SharedPrefsService.getUserIdFromClaims();
      final authToken = token ?? SharedPrefsService.getToken();
      if (id == null || authToken == null) {
        AppLogger.error('Cannot create user profile – missing id or token');
        return null;
      }
      _api.setAuthToken(authToken);

      final formMap = <String, dynamic>{};
      if (firstName != null) formMap['first_name'] = firstName;
      if (lastName != null) formMap['last_name'] = lastName;
      if (profilePicture != null) formMap['profile_picture'] = profilePicture;

      final formData = FormData.fromMap(formMap);
      // ✅ IMPORTANT: No 'api/' prefix – ApiService already adds it
      final path = '/user/$id/profile/create';
      final response = await _api.postMultipart(path, data: formData);

      if (response.statusCode == 200) {
        _updateUserFromResponse(response.data);
        // Return the updated user from local storage
        return SharedPrefsService.getUser();
      }
      return null;
    } on DioException catch (e) {
      AppLogger.error('Create user profile Dio error', e);
      return null;
    } catch (e) {
      AppLogger.error('Create user profile error', e);
      return null;
    }
  }

  static Future<List<Map<String, dynamic>>> getUserBookmarks({
    String? userId,
    String? token,
    int page = 1,
    int pageSize = 100,
  }) async {
    try {
      final id = userId ?? SharedPrefsService.getUserIdFromClaims();
      final authToken = token ?? SharedPrefsService.getToken();
      if (id == null || authToken == null) {
        AppLogger.error('Cannot fetch bookmarks – missing id or token');
        return [];
      }
      _api.setAuthToken(authToken);
      final response = await _api.get(
        '/user/$id/bookmarks',
        queryParameters: {'page': page, 'page_size': pageSize},
      );
      if (response.statusCode == 200) {
        final data = response.data;
        // Handle different response structures
        if (data is List) {
          return data.cast<Map<String, dynamic>>();
        } else if (data is Map && data['bookmarks'] is List) {
          return List<Map<String, dynamic>>.from(data['bookmarks']);
        } else if (data is Map && data['data'] is List) {
          return List<Map<String, dynamic>>.from(data['data']);
        }
      }
      return [];
    } catch (e) {
      AppLogger.error('Error fetching bookmarks', e);
      return [];
    }
  }
}
