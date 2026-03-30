import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:zkutz_barber/core/themes/font_styles.dart';
import 'package:zkutz_barber/core/themes/themes.dart';
import 'package:zkutz_barber/modules/bookings/presentation/pages/completed_booking_details_screen.dart';
import 'package:zkutz_barber/modules/bookings/presentation/pages/upcoming_booking_details_screen.dart';
import 'package:zkutz_barber/modules/bookings/widgets/booking_status.dart';
import 'package:zkutz_barber/modules/bookings/widgets/filter_bottom_sheet.dart';
import 'package:zkutz_barber/modules/home/widgets/request_card.dart';
import 'package:zkutz_barber/shared/services/booking_service.dart';
import 'package:zkutz_barber/shared/services/shop_service.dart';
import 'package:zkutz_barber/shared/services/shared_prefs_service.dart';
import 'package:zkutz_barber/shared/models/booking_model.dart';
import 'package:zkutz_barber/config/logger.dart';

class BookingsContent extends StatefulWidget {
  const BookingsContent({super.key});

  @override
  State<BookingsContent> createState() => _BookingsContentState();
}

class _BookingsContentState extends State<BookingsContent> {
  List<BookingModel> _allBookings = [];
  List<BookingModel> _pendingBookings = [];
  List<BookingModel> _acceptedBookings = [];
  List<BookingModel> _rejectedBookings = [];
  bool _isLoading = false;

  final BookingFilterData _filters = BookingFilterData();
  List<String> _availableServices = [];
  List<String> _availableBarbers = [];

  @override
  void initState() {
    super.initState();
    _fetchAllBookings();
    _fetchServicesAndBarbers();
  }

