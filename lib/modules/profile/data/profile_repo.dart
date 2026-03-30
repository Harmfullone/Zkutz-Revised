import 'package:dio/dio.dart';
import 'package:zkutz_customer/shared/services/api_service.dart';
import 'package:zkutz_customer/config/logger.dart';

class ProfileRepo {
  final ApiService _apiService;
  ProfileRepo({required ApiService apiService}) : _apiService = apiService;
  // Future<Map<String, dynamic>> createProfile({
  //   required String userId,

  //   required String firstName,
  //   required String lastName,
  //   required String profilePicturePath,
  // }) async {
  //   final api = ApiService();

  //   final formData = FormData.fromMap({
  //     'first_name': firstName,
  //     'last_name': lastName,
  //     'profile_picture': await MultipartFile.fromFile(profilePicturePath),
  //   });
  //   final response = await api.post(
  //     '/api/user/$userId/profile/create',
  //     data: formData,
  //   );
  //   if (response.statusCode == 200 || response.statusCode == 201) {
  //     if (response.data is Map<String, dynamic>) {
  //       return response.data as Map<String, dynamic>;
  //     } else {
  //       AppLogger.warning('Create profile response is not a Map: ${response.data}');
  //       return {'success': true};
  //     }
  //   } else {
  //     throw Exception('Failed to create profile: ${response.statusCode}');
  //   }
  // }

  Future<Map<String, dynamic>> createProfile({
    required String userId,
    required String token,
    required String firstName,
    required String lastName,
    String? profilePicturePath,
  }) async {
    final api = ApiService();
    api.setAuthToken(token);
    final formData = FormData.fromMap({
      'first_name': firstName,
      'last_name': lastName,
    });
    if (profilePicturePath != null) {
      formData.files.add(
        MapEntry(
          'profile_picture',
          await MultipartFile.fromFile(profilePicturePath),
        ),
      );
    }
    final response = await api.post(
      '/api/user/$userId/profile/create',
      data: formData,
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      if (response.data is Map<String, dynamic>) {
        return response.data as Map<String, dynamic>;
      } else {
        AppLogger.warning(
          'Create profile response is not a Map: ${response.data}',
        );
        return {'success': true};
      }
    } else {
      throw Exception('Failed to create profile: ${response.statusCode}');
    }
  }

  // Future<Map<String, dynamic>> updateProfile({
  //   required String userId,
  //   required String token,
  //   String? firstName,
  //   String? lastName,
  //   String? profilePicturePath,
  // }) async {
  //   final api = ApiService();
  //   api.setAuthToken(token);
  //   final formData = FormData();
  //   if (firstName != null)
  //     formData.fields.add(MapEntry('first_name', firstName));
  //   if (lastName != null) formData.fields.add(MapEntry('last_name', lastName));
  //   if (profilePicturePath != null) {
  //     formData.files.add(
  //       MapEntry(
  //         'profile_picture',
  //         await MultipartFile.fromFile(profilePicturePath),
  //       ),
  //     );
  //   }
  //   AppLogger.info(formData.fields.toString());
  //   final response = await api.put(
  //     '/api/user/$userId/profile/update',
  //     data: formData,
  //   );
  //   if (response.statusCode == 200 || response.statusCode == 201) {
  //     if (response.data is Map<String, dynamic>) {
  //       AppLogger.info('Update profile response: ${response.data}');
  //       return response.data as Map<String, dynamic>;
  //     } else {
  //       AppLogger.warning(
  //         'Update profile response is not a Map: ${response.data}',
  //       );
  //       return {'success': true};
  //     }
  //   } else {
  //     throw Exception('Failed to update profile: ${response.statusCode}');
  //   }
  // }

  Future<Map<String, dynamic>> updateProfile({
    required String userId,
    required String token,
    String? firstName,
    String? lastName,
    String? profilePicturePath,
  }) async {
    final api = ApiService();
    api.setAuthToken(token);
    final formData = FormData();
    if (firstName != null) {
      formData.fields.add(MapEntry('first_name', firstName));
    }
    if (lastName != null) formData.fields.add(MapEntry('last_name', lastName));
    if (profilePicturePath != null) {
      formData.files.add(
        MapEntry(
          'profile_picture',
          await MultipartFile.fromFile(profilePicturePath),
        ),
      );
    }
    AppLogger.info(formData.fields.toString());
    try {
      final response = await api.put(
        '/api/user/$userId/profile/update',
        data: formData,
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        if (response.data is Map<String, dynamic>) {
          AppLogger.info('Update profile response: ${response.data}');
          return response.data as Map<String, dynamic>;
        } else {
          AppLogger.warning(
            'Update profile response is not a Map: ${response.data}',
          );
          return {'success': true};
        }
      } else {
        throw Exception('Failed to update profile: ${response.statusCode}');
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        // Profile not found → create it automatically
        AppLogger.info('Profile not found, attempting to create profile');
        return await createProfile(
          userId: userId,
          token: token,
          firstName: firstName ?? '',
          lastName: lastName ?? '',
          profilePicturePath: profilePicturePath,
        );
      } else {
        rethrow;
      }
    }
  }

  // Future<Map<String, dynamic>> getProfile({
  //   required String userId,
  //   required String token,
  // }) async {
  //   final api = ApiService();
  //   api.setAuthToken(token);
  //   final response = await api.get('/api/user/$userId/profile');
  //   if (response.statusCode == 200) {
  //     if (response.data is Map<String, dynamic>) {
  //       return response.data as Map<String, dynamic>;
  //     } else {
  //       AppLogger.warning(
  //         'Get profile response is not a Map: ${response.data}',
  //       );
  //       return {};
  //     }
  //   } else {
  //     throw Exception('Failed to get profile: ${response.statusCode}');
  //   }
  // }

  Future<Map<String, dynamic>> getProfile({
    required String userId,
    required String token,
  }) async {
    final api = ApiService();
    api.setAuthToken(token);
    // ✅ Use correct endpoint for fetching user details
    final response = await api.get('/api/user/$userId/get-details');
    if (response.statusCode == 200) {
      if (response.data is Map<String, dynamic>) {
        return response.data as Map<String, dynamic>;
      } else {
        AppLogger.warning(
          'Get profile response is not a Map: ${response.data}',
        );
        return {};
      }
    } else {
      throw Exception('Failed to get profile: ${response.statusCode}');
    }
  }
}
