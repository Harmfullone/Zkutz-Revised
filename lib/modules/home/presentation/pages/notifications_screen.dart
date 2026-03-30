// modules/home/presentation/pages/notifications_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zkutz_barber/core/themes/app_colors.dart';
import 'package:zkutz_barber/core/themes/font_styles.dart';
import 'package:zkutz_barber/modules/home/widgets/notification_card.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  // Dummy data with read status
  final List<Map<String, dynamic>> _notifications = [
    {
      'title': 'New Booking Received',
      'description':
          'You have received a new booking for Hair cut from John Doe',
      'dateTime': '12 July 2025 | 9:00 AM',
      'isRead': false,
    },
    {
      'title': 'Booking Confirmed',
      'description': 'Your booking for Hair cut has been confirmed',
      'dateTime': '11 July 2025 | 2:30 PM',
      'isRead': false,
    },
    {
      'title': 'Reminder',
      'description': 'You have a booking tomorrow at 10:00 AM',
      'dateTime': '11 July 2025 | 10:00 AM',
      'isRead': true,
    },
  ];

  void _markAsRead(int index) {
    setState(() {
      _notifications[index]['isRead'] = true;
    });
  }

  void _markAllAsRead() {
    setState(() {
      for (var notification in _notifications) {
        notification['isRead'] = true;
      }
    });
  }

  void _clearAll() {
    setState(() {
      _notifications.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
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

        title: Text(
          'Notifications',
          style: mediumStyle.copyWith(fontSize: 18.sp),
        ),
        actions: [
          // GestureDetector(
          //   onTap: _markAllAsRead,
          //   child: Text(
          //     'Mark All Read',
          //     style: normalTextStyle.copyWith(
          //       color: AppColors.white,
          //       fontSize: 14.sp,
          //     ),
          //   ),
          // ),
          SizedBox(width: 12.w),
          GestureDetector(
            onTap: _clearAll,
            child: Text(
              'Clear All',
              style: normalTextStyle.copyWith(
                color: AppColors.white,
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          SizedBox(width: 16.w),
        ],
      ),
      body:
          _notifications.isEmpty
              ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.notifications_none,
                      size: 64.sp,
                      color: AppColors.greyTextColor,
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      'No notifications yet',
                      style: mediumStyle.copyWith(
                        color: AppColors.greyTextColor,
                        fontSize: 18.sp,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'We\'ll notify you when something happens',
                      style: normalTextStyle.copyWith(
                        color: AppColors.greyTextColor,
                        fontSize: 14.sp,
                      ),
                    ),
                  ],
                ),
              )
              : ListView.builder(
                itemCount: _notifications.length,
                itemBuilder: (context, index) {
                  final notification = _notifications[index];
                  return NotificationCard(
                    title: notification['title'],
                    description: notification['description'],
                    dateTime: notification['dateTime'],
                    isRead: notification['isRead'],
                    onTap: () {
                      if (!notification['isRead']) {
                        _markAsRead(index);
                      }
                      // Optionally, navigate to details here
                    },
                  );
                },
              ),
    );
  }
}
