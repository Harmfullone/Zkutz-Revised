import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zkutz_barber/core/themes/font_styles.dart';
import 'package:zkutz_barber/core/themes/themes.dart';
import 'package:zkutz_barber/core/widgets/custom_text_button.dart';

class CustomRoundedDropdown extends StatelessWidget {
  final String text;
  final String placeholder;
  final VoidCallback onTap;
  final IconData icon;

  const CustomRoundedDropdown({
    super.key,
    required this.text,
    required this.placeholder,
    required this.onTap,
    this.icon = Icons.keyboard_arrow_down,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 54.h,
        padding: EdgeInsets.only(
          top: 16.h,
          right: 17.w,
          bottom: 16.h,
          left: 16.w,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFF201F1F),
          borderRadius: BorderRadius.circular(80.r),
          border: Border.all(color: AppColors.greyBorder, width: 1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              text.isNotEmpty ? text : placeholder,
              style: normalTitleStyle.copyWith(
                fontSize: 14.sp,
                color:
                    text.isNotEmpty ? AppColors.white : AppColors.greyTextColor,
              ),
            ),
            Icon(icon, color: AppColors.greyTextColor, size: 20.sp),
          ],
        ),
      ),
    );
  }
}

class BookingFilterData {
  String? selectedService;
  DateTime? selectedDate;
  int? selectedStatus; // 0 = pending, 1 = accepted, 2 = rejected, null = all
  String? selectedBarber;

  BookingFilterData({
    this.selectedService,
    this.selectedDate,
    this.selectedStatus,
    this.selectedBarber,
  });

  BookingFilterData copyWith({
    String? selectedService,
    DateTime? selectedDate,
    int? selectedStatus,
    String? selectedBarber,
    bool clearService = false,
    bool clearDate = false,
    bool clearStatus = false,
    bool clearBarber = false,
  }) {
    return BookingFilterData(
      selectedService:
          clearService ? null : (selectedService ?? this.selectedService),
      selectedDate: clearDate ? null : (selectedDate ?? this.selectedDate),
      selectedStatus:
          clearStatus ? null : (selectedStatus ?? this.selectedStatus),
      selectedBarber:
          clearBarber ? null : (selectedBarber ?? this.selectedBarber),
    );
  }

  bool get hasActiveFilters =>
      selectedService != null ||
      selectedDate != null ||
      selectedStatus != null ||
      selectedBarber != null;

  void clear() {
    selectedService = null;
    selectedDate = null;
    selectedStatus = null;
    selectedBarber = null;
  }
}

class FilterBottomSheet extends StatefulWidget {
  final BookingFilterData initialFilters;
  final List<String> availableServices;
  final List<String> availableBarbers;

  const FilterBottomSheet({
    super.key,
    required this.initialFilters,
    required this.availableServices,
    required this.availableBarbers,
  });

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  late BookingFilterData _filters;

  @override
  void initState() {
    super.initState();
    _filters = BookingFilterData(
      selectedService: widget.initialFilters.selectedService,
      selectedDate: widget.initialFilters.selectedDate,
      selectedStatus: widget.initialFilters.selectedStatus,
      selectedBarber: widget.initialFilters.selectedBarber,
    );
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _filters.selectedDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.dark(
              primary: AppColors.white,
              onPrimary: AppColors.primary,
              surface: AppColors.primary,
              onSurface: AppColors.white,
            ),
            dialogTheme: DialogThemeData(
              backgroundColor: AppColors.customCardBackgroundColor,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _filters.selectedDate) {
      setState(() {
        _filters.selectedDate = picked;
      });
    }
  }

  String _formatDate(DateTime date) {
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
    return '${date.day} ${months[date.month - 1]}, ${date.year}';
  }

  String _getStatusText(int? status) {
    if (status == null) return 'Select Status';
    switch (status) {
      case 0:
        return 'Pending';
      case 1:
        return 'Accepted';
      case 2:
        return 'Rejected';
      default:
        return 'Select Status';
    }
  }

  void _clearFilters() {
    setState(() {
      _filters.clear();
    });
  }

