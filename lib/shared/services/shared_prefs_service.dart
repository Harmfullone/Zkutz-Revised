import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zkutz_customer/shared/models/user_model.dart';
import 'package:zkutz_customer/shared/services/jwt_service.dart';
import 'package:zkutz_customer/config/logger.dart';

class SharedPrefsService {
  static const String _userKey = 'user_data';
  static const String _tokenKey = 'auth_token';
  static const String _jwtClaimsKey = 'jwt_claims';
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _isOnboardedKey = 'is_onboarded';
  static const String _locationLatKey = 'location_latitude';
  static const String _locationLonKey = 'location_longitude';
  static const String _locationAddressKey = 'location_address';
  static const String _locationTimestampKey = 'location_timestamp';
  // Add these keys at the top
  static const String _selectedCountryCodeKey = 'selected_country_code';
  static const String _selectedCountryNameKey = 'selected_country_name';
  static const String _selectedCountryFlagKey = 'selected_country_flag';
  static const String _notificationsEnabledKey = 'notifications_enabled';

  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    AppLogger.info('SharedPreferences initialized');
  }

  static SharedPreferences get prefs {
    if (_prefs == null) {
      throw Exception('SharedPreferences not initialized. Call init() first.');
    }
    return _prefs!;
  }

  // User Data Management
  static Future<bool> saveUser(UserModel user) async {
    try {
      final userJson = jsonEncode(user.toJson());
      final result = await prefs.setString(_userKey, userJson);
      AppLogger.info('User data saved: ${user.email}');
      return result;
    } catch (e) {
      AppLogger.error('Error saving user data', e);
      return false;
    }
  }

  static UserModel? getUser() {
    try {
      final userJson = prefs.getString(_userKey);
      if (userJson != null) {
        final userMap = jsonDecode(userJson) as Map<String, dynamic>;
        return UserModel.fromJson(userMap);
      }
      return null;
    } catch (e) {
      AppLogger.error('Error getting user data', e);
      return null;
    }
  }

  static Future<bool> removeUser() async {
    try {
      final result = await prefs.remove(_userKey);
      AppLogger.info('User data removed');
      return result;
    } catch (e) {
      AppLogger.error('Error removing user data', e);
      return false;
    }
  }

  // Token Management
  static Future<bool> saveToken(String token) async {
    try {
      final result = await prefs.setString(_tokenKey, token);

      // Extract and save JWT claims
      final claims = JwtService.extractUserDataFromToken(token);
      if (claims != null) {
        await saveJwtClaims(claims);
      }

      AppLogger.info('Auth token saved');
      return result;
    } catch (e) {
      AppLogger.error('Error saving auth token', e);
      return false;
    }
  }

  static String? getToken() {
    try {
      return prefs.getString(_tokenKey);
    } catch (e) {
      AppLogger.error('Error getting auth token', e);
      return null;
    }
  }

  static Future<bool> removeToken() async {
    try {
      final result = await prefs.remove(_tokenKey);
      // Also remove JWT claims when token is removed
      await removeJwtClaims();
      AppLogger.info('Auth token removed');
      return result;
    } catch (e) {
      AppLogger.error('Error removing auth token', e);
      return false;
    }
  }

  // JWT Claims Management
  static Future<bool> saveJwtClaims(Map<String, dynamic> claims) async {
    try {
      final claimsJson = jsonEncode(claims);
      final result = await prefs.setString(_jwtClaimsKey, claimsJson);
      AppLogger.info('JWT claims saved: $claims');
      return result;
    } catch (e) {
      AppLogger.error('Error saving JWT claims', e);
      return false;
    }
  }

  static Map<String, dynamic>? getJwtClaims() {
    try {
      final claimsJson = prefs.getString(_jwtClaimsKey);
      if (claimsJson != null) {
        return jsonDecode(claimsJson) as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      AppLogger.error('Error getting JWT claims', e);
      return null;
    }
  }

  static Future<bool> removeJwtClaims() async {
    try {
      final result = await prefs.remove(_jwtClaimsKey);
      AppLogger.info('JWT claims removed');
      return result;
    } catch (e) {
      AppLogger.error('Error removing JWT claims', e);
      return false;
    }
  }

  static String? getUserIdFromClaims() {
    final claims = getJwtClaims();
    return claims?['user_id'];
  }

  static String? getUserRoleFromClaims() {
    final claims = getJwtClaims();
    return claims?['user_role'];
  }

  static DateTime? getTokenExpirationFromClaims() {
    try {
      final claims = getJwtClaims();
      final exp = claims?['exp'];
      if (exp != null) {
        return DateTime.fromMillisecondsSinceEpoch(exp * 1000);
      }
      return null;
    } catch (e) {
      AppLogger.error('Error getting token expiration from claims', e);
      return null;
    }
  }

  static bool isTokenExpiredFromClaims() {
    try {
      final expirationDate = getTokenExpirationFromClaims();
      if (expirationDate == null) return true;

      final now = DateTime.now();
      return now.isAfter(expirationDate);
    } catch (e) {
      AppLogger.error('Error checking token expiration from claims', e);
      return true;
    }
  }

  // Login Status Management
  static Future<bool> setLoggedIn(bool isLoggedIn) async {
    try {
      final result = await prefs.setBool(_isLoggedInKey, isLoggedIn);
      AppLogger.info('Login status set: $isLoggedIn');
      return result;
    } catch (e) {
      AppLogger.error('Error setting login status', e);
      return false;
    }
  }

  static bool isLoggedIn() {
    try {
      return prefs.getBool(_isLoggedInKey) ?? false;
    } catch (e) {
      AppLogger.error('Error getting login status', e);
      return false;
    }
  }

  // Onboarding Status Management
  static Future<bool> setOnboarded(bool isOnboarded) async {
    try {
      final result = await prefs.setBool(_isOnboardedKey, isOnboarded);
      AppLogger.info('Onboarded status set: $isOnboarded');
      return result;
    } catch (e) {
      AppLogger.error('Error setting onboarded status', e);
      return false;
    }
  }

  static bool isOnboarded() {
    try {
      return prefs.getBool(_isOnboardedKey) ?? false;
    } catch (e) {
      AppLogger.error('Error getting onboarded status', e);
      return false;
    }
  }

  static const String _hasSeenOnboardingKey = 'has_seen_onboarding';

  // static Future<bool> setHasSeenOnboarding(bool value) async {
  //   return await prefs.setBool(_hasSeenOnboardingKey, value);
  // }

  // static bool hasSeenOnboarding() {
  //   return prefs.getBool(_hasSeenOnboardingKey) ?? false;
  // }
  static Future<bool> setHasSeenOnboarding(bool value) async {
    final result = await prefs.setBool(_hasSeenOnboardingKey, value);
    AppLogger.info('Onboarding flag set to $value, result=$result');
    return result;
  }

  static bool hasSeenOnboarding() {
    final value = prefs.getBool(_hasSeenOnboardingKey) ?? false;
    AppLogger.info('Onboarding flag read: $value');
    return value;
  }

  // Clear All Data
  static Future<bool> clearAll() async {
    try {
      final result = await prefs.clear();
      AppLogger.info('All shared preferences cleared');
      return result;
    } catch (e) {
      AppLogger.error('Error clearing shared preferences', e);
      return false;
    }
  }

  // Helper method to logout user
  static Future<bool> logout() async {
    try {
      await removeUser();
      await removeToken(); // This will also remove JWT claims
      await setLoggedIn(false);
      await setHasSeenOnboarding(false);
      AppLogger.info('User logged out successfully');
      return true;
    } catch (e) {
      AppLogger.error('Error during logout', e);
      return false;
    }
  }

  // Location Management
  static Future<bool> saveLocation(
    double latitude,
    double longitude,
    String? address,
  ) async {
    try {
      await prefs.setDouble(_locationLatKey, latitude);
      await prefs.setDouble(_locationLonKey, longitude);
      if (address != null) {
        await prefs.setString(_locationAddressKey, address);
      }
      await prefs.setInt(
        _locationTimestampKey,
        DateTime.now().millisecondsSinceEpoch,
      );
      AppLogger.info(
        'Location saved: lat=$latitude, lon=$longitude, address=$address',
      );
      return true;
    } catch (e) {
      AppLogger.error('Error saving location', e);
      return false;
    }
  }

  static Map<String, dynamic>? getSavedLocation() {
    try {
      final lat = prefs.getDouble(_locationLatKey);
      final lon = prefs.getDouble(_locationLonKey);

      if (lat == null || lon == null) {
        return null;
      }

      final address = prefs.getString(_locationAddressKey);
      final timestamp = prefs.getInt(_locationTimestampKey);

      AppLogger.info(
        'Retrieved saved location: lat=$lat, lon=$lon, address=$address',
      );

      return {
        'latitude': lat,
        'longitude': lon,
        'address': address,
        'timestamp': timestamp,
      };
    } catch (e) {
      AppLogger.error('Error getting saved location', e);
      return null;
    }
  }

  static Future<bool> clearLocation() async {
    try {
      await prefs.remove(_locationLatKey);
      await prefs.remove(_locationLonKey);
      await prefs.remove(_locationAddressKey);
      await prefs.remove(_locationTimestampKey);
      AppLogger.info('Saved location cleared');
      return true;
    } catch (e) {
      AppLogger.error('Error clearing saved location', e);
      return false;
    }
  }

  // Country methods
  static Future<bool> saveSelectedCountry(
    String code,
    String name,
    String flag,
  ) async {
    try {
      await prefs.setString(_selectedCountryCodeKey, code);
      await prefs.setString(_selectedCountryNameKey, name);
      await prefs.setString(_selectedCountryFlagKey, flag);
      AppLogger.info('Country saved: $code - $name');
      return true;
    } catch (e) {
      AppLogger.error('Error saving country', e);
      return false;
    }
  }

  static Map<String, String>? getSelectedCountry() {
    try {
      final code = prefs.getString(_selectedCountryCodeKey);
      final name = prefs.getString(_selectedCountryNameKey);
      final flag = prefs.getString(_selectedCountryFlagKey);
      if (code == null || name == null || flag == null) return null;
      return {'code': code, 'name': name, 'flag': flag};
    } catch (e) {
      AppLogger.error('Error getting country', e);
      return null;
    }
  }

  // Notification methods
  static bool getNotificationsEnabled() {
    return prefs.getBool(_notificationsEnabledKey) ?? true;
  }

  static Future<void> setNotificationsEnabled(bool enabled) async {
    await prefs.setBool(_notificationsEnabledKey, enabled);
  }
}
