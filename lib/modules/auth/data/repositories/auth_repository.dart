import 'package:dio/dio.dart';
import 'package:zkutz_customer/shared/models/auth_models.dart';
import 'package:zkutz_customer/shared/models/user_model.dart';
import 'package:zkutz_customer/shared/services/api_service.dart';
import 'package:zkutz_customer/shared/services/shared_prefs_service.dart';
import 'package:zkutz_customer/shared/services/jwt_service.dart';
import 'package:zkutz_customer/config/logger.dart';

class AuthRepository {
  final ApiService _apiService;

  AuthRepository({required ApiService apiService}) : _apiService = apiService;

  // Register user
  Future<AuthResponse> register(RegisterRequest request) async {
    try {
      AppLogger.info('📝 Starting user registration for: ${request.email}');
      AppLogger.info('📋 Register request data: ${request.toJson()}');

      final response = await _apiService.post(
        // '/auth/register',
        '/register',
        data: request.toJson(),
        requireAuth: false,
      );

      final authResponse = AuthResponse.fromJson(response.data);

      // Store user data after successful registration
      // In AuthRepository.register, after saving user (existing code)
      // if (authResponse.success && authResponse.userId != null) {
      //   final userData = authResponse.userId as Map<String, dynamic>;
      //   final user = UserModel.fromJson(userData);
      //   await SharedPrefsService.saveUser(user);
      //   AppLogger.info('User data saved to local storage after registration');

      //   // 🆕 Create a default profile to avoid 404 on edit
      //   // try {
      //   //   final profileRepo = sl<ProfileRepo>();
      //   //   await profileRepo.createProfile(
      //   //     userId: user.id!,
      //   //     token: authResponse.token!,
      //   //     firstName: "User",
      //   //     lastName: "",
      //   //     profilePicturePath: null,
      //   //   );
      //   //   AppLogger.info('Default profile created for user ${user.id}');
      //   // } catch (e) {
      //   //   AppLogger.error('Failed to create default profile', e);
      //   //   // Continue – user can still try to edit later
      //   // }
      // }

      if (authResponse.success && authResponse.userId != null) {
        // authResponse.userId is a Map with user details (including user_id)
        Map<String, dynamic> userData = authResponse.userId is Map
            ? Map<String, dynamic>.from(authResponse.userId)
            : {'email': request.email, 'mobile_number': request.mobileNumber};

        // If the map contains 'user_id', use it; otherwise fallback to JWT later
        final userId = userData['user_id']?.toString();
        final user = UserModel(
          id: userId,
          email: userData['email'] ?? request.email,
          mobileNumber: userData['mobile_number'] ?? request.mobileNumber,
          userRole: userData['user_role'] ?? 'user',
          token: authResponse.token,
          isEmailVerified: userData['is_email_verified'] ?? false,
          isMobileVerified: userData['is_phone_verified'] ?? false,
        );
        await SharedPrefsService.saveUser(user);
        AppLogger.info('User saved after registration: id=${user.id}');
      }

      return authResponse;
    } on DioException catch (e) {
      AppLogger.error('Register error', e);
      return AuthResponse(success: false, message: _getErrorMessage(e));
    } catch (e) {
      AppLogger.error('Unexpected register error', e);
      return const AuthResponse(
        success: false,
        message: 'An unexpected error occurred',
      );
    }
  }

  // Login Step 1 - Send OTP
  Future<AuthResponse> loginStep1(LoginStep1Request request) async {
    try {
      AppLogger.info('🔐 Starting login step 1 for: ${request.username}');
      AppLogger.info('📋 Login request data: ${request.toJson()}');

      final response = await _apiService.post(
        '/auth/login-step-1',
        data: request.toJson(),
        requireAuth: false,
      );

      AppLogger.info('✅ Raw API response: ${response.data}');
      final authResponse = AuthResponse.fromJson(response.data);
      AppLogger.info(
        '📋 Parsed AuthResponse - Success: ${authResponse.success}, Message: ${authResponse.message}',
      );

      return authResponse;
    } on DioException catch (e) {
      AppLogger.error('Login step 1 error', e);
      return AuthResponse(success: false, message: _getErrorMessage(e));
    } catch (e) {
      AppLogger.error('Unexpected login step 1 error', e);
      return const AuthResponse(
        success: false,
        message: 'An unexpected error occurred',
      );
    }
  }