  void _applyFilters() {
    Navigator.pop(context, _filters);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primaryBottomsheetColor,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.r),
          topRight: Radius.circular(20.r),
        ),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Padding(
              padding: EdgeInsets.all(20.w),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Padding(
                      padding: EdgeInsets.only(left: 8.w),
                      child: Icon(
                        Icons.arrow_back_ios,
                        color: AppColors.white,
                        size: 20.sp,
                      ),
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.white.withValues(alpha: 0.01),
                      shape: CircleBorder(
                        side: BorderSide(color: AppColors.greyBorder, width: 1),
                      ),
                      padding: EdgeInsets.zero,

                      minimumSize: Size(40.w, 40.h),
                      alignment: Alignment.center,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Text('Filter', style: mediumStyle.copyWith(fontSize: 18.sp)),
                  const Spacer(),
                  if (_filters.hasActiveFilters)
                    GestureDetector(
                      onTap: _clearFilters,
                      child: Text(
                        'Clear All',
                        style: normalTitleStyle.copyWith(
                          fontSize: 14.sp,
                          color: AppColors.white.withValues(alpha: 0.7),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            Divider(color: AppColors.greyBorder, height: 1),

            // Filter Options
            SingleChildScrollView(
              padding: EdgeInsets.all(20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Service Filter
                  Text(
                    'Service',
                    style: normalTitleStyle.copyWith(
                      fontSize: 14.sp,
                      color: AppColors.white,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  CustomRoundedDropdown(
                    text: _filters.selectedService ?? '',
                    placeholder: 'Select Service',
                    onTap: () => _showServicePicker(),
                  ),

                  SizedBox(height: 20.h),

                  // Date Filter
                  Text(
                    'Date',
                    style: normalTitleStyle.copyWith(
                      fontSize: 14.sp,
                      color: AppColors.white,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  CustomRoundedDropdown(
                    text:
                        _filters.selectedDate != null
                            ? _formatDate(_filters.selectedDate!)
                            : '',
                    placeholder: 'Select Date',
                    onTap: _selectDate,
                    icon: Icons.calendar_today,
                  ),

                  SizedBox(height: 20.h),

                  // Status Filter
                  Text(
                    'Status',
                    style: normalTitleStyle.copyWith(
                      fontSize: 14.sp,
                      color: AppColors.white,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  CustomRoundedDropdown(
                    text:
                        _filters.selectedStatus != null
                            ? _getStatusText(_filters.selectedStatus)
                            : '',
                    placeholder: 'Select Status',
                    onTap: () => _showStatusPicker(),
                  ),

                  SizedBox(height: 20.h),

                  // Barber Filter
                  Text(
                    'Barber',
                    style: normalTitleStyle.copyWith(
                      fontSize: 14.sp,
                      color: AppColors.white,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  CustomRoundedDropdown(
                    text: _filters.selectedBarber ?? '',
                    placeholder: 'Select Barber',
                    onTap: () => _showBarberPicker(),
                  ),

                  SizedBox(height: 30.h),

                  // Apply Button
                  CustomTextButton(title: 'APPLY', onPressed: _applyFilters),

                  SizedBox(height: 20.h),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showServicePicker() {
    if (widget.availableServices.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No services available')));
      return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.customCardBackgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.r),
          topRight: Radius.circular(20.r),
        ),
      ),
      builder:
          (context) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: EdgeInsets.all(20.w),
                  child: Text(
                    'Select Service',
                    style: mediumStyle.copyWith(fontSize: 16.sp),
                  ),
                ),
                Divider(color: AppColors.greyBorder, height: 1),
                ListView.builder(
                  shrinkWrap: true,
                  itemCount: widget.availableServices.length,
                  itemBuilder: (context, index) {
                    final service = widget.availableServices[index];
                    final isSelected = _filters.selectedService == service;
                    return ListTile(
                      title: Text(
                        service,
                        style: normalTitleStyle.copyWith(
                          fontSize: 14.sp,
                          color: AppColors.white,
                        ),
                      ),
                      trailing:
                          isSelected
                              ? Icon(
                                Icons.check,
                                color: AppColors.white,
                                size: 20.sp,
                              )
                              : null,
                      onTap: () {
                        setState(() {
                          _filters.selectedService = service;
                        });
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
                SizedBox(height: 20.h),
              ],
            ),
          ),
    );
  }

  void _showStatusPicker() {
    final statuses = [
      {'value': 0, 'label': 'Pending'},
      {'value': 1, 'label': 'Accepted'},
      {'value': 2, 'label': 'Rejected'},
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.customCardBackgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.r),
          topRight: Radius.circular(20.r),
        ),
      ),
      builder:
          (context) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: EdgeInsets.all(20.w),
                  child: Text(
                    'Select Status',
                    style: mediumStyle.copyWith(fontSize: 16.sp),
                  ),
                ),
                Divider(color: AppColors.greyBorder, height: 1),
                ListView.builder(
                  shrinkWrap: true,
                  itemCount: statuses.length,
                  itemBuilder: (context, index) {
                    final status = statuses[index];
                    final isSelected =
                        _filters.selectedStatus == status['value'];
                    return ListTile(
                      title: Text(
                        status['label'] as String,
                        style: normalTitleStyle.copyWith(
                          fontSize: 14.sp,
                          color: AppColors.white,
                        ),
                      ),
                      trailing:
                          isSelected
                              ? Icon(
                                Icons.check,
                                color: AppColors.white,
                                size: 20.sp,
                              )
                              : null,
                      onTap: () {
                        setState(() {
                          _filters.selectedStatus = status['value'] as int;
                        });
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
                SizedBox(height: 20.h),
              ],
            ),
          ),
    );
  }

  void _showBarberPicker() {
    if (widget.availableBarbers.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No barbers available')));
      return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.customCardBackgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.r),
          topRight: Radius.circular(20.r),
        ),
      ),
      builder:
          (context) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: EdgeInsets.all(20.w),
                  child: Text(
                    'Select Barber',
                    style: mediumStyle.copyWith(fontSize: 16.sp),
                  ),
                ),
                Divider(color: AppColors.greyBorder, height: 1),
                ListView.builder(
                  shrinkWrap: true,
                  itemCount: widget.availableBarbers.length,
                  itemBuilder: (context, index) {
                    final barber = widget.availableBarbers[index];
                    final isSelected = _filters.selectedBarber == barber;
                    return ListTile(
                      title: Text(
                        barber,
                        style: normalTitleStyle.copyWith(
                          fontSize: 14.sp,
                          color: AppColors.white,
                        ),
                      ),
                      trailing:
                          isSelected
                              ? Icon(
                                Icons.check,
                                color: AppColors.white,
                                size: 20.sp,
                              )
                              : null,
                      onTap: () {
                        setState(() {
                          _filters.selectedBarber = barber;
                        });
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
                SizedBox(height: 20.h),
              ],
            ),
          ),
    );
  }
}
