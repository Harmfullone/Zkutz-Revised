import 'package:flutter/material.dart';
import 'package:zkutz_customer/config/injection.dart';
import 'package:zkutz_customer/config/logger.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zkutz_customer/shared/services/shared_prefs_service.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SharedPrefsService.init();

  try {
    // Initialize dependencies
    await setupDependencyInjection();
    AppLogger.info('Dependencies initialized successfully');

    runApp(const MyApp());
  } catch (e, stackTrace) {
    AppLogger.fatal('Failed to initialize app', e, stackTrace);
    runApp(ErrorApp(error: e.toString()));
  }
}

class ErrorApp extends StatelessWidget {
  final String error;

  const ErrorApp({super.key, required this.error});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              const Text('App initialization failed'),
              const SizedBox(height: 8),
              Text(error, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }

  void main() async {
    WidgetsFlutterBinding.ensureInitialized();
    await GoogleFonts.pendingFonts([
      GoogleFonts.urbanist(fontWeight: FontWeight.w400),
      GoogleFonts.urbanist(fontWeight: FontWeight.w500),
      GoogleFonts.urbanist(fontWeight: FontWeight.w600),
      GoogleFonts.urbanist(fontWeight: FontWeight.w700),
    ]);

    runApp(const MyApp());
  }
}
