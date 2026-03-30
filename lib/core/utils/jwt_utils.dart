import 'dart:convert';

class JwtUtils {
  /// Decode JWT token and extract payload
  static Map<String, dynamic>? decodeToken(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) {
        return null;
      }

      final payload = parts[1];

      // Add padding if needed
      String normalized = base64Url.normalize(payload);

      // Decode the payload
      final decoded = utf8.decode(base64Url.decode(normalized));
      return json.decode(decoded);
    } catch (e) {
      print('Error decoding JWT: $e');
      return null;
    }
  }

  /// Extract user ID from JWT token
  static String? getUserId(String token) {
    final payload = decodeToken(token);
    return payload?['user_id'];
  }

  /// Extract user role from JWT token
  static String? getUserRole(String token) {
    final payload = decodeToken(token);
    return payload?['user_role'];
  }

  /// Check if token is expired
  static bool isTokenExpired(String token) {
    final payload = decodeToken(token);
    if (payload == null) return true;

    final exp = payload['exp'];
    if (exp == null) return true;

    final expirationDate = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
    return DateTime.now().isAfter(expirationDate);
  }
}
