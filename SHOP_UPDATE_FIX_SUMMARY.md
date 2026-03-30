# Shop Profile Update - Bug Fix Summary

## Problem
The shop profile update was failing with a **415 Unsupported Media Type** error. The server was receiving `application/json` content type when it expected `multipart/form-data` for file uploads.

## Root Causes Identified

### 1. Content-Type Header Issue
- **Problem**: The `Accept: application/json` header was set in BaseOptions and applied to ALL requests, including multipart uploads
- **Impact**: Server rejected multipart requests thinking they were JSON

### 2. Dio's Multipart Handling
- **Problem**: Using `Headers.multipartFormDataContentType` constant doesn't include the unique boundary parameter
- **Impact**: Dio couldn't properly encode multipart data

### 3. Sending Existing Image URLs
- **Problem**: The code was sending existing image URLs as form fields
- **Impact**: Server doesn't expect image URLs, only new file uploads

### 4. Redundant Screens
- **Problem**: Two separate edit screens existed (`EditShopProfileScreen` and `EditMyShopScreen`)
- **Impact**: Code duplication and maintenance overhead

## Solutions Applied

### 1. Fixed API Service (`api_service.dart`)

#### Removed Default Headers
```dart
// BEFORE
BaseOptions(
  baseUrl: Environment.baseUrl,
  headers: {
    'Accept': 'application/json',  // ❌ Applied to all requests
  },
)

// AFTER
BaseOptions(
  baseUrl: Environment.baseUrl,
  // No default headers
)
```

#### Added Headers Per Request Type
```dart
// JSON requests explicitly set Accept header
Options(
  contentType: 'application/json',
  headers: {'Accept': 'application/json'},
)

// Multipart requests let Dio handle everything
// No Options needed - Dio auto-generates proper headers with boundary
return await _dio.put(path, data: data, queryParameters: queryParameters);
```

### 2. Fixed Shop Service (`shop_service.dart`)

#### Removed Existing Image URLs from Update
```dart
// BEFORE
for (String imageUrl in existingImageUrls) {
  formData.fields.add(MapEntry('images', imageUrl));  // ❌ Server doesn't expect URLs
}

// AFTER
// Note: Don't send existing image URLs - server doesn't expect them
// Only send new images as files
```

#### Added Empty String Validation
```dart
// BEFORE
if (country != null) formData.fields.add(MapEntry('country', country));

// AFTER
if (country != null && country.isNotEmpty) {
  formData.fields.add(MapEntry('country', country));
}
```

### 3. Consolidated Edit Screens

#### Updated Navigation (`shop_profile_navigation.dart`)
- Removed dependency on `EditShopProfileScreen`
- Now uses `EditMyShopScreen` which wraps the reusable `ShopProfileForm` widget
- Changed from passing `Shop` model to passing `Map<String, dynamic>` shop details

```dart
// BEFORE
static Future<bool?> navigateToEditShop({
  required Shop shop,  // ❌ Tightly coupled to Shop model
  required String userId,
})

// AFTER
static Future<bool?> navigateToEditShop({
  required String userId,
  Map<String, dynamic>? shopDetails,  // ✅ Flexible data structure
})
```

## Files Changed

### Modified Files
1. `lib/shared/services/api_service.dart`
   - Removed default Accept header from BaseOptions
   - Added explicit headers per request type
   - Removed contentType from multipart methods (let Dio handle it)

2. `lib/shared/services/shop_service.dart`
   - Removed sending of existing image URLs
   - Added empty string validation for optional fields

3. `lib/core/navigation/shop_profile_navigation.dart`
   - Changed import from `edit_shop_profile_screen.dart` to `edit_my_shop_screen.dart`
   - Updated `navigateToEditShop` signature
   - Removed `Shop` model dependency

4. `lib/modules/shop/presentation/USAGE_EXAMPLES.dart`
   - Updated example to pass shopDetails map instead of Shop object

### Files to Consider Removing
- `lib/modules/shop/presentation/pages/edit_shop_profile_screen.dart` (728 lines)
  - **Status**: Redundant - replaced by `EditMyShopScreen`
  - **Action**: Can be safely deleted as it's no longer referenced in the codebase

## Testing

### Working curl Command (Reference)
```bash
curl --location --request PUT \
  'http://api.zkutz.com/api/shop/{shopId}/update-profile' \
  --header 'Authorization: Bearer {token}' \
  --form 'shop_name="Shop Name"' \
  --form 'about_us="Description"' \
  --form 'email="email@example.com"' \
  --form 'phone_number="1234567890"' \
  --form 'address="Address"' \
  --form 'latitude="12.9716"' \
  --form 'longitude="77.5946"' \
  --form 'images=@"image.png"' \
  --form 'venue_amenities="amenity1"' \
  --form 'venue_amenities="amenity2"' \
  --form 'user_id="user-id"' \
  --form 'country="country"' \
  --form 'landmark="landmark"' \
  --form 'pincode="123456"' \
  --form 'shopnumber="shop-number"' \
  --form 'state="state"'
```

### Expected Response
```json
{
  "message": "Shop profile updated successfully."
}
```

### What Changed in the Request
The Flutter app now sends:
- ✅ `Content-Type: multipart/form-data; boundary=<generated>`
- ✅ Only new image files (not existing URLs)
- ✅ All required fields matching curl format
- ✅ No conflicting `Accept: application/json` header

## Key Learnings

1. **Multipart Requests Need Clean Headers**: Don't set Accept or Content-Type headers for multipart requests - let Dio handle the complete multipart encoding including boundary generation.

2. **BaseOptions Applies Globally**: Any headers set in BaseOptions will apply to ALL requests unless explicitly overridden.

3. **Server Expectations Matter**: The server expected only file uploads for images, not a mix of files and URLs.

4. **Code Reusability**: Using `ShopProfileForm` widget in `EditMyShopScreen` is better than duplicating form logic in `EditShopProfileScreen`.

## Next Steps

1. ✅ Test shop profile update in the Flutter app
2. ✅ Verify multipart requests work for other endpoints (add service, add shop)
3. ⚠️ Consider deleting `edit_shop_profile_screen.dart` (redundant file)
4. ✅ Monitor logs to ensure proper Content-Type headers are sent

## Impact

- **Bug Fixed**: Shop profile updates now work correctly
- **Code Simplified**: Removed header conflicts
- **Consistency**: Edit flow now uses the same form component as create flow
- **Maintainability**: Single source of truth for shop profile forms
