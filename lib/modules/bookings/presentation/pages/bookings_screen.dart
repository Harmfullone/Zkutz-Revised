import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zkutz_customer/core/themes/app_colors.dart';
import 'package:zkutz_customer/core/themes/font_styles.dart';
import 'package:zkutz_customer/modules/bookings/bloc/booking_bloc.dart';
import 'package:zkutz_customer/shared/services/shared_prefs_service.dart';
import 'package:zkutz_customer/shared/models/booking_model.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});
  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  int selectedTab = 0; // 0 for Upcoming, 1 for Completed

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Refresh bookings whenever the screen becomes visible again
    _loadBookings();
  }

  void _loadBookings() {
    final userId = SharedPrefsService.getUserIdFromClaims();
    final token = SharedPrefsService.getToken();
    if (userId != null && token != null) {
      log(" Loading bookings for userId: $userId");
      context.read<BookingBloc>().add(LoadBookingsEvent(userId, token));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BookingBloc, BookingState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.primary,
          appBar: AppBar(
            leading: SizedBox(width: 0),
            leadingWidth: 0,
            backgroundColor: AppColors.primary,
            title: Text(
              'Bookings',
              style: mediumStyle.copyWith(fontSize: 18.sp),
            ),
            elevation: 0,
          ),
          body: SafeArea(child: _buildBody(state)),
        );
      },
    );
  }

  Widget _buildBody(BookingState state) {
    if (state is BookingLoadingState) {
      return const Center(child: CircularProgressIndicator());
    } else if (state is BookingErrorState) {
      return Center(child: Text('Error: ${state.message}'));
    } else if (state is BookingLoadedState) {
      return _buildBookingsList(state.bookings);
    } else {
      return const Center(child: Text('No bookings found'));
    }
  }

  Widget _buildBookingsList(List<BookingModel> bookings) {
    final filteredBookings = bookings.where((booking) {
      if (selectedTab == 0) {
        return booking.status == 0;
      } else {
        return booking.status != 0;
      }
    }).toList();

    return Column(
      children: [
        // Switch Button
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Container(
            height: 48.h,
            decoration: BoxDecoration(
              color: AppColors.customCardBackgroundColor,
              borderRadius: BorderRadius.circular(25),
            ),
            alignment: Alignment.center,
            child: Stack(
              children: [
                AnimatedAlign(
                  alignment: selectedTab == 0
                      ? Alignment.centerLeft
                      : Alignment.centerRight,
                  duration: Duration(milliseconds: 250),
                  curve: Curves.ease,
                  child: Container(
                    width: MediaQuery.of(context).size.width / 2 - 24,
                    height: 40,
                    margin: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(21),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => selectedTab = 0),
                        child: Container(
                          height: 48,
                          alignment: Alignment.center,
                          child: Text(
                            'Upcoming',
                            style: TextStyle(
                              color: selectedTab == 0
                                  ? Colors.black
                                  : Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => selectedTab = 1),
                        child: Container(
                          height: 48,
                          alignment: Alignment.center,
                          child: Text(
                            'Completed',
                            style: TextStyle(
                              color: selectedTab == 1
                                  ? Colors.black
                                  : Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        // Bookings List
        Expanded(
          child: filteredBookings.isEmpty
              ? Center(
                  child: Text(
                    'No ${selectedTab == 0 ? 'upcoming' : 'completed'} bookings',
                  ),
                )
              : ListView.separated(
                  itemCount: filteredBookings.length,
                  padding: EdgeInsets.all(16),
                  separatorBuilder: (context, index) => SizedBox(height: 12),
                  itemBuilder: (context, index) =>
                      BookingTile(booking: filteredBookings[index]),
                ),
        ),
      ],
    );
  }
}

class BookingTile extends StatelessWidget {
  final BookingModel booking;

  const BookingTile({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.customCardBackgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          // Profile Image with circular overlay
          Container(
            width: 72.sp,
            height: 72.sp,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.greyBorder),
              color: AppColors.customCardBackgroundColor,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Container(
                color: Colors.grey[700],
                child: Icon(Icons.person, color: Colors.grey[500], size: 30),
              ),
            ),
          ),

          SizedBox(width: 16),

          // Booking Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(
                      width: 120.w,
                      child: Text(
                        '#${booking.bookingId}',
                        style: smallStyle.copyWith(fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.amber,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        booking.status == 0 ? 'Upcoming' : 'Completed',
                        style: smallStyle.copyWith(
                          fontSize: 10.sp,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 4),

                Text(
                  booking.shopName,
                  style: smallStyle.copyWith(fontSize: 10.sp),
                ),

                SizedBox(height: 2),

                Text(
                  booking.totalPrice.toString() ??
                      '0'
                          ' EGP',
                  style: smallStyle.copyWith(fontWeight: FontWeight.w600),
                ),

                SizedBox(height: 6),

                FittedBox(
                  child: Row(
                    children: [
                      Text(booking.services.first, style: smallStyle),
                      SizedBox(width: 8),
                      Text(
                        booking.bookingDate,
                        style: smallStyle.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
