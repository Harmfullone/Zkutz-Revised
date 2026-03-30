import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zkutz_barber/core/themes/themes.dart';
import 'package:zkutz_barber/core/themes/font_styles.dart';

class BookingStatus extends StatelessWidget {
  const BookingStatus({
    super.key,
    this.clientName = "Jacob Whillsom",
    this.barberName = "John Doe",
    this.price = "\$120",
    this.service = "Hair Cutting",
    this.dateTime = "25 Dec, 2023 at 10:00 AM",
    required this.status,
  });

  final String clientName;
  final String barberName;
  final String price;
  final String service;
  final String dateTime;
  // final String status;
  final int status; // 0: Upcoming, 1: Completed, 2: Confirmed, 3: Rejected

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 335.w,
      height: 100.h,
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: AppColors.customCardBackgroundColor,
        border: Border.all(color: AppColors.greyBorder, width: 1),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Main content row
          SizedBox(
            width: 312.w,
            height: 67.h,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left content section
                SizedBox(
                  width: 209.w,
                  height: 67.h,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header section
                      SizedBox(
                        width: 121.w,
                        height: 31.h,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Client name
                            SizedBox(
                              width: 121.w,
                              height: 13.h,
                              child: Text(
                                clientName,
                                style: normalTextStyle.copyWith(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13.sp,
                                  height: 1.0,
                                  color: AppColors.white,
                                ),
                              ),
                            ),
                            SizedBox(height: 8.h),
                            // Barber info
                            SizedBox(
                              width: 77.w,
                              height: 10.h,
                              child: Text(
                                "Barber : $barberName",
                                style: smallStyle.copyWith(
                                  fontWeight: FontWeight.w400,
                                  fontSize: 10.sp,
                                  height: 1.0,
                                  letterSpacing: -0.0024,
                                  color: AppColors.whiteGrey,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 6.h),
                      // Price
                      SizedBox(
                        width: 26.w,
                        height: 12.h,
                        child: Text(
                          price.replaceAll(".", " "),
                          style: smallStyle.copyWith(
                            fontWeight: FontWeight.w700,
                            fontSize: 12.sp,
                            height: 1.0,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                      SizedBox(height: 6.h),
                      // Service and date/time row
                      SizedBox(
                        width: 209.w,
                        height: 12.h,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // Service
                            SizedBox(
                              width: 63.w,
                              height: 12.h,
                              child: Text(
                                service,
                                style: smallStyle.copyWith(
                                  fontWeight: FontWeight.w400,
                                  fontSize: 12.sp,
                                  height: 1.0,
                                  letterSpacing: -0.0024,
                                  color: AppColors.whiteGrey,
                                ),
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
                            SizedBox(
                              width: 136.w,
                              height: 12.h,
                              child: Text(
                                dateTime,
                                style: smallStyle.copyWith(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12.sp,
                                  height: 1.0,
                                  color: AppColors.whiteGrey,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                // status section
                SizedBox(
                  width: 80.w,
                  height: 67.h,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Status badge
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color:
                              status == "Upcoming"
                                  ? status == "Rejected"
                                      ? AppColors.rejected
                                      : AppColors.upcoming
                                  : status == "Completed"
                                  ? AppColors.completed
                                  : AppColors.rejected,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Text(
                          status.toString(),
                          style: smallStyle.copyWith(
                            fontSize: 10.sp,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // More options button
                SizedBox(
                  width: 20.w,
                  height: 20.h,
                  child: Stack(
                    children: [
                      Container(
                        width: 20.w,
                        height: 20.h,
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(80.r),
                        ),
                      ),
                      Positioned.fill(
                        child: Icon(
                          Icons.more_vert,
                          size: 11.67.sp,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 10.h),
        ],
      ),
    );
  }
}
