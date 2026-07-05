import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zkutz_customer/core/themes/app_colors.dart';
import 'package:zkutz_customer/core/themes/font_styles.dart';
import 'package:zkutz_customer/modules/home/presentation/main_navigation_screen.dart';
import 'package:zkutz_customer/modules/onboarding/presentation/pages/landing_screen.dart';
import 'package:zkutz_customer/shared/models/shop_model.dart';
import 'package:zkutz_customer/shared/models/user_model.dart';
import 'package:zkutz_customer/shared/services/shared_prefs_service.dart';
import 'package:zkutz_customer/modules/home/widgets/shop_card.dart';

// Dummy shops for UI only – using local asset images
final dummyShop = Shop(
  id: '1',
  name: 'The Fade Factory',
  workingHours: 'Open Now · 9:00 - 21:00',
  isOpen: true,
  services: [Service(id: 's1', name: 'Haircut', price: 30.0)],
  rating: 5.0,
  distance: 0.5,
  profileImage: 'assets/images/onboarding1.png', // local asset
);

final dummyShop2 = Shop(
  id: '2',
  name: 'The Fade Factory 2',
  workingHours: 'Open Now · 9:00 - 21:00',
  isOpen: true,
  services: [Service(id: 's2', name: 'Haircut', price: 30.0)],
  rating: 5.0,
  distance: 0.5,
  profileImage: 'assets/images/onboarding2.png', // local asset
);

class OnboardingDialog extends StatefulWidget {
  final UserModel user;
  const OnboardingDialog({super.key, required this.user});

  @override
  State<OnboardingDialog> createState() => _OnboardingDialogState();
}

class _OnboardingDialogState extends State<OnboardingDialog> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  void _nextPage() {
    if (_currentPage < 3) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _finishOnboarding();
    }
  }

  void _prevPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _finishOnboarding() async {
    await SharedPrefsService.setHasSeenOnboarding(true);
    if (mounted) {
      Navigator.of(context).pop(); // close onboarding dialog
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const LandingDialog(),
      );
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.zero,
      child: Stack(
        children: [
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
            child: Container(
              width: double.infinity,
              height: double.infinity,
              color: Colors.black.withOpacity(
                0.4,
              ), // semi-transparent background
              child: SafeArea(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: 4,
                  onPageChanged: (index) =>
                      setState(() => _currentPage = index),
                  itemBuilder: (context, index) {
                    switch (index) {
                      case 0:
                        return FirstOnboardingPage(onNext: _nextPage);
                      case 1:
                        return SecondOnboardingPage(
                          onPrev: _prevPage,
                          onNext: _nextPage,
                        );
                      case 2:
                        return ThirdOnboardingPage(
                          onPrev: _prevPage,
                          onNext: _nextPage,
                        );
                      case 3:
                        return FourthOnboardingPage(
                          onPrev: _prevPage,
                          onFinish:
                              _nextPage, // _nextPage calls _finishOnboarding
                        );
                      default:
                        return const SizedBox();
                    }
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------- Page 1 (only NEXT button) ----------
class FirstOnboardingPage extends StatelessWidget {
  final VoidCallback onNext;
  const FirstOnboardingPage({super.key, required this.onNext});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
        child: Column(
          children: [
            Text('1 of 4', style: _pageIndicatorStyle()),
            SizedBox(height: 16.h),
            Text('Find Nearby Barbers', style: _titleStyle()),
            SizedBox(height: 8.h),
            Text(
              'Find best barbers near your locations',
              style: _descriptionStyle(),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16.h),
            ElevatedButton(
              onPressed: onNext,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.white,
                foregroundColor: AppColors.primary,
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30.r),
                ),
              ),
              child: Text(
                'NEXT',
                style: normalTitleStyle.copyWith(
                  color: AppColors.primary,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            SizedBox(height: 20.h),
            Align(
              alignment: Alignment.centerLeft,
              child: Image.asset(
                'assets/images/curve1.png',
                width: 171.w,
                height: 161.h,
              ),
            ),
            SizedBox(height: 20.h),

            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(color: AppColors.greyBorder),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Nearby Barber Shops',
                        style: mediumStyle.copyWith(
                          color: AppColors.white,
                          fontSize: 16.sp,
                        ),
                      ),
                      TextButton(
                        onPressed: () {},
                        child: Text(
                          'See All',
                          style: normalTitleStyle.copyWith(fontSize: 12.sp),
                        ),
                      ),
                    ],
                  ),
                  // SizedBox(height: 16.h),
                  BuildShopsCard(
                    shop: dummyShop,
                    onTap: () {},
                    onBookmarkTap: () {},
                  ),
                  // SizedBox(height: 16.h),
                  BuildShopsCard(
                    shop: dummyShop2,
                    onTap: () {},
                    onBookmarkTap: () {},
                  ),
                ],
              ),
            ),
            SizedBox(height: 30.h),
          ],
        ),
      ),
    );
  }
}

