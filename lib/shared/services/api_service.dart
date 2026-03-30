import 'package:dio/dio.dart';
import 'package:zkutz_barber/config/env.dart';
import 'package:zkutz_barber/config/logger.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  late Dio _dio;
  bool _isInitialized = false;

  void init() {
    _dio = Dio(
      BaseOptions(
        baseUrl: Environment.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        // Don't set default headers here - set them per request
      ),
    );

    // Add request/response interceptors for logging
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final fullUrl = '${options.baseUrl}${options.path}';
          AppLogger.info('🚀 REQUEST[${options.method}] => URL: $fullUrl');
          AppLogger.info('📤 BASE URL: ${options.baseUrl}');
          AppLogger.info('📤 PATH: ${options.path}');
          AppLogger.info('📤 REQUEST HEADERS: ${options.headers}');
          AppLogger.info('📤 REQUEST DATA: ${options.data}');
          if (options.queryParameters.isNotEmpty) {
            AppLogger.info('📤 QUERY PARAMS: ${options.queryParameters}');
          }
          handler.next(options);
        },
        onResponse: (response, handler) {
          final fullUrl =
              '${response.requestOptions.baseUrl}${response.requestOptions.path}';
          AppLogger.info('✅ RESPONSE[${response.statusCode}] => URL: $fullUrl');
          AppLogger.info('📥 RESPONSE HEADERS: ${response.headers.map}');
          AppLogger.info('📥 RESPONSE DATA: ${response.data}');
          handler.next(response);
        },
        onError: (error, handler) {
          final fullUrl =
              '${error.requestOptions.baseUrl}${error.requestOptions.path}';
          AppLogger.error(
            '❌ ERROR[${error.response?.statusCode}] => URL: $fullUrl',
          );
          AppLogger.error('❌ ERROR TYPE: ${error.type}');
          AppLogger.error('❌ ERROR MESSAGE: ${error.message}');
          if (error.response?.data != null) {
            AppLogger.error('❌ ERROR RESPONSE: ${error.response?.data}');
          }
          if (error.response?.headers != null) {
            AppLogger.error(
              '❌ ERROR RESPONSE HEADERS: ${error.response?.headers.map}',
            );
          }
          handler.next(error);
        },
      ),
    );

    _isInitialized = true;
  }

  void _ensureInitialized() {
    if (!_isInitialized) {
      throw StateError('ApiService not initialized. Call init() first.');
    }
  }

  void setAuthToken(String token) {
    _ensureInitialized();
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  void removeAuthToken() {
    _ensureInitialized();
    _dio.options.headers.remove('Authorization');
    AppLogger.info('🚫 Authorization header removed');
  }

  void clearAllAuthHeaders() {
    _ensureInitialized();
    _dio.options.headers.remove('Authorization');
    AppLogger.info('🧹 All auth headers cleared');
  }

  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    dynamic data,
    bool requireAuth = true,
  }) async {
    try {
      _ensureInitialized();

      // Store original base URL
      final originalBaseUrl = _dio.options.baseUrl;

      // Set appropriate base URL based on auth requirement
      _dio.options.baseUrl =
          requireAuth ? Environment.baseUrl : Environment.baseUrlNoAuth;

      try {
        return await _dio.get(
          path,
          queryParameters: queryParameters,
          data: data,
          options: Options(headers: {'Accept': 'application/json'}),
        );
      } finally {
        // Restore original base URL
        _dio.options.baseUrl = originalBaseUrl;
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    bool requireAuth = true,
  }) async {
    try {
      _ensureInitialized();

      // Store original base URL
      final originalBaseUrl = _dio.options.baseUrl;

      // Set appropriate base URL based on auth requirement
      _dio.options.baseUrl =
          requireAuth ? Environment.baseUrl : Environment.baseUrlNoAuth;

      // For auth endpoints that shouldn't require authentication
      if (!requireAuth) {
        final hasAuthHeader = _dio.options.headers.containsKey('Authorization');
        final authValue = _dio.options.headers['Authorization'];

        // Temporarily remove Authorization header
        _dio.options.headers.remove('Authorization');

        AppLogger.info('🔓 Making request WITHOUT authentication');
        AppLogger.info(
          '📤 Headers after removing auth: ${_dio.options.headers}',
        );

        try {
          final response = await _dio.post(
            path,
            data: data,
            queryParameters: queryParameters,
            options: Options(
              contentType: 'application/json',
              headers: {'Accept': 'application/json'},
            ),
          );
          return response;
        } finally {
          // Restore Authorization header only if it was present before
          if (hasAuthHeader && authValue != null) {
            _dio.options.headers['Authorization'] = authValue;
            AppLogger.info('🔐 Restored Authorization header');
          }
          // Restore original base URL
          _dio.options.baseUrl = originalBaseUrl;
        }
      }

      AppLogger.info('🔐 Making request WITH authentication');
      try {
        return await _dio.post(
          path,
          data: data,
          queryParameters: queryParameters,
          options: Options(
            contentType: 'application/json',
            headers: {'Accept': 'application/json'},
          ),
        );
      } finally {
        // Restore original base URL
        _dio.options.baseUrl = originalBaseUrl;
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    bool requireAuth = true,
  }) async {
    try {
      _ensureInitialized();

      // Store original base URL
      final originalBaseUrl = _dio.options.baseUrl;

      // Set appropriate base URL based on auth requirement
      _dio.options.baseUrl =
          requireAuth ? Environment.baseUrl : Environment.baseUrlNoAuth;

      try {
        return await _dio.put(
          path,
          data: data,
          queryParameters: queryParameters,
          options: Options(
            contentType: 'application/json',
            headers: {'Accept': 'application/json'},
          ),
        );
      } finally {
        // Restore original base URL
        _dio.options.baseUrl = originalBaseUrl;
      }
    } catch (e) {
      rethrow;
    }
  }

  // Multipart POST (e.g., shop profile creation with image)
  Future<Response> postMultipart(
    String path, {
    required FormData data,
    Map<String, dynamic>? queryParameters,
    bool requireAuth = true,
  }) async {
    try {
      _ensureInitialized();

      // Store original base URL and content type
      final originalBaseUrl = _dio.options.baseUrl;
      final originalContentType = _dio.options.contentType;

      // Set appropriate base URL based on auth requirement
      _dio.options.baseUrl =
          requireAuth ? Environment.baseUrl : Environment.baseUrlNoAuth;

      // CRITICAL: Remove default content-type so Dio auto-sets multipart/form-data with boundary
      _dio.options.contentType = null;

      try {
        // Build headers for multipart request (WITHOUT content-type - let Dio set it)
        final Map<String, dynamic> multipartHeaders = {
          'Accept': 'application/json',
        };

        // Add Authorization header if required
        if (requireAuth && _dio.options.headers.containsKey('Authorization')) {
          multipartHeaders['Authorization'] =
              _dio.options.headers['Authorization'];
        }

        AppLogger.info(
          '📦 postMultipart: Sending FormData with ${data.fields.length} fields, ${data.files.length} files',
        );
        AppLogger.info(
          '📦 postMultipart: Content-Type will be auto-set by Dio with boundary',
        );

        return await _dio.post(
          path,
          data: data,
          queryParameters: queryParameters,
          options: Options(
            headers: multipartHeaders,
            contentType: 'multipart/form-data',
          ),
        );
      } finally {
        // Restore original base URL and content type
        _dio.options.baseUrl = originalBaseUrl;
        _dio.options.contentType = originalContentType;
      }
    } catch (e) {
      rethrow;
    }
  }

  // Multipart PUT (e.g., profile update with image)
  Future<Response> putMultipart(
    String path, {
    required FormData data,
    Map<String, dynamic>? queryParameters,
    bool requireAuth = true,
  }) async {
    try {
      _ensureInitialized();

      // Store original base URL and content type
      final originalBaseUrl = _dio.options.baseUrl;
      final originalContentType = _dio.options.contentType;

      // Set appropriate base URL based on auth requirement
      _dio.options.baseUrl =
          requireAuth ? Environment.baseUrl : Environment.baseUrlNoAuth;

      // CRITICAL: Remove default content-type so Dio auto-sets multipart/form-data with boundary
      _dio.options.contentType = null;

      try {
        // Build headers for multipart request (WITHOUT content-type - let Dio set it)
        final Map<String, dynamic> multipartHeaders = {
          'Accept': 'application/json',
        };

        // Add Authorization header if required
        if (requireAuth && _dio.options.headers.containsKey('Authorization')) {
          multipartHeaders['Authorization'] =
              _dio.options.headers['Authorization'];
        }

        AppLogger.info(
          '📦 putMultipart: Sending FormData with ${data.fields.length} fields, ${data.files.length} files',
        );
        AppLogger.info(
          '📦 putMultipart: Content-Type will be auto-set by Dio with boundary',
        );

        return await _dio.put(
          path,
          data: data,
          queryParameters: queryParameters,
          options: Options(
            headers: multipartHeaders,
            contentType: 'multipart/form-data',
          ),
        );
      } finally {
        // Restore original base URL and content type
        _dio.options.baseUrl = originalBaseUrl;
        _dio.options.contentType = originalContentType;
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    bool requireAuth = true,
  }) async {
    try {
      _ensureInitialized();

      // Store original base URL
      final originalBaseUrl = _dio.options.baseUrl;

      // Set appropriate base URL based on auth requirement
      _dio.options.baseUrl =
          requireAuth ? Environment.baseUrl : Environment.baseUrlNoAuth;

      try {
        return await _dio.delete(
          path,
          data: data,
          queryParameters: queryParameters,
          options: Options(headers: {'Accept': 'application/json'}),
        );
      } finally {
        // Restore original base URL
        _dio.options.baseUrl = originalBaseUrl;
      }
    } catch (e) {
      rethrow;
    }
  }
}
