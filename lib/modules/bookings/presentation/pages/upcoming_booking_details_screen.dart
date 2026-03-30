// upcoming_booking_details_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zkutz_barber/core/themes/app_colors.dart';
import 'package:zkutz_barber/core/themes/font_styles.dart';
import 'package:zkutz_barber/core/widgets/custom_button.dart';
import 'package:zkutz_barber/modules/bookings/presentation/pages/cancel_booking_screen.dart';
import 'package:zkutz_barber/modules/bookings/presentation/pages/reschedule_request_screen.dart';
import 'package:zkutz_barber/shared/models/booking_model.dart';

class UpcomingBookingDetailsScreen extends StatelessWidget {
  final BookingModel booking;

  const UpcomingBookingDetailsScreen({super.key, required this.booking});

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
            // Client & barber
            Text(
              booking.clientName,
              style: mediumStyle.copyWith(fontSize: 20.sp),
            ),
            SizedBox(height: 4.h),
            Text(
              'Barber : ${booking.barberName ?? 'Unassigned'}',
              style: normalTextStyle,
            ),
            SizedBox(height: 16.h),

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

            const Spacer(),

            // Action buttons
            CustomButton(
              backgroundColor: AppColors.completed,
              onPressed: () => _startAppointment(context),
              child: Text(
                'Start Appointment',
                style: normalTitleStyle.copyWith(color: AppColors.primary),
              ),
            ),
            SizedBox(height: 12.h),
            CustomButton(
              buttonType: ButtonType.outlined,
              onPressed: () => _showRescheduleRequest(context),
              child: Text('Reschedule Request', style: normalTitleStyle),
            ),
            SizedBox(height: 12.h),
            CustomButton(
              backgroundColor: AppColors.rejected,
              onPressed: () => _showCancelBooking(context),
              child: Text(
                'Cancel Booking',
                style: normalTitleStyle.copyWith(color: AppColors.white),
              ),
            ),
            SizedBox(height: 20.h),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime dateTime) {
    // Format as "25 Dec, 2023 at 10:00 AM"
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

  void _startAppointment(BuildContext context) {
    // Placeholder – no API endpoint for start appointment yet
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Start appointment feature coming soon'),
        backgroundColor: AppColors.upcoming,
      ),
    );
  }

  void _showRescheduleRequest(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => RescheduleRequestScreen(booking: booking),
    );
  }

  void _showCancelBooking(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CancelBookingScreen(booking: booking),
    );
  }
}
