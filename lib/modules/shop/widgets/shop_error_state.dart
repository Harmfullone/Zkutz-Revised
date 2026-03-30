import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zkutz_barber/core/themes/font_styles.dart';
import 'package:zkutz_barber/core/themes/themes.dart';

class ShopErrorState extends StatelessWidget {
  final String errorMessage;
  final VoidCallback onRetry;

  const ShopErrorState({
    super.key,
    required this.errorMessage,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, color: AppColors.rejected, size: 48.sp),
            SizedBox(height: 16.h),
            Text(
              'Error',
              style: mediumStyle.copyWith(
                color: AppColors.rejected,
                fontSize: 20.sp,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              errorMessage,
              style: normalTitleStyle.copyWith(color: AppColors.white),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20.h),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.white,
                foregroundColor: AppColors.primary,
              ),
              child: Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
