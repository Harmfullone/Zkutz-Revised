// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:zkutz_barber/core/themes/font_styles.dart';
// import 'package:zkutz_barber/core/themes/themes.dart';
// import 'package:zkutz_barber/core/widgets/custom_button.dart';
// import 'package:zkutz_barber/modules/profile/widgets/profile_button.dart';
// import 'package:zkutz_barber/modules/auth/presentation/bloc/auth_bloc.dart';
// import 'package:zkutz_barber/shared/services/shared_prefs_service.dart';
// import 'package:zkutz_barber/modules/profile/presentation/pages/edit_profile_screen.dart';

// class ProfileContent extends StatefulWidget {
//   const ProfileContent({super.key});

//   @override
//   State<ProfileContent> createState() => _ProfileContentState();
// }

// class _ProfileContentState extends State<ProfileContent> {
//   String _merchantName = "Merchant";
//   String _merchantContact = "";

//   @override
//   void initState() {
//     super.initState();
//     _loadMerchantData();
//   }

//   void _loadMerchantData() {
//     final user = SharedPrefsService.getUser();
//     if (user != null) {
//       setState(() {
//         // Use firstName and lastName if available, otherwise fallback to email username
//         final firstName = user.firstName ?? '';
//         final lastName = user.lastName ?? '';

//         if (firstName.isNotEmpty || lastName.isNotEmpty) {
//           _merchantName =
//               [firstName, lastName].where((e) => e.isNotEmpty).join(' ').trim();
//         } else {
//           _merchantName =
//               user.email.isNotEmpty ? user.email.split('@')[0] : "Merchant";
//         }

//         _merchantContact = user.mobileNumber ?? user.email;
//       });
//     }
//   }

//   void _navigateToEditProfile() {
//     print('_navigateToEditProfile called from ProfileContent');
//     final user = SharedPrefsService.getUser();
//     Navigator.of(context)
//         .push<bool>(
//           MaterialPageRoute(builder: (_) => EditProfileScreen(user: user)),
//         )
//         .then((updated) {
//           if (updated == true) {
//             _loadMerchantData(); // Refresh data if profile was updated
//           }
//         });
//   }

//   void _showLogoutDialog() {
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           backgroundColor: AppColors.primary,
//           title: Text(
//             'Logout',
//             style: mediumStyle.copyWith(color: AppColors.white),
//           ),
//           content: Text(
//             'Are you sure you want to logout?',
//             style: normalTextStyle.copyWith(color: AppColors.white),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.of(context).pop(),
//               child: Text(
//                 'Cancel',
//                 style: normalTextStyle.copyWith(color: AppColors.greyTextColor),
//               ),
//             ),
//             TextButton(
//               onPressed: () {
//                 Navigator.of(context).pop();
//                 _performLogout();
//               },
//               child: Text(
//                 'Logout',
//                 style: normalTextStyle.copyWith(color: AppColors.rejected),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   void _performLogout() {
//     context.read<AuthBloc>().add(const AuthLogoutEvent());
//   }

