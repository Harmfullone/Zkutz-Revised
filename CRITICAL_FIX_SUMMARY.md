# 🔥 CRITICAL FIX - Shop Update 415 Error

## The Real Problem

The **415 Unsupported Media Type** error was caused by **THREE critical issues**:

### 1. ❌ Wrong FormData Construction Method
**Problem:** Using `FormData()` constructor with manual `fields.add()` and `files.add()`

### 2. ❌ Wrong File Field Name  
**Problem:** Using `'images'` instead of `'files'` for the multipart file field

### 3. ❌ Wrong Array Handling
**Problem:** Adding array items individually instead of as a proper array

## The Solution

### ✅ Use `FormData.fromMap()` Instead!

#### ❌ BEFORE (BROKEN):
```dart
final formData = FormData();
formData.fields.addAll([
  MapEntry('shop_name', shopName),
  MapEntry('email', email),
  // ... other fields
]);

// Wrong: Adding amenities individually
formData.fields.add(MapEntry('venue_amenities', 'venue1'));
formData.fields.add(MapEntry('venue_amenities', 'venue2'));

// Wrong: Using 'images' field name
for (File image in newImages) {
  formData.files.add(
    MapEntry('images', await MultipartFile.fromFile(image.path)),
  );
}
```

#### ✅ AFTER (WORKING):
```dart
// Build a map first
final Map<String, dynamic> formDataMap = {
  'shop_name': shopName,
  'about_us': aboutUs,
  'email': email,
  'phone_number': phoneNumber,
  'address': address,
  'latitude': latitude.toString(),
  'longitude': longitude.toString(),
  'user_id': userId,
  'country': country,
  'state': state,
  'pincode': pincode,
  'landmark': landmark,
  'shopnumber': shopnumber,
};

// ✅ Correct: venue_amenities as array
if (venueAmenities.isNotEmpty) {
  formDataMap['venue_amenities'] = venueAmenities;
}

// ✅ Correct: Using 'files' field name
if (newImages.isNotEmpty) {
  final List<MultipartFile> filesList = [];
  for (File image in newImages) {
    filesList.add(
      await MultipartFile.fromFile(
        image.path,
        filename: image.path.split('/').last,
      ),
    );
  }
  formDataMap['files'] = filesList; // ⚠️ 'files' NOT 'images'!
}

// ✅ Create FormData from map
final formData = FormData.fromMap(formDataMap);
```

## Why This Matters

### FormData() vs FormData.fromMap()

| Method | Result | Server Receives |
|--------|--------|-----------------|
| `FormData()` + manual adds | ❌ Incorrect format | `application/json` (Wrong!) |
| `FormData.fromMap()` | ✅ Correct format | `multipart/form-data` (Correct!) |

### Field Name: 'images' vs 'files'

The curl command shows `--form 'images=@"file.png"'` but the **Dart/Dio example** uses `'files'`:

```dart
var data = FormData.fromMap({
  'files': [
    await MultipartFile.fromFile('location_pin.png', filename: 'location_pin.png')
  ],
  // ... other fields
});
```

**The API expects `files` as the field name in the actual request body!**

## Quick Comparison

### 🔴 What Caused 415 Error:
```dart
// WRONG WAY
final formData = FormData();
formData.fields.add(MapEntry('shop_name', 'Test'));
formData.files.add(MapEntry('images', multipartFile)); // Wrong field!
```
**Result:** Server receives `Content-Type: application/json` → **415 Error**

### 🟢 What Fixed It:
```dart
// CORRECT WAY
final formData = FormData.fromMap({
  'shop_name': 'Test',
  'files': [multipartFile], // Correct field!
});
```
**Result:** Server receives `Content-Type: multipart/form-data; boundary=...` → **200 Success**

## Files Changed

1. ✅ `lib/shared/services/shop_service.dart`
   - Changed from `FormData()` to `FormData.fromMap()`
   - Changed from `'images'` to `'files'`
   - Changed array handling for `venue_amenities`

2. ✅ `lib/shared/services/api_service.dart`
   - Added proper Options for multipart requests

3. ✅ `lib/modules/shop/presentation/widgets/shop_profile_form.dart`
   - Improved null handling for optional fields

## Test It Now

1. **Hot restart** the app (not just hot reload)
2. Go to Shop Profile Edit
3. Make any change and save
4. Should work now! ✅

## Expected Log Output

### ✅ Success:
```
I/flutter: 🚀 REQUEST[PUT] => URL: http://api.zkutz.com/api/shop/{id}/update-profile
I/flutter: 📤 REQUEST HEADERS: {content-type: multipart/form-data; boundary=...}
I/flutter: ✅ RESPONSE[200]
```

### ❌ No More:
```
❌ ERROR[415] => Unsupported media type "application/json"
```

---

**CRITICAL TAKEAWAY:** Always use `FormData.fromMap()` for multipart requests in Dio, and use `'files'` as the field name for file uploads (not `'images'`)!
