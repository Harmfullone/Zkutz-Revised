import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zkutz_barber/core/themes/font_styles.dart';
import 'package:zkutz_barber/core/themes/themes.dart';
import 'package:zkutz_barber/core/widgets/custom_app_bar.dart';
import 'package:zkutz_barber/core/widgets/custom_text_button.dart';
import 'package:zkutz_barber/modules/shop/presentation/widgets/business_hours_widget.dart';
import 'package:zkutz_barber/shared/services/shop_service.dart';

class EditBusinessHoursScreen extends StatefulWidget {
  final String token;
  final String shopId;
  final Map<String, dynamic>? currentPreferences;

  const EditBusinessHoursScreen({
    super.key,
    required this.token,
    required this.shopId,
    this.currentPreferences,
  });

  @override
  State<EditBusinessHoursScreen> createState() =>
      _EditBusinessHoursScreenState();
}

class _EditBusinessHoursScreenState extends State<EditBusinessHoursScreen> {
  bool _bookingEnable = true;
  bool _confirmationRequired = true;
  bool _disableWeekend = false;
  int _availableBookingMonths = 1;
  int _maxBookingPerDay = 5;
  String _periodOfEachBooking = '30';
  int _maxBookingPerTime = 3;
  List<Map<String, dynamic>> _businessHours = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadCurrentPreferences();
  }

  /// Convert API business hours format to widget format
  /// API format: [{"Monday": "06:00am - 10:00pm"}, ...]
  /// Widget format: [{"day": 1, "start_time": "06:00", "end_time": "22:00"}, ...]
  List<Map<String, dynamic>> _convertApiBusinessHoursToWidgetFormat(
    List<dynamic> apiBusinessHours,
  ) {
    final Map<String, int> dayNameToNumber = {
      'Monday': 1,
      'Tuesday': 2,
      'Wednesday': 3,
      'Thursday': 4,
      'Friday': 5,
      'Saturday': 6,
      'Sunday': 7,
    };

    final List<Map<String, dynamic>> converted = [];

    for (final dayEntry in apiBusinessHours) {
      if (dayEntry is! Map) continue;

      // Get the day name and time range
      final dayName = dayEntry.keys.first;
      final timeRange = dayEntry[dayName] as String?;

      if (timeRange == null || !dayNameToNumber.containsKey(dayName)) continue;

      // Parse time range like "06:00am - 10:00pm"
      final parts = timeRange.split(' - ');
      if (parts.length != 2) continue;

      final startTime = _convertTo24HourFormat(parts[0].trim());
      final endTime = _convertTo24HourFormat(parts[1].trim());

      if (startTime != null && endTime != null) {
        converted.add({
          'day': dayNameToNumber[dayName]!,
          'start_time': startTime,
          'end_time': endTime,
        });
      }
    }

    return converted;
  }

  /// Convert 12-hour format to 24-hour format
  /// "06:00am" -> "06:00", "10:00pm" -> "22:00"
  String? _convertTo24HourFormat(String time12) {
    try {
      final regex = RegExp(r'(\d{1,2}):(\d{2})(am|pm)', caseSensitive: false);
      final match = regex.firstMatch(time12.toLowerCase());

      if (match == null) return null;

      int hour = int.parse(match.group(1)!);
      final minute = match.group(2)!;
      final period = match.group(3)!;

      if (period == 'pm' && hour != 12) {
        hour += 12;
      } else if (period == 'am' && hour == 12) {
        hour = 0;
      }

      return '${hour.toString().padLeft(2, '0')}:$minute';
    } catch (e) {
      print('❌ Failed to convert time format: $time12 - $e');
      return null;
    }
  }

  void _loadCurrentPreferences() {
    if (widget.currentPreferences != null) {
      final prefs = widget.currentPreferences!;
      setState(() {
        _bookingEnable = prefs['booking_enable'] ?? true;
        _confirmationRequired = prefs['confirmation_required'] ?? true;
        _disableWeekend = prefs['disable_weekend'] ?? false;
        _availableBookingMonths = prefs['available_booking_months'] ?? 1;
        _maxBookingPerDay = prefs['max_booking_per_day'] ?? 5;
        _maxBookingPerTime = prefs['max_booking_per_time'] ?? 3;

        // Handle period_of_each_booking which could be string or int
        final period = prefs['period_of_each_booking'];
        if (period is String) {
          _periodOfEachBooking = period;
        } else if (period is int) {
          _periodOfEachBooking = period.toString();
        } else {
          _periodOfEachBooking = '30';
        }

        // Load business hours
        final businessHours = prefs['business_hours'];
        if (businessHours is List && businessHours.isNotEmpty) {
          // Check if it's in API format or widget format
          if (businessHours.first is Map &&
              businessHours.first.containsKey('day')) {
            // Already in widget format
            _businessHours = businessHours.cast<Map<String, dynamic>>();
          } else {
            // In API format, need conversion
            _businessHours = _convertApiBusinessHoursToWidgetFormat(
              businessHours,
            );
          }
        }
      });
    }
  }

  Future<void> _savePreferences() async {
    if (_businessHours.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please set business hours for at least one day'),
          backgroundColor: AppColors.rejected,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await ShopService.updateShopPreferences(
        shopId: widget.shopId,
        token: widget.token,
        bookingEnable: _bookingEnable,
        confirmationRequired: _confirmationRequired,
        maxBookingPerDay: _maxBookingPerDay,
        periodOfEachBooking: _periodOfEachBooking,
        businessHours: _businessHours,
        disableWeekend: _disableWeekend,
        availableBookingMonths: _availableBookingMonths,
        maxBookingPerTime: _maxBookingPerTime,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Business hours updated successfully!'),
            backgroundColor: AppColors.completed,
          ),
        );
        Navigator.of(context).pop(true); // Return true to indicate success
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
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: const CustomAppBar(title: 'Edit Business Hours'),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Booking Settings
            Text('Booking Settings', style: normalTitleStyle),
            SizedBox(height: 16.h),

            // Enable Booking Toggle
            _buildToggleTile(
              title: 'Enable Online Booking',
              subtitle: 'Allow customers to book appointments online',
              value: _bookingEnable,
              onChanged: (value) => setState(() => _bookingEnable = value),
            ),

            // Confirmation Required Toggle
            _buildToggleTile(
              title: 'Confirmation Required',
              subtitle: 'Require manual confirmation for bookings',
              value: _confirmationRequired,
              onChanged:
                  (value) => setState(() => _confirmationRequired = value),
            ),

            // Disable Weekend Toggle
            _buildToggleTile(
              title: 'Disable Weekends',
              subtitle: 'Disable booking on Saturdays and Sundays',
              value: _disableWeekend,
              onChanged: (value) => setState(() => _disableWeekend = value),
            ),

            SizedBox(height: 24.h),

            // Business Hours Widget
            BusinessHoursWidget(
              initialBusinessHours:
                  _businessHours.isEmpty ? null : _businessHours,
              onBusinessHoursChanged: (hours) {
                setState(() => _businessHours = hours);
              },
            ),

            SizedBox(height: 24.h),

            // Booking Limits
            Text('Booking Limits', style: normalTitleStyle),
            SizedBox(height: 16.h),

            // Available Booking Months
            _buildNumberInput(
              title: 'Available Booking Months',
              subtitle: 'How many months in advance can customers book?',
              value: _availableBookingMonths,
              min: 1,
              max: 12,
              onChanged:
                  (value) => setState(() => _availableBookingMonths = value),
            ),

            // Max Booking Per Day
            _buildNumberInput(
              title: 'Max Bookings Per Day',
              subtitle: 'Maximum number of bookings allowed per day',
              value: _maxBookingPerDay,
              min: 1,
              max: 50,
              onChanged: (value) => setState(() => _maxBookingPerDay = value),
            ),

            // Period of Each Booking
            _buildDropdownInput(
              title: 'Booking Duration',
              subtitle: 'Duration of each booking slot',
              value: _periodOfEachBooking,
              items: ['15', '30', '45', '60', '90', '120'],
              itemLabels: [
                '15 minutes',
                '30 minutes',
                '45 minutes',
                '1 hour',
                '1.5 hours',
                '2 hours',
              ],
              onChanged:
                  (value) => setState(() => _periodOfEachBooking = value!),
            ),

            // Max Booking Per Time Slot
            _buildNumberInput(
              title: 'Max Bookings Per Time Slot',
              subtitle: 'Maximum bookings allowed for each time slot',
              value: _maxBookingPerTime,
              min: 1,
              max: 10,
              onChanged: (value) => setState(() => _maxBookingPerTime = value),
            ),

            SizedBox(height: 40.h),

            // Save Button
            CustomTextButton(
              title: _isLoading ? 'Saving...' : 'Save Business Hours',
              textColor: AppColors.primary,
              onPressed: _isLoading ? null : _savePreferences,
            ),

            SizedBox(height: 20.h),
          ],
        ),
      ),
    );
  }

  Widget _buildToggleTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.textFieldGrey,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: mediumStyle.copyWith(
                    color: AppColors.white,
                    fontSize: 16.sp,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  subtitle,
                  style: smallStyle.copyWith(
                    color: AppColors.greyTextColor,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.primary,
            activeTrackColor: AppColors.greyBorder,
          ),
        ],
      ),
    );
  }

  Widget _buildNumberInput({
    required String title,
    required String subtitle,
    required int value,
    required int min,
    required int max,
    required ValueChanged<int> onChanged,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.textFieldGrey,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: mediumStyle.copyWith(
              color: AppColors.white,
              fontSize: 16.sp,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            subtitle,
            style: smallStyle.copyWith(
              color: AppColors.greyTextColor,
              fontSize: 12.sp,
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              IconButton(
                onPressed: value > min ? () => onChanged(value - 1) : null,
                icon: Icon(
                  Icons.remove,
                  color:
                      value > min ? AppColors.white : AppColors.greyTextColor,
                ),
              ),
              Expanded(
                child: Text(
                  value.toString(),
                  textAlign: TextAlign.center,
                  style: mediumStyle.copyWith(
                    color: AppColors.white,
                    fontSize: 18.sp,
                  ),
                ),
              ),
              IconButton(
                onPressed: value < max ? () => onChanged(value + 1) : null,
                icon: Icon(
                  Icons.add,
                  color:
                      value < max ? AppColors.white : AppColors.greyTextColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownInput({
    required String title,
    required String subtitle,
    required String value,
    required List<String> items,
    required List<String> itemLabels,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.textFieldGrey,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: mediumStyle.copyWith(
              color: AppColors.white,
              fontSize: 16.sp,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            subtitle,
            style: smallStyle.copyWith(
              color: AppColors.greyTextColor,
              fontSize: 12.sp,
            ),
          ),
          SizedBox(height: 12.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: AppColors.greyBorder),
            ),
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              dropdownColor: AppColors.textFieldGrey,
              style: smallStyle.copyWith(
                color: AppColors.white,
                fontSize: 12.sp,
              ),
              underline: SizedBox(),
              items:
                  items.map((item) {
                    final index = items.indexOf(item);
                    return DropdownMenuItem(
                      value: item,
                      child: Text(itemLabels[index]),
                    );
                  }).toList(),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}
