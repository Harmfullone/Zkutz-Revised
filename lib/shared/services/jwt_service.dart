import 'dart:convert';
import 'package:zkutz_customer/config/logger.dart';

class JwtService {
  /// Decode JWT token without verification (for extracting user data)
  static Map<String, dynamic>? decodeToken(String token) {
    try {
      // Remove 'Bearer ' prefix if present
      final cleanToken = token.replaceFirst('Bearer ', '');

      // Split the token into parts
      final parts = cleanToken.split('.');
      if (parts.length != 3) {
        AppLogger.error('Invalid JWT token format');
        return null;
      }

      // Decode the payload (second part)
      final payload = parts[1];

      // Add padding if needed
      String normalizedPayload = payload;
      switch (payload.length % 4) {
        case 0:
          break;
        case 2:
          normalizedPayload += '==';
          break;
        case 3:
          normalizedPayload += '=';
          break;
        default:
          AppLogger.error('Invalid base64 string');
          return null;
      }

      // Decode base64
      final decodedBytes = base64.decode(normalizedPayload);
      final decodedString = utf8.decode(decodedBytes);

      // Parse JSON
      final Map<String, dynamic> claims = json.decode(decodedString);

      AppLogger.info('JWT token decoded successfully');
      AppLogger.info('Token claims: $claims');

      return claims;
    } catch (e) {
      AppLogger.error('Error decoding JWT token', e);
      return null;
    }
  }

  /// Extract user ID from JWT token
  static String? getUserIdFromToken(String token) {
    final claims = decodeToken(token);
    return claims?['user_id'];
  }

  /// Extract user role from JWT token
  static String? getUserRoleFromToken(String token) {
    final claims = decodeToken(token);
    return claims?['user_role'];
  }

  /// Check if token is expired
  static bool isTokenExpired(String token) {
    try {
      final claims = decodeToken(token);
      if (claims == null) return true;

      final exp = claims['exp'];
      if (exp == null) return true;

      final expirationDate = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
      final now = DateTime.now();

      final isExpired = now.isAfter(expirationDate);
      AppLogger.info('Token expiration check - Is expired: $isExpired');
      AppLogger.info('Token expires at: $expirationDate, Current time: $now');

      return isExpired;
    } catch (e) {
      AppLogger.error('Error checking token expiration', e);
      return true;
    }
  }

  /// Get token expiration date
  static DateTime? getTokenExpirationDate(String token) {
    try {
      final claims = decodeToken(token);
      if (claims == null) return null;

      final exp = claims['exp'];
      if (exp == null) return null;

      return DateTime.fromMillisecondsSinceEpoch(exp * 1000);
    } catch (e) {
      AppLogger.error('Error getting token expiration date', e);
      return null;
    }
  }

  /// Get token issued date
  static DateTime? getTokenIssuedDate(String token) {
    try {
      final claims = decodeToken(token);
      if (claims == null) return null;

      final iat = claims['iat'];
      if (iat == null) return null;

      return DateTime.fromMillisecondsSinceEpoch(iat * 1000);
    } catch (e) {
      AppLogger.error('Error getting token issued date', e);
      return null;
    }
  }

  /// Extract all user data from JWT token
  static Map<String, dynamic>? extractUserDataFromToken(String token) {
    try {
      final claims = decodeToken(token);
      if (claims == null) return null;

      return {
        'user_id': claims['user_id'],
        'user_role': claims['user_role'],
        'iat': claims['iat'],
        'exp': claims['exp'],
      };
    } catch (e) {
      AppLogger.error('Error extracting user data from token', e);
      return null;
    }
  }
}
