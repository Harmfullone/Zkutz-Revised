// completed_booking_details_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zkutz_barber/core/themes/app_colors.dart';
import 'package:zkutz_barber/core/themes/font_styles.dart';
import 'package:zkutz_barber/shared/models/booking_model.dart';

class CompletedBookingDetailsScreen extends StatelessWidget {
  final BookingModel booking;

  const CompletedBookingDetailsScreen({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Booking Details', style: mediumStyle),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              booking.clientName,
              style: mediumStyle.copyWith(fontSize: 20.sp),
            ),
            SizedBox(height: 4.h),
            Text(
              'Barber : ${booking.barberName ?? 'Unassigned'}',
              style: normalTextStyle,
            ),

            // Status chip
            Container(
              margin: EdgeInsets.symmetric(vertical: 12.h),
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: AppColors.completed,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Text(
                'Completed',
                style: smallStyle.copyWith(color: AppColors.primary),
              ),
            ),

            // Service & date
            Text(booking.service, style: normalTextStyle),
            SizedBox(height: 8.h),
            Text(_formatDate(booking.dateTime), style: smallStyle),

            // Total Earnings
            SizedBox(height: 24.h),
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: AppColors.textFieldGrey,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Total Earnings', style: normalTitleStyle),
                  Text(
                    '\$${booking.price.toStringAsFixed(2)}',
                    style: mediumStyle,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime dateTime) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final hour = dateTime.hour;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '${dateTime.day} ${months[dateTime.month - 1]}, ${dateTime.year} at $displayHour:$minute $period';
  }
}
