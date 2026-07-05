import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zkutz_customer/config/injection.dart';
import 'package:zkutz_customer/modules/auth/presentation/bloc/auth_bloc.dart';
import 'package:zkutz_customer/modules/auth/presentation/pages/enhanced_login_page.dart';
import 'package:zkutz_customer/modules/bookings/bloc/booking_bloc.dart';
import 'package:zkutz_customer/modules/home/bloc/home_bloc.dart';
import 'package:zkutz_customer/modules/home/presentation/main_navigation_screen.dart';
import 'package:zkutz_customer/modules/profile/presentation/bloc/user_bloc.dart';
import 'package:zkutz_customer/shared/services/shared_prefs_service.dart';
import 'core/themes/themes.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (context) => sl<AuthBloc>()..add(const AuthInitializeEvent()),
        ),
        BlocProvider<BookingBloc>(create: (context) => sl<BookingBloc>()),
        BlocProvider<HomeBloc>(create: (context) => sl<HomeBloc>()),
        BlocProvider<UserBloc>(
          create: (context) {
            //final bloc = UserBloc();
            final bloc = sl<UserBloc>();
            final user = SharedPrefsService.getUser();
            if (user != null && user.id != null) {
              bloc.add(LoadUserEvent());
            }
            return bloc;
          },
        ),
      ],
      child: ScreenUtilInit(
        designSize: const Size(375, 812),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) {
          return Builder(
            builder: (context) => MaterialApp(
              title: 'zkutz',
              theme: appTheme,
              home: BlocBuilder<AuthBloc, AuthState>(
                builder: (context, state) {
                  if (state is AuthLoading) {
                    return const Scaffold(
                      body: Center(child: CircularProgressIndicator()),
                    );
                  } else if (state is AuthLoggedIn ||
                      state is AuthSessionValid) {
                    return const MainNavigationScreen();
                  } else if (state is AuthOnboardingRequired) {
                    // Fallback – agar koi aur screen se aaya to home pe bhej do
                    return const MainNavigationScreen();
                  } else {
                    return const EnhancedLoginPage();
                  }
                },
              ),
              debugShowCheckedModeBanner: false,
            ),
          );
        },
      ),
    );
  }
}
