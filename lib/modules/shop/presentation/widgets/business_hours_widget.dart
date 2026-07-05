import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zkutz_barber/core/themes/font_styles.dart';
import 'package:zkutz_barber/core/themes/themes.dart';

class BusinessHoursWidget extends StatefulWidget {
  final Function(List<Map<String, dynamic>>) onBusinessHoursChanged;
  final List<Map<String, dynamic>>? initialBusinessHours;

  const BusinessHoursWidget({
    super.key,
    required this.onBusinessHoursChanged,
    this.initialBusinessHours,
  });

  @override
  State<BusinessHoursWidget> createState() => _BusinessHoursWidgetState();
}

class _BusinessHoursWidgetState extends State<BusinessHoursWidget> {
  final Map<int, bool> _enabledDays = {
    1: true, // Monday
    2: true, // Tuesday
    3: true, // Wednesday
    4: true, // Thursday
    5: true, // Friday
    6: true, // Saturday
    7: false, // Sunday
  };

  final Map<int, TimeOfDay> _startTimes = {
    1: const TimeOfDay(hour: 9, minute: 0),
    2: const TimeOfDay(hour: 9, minute: 0),
    3: const TimeOfDay(hour: 9, minute: 0),
    4: const TimeOfDay(hour: 9, minute: 0),
    5: const TimeOfDay(hour: 9, minute: 0),
    6: const TimeOfDay(hour: 9, minute: 0),
    7: const TimeOfDay(hour: 9, minute: 0),
  };

  final Map<int, TimeOfDay> _endTimes = {
    1: const TimeOfDay(hour: 18, minute: 0),
    2: const TimeOfDay(hour: 18, minute: 0),
    3: const TimeOfDay(hour: 18, minute: 0),
    4: const TimeOfDay(hour: 18, minute: 0),
    5: const TimeOfDay(hour: 18, minute: 0),
    6: const TimeOfDay(hour: 18, minute: 0),
    7: const TimeOfDay(hour: 18, minute: 0),
  };

  final List<String> _dayNames = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  @override
  void initState() {
    super.initState();
    _loadInitialBusinessHours();
    // Schedule notification after the widget is built to avoid setState during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _notifyChanges();
    });
  }

  void _loadInitialBusinessHours() {
    if (widget.initialBusinessHours != null &&
        widget.initialBusinessHours!.isNotEmpty) {
      // Reset all days to disabled first
      for (int i = 1; i <= 7; i++) {
        _enabledDays[i] = false;
      }

      // Load the provided business hours
      for (var hour in widget.initialBusinessHours!) {
        final day = hour['day'] as int;
        final startTime = hour['start_time'] as String;
        final endTime = hour['end_time'] as String;

        _enabledDays[day] = true;
        _startTimes[day] = _parseTime(startTime);
        _endTimes[day] = _parseTime(endTime);
      }
    }
  }

  TimeOfDay _parseTime(String time) {
    final parts = time.split(':');
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String _formatTimeDisplay(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:${time.minute.toString().padLeft(2, '0')} $period';
  }

  void _notifyChanges() {
    final businessHours = <Map<String, dynamic>>[];
    for (int day = 1; day <= 7; day++) {
      if (_enabledDays[day] == true) {
        businessHours.add({
          'day': day,
          'start_time': _formatTime(_startTimes[day]!),
          'end_time': _formatTime(_endTimes[day]!),
        });
      }
    }
    widget.onBusinessHoursChanged(businessHours);
  }

  Future<void> _selectTime(int day, bool isStartTime) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: isStartTime ? _startTimes[day]! : _endTimes[day]!,
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.dark(
              primary: AppColors.primary,
              onPrimary: AppColors.white,
              surface: AppColors.textFieldGrey,
              onSurface: AppColors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isStartTime) {
          _startTimes[day] = picked;
        } else {
          _endTimes[day] = picked;
        }
      });
      _notifyChanges();
    }
  }

  void _toggleDay(int day, bool value) {
    setState(() {
      _enabledDays[day] = value;
    });
    _notifyChanges();
  }

  void _applyToAll() {
    // Find the first enabled day and copy its times to all enabled days
    TimeOfDay? referenceStart;
    TimeOfDay? referenceEnd;

    for (int day = 1; day <= 7; day++) {
      if (_enabledDays[day] == true) {
        referenceStart = _startTimes[day];
        referenceEnd = _endTimes[day];
        break;
      }
    }

    if (referenceStart != null && referenceEnd != null) {
      setState(() {
        for (int day = 1; day <= 7; day++) {
          if (_enabledDays[day] == true) {
            _startTimes[day] = referenceStart!;
            _endTimes[day] = referenceEnd!;
          }
        }
      });
      _notifyChanges();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Times applied to all enabled days'),
          backgroundColor: AppColors.completed,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Business Hours',
              style: normalTitleStyle.copyWith(
                color: AppColors.white,
                fontSize: 14.sp,
              ),
            ),
            TextButton.icon(
              onPressed: _applyToAll,
              icon: Icon(Icons.copy, size: 16.sp, color: AppColors.white),
              label: Text(
                'Apply to All',
                style: smallStyle.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 12.sp,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        Text(
          'Set your operating hours for each day of the week',
          style: smallStyle.copyWith(
            color: AppColors.greyTextColor,
            fontSize: 12.sp,
          ),
        ),
        SizedBox(height: 16.h),
        ...List.generate(7, (index) {
          final day = index + 1;
          return _buildDayRow(day);
        }),
      ],
    );
  }

  Widget _buildDayRow(int day) {
    final isEnabled = _enabledDays[day] ?? false;
    final dayName = _dayNames[day - 1];

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppColors.textFieldGrey,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color:
              isEnabled
                  ? AppColors.primary.withValues(alpha: 0.3)
                  : AppColors.greyBorder,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  dayName,
                  style: mediumStyle.copyWith(
                    color: AppColors.white,
                    fontSize: 16.sp,
                  ),
                ),
              ),
              Switch(
                value: isEnabled,
                onChanged: (value) => _toggleDay(day, value),
                activeThumbColor: AppColors.primary,
                activeTrackColor: AppColors.greyBorder,
              ),
            ],
          ),
          if (isEnabled) ...[
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => _selectTime(day, true),
                    child: Container(
                      padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(color: AppColors.greyBorder),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.access_time,
                            color: AppColors.white,
                            size: 18.sp,
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: Text(
                              _formatTimeDisplay(_startTimes[day]!),
                              style: smallStyle.copyWith(
                                color: AppColors.white,
                                fontSize: 12.sp,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                  child: Text(
                    'to',
                    style: smallStyle.copyWith(
                      color: AppColors.greyTextColor,
                      fontSize: 12.sp,
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _selectTime(day, false),
                    child: Container(
                      padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(color: AppColors.greyBorder),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.access_time,
                            color: AppColors.white,
                            size: 18.sp,
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: Text(
                              _formatTimeDisplay(_endTimes[day]!),
                              style: smallStyle.copyWith(
                                color: AppColors.white,
                                fontSize: 12.sp,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
