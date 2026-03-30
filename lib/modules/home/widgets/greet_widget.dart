import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zkutz_barber/core/themes/font_styles.dart';

class WelcomeGreetingWidget extends StatelessWidget {
  const WelcomeGreetingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Text(getGreetingText(), style: smallStyle.copyWith(fontSize: 16.sp));
  }

  static String getGreetingText() {
    final hour = DateTime.now().hour;

    if (hour < 12) {
      return 'Good Morning!';
    } else if (hour < 18) {
      return 'Good Afternoon!';
    } else {
      return 'Good Evening!';
    }
  }
}
