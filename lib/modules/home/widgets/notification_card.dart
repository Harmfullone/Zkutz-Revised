// modules/home/widgets/notification_card.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zkutz_barber/core/themes/app_colors.dart';
import 'package:zkutz_barber/core/themes/font_styles.dart';

class NotificationCard extends StatelessWidget {
  final String title;
  final String description;
  final String dateTime;
  final bool isRead;
  final VoidCallback onTap;

  const NotificationCard({
    super.key,
    required this.title,
    required this.description,
    required this.dateTime,
    this.isRead = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color:
              isRead
                  ? AppColors.customCardBackgroundColor
                  : AppColors.customCardBackgroundColor.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: AppColors.greyBorder),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: normalTitleStyle.copyWith(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                            color:
                                isRead
                                    ? AppColors.greyTextColor
                                    : AppColors.white,
                          ),
                        ),
                      ),
                      if (!isRead)
                        Container(
                          width: 8.w,
                          height: 8.w,
                          decoration: BoxDecoration(
                            color: AppColors.completed,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    description,
                    style: smallStyle.copyWith(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w500,
                      color: isRead ? AppColors.greyTextColor : AppColors.white,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    dateTime,
                    style: smallStyle.copyWith(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w500,
                      color: isRead ? AppColors.greyTextColor : AppColors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