  void _navigateToBookingDetails(BookingModel booking) {
    if (booking.status == 0) {
      // Pending – maybe we don't have a details screen for pending? Could open upcoming details.
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => UpcomingBookingDetailsScreen(booking: booking),
        ),
      );
    } else if (booking.status == 1) {
      // Accepted/Upcoming
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => UpcomingBookingDetailsScreen(booking: booking),
        ),
      );
    } else if (booking.status == 2) {
      // Rejected/Completed
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => CompletedBookingDetailsScreen(booking: booking),
        ),
      );
    }
  }

  Future<void> _fetchAllBookings() async {
    setState(() => _isLoading = true);
    try {
      final allBookings = await BookingService.getTodaysAllBookings();
      if (mounted) {
        setState(() {
          _allBookings = allBookings;
          _applyFilters();
          _isLoading = false;
        });
      }
      AppLogger.info('Fetched ${allBookings.length} total bookings');
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
      AppLogger.error('Error fetching bookings', e);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            //content: Text('Failed to load bookings: $e'),
            content: Text('Failed to load bookings'),
            backgroundColor: AppColors.rejected,
          ),
        );
      }
    }
  }

  Future<void> _fetchServicesAndBarbers() async {
    try {
      final shopId = SharedPrefsService.getShopId();
      final token = SharedPrefsService.getToken();

      if (shopId == null || token == null) {
        AppLogger.warning(
          'Cannot fetch services and barbers - missing shopId or token',
        );
        return;
      }

      // Fetch services from API
      final servicesData = await ShopService.getAllShopServices(
        shopId: shopId,
        token: token,
      );

      // Fetch barbers from API
      final barbersData = await ShopService.getShopBarbers(
        shopId: shopId,
        token: token,
      );

      if (mounted) {
        setState(() {
          _availableServices =
              servicesData
                  .map((service) => service['service_name']?.toString() ?? '')
                  .where((name) => name.isNotEmpty)
                  .toList()
                ..sort();

          _availableBarbers =
              barbersData
                  .map((barber) => barber['barber_name']?.toString() ?? '')
                  .where((name) => name.isNotEmpty)
                  .toList()
                ..sort();
        });
      }

      AppLogger.info(
        'Fetched ${_availableServices.length} services and ${_availableBarbers.length} barbers for filter',
      );
    } catch (e) {
      AppLogger.error('Error fetching services and barbers for filter', e);
    }
  }

  void _applyFilters() {
    var filtered = _allBookings;

    // Apply service filter
    if (_filters.selectedService != null) {
      filtered =
          filtered
              .where((booking) => booking.service == _filters.selectedService)
              .toList();
    }

    // Apply date filter
    if (_filters.selectedDate != null) {
      filtered =
          filtered.where((booking) {
            final bookingDate = DateTime(
              booking.dateTime.year,
              booking.dateTime.month,
              booking.dateTime.day,
            );
            final filterDate = DateTime(
              _filters.selectedDate!.year,
              _filters.selectedDate!.month,
              _filters.selectedDate!.day,
            );
            return bookingDate == filterDate;
          }).toList();
    }

    // Apply status filter
    if (_filters.selectedStatus != null) {
      filtered =
          filtered
              .where((booking) => booking.status == _filters.selectedStatus)
              .toList();
    }

    // Apply barber filter
    if (_filters.selectedBarber != null) {
      filtered =
          filtered
              .where((booking) => booking.barberName == _filters.selectedBarber)
              .toList();
    }

    // Categorize filtered bookings
    _pendingBookings = filtered.where((b) => b.status == 0).toList();
    _acceptedBookings = filtered.where((b) => b.status == 1).toList();
    _rejectedBookings = filtered.where((b) => b.status == 2).toList();
  }

  Future<void> _showFilterBottomSheet() async {
    final result = await showModalBottomSheet<BookingFilterData>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => FilterBottomSheet(
            initialFilters: _filters,
            availableServices: _availableServices,
            availableBarbers: _availableBarbers,
          ),
    );

    if (result != null && mounted) {
      setState(() {
        _filters.selectedService = result.selectedService;
        _filters.selectedDate = result.selectedDate;
        _filters.selectedStatus = result.selectedStatus;
        _filters.selectedBarber = result.selectedBarber;
        _applyFilters();
      });
    }
  }

  Future<void> _onAcceptBooking(String bookingId, int index) async {
    try {
      final success = await BookingService.acceptBooking(bookingId);
      if (success) {
        // Update booking status in all bookings list
        final booking = _pendingBookings[index];
        final allBookingIndex = _allBookings.indexWhere(
          (b) => b.id == bookingId,
        );
        if (allBookingIndex != -1) {
          _allBookings[allBookingIndex] = booking.copyWith(status: 1);
        }

        if (mounted) {
          setState(() {
            _applyFilters();
          });
        }
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Booking accepted successfully'),
              backgroundColor: AppColors.completed,
            ),
          );
        }
      } else {
        throw Exception('Failed to accept booking');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to accept booking: $e'),
            backgroundColor: AppColors.rejected,
          ),
        );
      }
    }
  }

  Future<void> _onRejectBooking(String bookingId, int index) async {
    try {
      final success = await BookingService.rejectBooking(bookingId);
      if (success) {
        // Update booking status in all bookings list
        final booking = _pendingBookings[index];
        final allBookingIndex = _allBookings.indexWhere(
          (b) => b.id == bookingId,
        );
        if (allBookingIndex != -1) {
          _allBookings[allBookingIndex] = booking.copyWith(status: 2);
        }

        if (mounted) {
          setState(() {
            _applyFilters();
          });
        }
        if (mounted) {
          const SnackBar(
            content: Text('Booking rejected successfully'),
            backgroundColor: AppColors.rejected,
          );
        }
      } else {
        throw Exception('Failed to reject booking');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to reject booking: $e'),
            backgroundColor: AppColors.rejected,
          ),
        );
      }
    }
  }

  String _formatBookingDateTime(DateTime dateTime) {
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

    final day = dateTime.day;
    final month = months[dateTime.month - 1];
    final year = dateTime.year;
    final hour = dateTime.hour;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);

    return '$day $month, $year at $displayHour:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: Padding(
          padding: EdgeInsets.only(
            left: 20.w,
            right: 20.w,
            top: 30.h,
            bottom: 26.h,
          ),
          child: Row(
            children: [
              Text('Bookings', style: mediumStyle.copyWith(fontSize: 18.sp)),
              Spacer(),
              GestureDetector(
                onTap: _showFilterBottomSheet,
                child: Row(
                  children: [
                    Stack(
                      children: [
                        SvgPicture.asset(
                          'assets/icons/filter.svg',
                          width: 20.w,
                          height: 20.h,
                        ),
                        if (_filters.hasActiveFilters)
                          Positioned(
                            right: 0,
                            top: 0,
                            child: Container(
                              width: 8.w,
                              height: 8.h,
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      "Filter",
                      style: mediumStyle.copyWith(fontSize: 16.sp),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: _fetchAllBookings,
        color: AppColors.white,
        backgroundColor: AppColors.primary,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: EdgeInsets.only(
              left: 20.w,
              right: 20.w,
              bottom: 100.h, // Bottom padding for navbar
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 16.h),

                if (_isLoading)
                  Center(
                    child: CircularProgressIndicator(color: AppColors.white),
                  )
                else ...[
                  // Pending Bookings Section
                  if (_pendingBookings.isNotEmpty) ...[
                    Text(
                      'Pending Requests',
                      style: mediumStyle.copyWith(fontSize: 16.sp),
                    ),
                    SizedBox(height: 12.h),
                    ..._pendingBookings.asMap().entries.map((entry) {
                      final index = entry.key;
                      final booking = entry.value;
                      return Padding(
                        padding: EdgeInsets.only(bottom: 12.h),
                        child: GestureDetector(
                          onTap: () => _navigateToBookingDetails(booking),
                          child: RequestCard(
                            clientName: booking.clientName,
                            barberName: booking.barberName ?? 'Unassigned',
                            price: '\$${booking.price.toStringAsFixed(2)}',
                            service: booking.service,
                            dateTime: _formatBookingDateTime(booking.dateTime),
                            onAccept: () => _onAcceptBooking(booking.id, index),
                            onReject: () => _onRejectBooking(booking.id, index),
                          ),
                        ),
                      );
                    }),
                    SizedBox(height: 20.h),
                  ],

                  // Accepted Bookings Section
                  if (_acceptedBookings.isNotEmpty) ...[
                    // Text(
                    //   'Accepted Bookings',
                    //   style: mediumStyle.copyWith(fontSize: 16.sp),
                    // ),
                    // SizedBox(height: 12.h),
                    ..._acceptedBookings.map(
                      (booking) => Padding(
                        padding: EdgeInsets.only(bottom: 12.h),
                        child: BookingStatus(
                          clientName: booking.clientName,
                          barberName: booking.barberName ?? 'Unassigned',
                          service: booking.service,
                          dateTime: _formatBookingDateTime(booking.dateTime),
                          price: '\$${booking.price.toStringAsFixed(2)}',
                          // status: 'Completed',
                          status: booking.status, // Completed
                        ),
                      ),
                    ),
                    SizedBox(height: 20.h),
                  ],

                  // Rejected Bookings Section
                  if (_rejectedBookings.isNotEmpty) ...[
                    Text(
                      'Rejected Bookings',
                      style: mediumStyle.copyWith(fontSize: 16.sp),
                    ),
                    SizedBox(height: 12.h),
                    ..._rejectedBookings.map(
                      (booking) => Padding(
                        padding: EdgeInsets.only(bottom: 12.h),
                        child: BookingStatus(
                          clientName: booking.clientName,
                          barberName: booking.barberName ?? 'Unassigned',
                          service: booking.service,
                          dateTime: _formatBookingDateTime(booking.dateTime),
                          price: '\$${booking.price.toStringAsFixed(2)}',
                          // status: 'Rejected',
                          status: booking.status, // Rejected
                        ),
                      ),
                    ),
                  ],

                  // Empty state
                  if (_pendingBookings.isEmpty &&
                      _acceptedBookings.isEmpty &&
                      _rejectedBookings.isEmpty)
                    Container(
                      padding: EdgeInsets.all(24.w),
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.customCardBackgroundColor,
                        border: Border.all(
                          color: AppColors.greyBorder,
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.event_busy,
                            size: 48.sp,
                            color: AppColors.greyTextColor,
                          ),
                          SizedBox(height: 16.h),
                          Text(
                            'No bookings today',
                            style: mediumStyle.copyWith(
                              fontSize: 16.sp,
                              color: AppColors.white,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            'Booking requests will appear here',
                            style: normalTextStyle.copyWith(
                              fontSize: 14.sp,
                              color: AppColors.greyTextColor,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