  // Login Step 2 - Verify OTP and Login
  Future<AuthResponse> loginStep2(LoginStep2Request request) async {
    try {
      AppLogger.info('🔐 Starting login step 2 for: ${request.username}');
      AppLogger.info('📋 Login step 2 request data: ${request.toJson()}');

      final response = await _apiService.post(
        '/auth/login-step-2',
        data: request.toJson(),
        requireAuth: false,
      );

      AppLogger.info('✅ Raw API response: ${response.data}');
      final authResponse = AuthResponse.fromJson(response.data);

      if (authResponse.success && authResponse.token != null) {
        // Save token (this will automatically extract and save JWT claims)
        await SharedPrefsService.saveToken(authResponse.token!);
        await SharedPrefsService.setLoggedIn(true);
        _apiService.setAuthToken(authResponse.token!);

        // Extract user data from JWT token
        final jwtClaims = JwtService.extractUserDataFromToken(
          authResponse.token!,
        );

        // if (jwtClaims != null) {
        //   // Create user model from JWT claims and any additional data from response
        //   final user = UserModel(
        //     id: jwtClaims['user_id']?.toString(),
        //     email: request.username.contains('@') ? request.username : '',
        //     mobileNumber: !request.username.contains('@')
        //         ? request.username
        //         : null,
        //     userRole: jwtClaims['user_role'] ?? 'user',
        //     token: authResponse.token,
        //     // Set verification status based on login method
        //     isEmailVerified: request.username.contains('@') ? true : null,
        //     isMobileVerified: !request.username.contains('@') ? true : null,
        //   );

        //   // Save user data
        //   await SharedPrefsService.saveUser(user);
        //   AppLogger.info('User data created and saved from JWT token');
        //   AppLogger.info('User ID: ${user.id}, Role: ${user.userRole}');
        // }

        if (jwtClaims != null) {
          final userId = jwtClaims['user_id']?.toString();
          final user = UserModel(
            id: userId,
            email: request.username.contains('@') ? request.username : '',
            mobileNumber: !request.username.contains('@')
                ? request.username
                : null,
            userRole: jwtClaims['user_role'] ?? 'user',
            token: authResponse.token,
            isEmailVerified: request.username.contains('@') ? true : null,
            isMobileVerified: !request.username.contains('@') ? true : null,
          );
          await SharedPrefsService.saveUser(user);
          AppLogger.info('User saved after login: id=${user.id}');
        }

        // If response contains additional user data, merge it
        if (authResponse.data != null) {
          try {
            final existingUser = SharedPrefsService.getUser();
            if (existingUser != null) {
              final updatedUser = UserModel.fromJson(authResponse.data)
                  .copyWith(
                    token: authResponse.token,
                    id: existingUser.id, // Keep ID from JWT
                    userRole: existingUser.userRole, // Keep role from JWT
                  );
              await SharedPrefsService.saveUser(updatedUser);
              AppLogger.info('User data updated with additional response data');
            }
          } catch (e) {
            AppLogger.error('Error merging user data from response', e);
          }
        }

        AppLogger.info('User logged in successfully');
      }

      return authResponse;
    } on DioException catch (e) {
      AppLogger.error('Login step 2 error', e);
      return AuthResponse(success: false, message: _getErrorMessage(e));
    } catch (e) {
      AppLogger.error('Unexpected login step 2 error', e);
      return const AuthResponse(
        success: false,
        message: 'An unexpected error occurred',
      );
    }
  }

  // Verify Email
  Future<AuthResponse> verifyEmail(VerifyEmailRequest request) async {
    try {
      final response = await _apiService.post(
        '/auth/verify-email',
        data: request.toJson(),
        requireAuth: false,
      );
      (response.data);
      return AuthResponse.fromJson(response.data);
    } on DioException catch (e) {
      AppLogger.error('Verify email error', e);
      return AuthResponse(success: false, message: _getErrorMessage(e));
    } catch (e) {
      AppLogger.error('Unexpected verify email error', e);
      return const AuthResponse(
        success: false,
        message: 'An unexpected error occurred',
      );
    }
  }

  // Verify Mobile
  Future<AuthResponse> verifyMobile(VerifyMobileRequest request) async {
    try {
      final response = await _apiService.post(
        '/auth/verify-mobile',
        data: request.toJson(),
        requireAuth: false,
      );
      return AuthResponse.fromJson(response.data);
    } on DioException catch (e) {
      AppLogger.error('Verify mobile error', e);
      return AuthResponse(success: false, message: _getErrorMessage(e));
    } catch (e) {
      AppLogger.error('Unexpected verify mobile error', e);
      return const AuthResponse(
        success: false,
        message: 'An unexpected error occurred',
      );
    }
  }

  // Generate Email OTP
  Future<AuthResponse> generateEmailOtp(GenerateEmailOtpRequest request) async {
    try {
      AppLogger.info('📧 Generating email OTP for: ${request.email}');
      AppLogger.info('📋 Email OTP request data: ${request.toJson()}');

      final response = await _apiService.post(
        '/auth/generate-email-otp',
        data: request.toJson(),
        requireAuth: false,
      );
      return AuthResponse.fromJson(response.data);
    } on DioException catch (e) {
      AppLogger.error('Generate email OTP error', e);
      return AuthResponse(success: false, message: _getErrorMessage(e));
    } catch (e) {
      AppLogger.error('Unexpected generate email OTP error', e);
      return const AuthResponse(
        success: false,
        message: 'An unexpected error occurred',
      );
    }
  }

