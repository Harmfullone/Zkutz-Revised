import 'package:flutter/material.dart';
import 'package:page_transition/page_transition.dart';
import 'package:zkutz_barber/core/navigation/main_wrapper.dart';

class NavigationHelper {
  static void navigateToTab(BuildContext context, int tabIndex) {
    Navigator.pushReplacement(
      context,
      PageTransition(
        type: PageTransitionType.fade,
        duration: const Duration(milliseconds: 300),
        child: MainWrapper(initialIndex: tabIndex),
      ),
    );
  }

  static void navigateToHome(BuildContext context) {
    navigateToTab(context, 0);
  }

  static void navigateToBookings(BuildContext context) {
    navigateToTab(context, 1);
  }

  static void navigateToShop(BuildContext context) {
    navigateToTab(context, 2);
  }

  static void navigateToProfile(BuildContext context) {
    navigateToTab(context, 3);
  }
}
