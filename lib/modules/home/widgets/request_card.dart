import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zkutz_barber/core/themes/themes.dart';
import 'package:zkutz_barber/core/themes/font_styles.dart';

class RequestCard extends StatelessWidget {
  const RequestCard({
    super.key,
    this.clientName = "Jacob Whillsom",
    this.barberName = "John Doe",
    this.price = "\$120",
    this.service = "Hair Cutting",
    this.dateTime = "25 Dec, 2023 at 10:00 AM",
    this.onAccept,
    this.onReject,
  });

  final String clientName;
  final String barberName;
  final String price;
  final String service;
  final String dateTime;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 335.w,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.customCardBackgroundColor,
        border: Border.all(color: AppColors.greyBorder, width: 1),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Main content row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left content section
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Client name
                    Text(
                      clientName,
                      style: normalTitleStyle.copyWith(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.white,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    // Barber info
                    Text(
                      "Barber : $barberName",
                      style: smallStyle.copyWith(
                        fontSize: 10.sp,
                        color: AppColors.whiteGrey,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    // Price
                    Text(
                      price,
                      style: smallStyle.copyWith(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.white,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    // Service and date/time row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Service
                        Text(
                          service,
                          style: smallStyle.copyWith(
                            fontSize: 12.sp,
                            color: AppColors.whiteGrey,
                          ),
                        ),
                        SizedBox(width: 4.w),
                        // Dot separator
                        Container(
                          width: 2.w,
                          height: 2.h,
                          decoration: BoxDecoration(
                            color: AppColors.white.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(1.r),
                          ),
                        ),
                        SizedBox(width: 4.w),
                        // Date/time
                        Expanded(
                          child: Text(
                            dateTime,
                            style: smallStyle.copyWith(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.whiteGrey,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // More options button
              Container(
                width: 20.w,
                height: 20.h,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(80.r),
                ),
                child: Icon(
                  Icons.more_vert,
                  size: 11.67.sp,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          // Action buttons
          Row(
            children: [
              // Reject button
              Expanded(
                child: GestureDetector(
                  onTap: onReject,
                  child: Container(
                    height: 40.h,
                    padding: EdgeInsets.symmetric(
                      horizontal: 19.w,
                      vertical: 8.h,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.white, width: 1),
                      borderRadius: BorderRadius.circular(80.r),
                    ),
                    child: Center(
                      child: Text(
                        "REJECT",
                        textAlign: TextAlign.center,
                        style: normalTitleStyle.copyWith(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w800,
                          color: AppColors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              // Accept button
              Expanded(
                child: GestureDetector(
                  onTap: onAccept,
                  child: Container(
                    height: 40.h,
                    padding: EdgeInsets.symmetric(
                      horizontal: 19.w,
                      vertical: 8.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(80.r),
                    ),
                    child: Center(
                      child: Text(
                        "ACCEPT",
                        textAlign: TextAlign.center,
                        style: normalTitleStyle.copyWith(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