  // Generate Mobile OTP
  Future<AuthResponse> generateMobileOtp(
    GenerateMobileOtpRequest request,
  ) async {
    try {
      final response = await _apiService.post(
        '/auth/generate-mobile-otp',
        data: request.toJson(),
        requireAuth: false,
      );
      return AuthResponse.fromJson(response.data);
    } on DioException catch (e) {
      AppLogger.error('Generate mobile OTP error', e);
      return AuthResponse(success: false, message: _getErrorMessage(e));
    } catch (e) {
      AppLogger.error('Unexpected generate mobile OTP error', e);
      return const AuthResponse(
        success: false,
        message: 'An unexpected error occurred',
      );
    }
  }

  // Check Session
  Future<AuthResponse> checkSession() async {
    try {
      final token = SharedPrefsService.getToken();
      if (token == null) {
        return const AuthResponse(
          success: false,
          message: 'No auth token found',
        );
      }

      // Check if token is expired using JWT claims
      if (SharedPrefsService.isTokenExpiredFromClaims()) {
        AppLogger.info('Token is expired, logging out user');
        await logout();
        return const AuthResponse(success: false, message: 'Token expired');
      }

      _apiService.setAuthToken(token);

      // Comment out the actual check-session API call as requested
      // final response = await _apiService.post('/check-session');
      // return AuthResponse.fromJson(response.data);

      // For now, return success if token exists and is not expired
      return const AuthResponse(success: true, message: 'Session is valid');
    } on DioException catch (e) {
      AppLogger.error('Check session error', e);
      // If session is invalid, logout user
      if (e.response?.statusCode == 401) {
        await logout();
      }
      return AuthResponse(success: false, message: _getErrorMessage(e));
    } catch (e) {
      AppLogger.error('Unexpected check session error', e);
      return const AuthResponse(
        success: false,
        message: 'An unexpected error occurred',
      );
    }
  }

  // Logout
  // Future<bool> logout() async {
  //   try {
  //     _apiService.removeAuthToken();
  //     await SharedPrefsService.logout();
  //     AppLogger.info('User logged out');
  //     return true;
  //   } catch (e) {
  //     AppLogger.error('Logout error', e);
  //     return false;
  //   }
  // }

  Future<bool> logout() async {
    try {
      _apiService.removeAuthToken();
      // Force clear any cached interceptors or headers
      _apiService.clearAllAuthHeaders();
      await SharedPrefsService.logout();
      AppLogger.info('User logged out');
      return true;
    } catch (e) {
      AppLogger.error('Logout error', e);
      return false;
    }
  }

  // Get current user from shared preferences
  UserModel? getCurrentUser() {
    return SharedPrefsService.getUser();
  }

  // Get user data from JWT claims
  Map<String, dynamic>? getUserDataFromToken() {
    final token = SharedPrefsService.getToken();
    if (token == null) return null;

    return JwtService.extractUserDataFromToken(token);
  }

  // Get JWT claims from shared preferences
  Map<String, dynamic>? getJwtClaims() {
    return SharedPrefsService.getJwtClaims();
  }

  // Check if user is logged in
  bool isLoggedIn() {
    return SharedPrefsService.isLoggedIn() &&
        SharedPrefsService.getToken() != null;
  }

  // Initialize auth state (call this on app start)
  Future<void> initializeAuth() async {
    final token = SharedPrefsService.getToken();
    if (token != null && SharedPrefsService.isLoggedIn()) {
      _apiService.setAuthToken(token);
      AppLogger.info('Auth initialized with existing token');

      // Optionally check if session is still valid
      await checkSession();
    }
  }

  // Helper method to extract error message from DioException
  String _getErrorMessage(DioException error) {
    AppLogger.error('DioException details: ${error.toString()}');
    AppLogger.error('Response data: ${error.response?.data}');
    AppLogger.error('Status code: ${error.response?.statusCode}');

    if (error.response?.data != null) {
      if (error.response!.data is Map<String, dynamic>) {
        final data = error.response!.data as Map<String, dynamic>;

        // Handle nested message structure: {message: {message: "..."}}
        if (data['message'] is Map<String, dynamic>) {
          final messageMap = data['message'] as Map<String, dynamic>;
          return messageMap['message'] ??
              messageMap['error'] ??
              'Unknown error occurred';
        }

        // Handle simple message structure: {message: "..."}
        if (data['message'] is String) {
          return data['message'] as String;
        }

        // Fallback to error field or generic message
        return data['error'] ?? 'Unknown error occurred';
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
            return 'Service not found.';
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

  Future<String?> fetchUserIdFallback(String email, String mobileNumber) async {
    try {
      final formData = FormData.fromMap({
        'email': email,
        'mobile_number': mobileNumber,
      });
      final response = await _apiService.postMultipart(
        '/api/user/register',
        data: formData,
        requireAuth: false,
      );
      final data = response.data;
      return data['user_id']?.toString();
    } catch (e) {
      AppLogger.error('Fallback user ID fetch failed', e);
      return null;
    }
  }
}
