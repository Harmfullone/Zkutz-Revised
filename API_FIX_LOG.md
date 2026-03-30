# API Error Fix - GET Request Issue

## Problem
The app was throwing an error when fetching nearby shops because the API request was incorrectly configured.

**Error Stack Trace:**
```
AppLogger.error() at logger.dart:30
  <- ShopsService.getNearbyShops() at shops_service.dart:47
    <- HomeBloc._onLoadNearbyShops() at home_bloc.dart:164
```

## Root Cause
In `ShopsService.getNearbyShops()`, the request body was being passed as a `data` parameter in a `GET` request:

```dart
// WRONG - GET requests should not use 'data' parameter
final response = await _apiService.get(
  '/api/app/user/$userId/get_shops_nearby',
  data: request.toJson(),  // ❌ This is incorrect for GET requests
);
```

**Why this is wrong:**
- GET requests should send parameters via `queryParameters`, not `data` body
- The API server expects query parameters in the URL, not a request body
- This causes the API to reject the request, resulting in an error

## Solution

### Fix 1: Convert GET request to use queryParameters
**File:** `/lib/shared/services/shops_service.dart` (Line 31-33)

Changed from:
```dart
final response = await _apiService.get(
  '/api/app/user/$userId/get_shops_nearby',
  data: request.toJson(),
);
```

To:
```dart
final response = await _apiService.get(
  '/api/app/user/$userId/get_shops_nearby',
  queryParameters: {
    'latitude': request.latitude,
    'longitude': request.longitude,
    'page': request.page,
    'per_page': request.perPage,
  },
);
```

### Fix 2: Correct API endpoint path
**File:** `/lib/shared/services/shops_service.dart` (Line 113)

Changed from:
```dart
'/app/user/$userId/search_shops',  // Missing '/api' prefix
```

To:
```dart
'/api/app/user/$userId/search_shops',  // Correct full path
```

## Why This Fixes the Issue

1. **Proper GET Request Format**: GET requests now correctly send location and pagination data as query parameters
2. **API Compatibility**: The server receives parameters in the expected format (query string, not body)
3. **Correct Endpoint Path**: Full endpoint path matches the API documentation

## Verification

✅ No compilation errors
✅ Proper GET request format with queryParameters
✅ Correct API endpoint paths
✅ Request structure matches API documentation

## Testing

The nearby shops feature should now:
1. Successfully fetch shops from the API
2. Handle location coordinates correctly
3. Support pagination
4. Return shop data without errors

Try these scenarios:
- [ ] Open home screen - nearby shops should load
- [ ] Edit location and save - shops should reload for new location
- [ ] Scroll to load more shops - pagination should work
- [ ] Search for shops - search should work with new path
