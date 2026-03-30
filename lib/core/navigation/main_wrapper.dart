import 'package:flutter/material.dart';
import 'package:zkutz_barber/modules/bookings/widgets/bookings_content.dart';
import 'package:zkutz_barber/modules/shop/widgets/shop_content.dart';
import 'package:zkutz_barber/modules/profile/widgets/profile_content.dart';
import 'package:zkutz_barber/modules/home/widgets/bottom_navbar.dart';
import 'package:zkutz_barber/modules/home/widgets/home_content.dart';
import 'package:zkutz_barber/shared/services/shared_prefs_service.dart';
import 'package:zkutz_barber/config/logger.dart';

class MainWrapper extends StatefulWidget {
  final int initialIndex;

  const MainWrapper({super.key, this.initialIndex = 0});

  @override
  State<MainWrapper> createState() => _MainWrapperState();
}

class _MainWrapperState extends State<MainWrapper> {
  late int _currentIndex;
  late PageController _pageController;

  final List<Widget> _pages = [
    const HomeContent(),
    const BookingsContent(),
    const ShopContent(),
    const ProfileContent(),
  ];

  @override
  void initState() {
    super.initState();
    // Load the saved page index from SharedPreferences
    _currentIndex =
        widget.initialIndex != 0
            ? widget.initialIndex
            : SharedPrefsService.getCurrentPageIndex();
    _pageController = PageController(initialPage: _currentIndex);
    AppLogger.info('MainWrapper initialized with page index: $_currentIndex');
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(), // Disable swipe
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
        //children: _pages,
        children: _pages,
      ),
      bottomNavigationBar: FloatingBottomNavBar(
        currentIndex: _currentIndex,
        onTap: _onPageChanged,
      ),
    );
  }
}
