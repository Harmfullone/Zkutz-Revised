# Page Persistence Fix Summary

## Problem
When the app was reloaded or refreshed (hot reload), users were always redirected to the home page (index 0), regardless of which page they were currently viewing (Shop, Bookings, or Profile). This created a poor user experience as users lost their navigation context.

## Root Cause
The real issue was in the **navigation architecture**, not just data persistence:

1. **Widget Recreation on Rebuild**: The `AuthWrapper` was recreating `MainWrapper` as a **const** widget on every rebuild (including hot reloads)
2. **No State Preservation**: Without a key, Flutter treated each rebuild as a new widget instance, losing the page state
3. **Missing PageView Callback**: The `PageView` widget didn't have an `onPageChanged` callback to sync state when pages changed programmatically

## Solution
Combined approach using **GlobalKey for state preservation** + **SharedPreferences for persistence**:

1. Added `GlobalKey` to MainWrapper to preserve state across rebuilds
2. Added `onPageChanged` callback to PageView for state synchronization
3. Enhanced SharedPreferences to save/restore page index across app restarts

## Changes Made

### 1. SharedPrefsService Updates (`lib/shared/services/shared_prefs_service.dart`)

#### Added New Constant
```dart
static const String _currentPageIndexKey = 'current_page_index';
```

#### Added Three New Methods

**saveCurrentPageIndex(int index)**
- Saves the current page index to SharedPreferences
- Called whenever the user navigates to a different page
- Returns a boolean indicating success/failure

**getCurrentPageIndex()**
- Retrieves the saved page index from SharedPreferences
- Returns 0 (home page) as default if no saved index exists
- Called during app initialization to restore the last viewed page

**removeCurrentPageIndex()**
- Removes the saved page index from SharedPreferences
- Called during logout to reset navigation state

#### Updated Logout Method
- Added `removeCurrentPageIndex()` call to clear the saved page on logout
- Ensures fresh navigation state when a new user logs in

### 2. AuthWrapper Updates (`lib/core/navigation/auth_wrapper.dart`)

#### Added GlobalKey for State Preservation
```dart
// Static key to preserve MainWrapper state across rebuilds
static final GlobalKey _mainWrapperKey = GlobalKey();
```

**Why this is critical:**
- Without a key, Flutter treats each rebuild as a new widget
- The `const MainWrapper()` was being recreated on every hot reload
- The GlobalKey tells Flutter to preserve the existing state instead of creating new state
- This is the **primary fix** for the hot reload issue

#### Updated MainWrapper Instantiation
```dart
// Before (const widget recreated on every rebuild)
return const MainWrapper();

// After (keyed widget preserves state)
return MainWrapper(key: _mainWrapperKey);
```

### 3. MainWrapper Updates (`lib/core/navigation/main_wrapper.dart`)

#### Added Imports
```dart
import 'package:zkutz_barber/shared/services/shared_prefs_service.dart';
import 'package:zkutz_barber/config/logger.dart';
```

#### Added onPageChanged Callback to PageView
```dart
PageView(
  controller: _pageController,
  physics: const NeverScrollableScrollPhysics(),
  onPageChanged: (index) {
    // Update state when page changes programmatically
    if (_currentIndex != index) {
      setState(() {
        _currentIndex = index;
      });
      SharedPrefsService.saveCurrentPageIndex(index);
      AppLogger.info('PageView changed to index: $index');
    }
  },
  children: _pages,
),
```

**Why this matters:**
- Ensures state synchronization when PageController changes pages programmatically
- Saves the index immediately when page changes
- Provides debugging feedback via logging

#### Updated initState Method
```dart
@override
void initState() {
  super.initState();
  // Load the saved page index from SharedPreferences
  _currentIndex = widget.initialIndex != 0 
      ? widget.initialIndex 
      : SharedPrefsService.getCurrentPageIndex();
  _pageController = PageController(initialPage: _currentIndex);
  AppLogger.info('MainWrapper initialized with page index: $_currentIndex');
}
```

**Logic:**
- First checks if an explicit `initialIndex` was provided (not default 0)
- If no explicit index, loads the saved index from SharedPreferences
- Initializes the PageController with the retrieved index
- Logs the initialization for debugging purposes

#### Updated _onPageChanged Method
```dart
void _onPageChanged(int index) {
  if (_currentIndex != index) {
    setState(() {
      _currentIndex = index;
    });
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
    );
    // Save the current page index to SharedPreferences
    SharedPrefsService.saveCurrentPageIndex(index);
    AppLogger.info('Page changed to index: $index');
  }
}
```

