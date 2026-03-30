import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:zkutz_customer/core/themes/app_colors.dart';
import 'package:zkutz_customer/core/themes/font_styles.dart';
import 'package:zkutz_customer/shared/models/shop_model.dart';
import 'package:zkutz_customer/modules/barber_details/bloc/barber_details_bloc.dart';
import 'package:zkutz_customer/config/injection.dart';
import 'package:zkutz_customer/modules/bookings/data/booking_repo.dart';
import 'package:zkutz_customer/shared/services/shared_prefs_service.dart';
import 'package:zkutz_customer/config/logger.dart';

class ServiceOption {
  final String name;
  final double price;
  final String duration;
  final String image;

  ServiceOption({
    required this.name,
    required this.price,
    required this.duration,
    required this.image,
  });
}

class BookAppointmentScreen extends StatelessWidget {
  final Shop shop;
  final String? selectedServiceName;
  final double? selectedServicePrice;

  const BookAppointmentScreen({
    super.key,
    required this.shop,
    this.selectedServiceName,
    this.selectedServicePrice,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          sl<BarberDetailsBloc>()..add(LoadShopServices(shopId: shop.id)),
      child: BookAppointmentView(
        shop: shop,
        selectedServiceName: selectedServiceName,
        selectedServicePrice: selectedServicePrice,
      ),
    );
  }
}

class BookAppointmentView extends StatefulWidget {
  final Shop shop;
  final String? selectedServiceName;
  final double? selectedServicePrice;

  const BookAppointmentView({
    super.key,
    required this.shop,
    this.selectedServiceName,
    this.selectedServicePrice,
  });

  @override
  State<BookAppointmentView> createState() => _BookAppointmentViewState();
}

class _BookAppointmentViewState extends State<BookAppointmentView> {
  DateTime selectedDate = DateTime.now();
  Set<String> selectedServiceIds =
      <String>{}; // Changed to track multiple service IDs
  String? selectedTimeSlot;
  bool isBooking = false;

  final List<ServiceOption> services = [
    ServiceOption(
      name: 'Hair Cut',
      price: 30.0,
      duration: '25min',
      image: 'assets/images/barber.jpg',
    ),
    ServiceOption(
      name: 'Kids Cut',
      price: 20.0,
      duration: '15min',
      image: 'assets/images/barber.jpg',
    ),
    ServiceOption(
      name: 'Hair Spa',
      price: 100.0,
      duration: '45min',
      image: 'assets/images/barber.jpg',
    ),
    ServiceOption(
      name: 'Hair Color',
      price: 130.0,
      duration: '60min',
      image: 'assets/images/barber.jpg',
    ),
  ];

  final List<String> timeSlots = [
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
  ];

