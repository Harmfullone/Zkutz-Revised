import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zkutz_customer/core/themes/app_colors.dart';
import 'package:zkutz_customer/core/themes/font_styles.dart';

class SortBottomSheet extends StatelessWidget {
  final String currentSortType; // 'distance' or 'cost'

  const SortBottomSheet({super.key, required this.currentSortType});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.r),
          topRight: Radius.circular(20.r),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(20.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Sort By', style: mediumStyle.copyWith(fontSize: 18.sp)),
              SizedBox(height: 16.h),
              ListTile(
                title: Text('Distance', style: normalTitleStyle),
                leading: Radio<String>(
                  value: 'distance',
                  groupValue: currentSortType,
                  onChanged: (val) => Navigator.pop(context, 'distance'),
                  activeColor: AppColors.white,
                ),
              ),
              ListTile(
                title: Text('Price (Low to High)', style: normalTitleStyle),
                leading: Radio<String>(
                  value: 'cost',
                  groupValue: currentSortType,
                  onChanged: (val) => Navigator.pop(context, 'cost'),
                  activeColor: AppColors.white,
                ),
              ),
              SizedBox(height: 20.h),
            ],
          ),
        ),
      ),
    );
  }
}