**Added:**
- Call to `saveCurrentPageIndex()` after page navigation
- Logging for debugging purposes

## How It Works

### Navigation Flow

#### During Hot Reload (Primary Fix)
1. **AuthWrapper Rebuilds**: BlocBuilder triggers rebuild
2. **GlobalKey Preserves State**: Flutter recognizes the MainWrapper by its key
3. **State Maintained**: The existing `_MainWrapperState` is preserved with current page
4. **No Navigation Reset**: User stays on the same page (Shop/Bookings/Profile)

#### During User Navigation
1. **User Navigates**: User taps on bottom navigation (Home, Bookings, Shop, or Profile)
2. **Save State**: `_onPageChanged()` is called, which saves the new index to SharedPreferences
3. **Update UI**: PageController animates to the new page

#### During App Restart (Full Restart)
1. **App Starts**: AuthWrapper initializes
2. **MainWrapper Created**: New instance created with GlobalKey
3. **Restore State**: `initState()` loads the saved index from SharedPreferences
4. **Resume Position**: App opens at the last viewed page instead of always going to home

### Page Index Mapping
- 0 = Home
- 1 = Bookings
- 2 = Shop
- 3 = Profile

### Edge Cases Handled
- **First Time Launch**: Returns default index 0 (home page)
- **Logout**: Clears saved index to prevent confusion when new user logs in
- **Explicit Navigation**: Respects `initialIndex` parameter if provided programmatically

## Benefits
✅ Better user experience - users stay on the page they were viewing
✅ Persistent navigation state across app reloads
✅ Clean architecture - separation of concerns
✅ Logging for debugging and monitoring
✅ Graceful fallback to home page if no saved state exists

## Visual Summary

### Before Fix
```
User on Shop page (index 2)
         ↓
    Hot Reload
         ↓
AuthWrapper rebuilds
         ↓
const MainWrapper() created (new instance)
         ↓
initialIndex = 0 (default)
         ↓
❌ User back on Home page
```

### After Fix
```
User on Shop page (index 2)
         ↓
    Hot Reload
         ↓
AuthWrapper rebuilds
         ↓
MainWrapper(key: _mainWrapperKey) ← Flutter recognizes this key
         ↓
Existing state preserved (_currentIndex = 2)
         ↓
✅ User stays on Shop page
```

## Testing Recommendations

### Hot Reload Test (Primary Fix)
1. Navigate to Shop page → **Hot Reload** → ✅ Should stay on Shop page
2. Navigate to Bookings page → **Hot Reload** → ✅ Should stay on Bookings page
3. Navigate to Profile page → **Hot Reload** → ✅ Should stay on Profile page

### Full Restart Test (Secondary Fix)
4. Navigate to Shop page → **Full App Restart** → ✅ Should stay on Shop page
5. Navigate to Bookings page → **Full App Restart** → ✅ Should stay on Bookings page
6. Navigate to Profile page → **Full App Restart** → ✅ Should stay on Profile page

### Edge Cases
7. Logout → Login → Should start at Home page (index 0)
8. Fresh install → Should start at Home page (default behavior)

## Technical Notes

### Key Architecture Decisions

**1. GlobalKey vs ValueKey**
- Used `GlobalKey` (not `ValueKey`) because we need to preserve the actual state instance
- GlobalKey tells Flutter: "This is the same widget, keep its state"
- Static key ensures the same key instance across rebuilds

**2. Why Hot Reload Was Failing**
- BlocBuilder rebuilds on every auth state change
- `const MainWrapper()` created a new instance each time
- Without a key, Flutter couldn't identify it as the same widget
- State was lost and defaulted to `initialIndex = 0`

**3. PageView onPageChanged**
- Necessary for programmatic page changes (not just tap navigation)
- Keeps `_currentIndex` in sync with actual page
- Saves state immediately for persistence

**4. SharedPreferences Layer**
- Handles persistence across full app restarts (not hot reloads)
- Lightweight solution with minimal performance impact
- Synchronous read on app initialization (acceptable for single integer)
- Asynchronous write on navigation (non-blocking)
- Proper error handling with try-catch blocks

## Files Modified
1. `lib/core/navigation/auth_wrapper.dart` - **PRIMARY FIX**: Added GlobalKey for state preservation
2. `lib/core/navigation/main_wrapper.dart` - Added PageView.onPageChanged callback
3. `lib/shared/services/shared_prefs_service.dart` - Added page persistence methods (secondary fix for full restarts)
