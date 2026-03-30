// Example usage of the Shop Profile screens

/*
=== CREATE SHOP PROFILE ===

// Navigate to create shop profile
final result = await ShopProfileNavigation.navigateToCreateShop(
  context: context,
  token: userToken,
  userId: currentUserId,
);

if (result == true) {
  // Shop profile created successfully
  // You might want to refresh the shop data or navigate somewhere
}

=== EDIT SHOP PROFILE ===

// First, fetch the shop data
final shopData = await ShopService.getShopDetails(
  shopId: shopId,
  token: userToken,
);

if (shopData != null) {
  final shop = Shop.fromJson(shopData['data']);
  
  // Navigate to edit shop profile
  final result = await ShopProfileNavigation.navigateToEditShop(
    context: context,
    token: userToken,
    userId: userId,
    shopDetails: shopData['data'], // Pass the shop details map
  );
  
  if (result == true) {
    // Shop profile updated successfully
    // Refresh the shop data
  }
}

=== FEATURES IMPLEMENTED ===

1. Photo Upload at Top:
   - Both create and edit screens now have image selection at the top
   - Edit screen shows existing images with ability to remove them
   - New images can be added alongside existing ones

2. Map Preview with Barber Shops:
   - MapPreviewWidget shows a preview of the location
   - Nearby barber shops are highlighted with scissor icons
   - User's selected location is shown with a red pin
   - Tapping opens the full map location picker

3. Map Location Picker:
   - Full-screen map for precise location selection
   - Shows nearby barber shops for context
   - Current location button to get user's location
   - Interactive map with tap-to-select functionality

4. Create vs Edit Functionality:
   - CreateShopProfileScreen: For new shop creation
   - EditShopProfileScreen: For updating existing shop
   - Both share similar UI but different service calls
   - Edit screen pre-fills data from existing shop
   - Edit screen handles both existing and new images

=== DEPENDENCIES ADDED ===

- flutter_map: ^7.0.2 (OpenStreetMap integration)
- latlong2: ^0.9.1 (Latitude/longitude handling)
- geolocator: ^13.0.1 (Current location access)

=== PERMISSIONS ADDED ===

Android (android/app/src/main/AndroidManifest.xml):
- ACCESS_FINE_LOCATION
- ACCESS_COARSE_LOCATION

=== API STRUCTURE ===

The ShopService now includes:
- createShopProfile(): For creating new shops
- updateShopProfile(): For updating existing shops
- getShopDetails(): For fetching shop data

Both methods handle multipart form data for images and support:
- Multiple image uploads
- Venue amenities as array
- Location coordinates
- All shop profile fields

=== USAGE TIPS ===

1. Always check location permissions before opening map
2. Handle image loading errors gracefully in edit mode
3. Validate required fields before submission
4. Show loading states during API calls
5. Handle network errors appropriately

=== NEXT STEPS ===

1. Implement venue amenities API integration
2. Add real barber shop data fetching
3. Implement image caching for better performance
4. Add offline mode support
5. Implement image compression before upload

*/
