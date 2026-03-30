import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:zkutz_barber/core/themes/font_styles.dart';
import 'package:zkutz_barber/core/themes/themes.dart';
import 'package:zkutz_barber/core/widgets/custom_button.dart';
import 'package:zkutz_barber/modules/profile/widgets/profile_button.dart';
import 'package:zkutz_barber/shared/services/shared_prefs_service.dart';
import 'package:zkutz_barber/modules/profile/presentation/pages/edit_profile_screen.dart';
import 'package:zkutz_barber/shared/models/user_model.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  UserModel? _user;
  final bool _updating = false;

  @override
  void initState() {
    super.initState();
    _user = SharedPrefsService.getUser();
  }

  Future<void> _refreshUser() async {
    setState(() => _user = SharedPrefsService.getUser());
  }

  void _navigateToEdit() {
    print('_navigateToEdit called');
    Navigator.of(context)
        .push<bool>(
          MaterialPageRoute(builder: (_) => EditProfileScreen(user: _user)),
        )
        .then((updated) {
          if (updated == true) _refreshUser();
        });
  }

  @override
  Widget build(BuildContext context) {
    final first = _user?.firstName ?? '';
    final last = _user?.lastName ?? '';
    final mobile = _user?.mobileNumber ?? '';
    final profileUrl = _user?.profilePictureUrl;

    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        leading: SizedBox(width: 0),
        leadingWidth: 16.w,
        title: Text(
          'My Profile',
          style: mediumStyle.copyWith(fontSize: 18.sp, color: AppColors.white),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.edit, color: AppColors.white),
            onPressed: () {
              print('Edit icon tapped');
              _navigateToEdit();
            },
            tooltip: 'Edit Profile',
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.only(left: 12.w, right: 12.w, bottom: 12.h),
        child: SingleChildScrollView(
          child: Column(
            children: [
              GestureDetector(
                onTap: _navigateToEdit,
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 44.r,
                      backgroundColor: AppColors.customCardBackgroundColor,
                      backgroundImage:
                          profileUrl != null ? NetworkImage(profileUrl) : null,
                      child:
                          profileUrl == null
                              ? Icon(Icons.person, size: 40.sp)
                              : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: EdgeInsets.all(6.w),
                        decoration: BoxDecoration(
                          color: AppColors.completed,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.camera_alt,
                          size: 16.sp,
                          color: AppColors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16.h),
              Text(
                [first, last].where((e) => e.isNotEmpty).join(' ').trim(),
                style: mediumStyle.copyWith(
                  fontSize: 18.sp,
                  color: AppColors.white,
                ),
              ),
              SizedBox(height: 5.h),
              Text(
                mobile,
                style: normalTextStyle.copyWith(
                  fontSize: 14.sp,
                  color: AppColors.white,
                ),
              ),
              SizedBox(height: 20.h),
              SvgPicture.asset(
                'assets/images/sleek_divider.svg',
                width: MediaQuery.of(context).size.width - 32.w,
              ),
              SizedBox(height: 20.h),
              GestureDetector(
                onTap: () {
                  print('Direct gesture detector tapped');
                  _navigateToEdit();
                },
                child: ProfileButton(
                  iconPath: 'assets/icons/profile.svg',
                  title: 'Profile',
                  onTap: null, // disable internal tap
                ),
              ),
              SizedBox(height: 15.h),
              const ProfileButton(
                iconPath: 'assets/icons/star.svg',
                title: 'Favorite',
              ),
              SizedBox(height: 15.h),
              const ProfileButton(
                iconPath: 'assets/icons/flag.svg',
                title: 'Country',
              ),
              SizedBox(height: 15.h),
              const ProfileButton(
                iconPath: 'assets/icons/notification.svg',
                title: 'Notifications',
              ),
              SizedBox(height: 15.h),
              const ProfileButton(
                iconPath: 'assets/icons/setting.svg',
                title: 'Settings',
              ),
              SizedBox(height: 15.h),
              const ProfileButton(
                iconPath: 'assets/icons/help.svg',
                title: 'Help',
              ),
              SizedBox(height: 15.h),
              CustomButton(
                onPressed: _updating ? () {} : () {},
                buttonType: ButtonType.outlined,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SvgPicture.asset('assets/icons/logout.svg', height: 20.h),
                    SizedBox(width: 10.w),
                    Text(
                      'Log out',
                      style: mediumStyle.copyWith(fontSize: 14.sp),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
