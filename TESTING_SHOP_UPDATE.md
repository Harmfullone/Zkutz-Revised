# Testing Guide - Shop Update Profile Fix

## What Was Fixed
Fixed the **415 Unsupported Media Type** error when updating shop profiles by ensuring proper multipart/form-data format.

## Quick Test Steps

### 1. Start the App
```bash
flutter run
```

### 2. Navigate to Shop Profile Edit
- Home Screen → Profile/Settings
- Find "Edit Shop Profile" or similar option
- Or navigate directly to the shop edit screen

### 3. Test Scenarios

#### Scenario A: Update with New Images
1. Click on "Upload Images"
2. Select 1-3 new images from gallery
3. Update shop name: "Test Shop Updated"
4. Update about us: "This is a test update"
5. Click "Save Changes"
6. **Expected Result:** ✅ Success message, no errors

#### Scenario B: Update without Images
1. Don't add any new images (use existing ones)
2. Update phone number
3. Update address
4. Add a new venue amenity
5. Click "Save Changes"
6. **Expected Result:** ✅ Success message, no errors

#### Scenario C: Update Location
1. Click on the map to change location
2. Select a new location
3. Update landmark field
4. Update shop number
5. Click "Save Changes"
6. **Expected Result:** ✅ Success message, location updated

#### Scenario D: Comprehensive Update
1. Change shop name
2. Update about us
3. Add 2 new images
4. Remove 1 existing image
5. Add 3 venue amenities
6. Update all optional fields (country, state, pincode, landmark, shopnumber)
7. Change location on map
8. Click "Save Changes"
9. **Expected Result:** ✅ All changes saved successfully

## What to Look For in Logs

### ✅ Success Indicators
Look for these in the console output:

```
I/flutter: 🚀 REQUEST[PUT] => URL: http://api.zkutz.com/api/shop/{shopId}/update-profile
I/flutter: 📤 REQUEST HEADERS: {Authorization: Bearer ..., Accept: application/json, content-type: multipart/form-data; boundary=...}
I/flutter: 📤 REQUEST DATA: Instance of 'FormData'
I/flutter: ✅ RESPONSE[200] => URL: http://api.zkutz.com/api/shop/{shopId}/update-profile
I/flutter: 📥 RESPONSE DATA: {shop_id: ..., shop_name: ..., email: ..., ...}
```

### ❌ Error Indicators (Should NOT appear)
These should NO LONGER appear:

```
❌ ERROR[415] => URL: ...
❌ ERROR RESPONSE: {detail: Unsupported media type "application/json" in request.}
```

## Verify the Update

After successful update:

1. **Check UI Updates:**
   - Shop name should reflect new value
   - Images should show updated gallery
   - All fields should display new values

2. **Verify in Backend:**
   - Navigate away and come back to edit screen
   - All changes should persist
   - New images should be loaded from server

3. **Check Network Tab (Optional):**
   - Use Flutter DevTools Network tab
   - Find the PUT request to `/update-profile`
   - Verify `Content-Type: multipart/form-data; boundary=...`
   - Check all form fields are present

## Common Issues & Solutions

### Issue: Still getting 415 error
**Solution:** 
- Restart the app completely
- Clear app cache: `flutter clean && flutter pub get`
- Rebuild: `flutter run`

### Issue: Images not uploading
**Solution:**
- Check file permissions
- Verify images are selected correctly
- Check console for image processing errors

### Issue: Optional fields not updating
**Solution:**
- Ensure fields have values (not just empty strings)
- Check if fields are properly trimmed
- Verify the form validation passes

## API Request Format Verification

The app should send a request matching this format:

```bash
PUT /api/shop/{shopId}/update-profile
Content-Type: multipart/form-data; boundary=----WebKitFormBoundary...
Authorization: Bearer {token}

Fields:
- shop_name: "Shop Name"
- about_us: "Description"
- email: "email@example.com"
- phone_number: "1234567890"
- address: "Full address"
- latitude: "25.9716"
- longitude: "77.5946"
- venue_amenities: "amenity1" (can be multiple)
- venue_amenities: "amenity2"
- user_id: "user-uuid"
- country: "India" (optional)
- landmark: "Near XYZ" (optional)
- pincode: "560001" (optional)
- shopnumber: "123" (optional)
- state: "Karnataka" (optional)
- images: [binary file data] (optional, can be multiple)
```

## Success Criteria

✅ All test scenarios pass without 415 errors
✅ Shop profile updates successfully
✅ Images upload correctly
✅ Optional fields save properly
✅ Location updates work
✅ Venue amenities are saved
✅ Success message appears
✅ Changes persist after navigation

## Report Issues

If you still encounter problems:

1. **Check Logs:** Copy the full error message from console
2. **Network Details:** Note the request headers and body
3. **Test Case:** Which scenario failed?
4. **Environment:** Device type, Flutter version
5. **Server Response:** What did the server return?

---

**Last Updated:** October 14, 2025
**Status:** ✅ Fixed and Ready for Testing
