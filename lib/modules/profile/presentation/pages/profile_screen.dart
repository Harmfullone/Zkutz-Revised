// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:page_transition/page_transition.dart';
// import 'package:zkutz_customer/core/themes/app_colors.dart';
// import 'package:zkutz_customer/core/themes/font_styles.dart';
// import 'package:zkutz_customer/core/widgets/custom_button.dart';
// import 'package:zkutz_customer/modules/auth/presentation/pages/enhanced_login_page.dart';
// import 'package:zkutz_customer/modules/profile/presentation/pages/edit_profile_screen.dart';
// import 'package:zkutz_customer/modules/profile/widgets/profile_button.dart';
// import 'package:zkutz_customer/shared/services/shared_prefs_service.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:zkutz_customer/modules/profile/presentation/bloc/user_bloc.dart';
// import 'package:zkutz_customer/shared/models/user_model.dart';
// import 'package:crypto/crypto.dart';
// import 'dart:convert';

// class ProfileScreen extends StatefulWidget {
//   const ProfileScreen({super.key});

//   @override
//   State<ProfileScreen> createState() => _ProfileScreenState();
// }

// class _ProfileScreenState extends State<ProfileScreen> {
//   initstate() {
//     super.initState();
//     context.read<UserBloc>().add(LoadUserEvent());
//   }

//   // Generate Gravatar URL from email
//   String _getGravatarUrl(String email) {
//     final hash = md5
//         .convert(utf8.encode(email.toLowerCase().trim()))
//         .toString();
//     return 'https://images.unsplash.com/photo-1740252117070-7aa2955b25f8?q=80&w=2080&auto=format&fit=crop&ixlib=rb-4.1.0&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D';
//   }

//   // Get initials from email
//   String _getInitials(String email) {
//     final username = email.split('@')[0];
//     if (username.isEmpty) return '?';
//     if (username.length == 1) return username[0].toUpperCase();
//     return username.substring(0, 2).toUpperCase();
//   }

