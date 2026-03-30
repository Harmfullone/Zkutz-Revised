import 'package:flutter/material.dart';
import 'package:zkutz_barber/modules/shop/presentation/pages/create_shop_profile_screen.dart';
import 'package:zkutz_barber/modules/shop/presentation/pages/edit_my_shop_screen.dart';
import 'package:zkutz_barber/modules/shop/presentation/pages/venue_amenities_screen.dart';

class ShopProfileNavigation {
  /// Navigate to create shop profile screen
  static Future<bool?> navigateToCreateShop({
    required BuildContext context,
    required String token,
    required String userId,
  }) {
    return Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder:
            (context) => CreateShopProfileScreen(token: token, userId: userId),
      ),
    );
  }

  /// Navigate to edit shop profile screen
  /// Uses EditMyShopScreen which wraps ShopProfileForm
  static Future<bool?> navigateToEditShop({
    required BuildContext context,
    required String token,
    required String userId,
    Map<String, dynamic>? shopDetails,
  }) {
    return Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder:
            (context) => EditMyShopScreen(
              token: token,
              userId: userId,
              shopDetails: shopDetails,
            ),
      ),
    );
  }

  /// Navigate to Venue Amenities screen and return updated list.
  static Future<List<String>?> navigateToVenueAmenities(
    BuildContext context, {
    required List<String> initialAmenities,
  }) {
    return Navigator.of(context).push<List<String>>(
      MaterialPageRoute(
        builder:
            (_) => VenueAmenitiesScreen(initialAmenities: initialAmenities),
      ),
    );
  }
}
