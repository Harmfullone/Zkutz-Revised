import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zkutz_barber/modules/auth/presentation/bloc/auth_bloc.dart';
import 'package:zkutz_barber/modules/auth/presentation/pages/enhanced_login_page.dart';
import 'package:zkutz_barber/core/navigation/main_wrapper.dart';
import 'package:zkutz_barber/config/logger.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  // Static key to preserve MainWrapper state across rebuilds
  static final GlobalKey _mainWrapperKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        AppLogger.info('AuthWrapper state: ${state.runtimeType}');

        // if (state is AuthLoading || state is AuthInitial) {
        //   // Show loading screen while checking authentication
        //   return const Scaffold(
        //     body: Center(child: CircularProgressIndicator()),
        //   );
        // } else if (state is AuthLoggedIn || state is AuthSessionValid) {
        //   // User is authenticated, show main app
        //   // Use a constant key to preserve state across hot reloads
        //   AppLogger.info('User is authenticated, showing main app');
        //   return MainWrapper(key: _mainWrapperKey);
        // } else {
        //   // User is not authenticated, show login page
        //   AppLogger.info('User is not authenticated, showing login page');
        //   return const EnhancedLoginPage();
        // }
        // Never show a loading screen – decide immediately
        if (state is AuthLoggedIn ||
            state is AuthSessionValid ||
            state is AuthShopProfileFound) {
          // User is authenticated – show main app
          return MainWrapper(key: _mainWrapperKey);
        } else {
          // Not authenticated – show login page
          return const EnhancedLoginPage();
        }
      },
    );
  }
}
