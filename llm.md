# ZKUTZ Customer App - Project Structure & Architecture Guide

## Overview
The ZKUTZ Customer App is a Flutter-based mobile application that follows **Clean Architecture** principles with **BLoC (Business Logic Component)** pattern for state management. This app appears to be a customer-facing application for a service booking platform (likely a barber/salon booking app based on assets).

## Architecture Pattern

### Clean Architecture Implementation
The project follows a modular, feature-based Clean Architecture with the following layers:

```
lib/
├── app.dart                 # Main app configuration
├── main.dart               # App entry point
├── config/                 # App configuration
│   ├── env.dart           # Environment variables
│   ├── injection.dart     # Dependency injection
│   └── logger.dart        # Logging configuration
├── core/                   # Core/shared functionality
│   ├── constants/         # App constants
│   ├── routes/           # Navigation routes
│   ├── themes/           # App theming
│   ├── utils/            # Utility functions
│   └── widgets/          # Reusable UI components
├── modules/              # Feature modules
│   ├── auth/             # Authentication module
│   ├── bookings/         # Booking management
│   ├── home/             # Home/dashboard
│   ├── profile/          # User profile
│   └── wishlist/         # User wishlist
└── shared/               # Shared components
    ├── blocs/            # Shared BLoC components
    ├── models/           # Data models
    └── services/         # Services layer
```

### BLoC State Management
The app uses the **BLoC pattern** for state management with the following structure:

#### Dependencies
```yaml
bloc: ^9.0.0
flutter_bloc: ^9.1.1
```

#### BLoC Structure Per Module
Each feature module follows this structure:
```
modules/[feature]/
├── bloc/
│   ├── [feature]_bloc.dart    # Main BLoC class
│   ├── [feature]_event.dart   # Events (part of bloc)
│   └── [feature]_state.dart   # States (part of bloc)
├── data/                      # Data layer (repositories, data sources)
├── domain/                    # Domain layer (entities, use cases)
└── presentation/              # Presentation layer (pages, widgets)
    ├── pages/
    ├── widgets/
    └── bloc/                  # Feature-specific BLoCs
```

## Module Breakdown

### 1. Authentication Module (`modules/auth/`)
- **Purpose**: Handle user authentication (login, signup, logout)
- **Structure**:
  - `presentation/pages/login_page.dart` - Login UI
  - `presentation/pages/signup_page.dart` - Registration UI
  - `presentation/bloc/` - Auth-related BLoCs
  - `data/` - Auth repositories and data sources
  - `domain/` - Auth entities and use cases

### 2. Home Module (`modules/home/`)
- **Purpose**: Main dashboard and navigation
- **Key Files**:
  - `bloc/home_bloc.dart` - Home state management
  - `presentation/main_navigation_screen.dart` - Main navigation
- **BLoC Implementation**:
  ```dart
  class HomeBloc extends Bloc<HomeEvent, HomeState> {
    HomeBloc() : super(HomeInitial()) {
      on<HomeEvent>((event, emit) {
        // TODO: implement event handler
      });
    }
  }
  ```

### 3. Bookings Module (`modules/bookings/`)
- **Purpose**: Manage service bookings and appointments
- **Status**: Under development

### 4. Profile Module (`modules/profile/`)
- **Purpose**: User profile management
- **Key Files**:
  - `presentation/pages/profile_screen.dart`

### 5. Wishlist Module (`modules/wishlist/`)
- **Purpose**: Manage user's saved services/preferences
- **Status**: Under development

## Core Components

### Themes & Styling
Located in `core/themes/`:
- **Primary Colors**:
  - Primary: `#0E0D0D` (Dark)
  - White: `#FFFFFF`
  - Text Field Grey: `#201F1F`
  - Card Background: `#201F1F`
  - Grey Text: `#8F8F8F`
- **Status Colors**:
  - Completed: `#9DFF62` (Green)
  - Rejected: `#F36D6D` (Red)
  - Upcoming: `#FFE350` (Yellow)

### Dependencies & Packages
Key packages used:
```yaml
# UI & Design
flutter_screenutil: ^5.9.3    # Screen adaptation
flutter_svg: ^2.2.0          # SVG support
google_fonts: ^6.2.1         # Custom fonts
page_transition: ^2.2.1      # Page transitions

# State Management
bloc: ^9.0.0                 # BLoC pattern
flutter_bloc: ^9.1.1         # Flutter BLoC widgets

# Utilities
logger: ^2.6.0               # Logging
cupertino_icons: ^1.0.8      # iOS icons
```

## BLoC Pattern Implementation

### Event-Driven Architecture
The app follows event-driven architecture where:
1. **UI dispatches events** to BLoCs
2. **BLoCs process events** and emit new states
3. **UI rebuilds** based on state changes

### BLoC Structure Example (Home Module)
```dart
// Events
@immutable
sealed class HomeEvent {}

// States  
@immutable
sealed class HomeState {}
final class HomeInitial extends HomeState {}

// BLoC
class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc() : super(HomeInitial()) {
    on<HomeEvent>((event, emit) {
      // Event handling logic
    });
  }
}
```

## Development Status

### Implemented Features
- ✅ Basic app structure with Clean Architecture
- ✅ BLoC state management setup
- ✅ Authentication UI (Login/Signup pages)
- ✅ Theme system with dark design
- ✅ Home module structure
- ✅ Navigation system
- ✅ Custom widgets (buttons, text fields)

### In Development
- 🔄 BLoC event handlers (currently TODO)
- 🔄 Data layer implementation
- 🔄 Domain layer (use cases, entities)
- 🔄 Booking functionality
- 🔄 Profile management
- 🔄 Wishlist features

## Navigation & Routing
- Entry point: `LoginPage`
- Main navigation: `MainNavigationScreen`
- Current routing: Basic navigation without named routes
- Future: Route management in `core/routes/`

## Asset Management
Located in `assets/`:
- **Icons**: SVG icons for UI elements (apple, google, bookmark, etc.)
- **Images**: App images (barber.jpg, barber.png, sleek_divider.svg)

## Development Guidelines

### Adding New Features
1. Create module in `modules/[feature_name]/`
2. Implement Clean Architecture layers:
   - `domain/` - Business logic
   - `data/` - Data management
   - `presentation/` - UI components
3. Add BLoC for state management
4. Update navigation if needed

### BLoC Implementation Pattern
1. Define events in `[feature]_event.dart`
2. Define states in `[feature]_state.dart`
3. Implement business logic in `[feature]_bloc.dart`
4. Use `BlocBuilder`, `BlocListener`, `BlocConsumer` in UI

### Code Organization Best Practices
- Keep features modular and independent
- Share common functionality through `core/` and `shared/`
- Follow consistent naming conventions
- Implement proper error handling in BLoCs
- Use dependency injection for better testability

## Next Steps for Development
1. Complete BLoC event handlers for existing modules
2. Implement data layer with repositories
3. Add API integration for backend communication
4. Implement proper navigation with named routes
5. Add unit and widget tests
6. Implement booking workflow
7. Add user profile functionality
8. Integrate real authentication

## Technical Notes
- **Flutter Version**: SDK ">=3.8.1 <4.0.0"
- **Architecture**: Clean Architecture + BLoC
- **State Management**: BLoC Pattern
- **UI Framework**: Flutter with Material Design
- **Platform Support**: Android & iOS
- **Design System**: Custom dark theme with specific color palette
