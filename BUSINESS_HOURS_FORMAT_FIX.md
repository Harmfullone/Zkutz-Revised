# Business Hours Format Conversion Fix

## Problem
The API returns business hours in a different format than what the `BusinessHoursWidget` expects:

### API Format (from response)
```json
"business_hours": [
    {"Monday": "06:00am - 10:00pm"},
    {"Tuesday": "06:00am - 10:00pm"},
    {"Wednesday": "08:00am - 10:00pm"},
    {"Thursday": "06:00am - 10:00pm"},
    {"Friday": "08:00am - 10:00pm"},
    {"Saturday": "10:00am - 06:00pm"},
    {"Sunday": "10:00am - 06:00pm"}
]
```

### Widget Format (expected by BusinessHoursWidget)
```json
"business_hours": [
    {"day": 1, "start_time": "06:00", "end_time": "22:00"},
    {"day": 2, "start_time": "06:00", "end_time": "22:00"},
    {"day": 3, "start_time": "08:00", "end_time": "22:00"},
    {"day": 4, "start_time": "06:00", "end_time": "22:00"},
    {"day": 5, "start_time": "08:00", "end_time": "22:00"},
    {"day": 6, "start_time": "10:00", "end_time": "18:00"},
    {"day": 7, "start_time": "10:00", "end_time": "18:00"}
]
```

## Solution
Added conversion functions to both `ShopProfileForm` and `EditBusinessHoursScreen` to convert the API format to the widget format:

### 1. ShopProfileForm (`shop_profile_form.dart`)

#### New Functions Added:
```dart
/// Convert API business hours format to widget format
List<Map<String, dynamic>> _convertApiBusinessHoursToWidgetFormat(
  List<dynamic> apiBusinessHours,
)

/// Convert 12-hour format to 24-hour format
String? _convertTo24HourFormat(String time12)
```

#### Updated Logic:
- When loading shop details in edit mode, business hours are now converted from API format to widget format
- Added logging to track the conversion process
- Handles both day name mapping (Monday→1, Tuesday→2, etc.) and time format conversion (12-hour→24-hour)

### 2. EditBusinessHoursScreen (`edit_business_hours_screen.dart`)

#### New Functions Added:
Same conversion functions as ShopProfileForm

#### Updated Logic:
- In `_loadCurrentPreferences()`, added detection to check if business hours are already in widget format or need conversion
- If business hours contain `"day"` key, they're already in widget format
- Otherwise, they're converted from API format

## Conversion Details

### Day Name to Number Mapping:
```dart
'Monday': 1,
'Tuesday': 2,
'Wednesday': 3,
'Thursday': 4,
'Friday': 5,
'Saturday': 6,
'Sunday': 7,
```

### Time Format Conversion:
- **Input**: `"06:00am"` or `"10:00pm"`
- **Output**: `"06:00"` or `"22:00"`
- Handles:
  - 12-hour to 24-hour conversion
  - PM times (adds 12 to hour, except for 12pm)
  - AM times (keeps as is, except for 12am which becomes 00)

## Testing

### Test Scenario 1: Edit Existing Shop
1. Open shop with existing business hours
2. Business hours should display correctly in the widget
3. Days with hours should be enabled with correct times
4. Days without hours should be disabled

### Test Scenario 2: Create New Shop
1. Create a new shop
2. Set business hours using the widget
3. Save and verify the hours are sent in the correct format to API

### Test Scenario 3: Edit Business Hours Screen
1. Navigate to Edit Business Hours screen
2. Existing hours should load correctly
3. Modify hours and save
4. Verify changes are persisted

## Files Modified
1. `lib/modules/shop/presentation/widgets/shop_profile_form.dart`
   - Added `_convertApiBusinessHoursToWidgetFormat()` method
   - Added `_convertTo24HourFormat()` method
   - Updated `_prefillFromInitial()` to use conversion

2. `lib/modules/shop/presentation/pages/edit_business_hours_screen.dart`
   - Added `_convertApiBusinessHoursToWidgetFormat()` method
   - Added `_convertTo24HourFormat()` method
   - Updated `_loadCurrentPreferences()` to use conversion

## Benefits
✅ Business hours now display accurately when editing shops
✅ Consistent data format across the app
✅ Handles both API format (from server) and widget format (internal)
✅ Robust error handling for time parsing
✅ Clear logging for debugging

## Notes
- The conversion is one-way: API format → Widget format
- Widget always sends data to API in the correct format (day, start_time, end_time)
- The conversion happens only when loading data from the API
- No changes needed to the API endpoints
