import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zkutz_barber/core/navigation/auth_wrapper.dart';
import 'package:zkutz_barber/modules/auth/presentation/bloc/auth_bloc.dart';
import 'package:zkutz_barber/modules/auth/data/repositories/auth_repository.dart';
import 'package:zkutz_barber/shared/services/api_service.dart';
import 'package:zkutz_barber/shared/services/shared_prefs_service.dart';
import 'package:zkutz_barber/config/logger.dart';
import 'core/themes/themes.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return FutureBuilder(
          future: _initializeServices(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const MaterialApp(
                home: Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                ),
              );
            }

            return BlocProvider(
              create:
                  (context) => AuthBloc(
                    authRepository: AuthRepository(apiService: ApiService()),
                  )..add(const AuthInitializeEvent()),
              child: MaterialApp(
                title: 'zkutz merchant',
                theme: appTheme,
                home: const AuthWrapper(),
                debugShowCheckedModeBanner: false,
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _initializeServices() async {
    try {
      AppLogger.info('Initializing app services...');
      await SharedPrefsService.init();
      ApiService().init();
      AppLogger.info('App services initialized successfully');
    } catch (e) {
      AppLogger.error('Failed to initialize services', e);
      rethrow;
    }
  }
}