//   // Get profile image provider
//   ImageProvider? _getProfileImageProvider(UserModel user) {
//     // First priority: uploaded profile picture
//     if (user.profilePicture != null && user.profilePicture!.isNotEmpty) {
//       return NetworkImage(user.profilePicture!);
//     }
//     // Second priority: Gravatar based on email
//     return NetworkImage(_getGravatarUrl(user.email));
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.primary,
//       appBar: AppBar(
//         backgroundColor: AppColors.primary,
//         leading: SizedBox(width: 0),
//         leadingWidth: 16.w,
//         title: Text("My Profile", style: mediumStyle.copyWith(fontSize: 18.sp)),
//       ),
//       body: Padding(
//         padding: EdgeInsets.symmetric(horizontal: 12.w),
//         child: BlocBuilder<UserBloc, UserState>(
//           builder: (context, state) {
//             if (state is UserInitial) {
//               return Center(child: CircularProgressIndicator());
//             }
//             if (state is UserLoaded) {
//               final user = state.user;
//               return SingleChildScrollView(
//                 child: Column(
//                   children: [
//                     CircleAvatar(
//                       radius: 44.r,
//                       backgroundColor: AppColors.customCardBackgroundColor,
//                       backgroundImage: _getProfileImageProvider(user),
//                       onBackgroundImageError: (exception, stackTrace) {
//                         // Fallback if image fails to load
//                       },
//                       child:
//                           (user.profilePicture == null ||
//                               user.profilePicture!.isEmpty)
//                           ? null // Show Gravatar
//                           : null, // Show actual profile picture
//                     ),
//                     SizedBox(height: 16.h),
//                     Text(
//                       user.email,
//                       style: mediumStyle.copyWith(fontSize: 18.sp),
//                     ),
//                     SizedBox(height: 5.h),
//                     Text(
//                       user.mobileNumber ?? "",
//                       style: normalTextStyle.copyWith(fontSize: 14.sp),
//                     ),
//                     SizedBox(height: 20.h),
//                     SvgPicture.asset(
//                       "assets/images/sleek_divider.svg",
//                       width: MediaQuery.of(context).size.width - 32.w,
//                     ),
//                     SizedBox(height: 20.h),
//                     ProfileButton(
//                       iconPath: "assets/icons/profile.svg",
//                       title: "Profile",
//                       onTap: () => Navigator.push(
//                         context,
//                         PageTransition(
//                           type: PageTransitionType.fade,
//                           child: EditProfileScreen(
//                             initialFirstName: user.email,
//                             initialLastName: user.mobileNumber,
//                             initialAvatarUrl: null,
//                           ),
//                         ),
//                       ),
//                     ),
//                     SizedBox(height: 15.h),
//                     ProfileButton(
//                       iconPath: "assets/icons/star.svg",
//                       title: "Favorite",
//                     ),
//                     SizedBox(height: 15.h),
//                     ProfileButton(
//                       iconPath: "assets/icons/flag.svg",
//                       title: "Country",
//                     ),
//                     SizedBox(height: 15.h),
//                     ProfileButton(
//                       iconPath: "assets/icons/notification.svg",
//                       title: "Notifications",
//                     ),
//                     SizedBox(height: 15.h),
//                     ProfileButton(
//                       iconPath: "assets/icons/setting.svg",
//                       title: "Settings",
//                     ),
//                     SizedBox(height: 15.h),
//                     ProfileButton(
//                       iconPath: "assets/icons/help.svg",
//                       title: "Help",
//                     ),
//                     SizedBox(height: 15.h),
//                     CustomButton(
//                       onPressed: () {
//                         SharedPrefsService.clearAll();
//                         Navigator.pushReplacement(
//                           context,
//                           PageTransition(
//                             type: PageTransitionType.fade,
//                             child: EnhancedLoginPage(),
//                           ),
//                         );
//                       },
//                       buttonType: ButtonType.outlined,
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           SvgPicture.asset(
//                             "assets/icons/logout.svg",
//                             height: 20.h,
//                           ),
//                           SizedBox(width: 10.w),
//                           Text(
//                             "Log out",
//                             style: mediumStyle.copyWith(fontSize: 14.sp),
//                           ),
//                         ],
//                       ),
//                     ),
//                     SizedBox(height: 130.h),
//                   ],
//                 ),
//               );
//             }
//             return Center(child: Text("Failed to load user data"));
//           },
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:zkutz_customer/core/themes/app_colors.dart';
import 'package:zkutz_customer/core/themes/font_styles.dart';
import 'package:zkutz_customer/core/widgets/custom_button.dart';
import 'package:zkutz_customer/modules/auth/presentation/bloc/auth_bloc.dart';
import 'package:zkutz_customer/modules/profile/presentation/bloc/user_bloc.dart';
import 'package:zkutz_customer/modules/profile/presentation/pages/edit_profile_screen.dart';
import 'package:zkutz_customer/modules/profile/presentation/pages/favorites_screen.dart';
import 'package:zkutz_customer/modules/profile/presentation/pages/country_screen.dart';
import 'package:zkutz_customer/modules/profile/presentation/pages/settings_screen.dart';
import 'package:zkutz_customer/modules/profile/presentation/pages/help_center_screen.dart';
import 'package:zkutz_customer/modules/profile/widgets/profile_button.dart';
import 'package:zkutz_customer/shared/services/shared_prefs_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, String>? _selectedCountry;

  @override
  void initState() {
    super.initState();
    _loadCountry();
  }

  Future<void> _loadCountry() async {
    final country = SharedPrefsService.getSelectedCountry();
    setState(() {
      _selectedCountry = country;
    });
  }

  String _getFullName(UserLoaded state) {
    final user = state.user;
    final first = user.firstName ?? '';
    final last = user.lastName ?? '';
    if (first.isEmpty && last.isEmpty) {
      return user.email.split('@').first;
    }
    return '$first $last'.trim();
  }

  String _getContact(UserLoaded state) {
    final user = state.user;
    return user.mobileNumber ?? user.email;
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.primary,
        title: Text(
          'Logout',
          style: mediumStyle.copyWith(color: AppColors.white),
        ),
        content: Text(
          'Are you sure you want to logout?',
          style: normalTextStyle.copyWith(color: AppColors.white),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: normalTextStyle.copyWith(color: AppColors.greyTextColor),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AuthBloc>().add(const AuthLogoutEvent());
            },
            child: Text(
              'Logout',
              style: normalTextStyle.copyWith(color: AppColors.rejected),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UserBloc, UserState>(
      builder: (context, state) {
        if (state is UserLoading) {
          return const Scaffold(
            backgroundColor: AppColors.primary,
            body: Center(
              child: CircularProgressIndicator(color: AppColors.white),
            ),
          );
        } else if (state is UserLoaded) {
          return Scaffold(
            backgroundColor: AppColors.primary,
            appBar: AppBar(
              backgroundColor: AppColors.primary,
              leadingWidth: 16.w,
              title: Text(
                "My Profile",
                style: mediumStyle.copyWith(
                  fontSize: 18.sp,
                  color: AppColors.white,
                ),
              ),
              elevation: 0,
              automaticallyImplyLeading: false,
              actions: [
                IconButton(
                  icon: Icon(Icons.edit, color: AppColors.white),
                  onPressed: () async {
                    final updated = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditProfileScreen(
                          initialFirstName: state.user.firstName,
                          initialLastName: state.user.lastName,
                          initialAvatarUrl: state.user.profilePicture,
                        ),
                      ),
                    );
                    if (updated == true) {
                      context.read<UserBloc>().add(const LoadUserEvent());
                    }
                  },
                  tooltip: 'Edit Profile',
                ),
              ],
            ),
            body: Column(
              children: [
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          // Profile picture with camera overlay
                          GestureDetector(
                            onTap: () async {
                              final updated = await Navigator.push<bool>(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => EditProfileScreen(
                                    initialFirstName: state.user.firstName,
                                    initialLastName: state.user.lastName,
                                    initialAvatarUrl: state.user.profilePicture,
                                  ),
                                ),
                              );
                              if (updated == true) {
                                context.read<UserBloc>().add(
                                  const LoadUserEvent(),
                                );
                              }
                            },
                            child: Stack(
                              children: [
                                CircleAvatar(
                                  radius: 44.r,
                                  backgroundColor:
                                      AppColors.customCardBackgroundColor,
                                  backgroundImage:
                                      state.user.profilePicture != null
                                      ? NetworkImage(state.user.profilePicture!)
                                      : null,
                                  child: state.user.profilePicture == null
                                      ? Icon(Icons.person, size: 40.sp)
                                      : null,
                                ),
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: Container(
                                    padding: EdgeInsets.all(6.w),
                                    decoration: const BoxDecoration(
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
                            _getFullName(state),
                            style: mediumStyle.copyWith(
                              fontSize: 18.sp,
                              color: AppColors.white,
                            ),
                          ),
                          SizedBox(height: 5.h),
                          Text(
                            _getContact(state),
                            style: normalTextStyle.copyWith(
                              fontSize: 14.sp,
                              color: AppColors.white,
                            ),
                          ),
                          SizedBox(height: 20.h),
                          SvgPicture.asset(
                            "assets/images/sleek_divider.svg",
                            width: MediaQuery.of(context).size.width - 32.w,
                          ),
                          SizedBox(height: 20.h),

                          // Menu buttons
                          ProfileButton(
                            iconPath: 'assets/icons/profile.svg',
                            title: 'Profile',
                            onTap: () async {
                              final updated = await Navigator.push<bool>(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => EditProfileScreen(
                                    initialFirstName: state.user.firstName,
                                    initialLastName: state.user.lastName,
                                    initialAvatarUrl: state.user.profilePicture,
                                  ),
                                ),
                              );
                              if (updated == true) {
                                context.read<UserBloc>().add(
                                  const LoadUserEvent(),
                                );
                              }
                            },
                          ),
                          SizedBox(height: 15.h),

                          ProfileButton(
                            iconPath: 'assets/icons/star.svg',
                            title: 'Favorite',
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const FavoritesScreen(),
                                ),
                              );
                            },
                          ),
                          SizedBox(height: 15.h),

                          // Country row
                          ListTile(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(50),
                            ),
                            tileColor: AppColors.customCardBackgroundColor,
                            leading: SvgPicture.asset(
                              'assets/icons/flag.svg',
                              height: 20.h,
                            ),
                            title: Text(
                              'Country',
                              style: mediumStyle.copyWith(fontSize: 16.sp),
                            ),
                            trailing: _selectedCountry != null
                                ? Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        '${_selectedCountry!['flag']} ${_selectedCountry!['name']}',
                                        style: smallStyle,
                                      ),
                                      SizedBox(width: 8.w),
                                      Icon(
                                        Icons.arrow_forward_ios,
                                        color: AppColors.white,
                                        size: 16.sp,
                                      ),
                                    ],
                                  )
                                : Icon(
                                    Icons.arrow_forward_ios,
                                    color: AppColors.white,
                                    size: 16.sp,
                                  ),
                            onTap: () async {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const CountryScreen(),
                                ),
                              );
                              if (result == true) {
                                _loadCountry();
                              }
                            },
                          ),
                          SizedBox(height: 15.h),

                          ProfileButton(
                            iconPath: 'assets/icons/setting.svg',
                            title: 'Settings',
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const SettingsScreen(),
                                ),
                              );
                            },
                          ),
                          SizedBox(height: 15.h),

                          ProfileButton(
                            iconPath: 'assets/icons/help.svg',
                            title: 'Help Center',
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const HelpCenterScreen(),
                                ),
                              );
                            },
                          ),
                          SizedBox(height: 20.h),

                          // Logout button
                          CustomButton(
                            backgroundColor: AppColors.rejected,
                            textColor: Colors.white,
                            onPressed: () => _showLogoutDialog(context),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SvgPicture.asset(
                                  "assets/icons/logout.svg",
                                  color: Colors.white,
                                  height: 20.h,
                                ),
                                SizedBox(width: 8.w),
                                Text(
                                  "Logout",
                                  style: mediumStyle.copyWith(
                                    fontSize: 16.sp,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 20.h),
                        ],
                      ),
                    ),
                  ),
                ),
                // Bottom padding for floating navbar
                SizedBox(height: 100.h),
              ],
            ),
          );
        } else if (state is UserError) {
          return Scaffold(
            backgroundColor: AppColors.primary,
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64.sp,
                    color: AppColors.rejected,
                  ),
                  SizedBox(height: 16.h),
                  // Text(
                  //   state.message,
                  //   style: normalTextStyle,
                  //   textAlign: TextAlign.center,
                  // ),
                  SizedBox(height: 16.h),
                  ElevatedButton(
                    onPressed: () {
                      context.read<UserBloc>().add(const LoadUserEvent());
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}
