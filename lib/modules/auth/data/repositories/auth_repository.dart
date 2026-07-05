import 'package:dio/dio.dart';
import 'package:zkutz_barber/shared/models/auth_models.dart';
import 'package:zkutz_barber/shared/models/user_model.dart';
import 'package:zkutz_barber/shared/services/api_service.dart';
import 'package:zkutz_barber/shared/services/shared_prefs_service.dart';
import 'package:zkutz_barber/shared/services/jwt_service.dart';
import 'package:zkutz_barber/shared/services/shop_service.dart';
import 'package:zkutz_barber/config/logger.dart';

class AuthRepository {
  final ApiService _apiService;
  final baseUrl = 'http://api.zkutz.com';

  AuthRepository({required ApiService apiService}) : _apiService = apiService;

  // Register merchant
  Future<AuthResponse> register(RegisterRequest request) async {
    try {
      AppLogger.info('📝 Starting merchant registration for: ${request.email}');
      AppLogger.info('📋 Register request data: ${request.toJson()}');

      final response = await _apiService.post(
        '/auth/register',
        // '/register',
        data: request.toJson(),
        requireAuth: false,
      );

      final authResponse = AuthResponse.fromJson(response.data);

      // If registration is successful and we have merchant data, store it locally
      if (authResponse.success && authResponse.userId != null) {
        final userData = authResponse.userId as Map<String, dynamic>;
        final user = UserModel.fromJson(userData);

        // Save merchant data to local storage
        await SharedPrefsService.saveUser(user);
        AppLogger.info(
          'Merchant data saved to local storage after registration',
        );

        // // If we have a token, fetch fresh user details from API
        // if (authResponse.token != null) {
        //   try {
        //     await UserService.fetchAndStoreUserDetails(
        //       token: authResponse.token!,
        //     );
        //     AppLogger.info(
        //       'User details fetched and stored after registration',
        //     );

        //     // Check if user has shops after successful registration
        //     await _checkAndHandleUserShops(authResponse.token!);
        //   } catch (e) {
        //     AppLogger.error(
        //       'Failed to fetch user details after registration',
        //       e,
        //     );
        //   }
        // }

        // If we have a token, check if user has shops
        if (authResponse.token != null) {
          await _checkAndHandleUserShops(authResponse.token!);
        }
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

      // In AuthRepository.loginStep2, after saving token and setting logged in:
      if (authResponse.success && authResponse.token != null) {
        await SharedPrefsService.saveToken(authResponse.token!);
        await SharedPrefsService.setLoggedIn(true);
        _apiService.setAuthToken(authResponse.token!);

        // Build user from JWT token and login username (no extra API call)
        final jwtClaims = JwtService.extractUserDataFromToken(
          authResponse.token!,
        );
        if (jwtClaims != null) {
          final user = UserModel(
            id: jwtClaims['user_id']?.toString(),
            email: request.username.contains('@') ? request.username : '',
            mobileNumber:
                !request.username.contains('@') ? request.username : null,
            userRole: jwtClaims['user_role'] ?? 'merchant',
            token: authResponse.token,
            isEmailVerified: request.username.contains('@') ? true : null,
            isMobileVerified: !request.username.contains('@') ? true : null,
          );
          await SharedPrefsService.saveUser(user);

          AppLogger.info('Merchant data created from JWT token after login');
        }

        AppLogger.info('Merchant logged in successfully');

        // Check if user has shops after successful login
        await _checkAndHandleUserShops(authResponse.token!);
      }

      // if (authResponse.success && authResponse.token != null) {
      //   // Save token (this will automatically extract and save JWT claims)
      //   await SharedPrefsService.saveToken(authResponse.token!);
      //   await SharedPrefsService.setLoggedIn(true);
      //   _apiService.setAuthToken(authResponse.token!);

      //   // Always pull authoritative user details first
      //   try {
      //     await UserService.fetchAndStoreUserDetails(
      //       token: authResponse.token!,
      //     );
      //     AppLogger.info(
      //       'User details refreshed from /user/:id/get-details API',
      //     );
      //   } catch (e) {
      //     AppLogger.error('Failed to refresh user details after login', e);

      //     // Fallback: Extract merchant data from JWT token only if API fetch failed
      //     final jwtClaims = JwtService.extractUserDataFromToken(
      //       authResponse.token!,
      //     );
      //     if (jwtClaims != null) {
      //       final user = UserModel(
      //         id: jwtClaims['user_id']?.toString(),
      //         email: request.username.contains('@') ? request.username : '',
      //         mobileNumber:
      //             !request.username.contains('@') ? request.username : null,
      //         userRole: jwtClaims['user_role'] ?? 'merchant',
      //         token: authResponse.token,
      //         isEmailVerified: request.username.contains('@') ? true : null,
      //         isMobileVerified: !request.username.contains('@') ? true : null,
      //       );

      //       await SharedPrefsService.saveUser(user);
      //       AppLogger.info('Fallback: Merchant data created from JWT token');
      //     }
      //   }

      //   AppLogger.info('Merchant logged in successfully');

      //   // Check if user has shops after successful login
      //   await _checkAndHandleUserShops(authResponse.token!);
      // }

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
      AppLogger.info("📲 GENERATE MOBILE OTP API CALLED");
      AppLogger.info("📲 Mobile Number: ${request.mobileNumber}");
      AppLogger.info("📲 Request JSON: ${request.toJson()}");

      final response = await _apiService.post(
        '/auth/generate-mobile-otp',
        data: request.toJson(),
        requireAuth: false,
      );
      AppLogger.info("📲 Request DATA: ${request.toJson()}");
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
        AppLogger.info('Token is expired, logging out merchant');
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
      // If session is invalid, logout merchant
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
  Future<bool> logout() async {
    try {
      _apiService.removeAuthToken();
      await SharedPrefsService.logout();
      AppLogger.info('Merchant logged out');
      return true;
    } catch (e) {
      AppLogger.error('Logout error', e);
      return false;
    }
  }

  // Get current merchant from shared preferences
  UserModel? getCurrentUser() {
    return SharedPrefsService.getUser();
  }

  // Get merchant data from JWT claims
  Map<String, dynamic>? getUserDataFromToken() {
    final token = SharedPrefsService.getToken();
    if (token == null) return null;

    return JwtService.extractUserDataFromToken(token);
  }

  // Get JWT claims from shared preferences
  Map<String, dynamic>? getJwtClaims() {
    return SharedPrefsService.getJwtClaims();
  }

  // Check if merchant is logged in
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

  // Check user shops after login/signup
  Future<void> _checkAndHandleUserShops(String token) async {
    try {
      final result = await ShopService.checkUserShopsAndHandle(token: token);
      final hasShops = result['hasShops'] as bool;

      if (hasShops) {
        final shops = result['shops'] as List<Map<String, dynamic>>;
        AppLogger.info('User has ${shops.length} shop(s)');

        // Store the first shop ID if available
        if (shops.isNotEmpty && shops.first['shop_id'] != null) {
          await SharedPrefsService.saveShopId(shops.first['shop_id']);
          AppLogger.info('Stored shop ID: ${shops.first['shop_id']}');
        }
      } else {
        AppLogger.info('User has no shops - will need to create shop profile');
      }
    } catch (e) {
      AppLogger.error('Error checking user shops after login', e);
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

        // Handle nested message structure: { "message": { "message": "..." } }
        if (data['message'] is Map<String, dynamic>) {
          final messageObj = data['message'] as Map<String, dynamic>;
          return messageObj['message'] ?? messageObj.toString();
        }

        // Handle direct message: { "message": "..." }
        if (data['message'] is String) {
          return data['message'] as String;
        }

        // Fallback to error field
        if (data['error'] is String) {
          return data['error'] as String;
        }

        // If message is neither Map nor String, convert to string
        return data['message']?.toString() ??
            data['error']?.toString() ??
            'Unknown error occurred';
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
}
