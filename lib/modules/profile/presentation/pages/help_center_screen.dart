import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zkutz_customer/core/themes/app_colors.dart';
import 'package:zkutz_customer/core/themes/font_styles.dart';

class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({super.key});

  Future<void> _launchEmail() async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: 'support@zkutz.com',
      query: 'subject=Help Request',
    );
    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    }
  }

  Future<void> _launchPhone() async {
    final Uri phoneUri = Uri(scheme: 'tel', path: '+1234567890');
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: Text(
          'Help Center',
          style: mediumStyle.copyWith(color: AppColors.white),
        ),
        iconTheme: const IconThemeData(color: AppColors.white),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Frequently Asked Questions',
              style: mediumStyle.copyWith(fontSize: 16.sp),
            ),
            SizedBox(height: 16.h),
            ExpansionTile(
              title: Text(
                'How to book an appointment?',
                style: normalTitleStyle,
              ),
              children: [
                Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Text(
                    'You can book an appointment through the home screen by selecting a shop and choosing a service and time.',
                    style: smallStyle,
                  ),
                ),
              ],
            ),
            ExpansionTile(
              title: Text('How to cancel a booking?', style: normalTitleStyle),
              children: [
                Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Text(
                    'Go to the Bookings tab, select the booking and tap Cancel.',
                    style: smallStyle,
                  ),
                ),
              ],
            ),
            SizedBox(height: 30.h),
            Text('Contact Us', style: mediumStyle.copyWith(fontSize: 16.sp)),
            SizedBox(height: 16.h),
            ListTile(
              leading: Icon(Icons.email, color: AppColors.white),
              title: Text('support@zkutz.com', style: normalTitleStyle),
              onTap: _launchEmail,
            ),
            ListTile(
              leading: Icon(Icons.phone, color: AppColors.white),
              title: Text('+1 234 567 890', style: normalTitleStyle),
              onTap: _launchPhone,
            ),
          ],
        ),
      ),
    );
  }
}
