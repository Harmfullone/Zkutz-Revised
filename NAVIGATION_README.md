# Global Bottom Navigation System

## Overview
This implementation provides a global bottom navigation bar that persists across all main screens of the app with smooth animations and transitions.

## Features
- **Global Navigation**: Bottom navigation bar appears on all main screens (Home, Bookings, Shop, Profile)
- **Smooth Animations**: 
  - Page transitions with fade effects
  - Icon scaling and color animations on tab selection
  - Elastic bounce effects for better user feedback
- **Consistent UI**: All screens maintain the same navigation experience
- **Proper Spacing**: All content areas are properly padded to accommodate the floating navbar

## Architecture

### Main Components

1. **MainWrapper** (`lib/core/navigation/main_wrapper.dart`)
   - Central navigation controller
   - Manages page transitions and animations
   - Contains all main screens as pages in a PageView

2. **Content Widgets**
   - `HomeContent` - Home screen content without navigation
   - `BookingsContent` - Bookings screen content
   - `ShopContent` - Shop screen content  
   - `ProfileContent` - Profile screen content

3. **NavigationHelper** (`lib/core/navigation/navigation_helper.dart`)
   - Utility class for programmatic navigation
   - Provides methods to navigate to specific tabs

4. **Enhanced FloatingBottomNavBar** (`lib/modules/home/widgets/bottom_navbar.dart`)
   - Animated bottom navigation with visual feedback
   - Smooth transitions between tab selections
   - Enhanced styling with shadows and animations

## Usage

### Basic Navigation
The app automatically shows the global navigation when launched. Users can tap on any tab to switch between screens with smooth animations.

### Programmatic Navigation
Use the NavigationHelper for programmatic navigation:

```dart
// Navigate to specific tabs
NavigationHelper.navigateToHome(context);
NavigationHelper.navigateToBookings(context);
NavigationHelper.navigateToShop(context);
NavigationHelper.navigateToProfile(context);
```

### Starting with Specific Tab
```dart
// Start app with a specific tab selected
MainWrapper(initialIndex: 2) // Opens with Shop tab
```

## Animation Details

### Page Transitions
- **Type**: Fade transition
- **Duration**: 300ms
- **Curve**: easeInOut

### Bottom Navigation
- **Icon Scaling**: 1.0 → 1.2 with elastic bounce
- **Color Transition**: Grey → White (300ms)
- **Tap Feedback**: Scale animation (200ms)
- **Background Highlight**: Subtle background for selected items

### Visual Feedback
- Selected tab icons scale up with elastic animation
- Color transitions from grey to white
- Background highlight for active tab
- Tap animations provide immediate feedback

## Implementation Benefits

1. **Consistent Experience**: Users always have access to main navigation
2. **Smooth Performance**: Optimized animations don't impact performance
3. **Maintainable Code**: Centralized navigation logic
4. **Flexible**: Easy to add new tabs or modify animations
5. **Accessible**: Clear visual feedback for selected states

## File Structure
```
lib/
├── core/
│   └── navigation/
│       ├── main_wrapper.dart       # Main navigation controller
│       └── navigation_helper.dart  # Navigation utilities
├── modules/
│   ├── home/
│   │   └── widgets/
│   │       ├── home_content.dart   # Home screen content
│   │       └── bottom_navbar.dart  # Enhanced navigation bar
│   ├── bookings/
│   │   └── widgets/
│   │       └── bookings_content.dart
│   ├── shop/
│   │   └── widgets/
│   │       └── shop_content.dart
│   └── profile/
│       └── widgets/
│           └── profile_content.dart
└── app.dart                       # App entry point (uses MainWrapper)
```

## Customization

### Animation Timing
Modify animation durations in MainWrapper:
```dart
duration: const Duration(milliseconds: 300), // Page transitions
```

### Animation Curves
Change animation curves for different effects:
```dart
curve: Curves.easeInOut,     // Smooth
curve: Curves.elasticOut,    // Bouncy
curve: Curves.fastOutSlowIn, // Material design
```

### Visual Styling
Customize the bottom navigation appearance in `FloatingBottomNavBar`:
- Colors
- Border radius
- Shadow effects
- Icon sizes
- Padding/margins

This implementation provides a professional, smooth navigation experience that enhances the overall user interface of the app.
