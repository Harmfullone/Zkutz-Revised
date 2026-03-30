// reschedule_request_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zkutz_barber/core/themes/app_colors.dart';
import 'package:zkutz_barber/core/themes/font_styles.dart';
import 'package:zkutz_barber/core/widgets/custom_text_button.dart';
import 'package:zkutz_barber/shared/models/booking_model.dart';

class RescheduleRequestScreen extends StatefulWidget {
  final BookingModel booking;

  const RescheduleRequestScreen({super.key, required this.booking});

  @override
  State<RescheduleRequestScreen> createState() =>
      _RescheduleRequestScreenState();
}

class _RescheduleRequestScreenState extends State<RescheduleRequestScreen> {
  DateTime? _selectedDate;
  String? _selectedTime;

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
                'Reschedule Appointment',
                style: mediumStyle.copyWith(fontSize: 18.sp),
              ),
              SizedBox(height: 16.h),
              Text('Reason', style: normalTitleStyle),
              SizedBox(height: 8.h),
              // Reason dropdown (simplified)
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: AppColors.textFieldGrey,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Select Reason',
                      style: normalTextStyle.copyWith(
                        color: AppColors.greyTextColor,
                      ),
                    ),
                    Icon(Icons.keyboard_arrow_down, color: AppColors.white),
                  ],
                ),
              ),
              SizedBox(height: 16.h),
              Text('Choose date', style: normalTitleStyle),
              SizedBox(height: 8.h),
              // Date picker button
              GestureDetector(
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate ?? DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(Duration(days: 30)),
                  );
                  if (date != null) setState(() => _selectedDate = date);
                },
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 12.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.textFieldGrey,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _selectedDate == null
                            ? 'Select Date'
                            : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
                        style: normalTextStyle.copyWith(
                          color: AppColors.greyTextColor,
                        ),
                      ),
                      Icon(
                        Icons.calendar_today,
                        color: AppColors.white,
                        size: 18.sp,
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              Text('Available time', style: normalTitleStyle),
              SizedBox(height: 8.h),
              // Time slot grid (placeholder)
              Wrap(
                spacing: 8.w,
                runSpacing: 8.h,
                children:
                    [
                          '08:00',
                          '08:30',
                          '09:00',
                          '09:30',
                          '10:00',
                          '10:30',
                          '11:30',
                          '13:00',
                          '15:30',
                          '16:00',
                          '17:00',
                          '17:30',
                        ]
                        .map(
                          (time) => ChoiceChip(
                            label: Text(time),
                            selected: _selectedTime == time,
                            onSelected:
                                (selected) => setState(
                                  () => _selectedTime = selected ? time : null,
                                ),
                            selectedColor: AppColors.completed,
                            backgroundColor: AppColors.textFieldGrey,
                            labelStyle: smallStyle,
                          ),
                        )
                        .toList(),
              ),
              SizedBox(height: 24.h),
              CustomTextButton(
                title: 'Reschedule Now',
                onPressed: () {
                  // No API – show placeholder
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Reschedule feature coming soon'),
                      backgroundColor: AppColors.upcoming,
                    ),
                  );
                  Navigator.pop(context);
                },
              ),
              SizedBox(height: 20.h),
            ],
          ),
        ),
      ),
    );
  }
}
