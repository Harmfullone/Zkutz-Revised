import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zkutz_customer/core/themes/app_colors.dart';
import 'package:zkutz_customer/core/themes/font_styles.dart';

class LandingDialog extends StatelessWidget {
  const LandingDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: EdgeInsets.zero,
      backgroundColor: Colors.transparent,
      child: Stack(
        children: [
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
            child: Container(
              width: double.infinity,
              height: double.infinity,
              color: Colors.black.withOpacity(0.4),
              child: SafeArea(
                child: Padding(
                  padding: EdgeInsets.all(20.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            'assets/images/barberIcon.png',
                            fit: BoxFit.contain,
                            height: 40.h,
                          ),
                          SizedBox(width: 10.w),
                          Text(
                            'BARbrr',
                            style: titleStyle.copyWith(fontSize: 32.sp),
                          ),
                        ],
                      ),
                      SizedBox(height: 10.h),
                      Text(
                        'Welcome!',
                        style: mediumStyle.copyWith(fontSize: 24.sp),
                      ),
                      SizedBox(height: 20.h),
                      Text(
                        'Here are some of our Best Features',
                        style: normalTitleStyle.copyWith(fontSize: 14.sp),
                      ),
                      SizedBox(height: 30.h),
                      Expanded(
                        child: GridView.count(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16.w,
                          mainAxisSpacing: 16.h,
                          childAspectRatio: 0.68,
                          children: [
                            _buildFeatureCard(
                              'Feature 1',
                              'Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s.',
                            ),
                            _buildFeatureCard(
                              'Feature 2',
                              'Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s.',
                            ),
                            _buildFeatureCard(
                              'Feature 3',
                              'Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s.',
                            ),
                            _buildFeatureCard(
                              'Feature 4',
                              'Lorem Ipsum has been the industry\'s standard dummy text ever since the 1500s.',
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 20.h),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.white,
                            foregroundColor: AppColors.primary,
                            padding: EdgeInsets.symmetric(vertical: 16.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30.r),
                            ),
                          ),
                          child: Text(
                            'Explore Now',
                            style: titleStyle.copyWith(
                              color: AppColors.primary,
                              fontSize: 16.sp,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Close button (top-left)
          Positioned(
            top: 16.h,
            left: 16.w,
            child: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                padding: EdgeInsets.all(8.w),
                child: Icon(Icons.close, color: Colors.white, size: 24.sp),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard(String title, String description) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 30.h),
      decoration: BoxDecoration(
        color: AppColors.customCardBackgroundColor,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.greyBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset('assets/images/feature.png', width: 60.w, height: 60.h),
          SizedBox(height: 10.h),
          Text(title, style: mediumStyle.copyWith(fontSize: 14.sp)),
          SizedBox(height: 10.h),
          Text(
            description,
            textAlign: TextAlign.center,
            style: normalTextStyle.copyWith(
              color: AppColors.white,
              fontSize: 12.sp,
            ),
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
