import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zkutz_barber/shared/models/user_model.dart';
import 'package:zkutz_barber/shared/services/jwt_service.dart';
import 'package:zkutz_barber/config/logger.dart';

class SharedPrefsService {
  static const String _userKey = 'user_data';
  static const String _tokenKey = 'auth_token';
  static const String _jwtClaimsKey = 'jwt_claims';
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _isOnboardedKey = 'is_onboarded';
  static const String _shopIdKey = 'shop_id';
  static const String _currentPageIndexKey = 'current_page_index';
  static const String _selectedCountryKey = 'selected_country';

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
      AppLogger.info(
        'User data being saved - Email: "${user.email}", Mobile: "${user.mobileNumber}"',
      );
      AppLogger.info('Full user JSON being saved: $userJson');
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
        final user = UserModel.fromJson(userMap);
        AppLogger.info(
          'User data retrieved - Email: "${user.email}", Mobile: "${user.mobileNumber}"',
        );
        return user;
      }
      AppLogger.info('No user data found in SharedPrefs');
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

  // Shop ID Management
  static Future<bool> saveShopId(String shopId) async {
    try {
      final result = await prefs.setString(_shopIdKey, shopId);
      AppLogger.info('Shop ID saved: $shopId');
      return result;
    } catch (e) {
      AppLogger.error('Error saving shop ID', e);
      return false;
    }
  }

  static String? getShopId() {
    try {
      return prefs.getString(_shopIdKey);
    } catch (e) {
      AppLogger.error('Error getting shop ID', e);
      return null;
    }
  }

  static Future<bool> removeShopId() async {
    try {
      final result = await prefs.remove(_shopIdKey);
      AppLogger.info('Shop ID removed');
      return result;
    } catch (e) {
      AppLogger.error('Error removing shop ID', e);
      return false;
    }
  }

  // Current Page Index Management
  static Future<bool> saveCurrentPageIndex(int index) async {
    try {
      final result = await prefs.setInt(_currentPageIndexKey, index);
      AppLogger.info('Current page index saved: $index');
      return result;
    } catch (e) {
      AppLogger.error('Error saving current page index', e);
      return false;
    }
  }

  static int getCurrentPageIndex() {
    try {
      return prefs.getInt(_currentPageIndexKey) ?? 0;
    } catch (e) {
      AppLogger.error('Error getting current page index', e);
      return 0;
    }
  }

  static Future<bool> removeCurrentPageIndex() async {
    try {
      final result = await prefs.remove(_currentPageIndexKey);
      AppLogger.info('Current page index removed');
      return result;
    } catch (e) {
      AppLogger.error('Error removing current page index', e);
      return false;
    }
  }

  static Future<bool> saveSelectedCountry(
    String code,
    String name,
    String flag,
  ) async {
    final data = {'code': code, 'name': name, 'flag': flag};
    return await prefs.setString(_selectedCountryKey, jsonEncode(data));
  }

  static Map<String, String>? getSelectedCountry() {
    final jsonStr = prefs.getString(_selectedCountryKey);
    if (jsonStr != null) {
      return Map<String, String>.from(jsonDecode(jsonStr));
    }
    return null;
  }

  static const String _notificationsEnabledKey = 'notifications_enabled';
  static Future<bool> setNotificationsEnabled(bool enabled) async {
    return await prefs.setBool(_notificationsEnabledKey, enabled);
  }

  static bool getNotificationsEnabled() {
    return prefs.getBool(_notificationsEnabledKey) ?? true;
  }

  // Helper method to logout user
  static Future<bool> logout() async {
    try {
      await removeUser();
      await removeToken(); // This will also remove JWT claims
      await setLoggedIn(false);
      await removeShopId();
      await removeCurrentPageIndex(); // Clear saved page on logout
      AppLogger.info('User logged out successfully');
      return true;
    } catch (e) {
      AppLogger.error('Error during logout', e);
      return false;
    }
  }
}