// ---------- Page 2 (PREV + NEXT) ----------
class SecondOnboardingPage extends StatelessWidget {
  final VoidCallback onPrev;
  final VoidCallback onNext;
  const SecondOnboardingPage({
    super.key,
    required this.onPrev,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return _buildCommonPage(
      context: context,
      pageNumber: 2,
      title: 'Manage Your Bookings',
      description: 'Manage your all the bookings here',
      icon: Icons.calendar_month,
      imagePath: 'assets/images/curve2.png',
      showPrev: true,
      onPrev: onPrev,
      onNext: onNext,
      isLastPage: false,
      imgheight: 191,
      imgwidth: 63,
      iconwidthFactor: 3,
      imagewidthFactor: 1.8,
      iconAlignment: Alignment.centerLeft,
      imageAlignment: Alignment.centerLeft,
      iconConHeight: 50,
      iconConWidth: 50,
    );
  }
}

// ---------- Page 3 (PREV + NEXT) ----------
class ThirdOnboardingPage extends StatelessWidget {
  final VoidCallback onPrev;
  final VoidCallback onNext;
  const ThirdOnboardingPage({
    super.key,
    required this.onPrev,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return _buildCommonPage(
      context: context,
      pageNumber: 3,
      title: 'Virtual Try On',
      description: 'Try virtual hairstyles on your photos',
      icon: Image.asset('assets/images/scan.png', height: 65, width: 65),
      imagePath: 'assets/images/curve3.png',
      imgheight: 166,
      imgwidth: 20,
      showPrev: true,
      onPrev: onPrev,
      onNext: onNext,
      isLastPage: false,
      iconwidthFactor: 1,
      imagewidthFactor: 0,
      iconAlignment: Alignment.center,
      imageAlignment: Alignment.center,
      iconConHeight: 0,
      iconConWidth: 0,
      showIconContainer: false,
    );
  }
}

// ---------- Page 4 (only FINISH button) ----------
class FourthOnboardingPage extends StatelessWidget {
  final VoidCallback onFinish;
  final VoidCallback onPrev;
  const FourthOnboardingPage({
    super.key,
    required this.onPrev,
    required this.onFinish,
  });

  @override
  Widget build(BuildContext context) {
    return _buildCommonPage(
      context: context,
      pageNumber: 4,
      title: 'Add barbers wishlist',
      description: 'You can add barbers in your wishlists',
      icon: Icons.bookmark_border_outlined,
      imagePath: 'assets/images/curve4.png',
      imgheight: 191,
      imgwidth: 63,
      showPrev: true,
      onPrev: onPrev,
      onNext: onFinish,
      isLastPage: true,
      imagewidthFactor: 2,
      iconwidthFactor: 3,
      iconAlignment: Alignment.centerRight,
      imageAlignment: Alignment.centerRight,
      iconConHeight: 50,
      iconConWidth: 50,
    );
  }
}

// Common widget for pages 2,3,4
Widget _buildCommonPage({
  required BuildContext context,
  required int pageNumber,
  required String title,
  required String description,
  required dynamic icon,
  required Alignment iconAlignment,
  required double iconwidthFactor,
  required String imagePath,
  required Alignment imageAlignment,
  required double imagewidthFactor,
  required bool showPrev,
  required VoidCallback onPrev,
  required VoidCallback onNext,
  required bool isLastPage,
  required double imgheight,
  required double imgwidth,
  required double iconConHeight,
  required double iconConWidth,
  bool showIconContainer = true,
}) {
  return SingleChildScrollView(
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
      child: Column(
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.38,
          ), // top spacing
          Text('$pageNumber of 4', style: _pageIndicatorStyle()),
          SizedBox(height: 16.h),
          Text(title, style: _titleStyle()),
          SizedBox(height: 8.h),
          Text(
            description,
            style: _descriptionStyle(),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 16.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (showPrev)
                OutlinedButton(
                  onPressed: onPrev,
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: AppColors.white),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30.r),
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 12.h,
                    ),
                  ),
                  child: Text(
                    'PREV',
                    style: normalTitleStyle.copyWith(
                      color: AppColors.white,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              if (showPrev) SizedBox(width: 20.w),
              ElevatedButton(
                onPressed: onNext,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.white,
                  foregroundColor: AppColors.primary,
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 12.h,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30.r),
                  ),
                ),
                child: Text(
                  isLastPage ? 'FINISH' : 'NEXT',
                  style: normalTitleStyle.copyWith(
                    color: AppColors.primary,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          Align(
            alignment: imageAlignment,
            widthFactor: imagewidthFactor,
            child: Image.asset(
              imagePath,
              width: imgwidth.w,
              height: imgheight.h,
            ),
          ),
          SizedBox(height: 20.h),
          Align(
            widthFactor: iconwidthFactor,
            alignment: iconAlignment,
            child: showIconContainer
                ? Container(
                    height: iconConHeight.h,
                    width: iconConWidth.w,
                    decoration: BoxDecoration(
                      color: AppColors.customCardBackgroundColor,
                      borderRadius: BorderRadius.circular(40.r),
                      border: Border.all(
                        color: AppColors.conBgColor,
                        width: 0.2,
                      ),
                    ),
                    child: icon is IconData
                        ? Center(
                            child: Icon(
                              icon,
                              size: 25.sp,
                              color: AppColors.white,
                            ),
                          )
                        : icon,
                  )
                : (icon is IconData
                      ? Icon(icon, size: 20.sp, color: AppColors.white)
                      : icon), // no container
          ),
          SizedBox(height: 30.h),
        ],
      ),
    ),
  );
}

// Text styles
TextStyle _pageIndicatorStyle() =>
    normalTitleStyle.copyWith(color: AppColors.white, fontSize: 14.sp);
TextStyle _titleStyle() =>
    titleStyle.copyWith(fontSize: 24.sp, color: AppColors.white);
TextStyle _descriptionStyle() =>
    normalTextStyle.copyWith(color: AppColors.white, fontSize: 14.sp);
