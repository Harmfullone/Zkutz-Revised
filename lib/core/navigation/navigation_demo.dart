import 'package:flutter/material.dart';
import 'package:zkutz_barber/core/navigation/main_wrapper.dart';

/// Demo class to show how global navigation works
///
/// This demonstrates:
/// 1. Smooth tab switching without page pushing
/// 2. Clean icon-only active states
/// 3. Consistent navigation across all screens
class NavigationDemo {
  /// Example: Start app with Home tab (default)
  static Widget createHomeDemo() {
    return const MainWrapper(initialIndex: 0);
  }

  /// Example: Start app with Bookings tab
  static Widget createBookingsDemo() {
    return const MainWrapper(initialIndex: 1);
  }

  /// Example: Start app with Wishlist tab
  static Widget createWishlistDemo() {
    return const MainWrapper(initialIndex: 2);
  }

  /// Example: Start app with Profile tab
  static Widget createProfileDemo() {
    return const MainWrapper(initialIndex: 3);
  }
}

/// Usage Examples:
/// 
/// 1. In main app (app.dart):
///    home: const MainWrapper(), // Starts with Home tab
/// 
/// 2. To navigate programmatically:
///    NavigationHelper.navigateToBookings(context);
/// 
/// 3. To start with specific tab:
///    home: const MainWrapper(initialIndex: 1), // Starts with Bookings
/// 
/// Features:
/// - ✅ Global bottom navigation on all main screens
/// - ✅ Smooth fade transitions between pages (300ms)
/// - ✅ Icon scaling animation on selection (1.0 → 1.2)
/// - ✅ Color transitions (grey → white)
/// - ✅ No square backgrounds on selected items
/// - ✅ Proper content padding for floating navbar
/// - ✅ Clean, minimal design
/// - ✅ No page pushing - direct tab switching