  @override
  void initState() {
    super.initState();
    // If a service was pre-selected, we'll handle it in the BlocBuilder
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDateSection(),
                  SizedBox(height: 24.h),
                  _buildServiceSection(),
                  SizedBox(height: 12.h),
                  _buildTimeSection(),

                  _buildBookButton(),
                  SizedBox(height: 60.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 320.h,
      pinned: true,
      backgroundColor: AppColors.primary,
      leadingWidth: 60,
      leading: Container(
        height: 44.h,
        width: 44.h,
        margin: EdgeInsets.all(8.w),
        decoration: BoxDecoration(
          color: AppColors.customCardBackgroundColor,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.greyBorder),
        ),
        child: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.white,
            size: 20.sp,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      title: Text(
        "Book Appointment",
        style: mediumStyle.copyWith(fontSize: 18.sp, color: AppColors.white),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/images/barber.jpg'),
              fit: BoxFit.cover,
            ),
          ),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  AppColors.primary.withValues(alpha: 0.7),
                ],
              ),
            ),
            child: Padding(
              padding: EdgeInsets.only(bottom: 20.h, left: 16.w, right: 16.w),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.shop.name,
                    style: titleStyle.copyWith(fontSize: 24.sp),
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    children: [
                      SvgPicture.asset(
                        "assets/icons/pin_filled.svg",
                        color: AppColors.white,
                        width: 16.w,
                        height: 16.h,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        widget.shop.address ?? 'Location',
                        style: smallStyle.copyWith(fontSize: 12.sp),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDateSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Select Date', style: mediumStyle.copyWith(fontSize: 18.sp)),
        SizedBox(height: 12.h),

        Column(
          children: [
            // Month/Year header with navigation
            Container(
              padding: EdgeInsets.symmetric(vertical: 4.h),
              decoration: BoxDecoration(
                color: AppColors.customCardBackgroundColor,
                borderRadius: BorderRadius.circular(25.r),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () {
                      setState(() {
                        selectedDate = DateTime(
                          selectedDate.year,
                          selectedDate.month - 1,
                          1,
                        );
                      });
                    },
                    icon: Icon(
                      Icons.arrow_back_ios,
                      color: AppColors.white,
                      size: 16.sp,
                    ),
                  ),
                  Text(
                    _getMonthYear(selectedDate),
                    style: normalTitleStyle.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        selectedDate = DateTime(
                          selectedDate.year,
                          selectedDate.month + 1,
                          1,
                        );
                      });
                    },
                    icon: Icon(
                      Icons.arrow_forward_ios,
                      color: AppColors.white,
                      size: 16.sp,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16.h),
            // Days of week header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
                  .map(
                    (day) => SizedBox(
                      width: 40.w,
                      child: Center(
                        child: Text(
                          day,
                          style: smallStyle.copyWith(
                            color: AppColors.greyTextColor,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            SizedBox(height: 6.h),
            // Calendar grid
            _buildCalendarGrid(),
          ],
        ),
      ],
    );
  }

  Widget _buildCalendarGrid() {
    final now = DateTime.now();
    final firstDayOfMonth = DateTime(selectedDate.year, selectedDate.month, 1);
    final lastDayOfMonth = DateTime(
      selectedDate.year,
      selectedDate.month + 1,
      0,
    );
    final firstDayWeekday = firstDayOfMonth.weekday % 7; // Sunday = 0
    final daysInMonth = lastDayOfMonth.day;

    List<Widget> dayWidgets = [];

    // Add empty spaces for days before the first day of the month
    for (int i = 0; i < firstDayWeekday; i++) {
      dayWidgets.add(SizedBox(width: 40.w, height: 40.h));
    }

    // Add days of the month
    for (int day = 1; day <= daysInMonth; day++) {
      final date = DateTime(selectedDate.year, selectedDate.month, day);
      final isToday =
          date.day == now.day &&
          date.month == now.month &&
          date.year == now.year;
      final isSelected =
          date.day == selectedDate.day &&
          date.month == selectedDate.month &&
          date.year == selectedDate.year;
      final isPastDate = date.isBefore(DateTime(now.year, now.month, now.day));

      dayWidgets.add(
        GestureDetector(
          onTap: isPastDate
              ? null
              : () {
                  setState(() {
                    selectedDate = date;
                  });
                },
          child: Container(
            width: 40.w,
            height: 40.h,
            margin: EdgeInsets.all(2.w),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.white
                  : isToday
                  ? AppColors.white.withValues(alpha: 0.2)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(30.r),
              border: isToday && !isSelected
                  ? Border.all(color: AppColors.white, width: 1)
                  : null,
            ),
            child: Center(
              child: Text(
                day.toString().padLeft(2, '0'),
                style: normalTextStyle.copyWith(
                  color: isPastDate
                      ? AppColors.greyTextColor.withValues(alpha: 0.5)
                      : isSelected
                      ? AppColors.primary
                      : AppColors.white,
                  fontSize: 14.sp,
                  fontWeight: isSelected || isToday
                      ? FontWeight.w600
                      : FontWeight.w400,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: 310.h,
      child: GridView.count(
        shrinkWrap: true,
        physics: NeverScrollableScrollPhysics(),
        crossAxisCount: 7,
        children: dayWidgets,
      ),
    );
  }

  String _getMonthYear(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[date.month - 1]} ${date.year}';
  }

  Widget _buildServiceSection() {
    return BlocBuilder<BarberDetailsBloc, BarberDetailsState>(
      builder: (context, state) {
        List<Service> availableServices = [];

        if (state is BarberDetailsLoaded) {
          availableServices = state.services;

          // If a service was pre-selected and services are loaded, select it
          if (widget.selectedServiceName != null &&
              selectedServiceIds.isEmpty) {
            for (var service in availableServices) {
              if (service.name.toLowerCase().contains(
                widget.selectedServiceName!.toLowerCase(),
              )) {
                selectedServiceIds.add(service.id);
                break;
              }
            }
          }
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Choose Service${selectedServiceIds.length > 1 ? 's' : ''}',
              style: mediumStyle.copyWith(fontSize: 18.sp),
            ),
            if (selectedServiceIds.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(top: 4.h),
                child: Text(
                  '${selectedServiceIds.length} service${selectedServiceIds.length > 1 ? 's' : ''} selected',
                  style: normalTextStyle.copyWith(
                    fontSize: 12.sp,
                    color: AppColors.greyTextColor,
                  ),
                ),
              ),
            SizedBox(height: 12.h),

            if (state is BarberDetailsLoaded && state.isLoadingServices)
              const Center(
                child: CircularProgressIndicator(color: AppColors.white),
              )
            else if (availableServices.isEmpty)
              _buildFallbackServices()
            else
              _buildServiceGrid(availableServices),
          ],
        );
      },
    );
  }

  Widget _buildServiceGrid(List<Service> availableServices) {
    return SizedBox(
      height: 140.h,
      child: ListView.builder(
        shrinkWrap: true,
        scrollDirection: Axis.horizontal,
        itemCount: availableServices.length,
        itemBuilder: (context, index) {
          final service = availableServices[index];
          final isSelected = selectedServiceIds.contains(service.id);

          return Padding(
            padding: EdgeInsets.only(right: 18.w),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  if (isSelected) {
                    selectedServiceIds.remove(service.id);
                  } else {
                    selectedServiceIds.add(service.id);
                  }
                });
              },
              child: Column(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    height: 65.h,
                    width: 65.h,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: isSelected
                            ? AppColors.white
                            : AppColors.greyBorder,
                        width: 5,
                      ),
                      shape: BoxShape.circle,
                      image:
                          service.images != null && service.images!.isNotEmpty
                          ? DecorationImage(
                              image: NetworkImage(service.images!.first),
                              fit: BoxFit.cover,
                            )
                          : const DecorationImage(
                              image: AssetImage("assets/images/barber.jpg"),
                              fit: BoxFit.cover,
                            ),
                    ),
                    child: isSelected
                        ? Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.white.withValues(alpha: 0.9),
                            ),
                            child: const Icon(
                              Icons.check,
                              color: AppColors.primary,
                              size: 30,
                            ),
                          )
                        : null,
                  ),
                  SizedBox(height: 8.h),
                  SizedBox(
                    width: 65.w,
                    child: Text(
                      service.name,
                      style: normalTextStyle.copyWith(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    "\$${service.price.toStringAsFixed(0)}",
                    style: normalTextStyle.copyWith(fontSize: 12.sp),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFallbackServices() {
    return SizedBox(
      height: 140.h,
      child: ListView.builder(
        shrinkWrap: true,
        scrollDirection: Axis.horizontal,
        itemCount: services.length,
        itemBuilder: (context, index) {
          final service = services[index];
          final isSelected = selectedServiceIds.contains(
            index.toString(),
          ); // Fallback ID

          return Padding(
            padding: EdgeInsets.only(right: 18.w),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  final serviceId = index.toString();
                  if (isSelected) {
                    selectedServiceIds.remove(serviceId);
                  } else {
                    selectedServiceIds.add(serviceId);
                  }
                });
              },
              child: Column(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    height: 65.h,
                    width: 65.h,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: isSelected
                            ? AppColors.white
                            : AppColors.greyBorder,
                        width: 5,
                      ),
                      shape: BoxShape.circle,
                      image: const DecorationImage(
                        image: AssetImage("assets/images/barber.jpg"),
                        fit: BoxFit.cover,
                      ),
                    ),
                    child: isSelected
                        ? Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.white.withValues(alpha: 0.9),
                            ),
                            child: const Icon(
                              Icons.check,
                              color: AppColors.primary,
                              size: 30,
                            ),
                          )
                        : null,
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    service.name,
                    style: normalTextStyle.copyWith(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    "\$${service.price.toStringAsFixed(0)}",
                    style: normalTextStyle.copyWith(fontSize: 12.sp),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTimeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Available Time',
          style: normalTextStyle.copyWith(fontSize: 16.sp),
        ),

        GridView.builder(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            crossAxisSpacing: 12.w,
            mainAxisSpacing: 12.h,
            mainAxisExtent: 40.h,
          ),
          itemCount: timeSlots.length,
          itemBuilder: (context, index) {
            final timeSlot = timeSlots[index];
            final isSelected = selectedTimeSlot == timeSlot;

            return GestureDetector(
              onTap: () {
                setState(() {
                  selectedTimeSlot = timeSlot;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.white
                      : AppColors.customCardBackgroundColor,
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(
                    color: isSelected ? AppColors.white : AppColors.greyBorder,
                  ),
                ),
                child: Center(
                  child: Text(
                    timeSlot,
                    style: normalTextStyle.copyWith(
                      color: isSelected ? AppColors.primary : AppColors.white,
                      fontSize: 12.sp,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w400,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildBookButton() {
    final canBook = selectedTimeSlot != null && selectedServiceIds.isNotEmpty;
    double totalPrice = _calculateTotalPrice();

    return Column(
      children: [
        if (selectedServiceIds.isNotEmpty)
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(16.w),
            margin: EdgeInsets.only(bottom: 16.h),
            decoration: BoxDecoration(
              color: AppColors.customCardBackgroundColor,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Selected Services:',
                  style: normalTitleStyle.copyWith(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 8.h),
                ..._getSelectedServicesDetails(),
                Divider(color: AppColors.greyBorder, height: 16.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total:',
                      style: normalTitleStyle.copyWith(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '\$${totalPrice.toStringAsFixed(2)}',
                      style: normalTitleStyle.copyWith(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.white,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

        GestureDetector(
          onTap: canBook && !isBooking ? _bookAppointment : null,
          child: Container(
            width: double.infinity,
            height: 50.h,
            decoration: BoxDecoration(
              color: canBook && !isBooking
                  ? AppColors.white
                  : AppColors.customCardBackgroundColor,
              borderRadius: BorderRadius.circular(25.r),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isBooking)
                  SizedBox(
                    width: 20.w,
                    height: 20.h,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: canBook ? AppColors.primary : AppColors.white,
                    ),
                  )
                else ...[
                  Text(
                    'Book Now',
                    style: mediumStyle.copyWith(
                      color: canBook ? AppColors.primary : AppColors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: 6.w),
                  SvgPicture.asset(
                    'assets/icons/book.svg',
                    color: canBook ? AppColors.primary : AppColors.white,
                    width: 18.w,
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  double _calculateTotalPrice() {
    double total = 0.0;
    final state = context.read<BarberDetailsBloc>().state;

    if (state is BarberDetailsLoaded) {
      for (String serviceId in selectedServiceIds) {
        final service = state.services.firstWhere(
          (s) => s.id == serviceId,
          orElse: () => Service(id: '', name: '', price: 0.0),
        );
        total += service.price;
      }
    } else {
      // Fallback to mock services
      for (String serviceId in selectedServiceIds) {
        final index = int.tryParse(serviceId);
        if (index != null && index < services.length) {
          total += services[index].price;
        }
      }
    }

    return total;
  }

  List<Widget> _getSelectedServicesDetails() {
    List<Widget> details = [];
    final state = context.read<BarberDetailsBloc>().state;

    if (state is BarberDetailsLoaded) {
      for (String serviceId in selectedServiceIds) {
        final service = state.services.firstWhere(
          (s) => s.id == serviceId,
          orElse: () => Service(id: '', name: 'Unknown', price: 0.0),
        );
        details.add(
          Padding(
            padding: EdgeInsets.only(bottom: 4.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    '• ${service.name}',
                    style: normalTextStyle.copyWith(fontSize: 12.sp),
                  ),
                ),
                Text(
                  '\$${service.price.toStringAsFixed(2)}',
                  style: normalTextStyle.copyWith(fontSize: 12.sp),
                ),
              ],
            ),
          ),
        );
      }
    } else {
      // Fallback to mock services
      for (String serviceId in selectedServiceIds) {
        final index = int.tryParse(serviceId);
        if (index != null && index < services.length) {
          final service = services[index];
          details.add(
            Padding(
              padding: EdgeInsets.only(bottom: 4.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '• ${service.name}',
                      style: normalTextStyle.copyWith(fontSize: 12.sp),
                    ),
                  ),
                  Text(
                    '\$${service.price.toStringAsFixed(2)}',
                    style: normalTextStyle.copyWith(fontSize: 12.sp),
                  ),
                ],
              ),
            ),
          );
        }
      }
    }

    return details;
  }

  void _bookAppointment() async {
    if (selectedServiceIds.isEmpty || selectedTimeSlot == null) return;

    setState(() {
      isBooking = true;
    });

    try {
      final user = SharedPrefsService.getUser();
      AppLogger.info(
        'Booking with user ID: ${user?.id}, token: ${user?.token}',
      );
      final token = SharedPrefsService.getToken();

      if (user?.id == null || token == null) {
        throw Exception('User not authenticated');
      }

      final bookingRepo = BookingRepo();
      final totalPrice = _calculateTotalPrice();

      // Format date as YYYY-MM-DD
      final formattedDate =
          '${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}';

      final result = await bookingRepo.createBooking(
        shopId: widget.shop.id,
        serviceIds: selectedServiceIds.toList(),
        date: formattedDate,
        time: '$selectedTimeSlot:00',
        userId: user!.id!,
        totalPrice: totalPrice,
        token: token,
      );

      setState(() {
        isBooking = false;
      });

      // Show success dialog with booking details
      if (mounted) {
        _showBookingSuccessDialog(result);
      }
    } catch (e) {
      setState(() {
        isBooking = false;
      });

      AppLogger.error('Booking failed', e);

      if (mounted) {
        _showBookingErrorDialog(e.toString());
      }
    }
  }

  void _showBookingSuccessDialog(Map<String, dynamic> bookingResult) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.customCardBackgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: Text(
          'Booking Confirmed!',
          style: normalTitleStyle.copyWith(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              bookingResult['message'] ??
                  'Your appointment has been booked successfully.',
              style: normalTextStyle.copyWith(
                color: AppColors.greyTextColor,
                fontSize: 14.sp,
              ),
            ),
            SizedBox(height: 16.h),
            if (bookingResult['booking_id'] != null) ...[
              Text(
                'Booking ID: ${bookingResult['booking_id']}',
                style: normalTextStyle.copyWith(fontSize: 12.sp),
              ),
              SizedBox(height: 4.h),
            ],
            Text(
              'Details:',
              style: normalTitleStyle.copyWith(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 8.h),
            ...(_getSelectedServicesForDialog()),
            Text(
              '• Date: ${_formatDate(selectedDate)}',
              style: normalTextStyle.copyWith(fontSize: 12.sp),
            ),
            Text(
              '• Time: $selectedTimeSlot',
              style: normalTextStyle.copyWith(fontSize: 12.sp),
            ),
            Text(
              '• Total: \$${_calculateTotalPrice().toStringAsFixed(2)}',
              style: normalTextStyle.copyWith(fontSize: 12.sp),
            ),
            if (bookingResult['amount'] != null) ...[
              SizedBox(height: 8.h),
              Text(
                'Payment Required: ${bookingResult['currency'] ?? 'INR'} ${bookingResult['amount']}',
                style: normalTextStyle.copyWith(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.white,
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // Close dialog
              Navigator.of(context).pop(); // Go back to previous screen
            },
            child: Text(
              'OK',
              style: normalTitleStyle.copyWith(
                color: AppColors.white,
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showBookingErrorDialog(String error) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.customCardBackgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: Text(
          'Booking Failed',
          style: normalTitleStyle.copyWith(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: Colors.red,
          ),
        ),
        content: Text(
          'Sorry, we couldn\'t process your booking. Please try again later.\n\nError: $error',
          style: normalTextStyle.copyWith(
            color: AppColors.greyTextColor,
            fontSize: 14.sp,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'OK',
              style: normalTitleStyle.copyWith(
                color: AppColors.white,
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _getSelectedServicesForDialog() {
    List<Widget> services = [];
    final state = context.read<BarberDetailsBloc>().state;

    if (state is BarberDetailsLoaded) {
      for (String serviceId in selectedServiceIds) {
        final service = state.services.firstWhere(
          (s) => s.id == serviceId,
          orElse: () => Service(id: '', name: 'Unknown Service', price: 0.0),
        );
        services.add(
          Text(
            '• Service: ${service.name}',
            style: normalTextStyle.copyWith(fontSize: 12.sp),
          ),
        );
      }
    } else {
      // Fallback for mock services
      for (String serviceId in selectedServiceIds) {
        final index = int.tryParse(serviceId);
        if (index != null && index < this.services.length) {
          services.add(
            Text(
              '• Service: ${this.services[index].name}',
              style: normalTextStyle.copyWith(fontSize: 12.sp),
            ),
          );
        }
      }
    }

    return services;
  }

  String _formatDate(DateTime date) {
    const months = [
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
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}
