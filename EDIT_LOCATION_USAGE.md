# Edit Location Feature - Quick Usage Guide

## How to Use

### From Home Screen
1. Open the app and navigate to the Home screen
2. Look at the app bar - you'll see your current location displayed with a pin icon
3. **Tap on the location text or the edit icon** - This opens the Edit Location screen

### On Edit Location Screen

#### Option 1: Manual Edit
1. Modify the **Location Name** field (e.g., change from "Bangalore, IN" to "Work Office")
2. Edit **Latitude** field - enter a valid decimal number
3. Edit **Longitude** field - enter a valid decimal number
4. Tap **Save** to persist the changes

#### Option 2: Use Device Location
1. Tap the **"Use Current Location"** button
2. The app will:
   - Request GPS access (if not already granted)
   - Fetch your device's current coordinates
   - Automatically resolve the address using reverse geocoding
   - Populate all three fields automatically
3. Review the populated data
4. Tap **Save** to keep the new location

#### Option 3: Use Saved Location
1. If you've previously saved a location, you can:
   - Clear the current fields
   - Manually enter coordinates from a saved location
   - Update the location name
   - Tap **Save**

## What Happens When You Save

After tapping **Save**, the app will:

✅ **Validate** your inputs (ensure coordinates are valid numbers)
✅ **Save** location to device storage (SharedPreferences)
✅ **Update** the home screen with new location
✅ **Reload** nearby shops based on new location
✅ **Show** a success message
✅ **Return** to home screen automatically

## Error Messages

| Error | Cause | Solution |
|-------|-------|----------|
| "Please enter a location name" | Location name is empty | Type a name in the Location Name field |
| "Please enter valid latitude and longitude" | Coordinates aren't valid numbers | Enter decimal numbers (e.g., 12.9740) |
| "Failed to get current location" | GPS service disabled or permission denied | Enable GPS or grant location permission |
| "Error getting location: ..." | Network timeout during geocoding | Try again with better internet connection |
| "Failed to save location" | App error | Restart the app and try again |

## Tips

💡 **Coordinate Format**: Use 4 decimal places for ~11 meter accuracy
   - Example: 12.9740, 77.5970

💡 **Location Names**: Use descriptive names
   - ✅ "Home", "Work", "Gym", "Shopping Mall"
   - ✅ "Friend's House", "Meeting Point"

💡 **GPS Accuracy**: "Use Current Location" works best when:
   - Outdoors with clear sky view
   - Location services enabled
   - Location permission granted to app

💡 **Persistence**: Your location is saved even if you:
   - Close and reopen the app
   - Restart your phone
   - Go offline

## Keyboard Shortcuts

| Field | Input Type |
|-------|-----------|
| Location Name | Text keyboard |
| Latitude | Number keyboard (with decimal) |
| Longitude | Number keyboard (with decimal) |

## Frequently Asked Questions

**Q: Can I save multiple locations?**
A: Currently, only one location is stored. Future versions may support saving multiple locations.

**Q: What if GPS is not available?**
A: You can still manually enter coordinates. The app will use your last saved location or default to Bangalore.

**Q: Are my coordinates public?**
A: No. Location data is stored locally on your device only. It's used to find nearby services.

**Q: Can I edit location while offline?**
A: Yes! You can edit and save coordinates offline. Nearby shops will load once you're online.

**Q: What's the accuracy of reverse geocoding?**
A: Typically accurate to the city/locality level. Exact address depends on map data availability in your region.

## Next Steps

After setting your location:
1. Nearby barber shops will reload automatically
2. Browse available services
3. Check shop details and reviews
4. Make a booking!

---

**Need help?** The app provides detailed error messages and feedback for every action.
