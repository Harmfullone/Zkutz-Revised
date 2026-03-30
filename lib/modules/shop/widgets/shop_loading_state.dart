import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zkutz_barber/core/themes/font_styles.dart';
import 'package:zkutz_barber/core/themes/themes.dart';

class ShopLoadingState extends StatelessWidget {
  const ShopLoadingState({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: AppColors.white),
          SizedBox(height: 16.h),
          Text(
            'Loading shop details...',
            style: normalTitleStyle.copyWith(color: AppColors.white),
          ),
        ],
      ),
    );
  }
}
