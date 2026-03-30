import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:page_transition/page_transition.dart';
import 'package:zkutz_barber/core/themes/font_styles.dart';
import 'package:zkutz_barber/core/themes/themes.dart';
import 'package:zkutz_barber/modules/home/presentation/pages/notifications_screen.dart';
import 'package:zkutz_barber/modules/home/presentation/pages/search_screen.dart';
import 'package:zkutz_barber/modules/home/widgets/bottom_navbar.dart';
import 'package:zkutz_barber/modules/home/widgets/greet_widget.dart';
import 'package:zkutz_barber/modules/home/widgets/request_card.dart';
import 'package:zkutz_barber/core/navigation/navigation_helper.dart';
import 'package:zkutz_barber/shared/services/shared_prefs_service.dart';
import 'package:zkutz_barber/shared/services/booking_service.dart';
import 'package:zkutz_barber/shared/services/shop_service.dart';
import 'package:zkutz_barber/shared/models/booking_model.dart';
import 'package:zkutz_barber/config/logger.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;
  bool _isAppBarExpanded = true;
  String? _firstName;
  List<BookingModel> _bookings = [];
  bool _isLoadingBookings = false;
  double _totalEarnings = 0.0;
  bool _isLoadingEarnings = false;

  // void _showNotifications() {
  //   // No API available – show a placeholder dialog
  //   showDialog(
  //     context: context,
  //     builder:
  //         (ctx) => AlertDialog(
  //           backgroundColor: AppColors.primary,
  //           title: Text('Notifications', style: mediumStyle),
  //           content: Text(
  //             'Notifications feature coming soon!',
  //             style: normalTextStyle,
  //           ),
  //           actions: [
  //             TextButton(
  //               onPressed: () => Navigator.pop(ctx),
  //               child: Text('OK', style: normalTitleStyle),
  //             ),
  //           ],
  //         ),
  //   );
  // }

  void _openNotifications() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const NotificationsScreen()),
    );
  }

  @override
  void initState() {
    super.initState();
    final user = SharedPrefsService.getUser();
    _firstName = user?.firstName;
    _fetchTodaysBookings();
    _fetchTodaysEarnings();
  }

  Future<void> _fetchTodaysEarnings() async {
    setState(() => _isLoadingEarnings = true);
    try {
      // Get shop ID from SharedPrefs
      final shopId = SharedPrefsService.getShopId();
      if (shopId == null || shopId.isEmpty) {
        AppLogger.info('No shop ID found, skipping earnings fetch');
        setState(() {
          _totalEarnings = 0.0;
          _isLoadingEarnings = false;
        });
        return;
      }

      // Get auth token
      final token = SharedPrefsService.getToken();
      if (token == null || token.isEmpty) {
        AppLogger.error('No auth token found for earnings fetch');
        setState(() {
          _totalEarnings = 0.0;
          _isLoadingEarnings = false;
        });
        return;
      }

      final earnings = await ShopService.getTodaysEarnings(
        shopId: shopId,
        token: token,
      );

      setState(() {
        _totalEarnings = earnings;
        _isLoadingEarnings = false;
      });

      AppLogger.info('Fetched today\'s earnings: \$$earnings');
    } catch (e) {
      setState(() => _isLoadingEarnings = false);
      AppLogger.error('Error fetching earnings', e);
      // Optionally show error to user
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load earnings: $e'),
            backgroundColor: AppColors.rejected,
          ),
        );
      }
    }
  }

  Future<void> _fetchTodaysBookings() async {
    setState(() => _isLoadingBookings = true);
    try {
      final bookings = await BookingService.getTodaysPendingBookings();
      setState(() {
        _bookings = bookings;
        _isLoadingBookings = false;
      });
      AppLogger.info('Fetched ${bookings.length} pending bookings');
    } catch (e) {
      setState(() => _isLoadingBookings = false);
      AppLogger.error('Error fetching bookings', e);
      // Show error message to user
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load bookings: $e'),
            backgroundColor: AppColors.rejected,
          ),
        );
      }
    }
  }

  Future<void> _onAcceptBooking(String bookingId, int index) async {
    try {
      final success = await BookingService.acceptBooking(bookingId);
      if (success) {
        setState(() {
          _bookings.removeAt(index);
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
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
        setState(() {
          _bookings.removeAt(index);
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Booking rejected successfully'),
              backgroundColor: AppColors.rejected,
            ),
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
      body: NotificationListener<ScrollNotification>(
        onNotification: (ScrollNotification scrollInfo) {
          // Check if the app bar is expanded or collapsed
          if (scrollInfo is ScrollUpdateNotification) {
            final double offset = scrollInfo.metrics.pixels;
            final double maxExtent =
                180.h - 80.h; // expandedHeight - toolbarHeight

            bool isExpanded =
                offset <
                maxExtent * 0.5; // Consider expanded if less than 50% scrolled

            if (isExpanded != _isAppBarExpanded) {
              setState(() {
                _isAppBarExpanded = isExpanded;
              });
            }
          }
          return false;
        },
        child: RefreshIndicator(
          onRefresh: () async {
            await Future.wait([_fetchTodaysBookings(), _fetchTodaysEarnings()]);
          },
          color: AppColors.white,
          backgroundColor: AppColors.primary,
          child: CustomScrollView(
            slivers: [
              SliverAppBar(
                backgroundColor: AppColors.primary,
                elevation: 0,
                floating: false,
                pinned: true,
                toolbarHeight: 100,
                // Always visible content in the app bar
                title: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(height: 30.h),
                        const WelcomeGreetingWidget(),
                        SizedBox(height: 4.h),
                        Text(
                          _firstName ?? '',
                          style: mediumStyle.copyWith(fontSize: 18.sp),
                        ),
                        // SizedBox(height: 10.h),
                      ],
                    ),
                    GestureDetector(
                      onTap: _openNotifications,
                      child: Container(
                        alignment: Alignment.center,
                        width: 48.w,
                        height: 48.w,
                        padding: EdgeInsets.symmetric(horizontal: 12.w),
                        decoration: ShapeDecoration(
                          color: const Color(0xFF201F1F),
                          shape: RoundedRectangleBorder(
                            side: BorderSide(
                              width: 1,
                              color: AppColors.greyBorder,
                            ),
                            borderRadius: BorderRadius.circular(80.r),
                          ),
                        ),
                        child: SvgPicture.asset(
                          "assets/icons/notification.svg",
                          width: 20.w,
                          height: 20.h,
                        ),
                      ),
                    ),
                  ],
                ),
                titleSpacing: 16.w,
              ),
              // Total Earning and Booking Complete Boxes
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Row(
                    children: [
                      // Total Earning Box
                      Expanded(
                        child: Container(
                          width: 158.w,
                          height: 168.h,
                          decoration: BoxDecoration(
                            color: const Color(0xFF201F1F),
                            border: Border.all(
                              color: AppColors.greyBorder,
                              width: 1,
                            ),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          padding: EdgeInsets.all(16.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                height: 64.h,
                                width: 64.w,
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(32.r),
                                ),
                                child: Center(
                                  child: SvgPicture.asset(
                                    "assets/icons/earning.svg",
                                    height: 34.h,
                                    width: 34.w,
                                  ),
                                ),
                              ),

                              Text(
                                "Total Earnings",
                                style: normalTextStyle.copyWith(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                              _isLoadingEarnings
                                  ? CircularProgressIndicator(
                                    color: AppColors.white,
                                    strokeWidth: 2,
                                  )
                                  : Text(
                                    "\$${_totalEarnings.toStringAsFixed(2)}",
                                    style: mediumStyle.copyWith(
                                      color: AppColors.white,
                                    ),
                                  ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      // Booking Complete Box
                      Expanded(
                        child: Container(
                          width: 158.w,
                          height: 168.h,
                          decoration: BoxDecoration(
                            color: const Color(0xFF201F1F),
                            border: Border.all(
                              color: AppColors.greyBorder,
                              width: 1,
                            ),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          padding: EdgeInsets.all(16.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                height: 64.h,
                                width: 64.w,
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(32.r),
                                ),
                                child: Center(
                                  child: SvgPicture.asset(
                                    "assets/icons/completed.svg",
                                    height: 34.h,
                                    width: 34.w,
                                  ),
                                ),
                              ),

                              FittedBox(
                                child: Text(
                                  "Bookings Completed",
                                  style: normalTextStyle.copyWith(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              Text(
                                "0",
                                style: mediumStyle,
                              ), // TODO: Implement completed bookings API
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Nearby Barber Shops Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(
                    left: 16.w,
                    right: 16.w,
                    top: 20.h,
                    bottom: 10.h,
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "New Requests",
                            style: smallStyle.copyWith(fontSize: 16.sp),
                          ),
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                PageTransition(
                                  type: PageTransitionType.rightToLeft,
                                  child: const SearchScreen(),
                                ),
                              );
                            },
                            child: Text(
                              "See All",
                              style: smallStyle.copyWith(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Nearby Barber Shops List
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    if (_isLoadingBookings) {
                      return Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 4.h,
                        ),
                        child: Container(
                          height: 150.h,
                          padding: EdgeInsets.all(16.w),
                          decoration: BoxDecoration(
                            color: AppColors.customCardBackgroundColor,
                            border: Border.all(
                              color: AppColors.greyBorder,
                              width: 1,
                            ),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: AppColors.white,
                            ),
                          ),
                        ),
                      );
                    }

                    if (_bookings.isEmpty) {
                      return Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 20.h,
                        ),
                        child: Container(
                          padding: EdgeInsets.all(24.w),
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
                                'No new requests today',
                                style: mediumStyle.copyWith(
                                  fontSize: 16.sp,
                                  color: AppColors.white,
                                ),
                              ),
                              SizedBox(height: 8.h),
                              Text(
                                'New booking requests will appear here',
                                style: normalTextStyle.copyWith(
                                  fontSize: 14.sp,
                                  color: AppColors.greyTextColor,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    final booking = _bookings[index];
                    return Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 4.h,
                      ),
                      child: RequestCard(
                        clientName: booking.clientName,
                        barberName: booking.barberName ?? 'Unassigned',
                        price: '\$${booking.price.toStringAsFixed(2)}',
                        service: booking.service,
                        dateTime: _formatBookingDateTime(booking.dateTime),
                        onAccept: () => _onAcceptBooking(booking.id, index),
                        onReject: () => _onRejectBooking(booking.id, index),
                      ),
                    );
                  },
                  childCount:
                      _isLoadingBookings
                          ? 1
                          : (_bookings.isEmpty ? 1 : _bookings.length),
                ),
              ),

              SliverToBoxAdapter(
                child: SizedBox(height: 100.h), // Add space at the bottom
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: FloatingBottomNavBar(
        currentIndex: _index,
        onTap: (int index) {
          setState(() {
            _index = index;
            // Navigate to the corresponding screen based on index
            if (index == 0) {
              // Stay on home
            } else if (index == 1) {
              // Navigate to bookings via global navigation
              NavigationHelper.navigateToBookings(context);
            } else if (index == 2) {
              // Navigate to wishlist via global navigation
              NavigationHelper.navigateToShop(context);
            } else if (index == 3) {
              // Navigate to profile via global navigation
              NavigationHelper.navigateToProfile(context);
            }
          });
        },
      ),

      extendBody: true,
    );
  }
}