//   @override
//   Widget build(BuildContext context) {
//     return BlocListener<AuthBloc, AuthState>(
//       listener: (context, state) {
//         if (state is AuthLoggedOut) {
//           // Show success message
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(
//               content: Text('Logged out successfully'),
//               backgroundColor: AppColors.completed,
//             ),
//           );
//           // Navigation back to login will be handled automatically by AuthWrapper
//         } else if (state is AuthError) {
//           // Show error message
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(
//               content: Text(state.message),
//               backgroundColor: AppColors.rejected,
//             ),
//           );
//         }
//       },
//       child: Scaffold(
//         backgroundColor: AppColors.primary,
//         appBar: AppBar(
//           backgroundColor: AppColors.primary,
//           leadingWidth: 16.w,
//           title: Text(
//             "My Profile",
//             style: mediumStyle.copyWith(
//               fontSize: 18.sp,
//               color: AppColors.white,
//             ),
//           ),
//           elevation: 0,
//           automaticallyImplyLeading: false,
//         ),
//         body: Column(
//           children: [
//             Expanded(
//               child: Padding(
//                 padding: EdgeInsets.symmetric(horizontal: 12.w),
//                 child: SingleChildScrollView(
//                   child: Column(
//                     children: [
//                       CircleAvatar(
//                         radius: 44.r,
//                         backgroundColor: AppColors.customCardBackgroundColor,
//                         child: const Icon(Icons.person),
//                       ),
//                       SizedBox(height: 16.h),
//                       Text(
//                         _merchantName,
//                         style: mediumStyle.copyWith(
//                           fontSize: 18.sp,
//                           color: AppColors.white,
//                         ),
//                       ),
//                       SizedBox(height: 5.h),
//                       Text(
//                         _merchantContact,
//                         style: normalTextStyle.copyWith(
//                           fontSize: 14.sp,
//                           color: AppColors.white,
//                         ),
//                       ),
//                       SizedBox(height: 20.h),
//                       SvgPicture.asset(
//                         "assets/images/sleek_divider.svg",
//                         width: MediaQuery.of(context).size.width - 32.w,
//                       ),
//                       SizedBox(height: 20.h),
//                       ProfileButton(
//                         iconPath: 'assets/icons/profile.svg',
//                         title: 'Profile',
//                         onTap: () {
//                           print(
//                             'Profile button callback executed in ProfileContent',
//                           );
//                           _navigateToEditProfile();
//                         },
//                       ),
//                       SizedBox(height: 15.h),
//                       ProfileButton(
//                         iconPath: "assets/icons/star.svg",
//                         title: "Favorite",
//                       ),
//                       SizedBox(height: 15.h),
//                       ProfileButton(
//                         iconPath: "assets/icons/flag.svg",
//                         title: "Country",
//                       ),
//                       SizedBox(height: 15.h),
//                       ProfileButton(
//                         iconPath: "assets/icons/setting.svg",
//                         title: "Settings",
//                       ),
//                       SizedBox(height: 15.h),
//                       ProfileButton(
//                         iconPath: "assets/icons/help.svg",
//                         title: "Help Center",
//                       ),
//                       SizedBox(height: 20.h),
//                       CustomButton(
//                         backgroundColor: AppColors.rejected,
//                         textColor: Colors.white,
//                         onPressed: _showLogoutDialog,
//                         child: Row(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             SvgPicture.asset(
//                               "assets/icons/logout.svg",
//                               color: Colors.white,
//                               height: 20.h,
//                             ),
//                             SizedBox(width: 8.w),
//                             Text(
//                               "Logout",
//                               style: mediumStyle.copyWith(
//                                 fontSize: 16.sp,
//                                 color: Colors.white,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                       SizedBox(height: 20.h),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//             // Bottom padding for floating navbar
//             SizedBox(height: 100.h),
//           ],
//         ),
//       ),
//     );
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:zkutz_barber/core/themes/font_styles.dart';
// import 'package:zkutz_barber/core/themes/themes.dart';
// import 'package:zkutz_barber/core/widgets/custom_button.dart';
// import 'package:zkutz_barber/modules/auth/presentation/bloc/auth_bloc.dart';
// import 'package:zkutz_barber/modules/profile/presentation/bloc/profile_bloc.dart';
// import 'package:zkutz_barber/modules/profile/presentation/pages/edit_profile_screen.dart';
// import 'package:zkutz_barber/modules/profile/presentation/pages/favorites_screen.dart';
// import 'package:zkutz_barber/modules/profile/presentation/pages/country_screen.dart';
// import 'package:zkutz_barber/modules/profile/presentation/pages/settings_screen.dart';
// import 'package:zkutz_barber/modules/profile/presentation/pages/help_center_screen.dart';
// import 'package:zkutz_barber/modules/profile/widgets/profile_button.dart';
// import 'package:zkutz_barber/shared/models/user_model.dart';
// import 'package:zkutz_barber/shared/services/shared_prefs_service.dart';

// class ProfileContent extends StatefulWidget {
//   const ProfileContent({super.key});

//   @override
//   State<ProfileContent> createState() => _ProfileContentState();
// }

// class _ProfileContentState extends State<ProfileContent> {
//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider(
//       create: (_) => ProfileBloc()..add(const LoadProfile()),
//       child: BlocConsumer<ProfileBloc, ProfileState>(
//         listener: (context, state) {
//           if (state is ProfileError) {
//             ScaffoldMessenger.of(context).showSnackBar(
//               SnackBar(
//                 content: Text(state.message),
//                 backgroundColor: AppColors.rejected,
//               ),
//             );
//           }
//         },
//         builder: (context, state) {
//           if (state is ProfileLoading) {
//             return const _ProfileLoading();
//           } else if (state is ProfileLoaded) {
//             return _ProfileContent(user: state.user);
//           } else if (state is ProfileError) {
//             return _ProfileError(message: state.message);
//           }
//           return const SizedBox.shrink();
//         },
//       ),
//     );
//   }
// }

// class _ProfileLoading extends StatelessWidget {
//   const _ProfileLoading();

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.primary,
//       body: Center(child: CircularProgressIndicator(color: AppColors.white)),
//     );
//   }
// }

// class _ProfileError extends StatelessWidget {
//   final String message;
//   const _ProfileError({required this.message});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.primary,
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(Icons.error_outline, size: 64.sp, color: AppColors.rejected),
//             SizedBox(height: 16.h),
//             Text(message, style: normalTextStyle, textAlign: TextAlign.center),
//             SizedBox(height: 16.h),
//             ElevatedButton(
//               onPressed: () {
//                 context.read<ProfileBloc>().add(
//                   const LoadProfile(forceRefresh: true),
//                 );
//               },
//               child: Text('Retry'),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _ProfileContent extends StatefulWidget {
//   final UserModel user;
//   const _ProfileContent({required this.user});

//   @override
//   State<_ProfileContent> createState() => __ProfileContentState();
// }

// class __ProfileContentState extends State<_ProfileContent> {
//   Map<String, String>? _selectedCountry;

//   @override
//   void initState() {
//     super.initState();
//     _loadCountry();
//   }

//   Future<void> _loadCountry() async {
//     final country = await SharedPrefsService.getSelectedCountry();
//     setState(() {
//       _selectedCountry = country;
//     });
//   }

//   String get _fullName {
//     final first = widget.user.firstName ?? '';
//     final last = widget.user.lastName ?? '';
//     if (first.isEmpty && last.isEmpty) {
//       return widget.user.email.split('@').first;
//     }
//     return '$first $last'.trim();
//   }

//   String get _contact => widget.user.mobileNumber ?? widget.user.email;

//   Future<void> _navigateToEdit(BuildContext context) async {
//     final updated = await Navigator.push<bool>(
//       context,
//       MaterialPageRoute(builder: (_) => EditProfileScreen(user: widget.user)),
//     );
//     if (updated == true) {
//       // Reload user from local storage
//       context.read<ProfileBloc>().add(const LoadProfile(forceRefresh: true));
//     }
//   }

//   void _showLogoutDialog(BuildContext context) {
//     showDialog(
//       context: context,
//       builder:
//           (ctx) => AlertDialog(
//             backgroundColor: AppColors.primary,
//             title: Text(
//               'Logout',
//               style: mediumStyle.copyWith(color: AppColors.white),
//             ),
//             content: Text(
//               'Are you sure you want to logout?',
//               style: normalTextStyle.copyWith(color: AppColors.white),
//             ),
//             actions: [
//               TextButton(
//                 onPressed: () => Navigator.pop(ctx),
//                 child: Text(
//                   'Cancel',
//                   style: normalTextStyle.copyWith(
//                     color: AppColors.greyTextColor,
//                   ),
//                 ),
//               ),
//               TextButton(
//                 onPressed: () {
//                   Navigator.pop(ctx);
//                   context.read<AuthBloc>().add(const AuthLogoutEvent());
//                 },
//                 child: Text(
//                   'Logout',
//                   style: normalTextStyle.copyWith(color: AppColors.rejected),
//                 ),
//               ),
//             ],
//           ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.primary,
//       appBar: AppBar(
//         backgroundColor: AppColors.primary,
//         leadingWidth: 16.w,
//         title: Text(
//           "My Profile",
//           style: mediumStyle.copyWith(fontSize: 18.sp, color: AppColors.white),
//         ),
//         elevation: 0,
//         automaticallyImplyLeading: false,
//         actions: [
//           IconButton(
//             icon: Icon(Icons.edit, color: AppColors.white),
//             onPressed: () => _navigateToEdit(context),
//             tooltip: 'Edit Profile',
//           ),
//         ],
//       ),
//       body: Column(
//         children: [
//           Expanded(
//             child: Padding(
//               padding: EdgeInsets.symmetric(horizontal: 12.w),
//               child: SingleChildScrollView(
//                 child: Column(
//                   children: [
//                     // Profile picture
//                     GestureDetector(
//                       onTap: () => _navigateToEdit(context),
//                       child: Stack(
//                         children: [
//                           CircleAvatar(
//                             radius: 44.r,
//                             backgroundColor:
//                                 AppColors.customCardBackgroundColor,
//                             backgroundImage:
//                                 widget.user.profilePictureUrl != null
//                                     ? NetworkImage(
//                                       widget.user.profilePictureUrl!,
//                                     )
//                                     : null,
//                             child:
//                                 widget.user.profilePictureUrl == null
//                                     ? Icon(Icons.person, size: 40.sp)
//                                     : null,
//                           ),
//                           Positioned(
//                             bottom: 0,
//                             right: 0,
//                             child: Container(
//                               padding: EdgeInsets.all(6.w),
//                               decoration: BoxDecoration(
//                                 color: AppColors.completed,
//                                 shape: BoxShape.circle,
//                               ),
//                               child: Icon(
//                                 Icons.camera_alt,
//                                 size: 16.sp,
//                                 color: AppColors.white,
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     SizedBox(height: 16.h),
//                     Text(
//                       _fullName,
//                       style: mediumStyle.copyWith(
//                         fontSize: 18.sp,
//                         color: AppColors.white,
//                       ),
//                     ),
//                     SizedBox(height: 5.h),
//                     Text(
//                       _contact,
//                       style: normalTextStyle.copyWith(
//                         fontSize: 14.sp,
//                         color: AppColors.white,
//                       ),
//                     ),
//                     SizedBox(height: 20.h),
//                     SvgPicture.asset(
//                       "assets/images/sleek_divider.svg",
//                       width: MediaQuery.of(context).size.width - 32.w,
//                     ),
//                     SizedBox(height: 20.h),

//                     // Menu buttons
//                     ProfileButton(
//                       iconPath: 'assets/icons/profile.svg',
//                       title: 'Profile',
//                       onTap: () => _navigateToEdit(context),
//                     ),
//                     SizedBox(height: 15.h),

//                     ProfileButton(
//                       iconPath: 'assets/icons/star.svg',
//                       title: 'Favorite',
//                       onTap: () {
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (_) => const FavoritesScreen(),
//                           ),
//                         );
//                       },
//                     ),
//                     SizedBox(height: 15.h),

//                     // Country row with custom display
//                     ListTile(
//                       leading: SvgPicture.asset(
//                         'assets/icons/flag.svg',
//                         height: 20.h,
//                       ),
//                       title: Text(
//                         'Country',
//                         style: mediumStyle.copyWith(fontSize: 16.sp),
//                       ),
//                       trailing:
//                           _selectedCountry != null
//                               ? Row(
//                                 mainAxisSize: MainAxisSize.min,
//                                 children: [
//                                   Text(
//                                     '${_selectedCountry!['flag']} ${_selectedCountry!['name']}',
//                                     style: smallStyle,
//                                   ),
//                                   SizedBox(width: 8.w),
//                                   Icon(
//                                     Icons.arrow_forward_ios,
//                                     color: AppColors.white,
//                                     size: 16.sp,
//                                   ),
//                                 ],
//                               )
//                               : Icon(
//                                 Icons.arrow_forward_ios,
//                                 color: AppColors.white,
//                                 size: 16.sp,
//                               ),
//                       onTap: () async {
//                         final result = await Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (_) => const CountryScreen(),
//                           ),
//                         );
//                         if (result == true) {
//                           _loadCountry(); // reload from prefs
//                         }
//                       },
//                     ),
//                     SizedBox(height: 15.h),

//                     ProfileButton(
//                       iconPath: 'assets/icons/setting.svg',
//                       title: 'Settings',
//                       onTap: () {
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (_) => const SettingsScreen(),
//                           ),
//                         );
//                       },
//                     ),
//                     SizedBox(height: 15.h),

//                     ProfileButton(
//                       iconPath: 'assets/icons/help.svg',
//                       title: 'Help Center',
//                       onTap: () {
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (_) => const HelpCenterScreen(),
//                           ),
//                         );
//                       },
//                     ),
//                     SizedBox(height: 20.h),

//                     // Logout button
//                     CustomButton(
//                       backgroundColor: AppColors.rejected,
//                       textColor: Colors.white,
//                       onPressed: () => _showLogoutDialog(context),
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           SvgPicture.asset(
//                             "assets/icons/logout.svg",
//                             color: Colors.white,
//                             height: 20.h,
//                           ),
//                           SizedBox(width: 8.w),
//                           Text(
//                             "Logout",
//                             style: mediumStyle.copyWith(
//                               fontSize: 16.sp,
//                               color: Colors.white,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     SizedBox(height: 20.h),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//           // Bottom padding for floating navbar
//           SizedBox(height: 100.h),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:zkutz_barber/config/logger.dart';
import 'package:zkutz_barber/core/themes/font_styles.dart';
import 'package:zkutz_barber/core/themes/themes.dart';
import 'package:zkutz_barber/core/widgets/custom_button.dart';
import 'package:zkutz_barber/modules/auth/presentation/bloc/auth_bloc.dart';
import 'package:zkutz_barber/modules/profile/presentation/bloc/profile_bloc.dart';
import 'package:zkutz_barber/modules/profile/presentation/pages/edit_profile_screen.dart';
import 'package:zkutz_barber/modules/profile/presentation/pages/favorites_screen.dart';
import 'package:zkutz_barber/modules/profile/presentation/pages/country_screen.dart';
import 'package:zkutz_barber/modules/profile/presentation/pages/settings_screen.dart';
import 'package:zkutz_barber/modules/profile/presentation/pages/help_center_screen.dart';
import 'package:zkutz_barber/modules/profile/widgets/profile_button.dart';
import 'package:zkutz_barber/shared/models/user_model.dart';
import 'package:zkutz_barber/shared/services/shared_prefs_service.dart';

class ProfileContent extends StatelessWidget {
  const ProfileContent({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProfileBloc()..add(const LoadProfile()),
      child: BlocBuilder<ProfileBloc, ProfileState>(
        builder: (context, state) {
          if (state is ProfileLoaded) {
            return _ProfileContent(user: state.user);
          } else if (state is ProfileError) {
            return _ProfileError(message: state.message);
          }
          // else if (state is ProfileLoading) {
          //   // Only shown on fresh install (no cache)
          //   return const _ProfileLoading();
          // }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}

// class _ProfileLoading extends StatelessWidget {
//   const _ProfileLoading();

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.primary,
//       body: Center(child: CircularProgressIndicator(color: AppColors.white)),
//     );
//   }
// }

class _ProfileError extends StatelessWidget {
  final String message;
  const _ProfileError({required this.message});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64.sp, color: AppColors.rejected),
            SizedBox(height: 16.h),
            Text(message, style: normalTextStyle, textAlign: TextAlign.center),
            SizedBox(height: 16.h),
            ElevatedButton(
              onPressed: () {
                context.read<ProfileBloc>().add(
                  const LoadProfile(forceRefresh: true),
                );
              },
              child: Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileContent extends StatefulWidget {
  final UserModel user;
  const _ProfileContent({required this.user});

  @override
  State<_ProfileContent> createState() => __ProfileContentState();
}

class __ProfileContentState extends State<_ProfileContent> {
  Map<String, String>? _selectedCountry;

  @override
  void initState() {
    super.initState();
    _loadCountry();
  }

  Future<void> _loadCountry() async {
    final country = SharedPrefsService.getSelectedCountry();
    AppLogger.info('Loaded country: $country');
    setState(() {
      _selectedCountry = country;
    });
  }

  String get _fullName {
    final first = widget.user.firstName ?? '';
    final last = widget.user.lastName ?? '';
    if (first.isEmpty && last.isEmpty) {
      return widget.user.email.split('@').first;
    }
    return '$first $last'.trim();
  }

  String get _contact => widget.user.mobileNumber ?? widget.user.email;

  Future<void> _navigateToEdit(BuildContext context) async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => EditProfileScreen(user: widget.user)),
    );
    if (updated == true) {
      // Force refresh from server/local after edit
      context.read<ProfileBloc>().add(const LoadProfile(forceRefresh: true));
    }
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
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
                  style: normalTextStyle.copyWith(
                    color: AppColors.greyTextColor,
                  ),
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
    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        leadingWidth: 16.w,
        title: Text(
          "My Profile",
          style: mediumStyle.copyWith(fontSize: 18.sp, color: AppColors.white),
        ),
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: Icon(Icons.edit, color: AppColors.white),
            onPressed: () => _navigateToEdit(context),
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
                    // Profile picture
                    GestureDetector(
                      onTap: () => _navigateToEdit(context),
                      child: Stack(
                        children: [
                          CircleAvatar(
                            radius: 44.r,
                            backgroundColor:
                                AppColors.customCardBackgroundColor,
                            backgroundImage:
                                widget.user.profilePictureUrl != null
                                    ? NetworkImage(
                                      widget.user.profilePictureUrl!,
                                    )
                                    : null,
                            child:
                                widget.user.profilePictureUrl == null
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
                      _fullName,
                      style: mediumStyle.copyWith(
                        fontSize: 18.sp,
                        color: AppColors.white,
                      ),
                    ),
                    SizedBox(height: 5.h),
                    Text(
                      _contact,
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
                      onTap: () => _navigateToEdit(context),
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

                    // Country row with custom display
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
                      trailing:
                          _selectedCountry != null
                              ? Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${_selectedCountry!['flag']} ${_selectedCountry!['name']}',
                                    style: smallStyle.copyWith(
                                      color: AppColors.white,
                                      fontSize: 14.sp,
                                    ),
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
                          _loadCountry(); // reload from prefs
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
  }
}
