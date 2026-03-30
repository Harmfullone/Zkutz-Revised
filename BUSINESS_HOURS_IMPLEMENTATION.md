# Business Hours Implementation Summary

## Overview
Added comprehensive business hours functionality to the shop creation flow. When creating a new shop, users can now configure business hours for each day of the week along with booking preferences.

## Changes Made

### 1. Updated `ShopService` (`lib/shared/services/shop_service.dart`)

#### New Method: `createShopPreferences`
- **Purpose**: Create business hours and preferences for a newly created shop
- **Endpoint**: `POST /shop/{shopId}/create-preferences`
- **Parameters**:
  - `shopId`: Shop ID
  - `token`: Auth token
  - `bookingEnable`: Enable/disable online booking
  - `confirmationRequired`: Require manual confirmation
  - `disableWeekend`: Disable weekend bookings
  - `availableBookingMonths`: Months in advance for booking
  - `maxBookingPerDay`: Max bookings per day
  - `periodOfEachBooking`: Duration of each booking slot (in minutes)
  - `maxBookingPerTime`: Max bookings per time slot
  - `businessHours`: Array of business hours with format:
    ```json
    [
      {"day": 1, "start_time": "06:00", "end_time": "22:00"},
      {"day": 2, "start_time": "06:00", "end_time": "22:00"}
    ]
    ```

#### Updated Method: `updateShopPreferences`
- **Purpose**: Update existing shop preferences
- **Endpoint**: `PUT /shop/{shopId}/update-preferences`
- **Changes**: 
  - Now uses `businessHours` array instead of single `startTime`/`endTime`
  - Required parameters: `bookingEnable`, `confirmationRequired`, `maxBookingPerDay`, `periodOfEachBooking`, `businessHours`
  - Optional parameters: `disableWeekend`, `availableBookingMonths`, `startTime`, `endTime`, `maxBookingPerTime`

### 2. New Widget: `BusinessHoursWidget` (`lib/modules/shop/presentation/widgets/business_hours_widget.dart`)

A reusable widget for configuring business hours:

**Features**:
- Toggle individual days on/off (Monday-Sunday)
- Set start and end times for each enabled day
- "Apply to All" feature to copy times to all enabled days
- Visual feedback with color-coded enabled/disabled states
- Time picker integration

**Usage**:
```dart
BusinessHoursWidget(
  onBusinessHoursChanged: (hours) {
    // Handle business hours changes
    // hours format: [{"day": 1, "start_time": "09:00", "end_time": "18:00"}, ...]
  },
  initialBusinessHours: [...], // Optional, for pre-filling
)
```

### 3. Updated `ShopProfileForm` (`lib/modules/shop/presentation/widgets/shop_profile_form.dart`)

#### New State Variables
- `_businessHours`: Array of business hours
- `_bookingEnable`: Online booking toggle
- `_confirmationRequired`: Confirmation required toggle
- `_disableWeekend`: Disable weekend toggle
- `_availableBookingMonths`: Months in advance (1-12)
- `_maxBookingPerDay`: Max bookings per day (1-50)
- `_periodOfEachBooking`: Booking duration in minutes (15, 30, 45, 60, 90, 120)
- `_maxBookingPerTime`: Max bookings per time slot (1-10)

#### UI Changes (Create Mode Only)
Added new sections to the shop creation form:

1. **Booking Preferences Section**:
   - Enable Online Booking toggle
   - Confirmation Required toggle
   - Disable Weekends toggle

2. **Booking Limits Section**:
   - Available Booking Months (number input with +/- buttons)
   - Max Bookings Per Day (number input)
   - Booking Duration (dropdown: 15min, 30min, 45min, 1hr, 1.5hr, 2hr)
   - Max Bookings Per Time Slot (number input)

3. **Business Hours Section**:
   - Integrated `BusinessHoursWidget`
   - Day-by-day configuration
   - Apply to all enabled days feature

#### Validation
- Added validation to ensure business hours are set before shop creation
- Shows error message: "Please set business hours" if business hours are empty

#### Submit Flow
When creating a shop:
1. Create shop profile (existing functionality)
2. **NEW**: Automatically create business preferences with the configured business hours
3. Show success/error messages
4. Fetch and display shop details

### 4. Updated `EditBusinessHoursScreen` (`lib/modules/shop/presentation/pages/edit_business_hours_screen.dart`)

- Updated to use the new API format with `businessHours` array
- Generates business hours for all 7 days with the same start/end times
- Maintains backward compatibility with existing preferences

## API Integration

### Create Preferences (New Shop)
```bash
curl --location 'api.zkutz.com/api/shop/{shopId}/create-preferences' \
--header 'Content-Type: application/json' \
--data '{
    "booking_enable": true,
    "confirmation_required": true,
    "disable_weekend": true,
    "available_booking_months": 1,
    "max_booking_per_day": 5,
    "period_of_each_booking": 30,
    "max_booking_per_time": 3,
    "business_hours": [
        {"day": 1, "start_time": "06:00", "end_time": "22:00"},
        {"day": 2, "start_time": "06:00", "end_time": "22:00"},
        {"day": 3, "start_time": "08:00", "end_time": "22:00"},
        {"day": 5, "start_time": "08:00", "end_time": "22:00"},
        {"day": 6, "start_time": "06:00", "end_time": "22:00"}
    ]
}'
```

### Update Preferences (Existing Shop)
```bash
curl --location --request PUT 'api.zkutz.com/api/shop/{shopId}/update-preferences' \
--header 'Content-Type: application/json' \
--data '{
    "booking_enable": true,
    "confirmation_required": true,
    "max_booking_per_day": 5,
    "period_of_each_booking": "30",
    "business_hours": [
        {"day": 1, "start_time": "06:00", "end_time": "22:00"},
        {"day": 2, "start_time": "06:00", "end_time": "22:00"},
        {"day": 3, "start_time": "08:00", "end_time": "22:00"},
        {"day": 4, "start_time": "06:00", "end_time": "22:00"},
        {"day": 5, "start_time": "08:00", "end_time": "22:00"},
        {"day": 6, "start_time": "10:00", "end_time": "18:00"},
        {"day": 7, "start_time": "10:00", "end_time": "18:00"}
    ]
}'
```

## User Experience

### Shop Creation Flow
1. Fill basic shop details (name, about, contact, etc.)
2. Upload shop images
3. Set location
4. Add venue amenities
5. **NEW**: Configure booking preferences
   - Set booking rules (enable/disable, confirmation, weekends)
   - Configure booking limits
   - Set business hours for each day
6. Submit to create shop with all preferences

### Default Values
- **Booking Enable**: `true`
- **Confirmation Required**: `true`
- **Disable Weekend**: `false`
- **Available Booking Months**: `1`
- **Max Booking Per Day**: `5`
- **Period of Each Booking**: `30` minutes
- **Max Booking Per Time**: `3`
- **Business Hours**: Monday-Saturday 9 AM - 6 PM (enabled), Sunday (disabled)

## Benefits
1. **Streamlined Onboarding**: Shop owners can set up everything in one go
2. **Flexible Scheduling**: Day-by-day business hours configuration
3. **Better Control**: Comprehensive booking preferences
4. **Visual Feedback**: Clear UI with toggles, number inputs, and time pickers
5. **Error Prevention**: Validation ensures business hours are set before creation

## Notes
- Business hours are only configurable during shop creation (create mode)
- Edit mode can modify business hours separately via "Edit Business Hours" screen
- Day numbering: 1 = Monday, 2 = Tuesday, ..., 7 = Sunday
- Time format: 24-hour format (HH:MM) e.g., "06:00", "22:00"
