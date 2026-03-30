# Testing Guide: Business Hours Feature

## Test Scenarios

### 1. Shop Creation with Business Hours

#### Test Case 1.1: Complete Shop Creation Flow
**Steps**:
1. Navigate to Create Shop screen
2. Fill in all required fields (name, about, email, phone, address)
3. Upload at least one image
4. Set shop location on map
5. Add venue amenities
6. Scroll down to "Booking Preferences" section
7. Toggle booking preferences as desired
8. Adjust booking limits
9. Configure business hours for each day:
   - Enable/disable specific days
   - Set start and end times
   - Use "Apply to All" button to copy times
10. Click "Create Shop Profile"

**Expected Result**:
- Shop profile created successfully
- Business preferences created with the configured hours
- Success message displayed
- Shop details shown in result dialog

#### Test Case 1.2: Validation - Missing Business Hours
**Steps**:
1. Fill all shop details
2. Leave business hours empty (disable all days)
3. Click "Create Shop Profile"

**Expected Result**:
- Error message: "Please set business hours"
- Form submission blocked
- User remains on the form

#### Test Case 1.3: Default Values
**Steps**:
1. Open Create Shop screen
2. Scroll to business hours section

**Expected Result**:
- Booking Enable: ON
- Confirmation Required: ON
- Disable Weekend: OFF
- Available Booking Months: 1
- Max Booking Per Day: 5
- Booking Duration: 30 minutes
- Max Booking Per Time: 3
- Monday-Saturday: Enabled (9 AM - 6 PM)
- Sunday: Disabled

### 2. Business Hours Widget Testing

#### Test Case 2.1: Toggle Day On/Off
**Steps**:
1. Click toggle switch for any day
2. Verify day becomes enabled/disabled
3. When enabled, time selectors appear

**Expected Result**:
- Toggle switches work smoothly
- Time pickers show/hide based on toggle state
- Visual feedback (color changes) when enabled

#### Test Case 2.2: Set Time for Individual Day
**Steps**:
1. Enable a day
2. Click start time picker
3. Select a time (e.g., 8:00 AM)
4. Click end time picker
5. Select a time (e.g., 9:00 PM)

**Expected Result**:
- Time picker opens with proper theme
- Selected time displayed in 12-hour format with AM/PM
- Time saved when picker closes

#### Test Case 2.3: Apply to All Feature
**Steps**:
1. Enable multiple days (e.g., Mon, Tue, Wed)
2. Set times for Monday (e.g., 6:00 AM - 10:00 PM)
3. Click "Apply to All" button

**Expected Result**:
- All enabled days get the same times as Monday
- Success snackbar: "Times applied to all enabled days"
- Disabled days remain unaffected

#### Test Case 2.4: Mixed Schedule
**Steps**:
1. Enable Mon-Fri: 9 AM - 6 PM
2. Enable Saturday: 10 AM - 4 PM
3. Leave Sunday disabled
4. Create shop

**Expected Result**:
- Business hours array contains 6 entries (Mon-Sat)
- Sunday not included in array
- Different times preserved for Saturday

### 3. Edit Business Hours (Existing Functionality)

#### Test Case 3.1: Edit Existing Business Hours
**Steps**:
1. Navigate to "Edit Business Hours" screen (from shop details)
2. Modify any preferences
3. Change start/end times
4. Click "Save Business Hours"

**Expected Result**:
- API called with business_hours array (all 7 days)
- Success message displayed
- Returns to previous screen

### 4. API Integration Testing

#### Test Case 4.1: Create Preferences API Call
**Steps**:
1. Create a shop with business hours
2. Monitor network calls
3. Check API request payload

**Expected Payload**:
```json
{
  "booking_enable": true,
  "confirmation_required": true,
  "disable_weekend": false,
  "available_booking_months": 1,
  "max_booking_per_day": 5,
  "period_of_each_booking": 30,
  "max_booking_per_time": 3,
  "business_hours": [
    {"day": 1, "start_time": "09:00", "end_time": "18:00"},
    // ... more days
  ]
}
```

**Expected Response**:
- Status: 200 or 201
- Success message from API

#### Test Case 4.2: Update Preferences API Call
**Steps**:
1. Edit business hours from shop details
2. Save changes
3. Monitor network calls

**Expected Payload**:
```json
{
  "booking_enable": true,
  "confirmation_required": true,
  "max_booking_per_day": 5,
  "period_of_each_booking": "30",
  "business_hours": [
    {"day": 1, "start_time": "09:00", "end_time": "18:00"},
    // ... all 7 days
  ]
}
```

### 5. Edge Cases

#### Test Case 5.1: All Days Disabled
**Steps**:
1. Disable all days in business hours
2. Try to create shop

**Expected Result**:
- Validation error shown
- Shop creation blocked

#### Test Case 5.2: Single Day Enabled
**Steps**:
1. Enable only one day (e.g., Wednesday)
2. Set times
3. Create shop

**Expected Result**:
- Shop created successfully
- business_hours array has only 1 entry

#### Test Case 5.3: Extreme Time Ranges
**Steps**:
1. Set start time: 12:00 AM (00:00)
2. Set end time: 11:59 PM (23:59)
3. Create shop

**Expected Result**:
- Times accepted and saved correctly
- 24-hour format used in API call

#### Test Case 5.4: Max Booking Limits
**Steps**:
1. Set max booking per day to 50 (maximum)
2. Set available booking months to 12 (maximum)
3. Create shop

**Expected Result**:
- Values accepted
- + button disabled at max values
- - button disabled at min values

### 6. UI/UX Testing

#### Test Case 6.1: Responsive Layout
**Steps**:
1. Test on different screen sizes
2. Scroll through entire form
3. Check all sections visible

**Expected Result**:
- All UI elements properly sized
- No overlapping
- Scrollable content
- Buttons accessible

#### Test Case 6.2: Visual Feedback
**Steps**:
1. Toggle switches
2. Adjust number inputs
3. Select times

**Expected Result**:
- Color changes on interactions
- Loading states shown
- Disabled states visually clear

## Debug Checklist

If issues occur, check:

1. **Network Logs**: 
   - Check API endpoint URLs
   - Verify request payloads
   - Check response status codes

2. **Console Logs**:
   - Look for Logger messages (✅ success, ❌ errors)
   - Check for validation errors

3. **State Management**:
   - Verify _businessHours array populated
   - Check booking preference values
   - Ensure setState called after changes

4. **API Format**:
   - Verify day numbers (1-7)
   - Check time format (HH:MM)
   - Ensure business_hours is array

## Success Criteria

✅ Shop can be created with business hours
✅ Validation prevents empty business hours
✅ Business hours widget is user-friendly
✅ "Apply to All" feature works
✅ API calls succeed with correct format
✅ Edit business hours screen updated
✅ No compilation errors
✅ UI is responsive and intuitive
