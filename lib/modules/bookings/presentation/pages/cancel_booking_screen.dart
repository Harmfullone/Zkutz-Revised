// cancel_booking_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zkutz_barber/core/themes/app_colors.dart';
import 'package:zkutz_barber/core/themes/font_styles.dart';
import 'package:zkutz_barber/core/widgets/custom_text_button.dart';
import 'package:zkutz_barber/shared/models/booking_model.dart';
import 'package:zkutz_barber/shared/services/booking_service.dart';

class CancelBookingScreen extends StatefulWidget {
  final BookingModel booking;

  const CancelBookingScreen({super.key, required this.booking});

  @override
  State<CancelBookingScreen> createState() => _CancelBookingScreenState();
}

class _CancelBookingScreenState extends State<CancelBookingScreen> {
  String? _selectedReason;
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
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
              Text(
                'Cancel Booking',
                style: mediumStyle.copyWith(fontSize: 18.sp),
              ),
              SizedBox(height: 16.h),
              Text('Reason', style: normalTitleStyle),
              SizedBox(height: 8.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: AppColors.textFieldGrey,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: DropdownButton<String>(
                  value: _selectedReason,
                  hint: Text(
                    'Select Reason',
                    style: normalTextStyle.copyWith(
                      color: AppColors.greyTextColor,
                    ),
                  ),
                  isExpanded: true,
                  underline: SizedBox(),
                  dropdownColor: AppColors.textFieldGrey,
                  items:
                      [
                            'Change of plans',
                            'Wrong booking details',
                            'Shop not available',
                            'Other',
                          ]
                          .map(
                            (reason) => DropdownMenuItem(
                              value: reason,
                              child: Text(reason, style: normalTextStyle),
                            ),
                          )
                          .toList(),
                  onChanged: (value) => setState(() => _selectedReason = value),
                ),
              ),
              SizedBox(height: 24.h),
              CustomTextButton(
                title: _isLoading ? 'Cancelling...' : 'Cancel',
                onPressed: _isLoading ? null : _cancelBooking,
              ),
              SizedBox(height: 20.h),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _cancelBooking() async {
    if (_selectedReason == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select a reason'),
          backgroundColor: AppColors.rejected,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      // Use existing rejectBooking (status 2) to cancel
      final success = await BookingService.rejectBooking(widget.booking.id);
      if (success && mounted) {
        Navigator.pop(context); // close bottom sheet
        Navigator.pop(context); // close details screen
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Booking cancelled'),
            backgroundColor: AppColors.completed,
          ),
        );
      } else {
        throw Exception('Failed to cancel');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.rejected,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
