import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zkutz_customer/core/themes/app_colors.dart';
import 'package:zkutz_customer/core/themes/font_styles.dart';
import 'package:zkutz_customer/shared/services/shared_prefs_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    _notificationsEnabled = SharedPrefsService.getNotificationsEnabled();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: Text(
          'Settings',
          style: mediumStyle.copyWith(color: AppColors.white),
        ),
        iconTheme: const IconThemeData(color: AppColors.white),
      ),
      body: ListView(
        padding: EdgeInsets.all(16.w),
        children: [
          SwitchListTile(
            title: Text('Push Notifications', style: normalTitleStyle),
            value: _notificationsEnabled,
            onChanged: (value) async {
              setState(() => _notificationsEnabled = value);
              await SharedPrefsService.setNotificationsEnabled(value);
            },
            activeThumbColor: AppColors.completed,
          ),
          Divider(color: AppColors.greyBorder),
          ListTile(
            title: Text('Privacy Policy', style: normalTitleStyle),
            trailing: Icon(
              Icons.arrow_forward_ios,
              color: AppColors.white,
              size: 16.sp,
            ),
            onTap: () {
              // TODO: navigate to privacy policy
            },
          ),
          ListTile(
            title: Text('Terms of Service', style: normalTitleStyle),
            trailing: Icon(
              Icons.arrow_forward_ios,
              color: AppColors.white,
              size: 16.sp,
            ),
            onTap: () {},
          ),
          ListTile(
            title: Text('App Version', style: normalTitleStyle),
            trailing: Text('1.0.0', style: smallStyle),
          ),
        ],
      ),
    );
  }
}
