import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:zkutz_barber/core/themes/font_styles.dart';
import 'package:zkutz_barber/core/themes/themes.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});
  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  int selectedTab = 0; // 0 for Upcoming, 1 for Completed

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: Row(
          children: [
            Text('Bookings', style: mediumStyle.copyWith(fontSize: 18.sp)),
            Spacer(),
            GestureDetector(
              onTap: () => {},
              child: SvgPicture.asset(
                'assets/icons/filter.svg',
                width: 24.w,
                height: 24.h,
              ),
            ),
            Text("Filter", style: mediumStyle.copyWith(fontSize: 14.sp)),
          ],
        ),
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Tab Section (if you want to add tabs later)
            // You can uncomment this section to add Upcoming/Completed tabs
            /*
            Container(
              margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => selectedTab = 0),
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: selectedTab == 0 ? AppColors.secondary : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Upcoming',
                          textAlign: TextAlign.center,
                          style: smallStyle.copyWith(
                            color: selectedTab == 0 ? AppColors.primary : AppColors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => selectedTab = 1),
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: selectedTab == 1 ? AppColors.secondary : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Completed',
                          textAlign: TextAlign.center,
                          style: smallStyle.copyWith(
                            color: selectedTab == 1 ? AppColors.primary : AppColors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            */

            // Bookings List - Enhanced for better scrolling
            Expanded(
              child: ListView.separated(
                physics: const BouncingScrollPhysics(), // Better scroll physics
                itemCount: 15, // Increased count to demonstrate scrolling
                padding: EdgeInsets.all(16),
                separatorBuilder: (context, index) => SizedBox(height: 12),
                itemBuilder:
                    (context, index) => BookingTile(
                      id: '#BID455641${index + 2}',
                      businessName:
                          index % 3 == 0
                              ? 'The Fade Factory'
                              : index % 3 == 1
                              ? 'Style Hub Salon'
                              : 'Premium Cuts',
                      price: '\$${120 + (index * 10)}',
                      service:
                          index % 4 == 0
                              ? 'Hair Cutting'
                              : index % 4 == 1
                              ? 'Beard Trim'
                              : index % 4 == 2
                              ? 'Hair Wash'
                              : 'Full Service',
                      dateTime:
                          '${25 + index} Dec. 2023 at ${10 + (index % 8)}:00 AM',
                      imageAsset: 'assets/barber1.jpg',
                      status:
                          index % 3 == 0
                              ? 'Upcoming'
                              : index % 3 == 1
                              ? 'Completed'
                              : 'Confirmed',
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BookingTile extends StatelessWidget {
  final String id;
  final String businessName;
  final String price;
  final String service;
  final String dateTime;
  final String imageAsset;
  final String status;

  const BookingTile({
    super.key,
    required this.id,
    required this.businessName,
    required this.price,
    required this.service,
    required this.dateTime,
    required this.imageAsset,
    required this.status,
  });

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
                    Text(
                      id,
                      style: smallStyle.copyWith(fontWeight: FontWeight.w600),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color:
                            status == 'Upcoming'
                                ? Colors.amber
                                : status == 'Completed'
                                ? Colors.green
                                : Colors.blue,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        status,
                        style: smallStyle.copyWith(
                          fontSize: 10.sp,
                          color:
                              status == 'Completed'
                                  ? Colors.white
                                  : Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 4),

                Text(businessName, style: smallStyle.copyWith(fontSize: 10.sp)),

                SizedBox(height: 2),

                Text(
                  price,
                  style: smallStyle.copyWith(fontWeight: FontWeight.w600),
                ),

                SizedBox(height: 6),

                FittedBox(
                  child: Row(
                    children: [
                      Text(service, style: smallStyle),
                      SizedBox(width: 8),
                      Text(
                        dateTime,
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
