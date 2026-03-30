import 'dart:io';
import 'package:dio/dio.dart' show MultipartFile;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:zkutz_barber/core/themes/font_styles.dart';
import 'package:zkutz_barber/core/themes/themes.dart';
import 'package:zkutz_barber/shared/models/user_model.dart';
import 'package:zkutz_barber/shared/services/shared_prefs_service.dart';
import 'package:zkutz_barber/shared/services/user_service.dart';

class EditProfileScreen extends StatefulWidget {
  final UserModel? user;
  const EditProfileScreen({super.key, this.user});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _firstController;
  late TextEditingController _lastController;
  final _picker = ImagePicker();
  File? _pickedImage;
  bool _saving = false;
  UserModel? _currentUser;

  @override
  void initState() {
    super.initState();
    _firstController = TextEditingController();
    _lastController = TextEditingController();
    // _loadUserDetails();
    _loadUserData();
  }

  // Future<void> _loadUserDetails() async {
  //   try {
  //     final user = await UserService.fetchAndStoreUserDetails();
  //     if (user != null) {
  //       setState(() {
  //         _currentUser = user;
  //         _firstController.text = user.firstName ?? '';
  //         _lastController.text = user.lastName ?? '';
  //       });
  //     }
  //   } catch (e) {
  //     // If fetch fails, fall back to widget.user
  //     setState(() {
  //       _currentUser = widget.user;
  //       _firstController.text = widget.user?.firstName ?? '';
  //       _lastController.text = widget.user?.lastName ?? '';
  //     });
  //   }
  // }

  /// Loads user data from widget.user or from SharedPrefs (no API call)
  void _loadUserData() {
    final user = widget.user ?? SharedPrefsService.getUser();
    if (user != null) {
      _currentUser = user;
      _firstController.text = user.firstName ?? '';
      _lastController.text = user.lastName ?? '';
    }
  }

  @override
  void dispose() {
    _firstController.dispose();
    _lastController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final source = await _showImageSourceDialog();
    if (source == null) return;

    try {
      final pickedFile = await _picker.pickImage(source: source);
      if (pickedFile == null) return;

      // Crop the image
      final croppedFile = await _cropImage(File(pickedFile.path));
      if (croppedFile == null) return;

      setState(() => _pickedImage = croppedFile);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error picking image: $e'),
            backgroundColor: AppColors.rejected,
          ),
        );
      }
    }
  }

  Future<ImageSource?> _showImageSourceDialog() async {
    return showDialog<ImageSource>(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: AppColors.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.r),
            ),
            title: Text(
              'Select Image Source',
              style: mediumStyle.copyWith(color: AppColors.white),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: Icon(Icons.camera_alt, color: AppColors.primary),
                  title: Text(
                    'Camera',
                    style: smallStyle.copyWith(color: AppColors.white),
                  ),
                  onTap: () => Navigator.of(context).pop(ImageSource.camera),
                ),
                ListTile(
                  leading: Icon(Icons.photo_library, color: AppColors.primary),
                  title: Text(
                    'Gallery',
                    style: smallStyle.copyWith(color: AppColors.white),
                  ),
                  onTap: () => Navigator.of(context).pop(ImageSource.gallery),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  'Cancel',
                  style: smallStyle.copyWith(color: AppColors.greyTextColor),
                ),
              ),
            ],
          ),
    );
  }

  Future<File?> _cropImage(File imageFile) async {
    final topPadding = MediaQuery.of(context).padding.top;
    final croppedFile = await ImageCropper().cropImage(
      sourcePath: imageFile.path,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Crop Image',
          toolbarColor: AppColors.primary,
          toolbarWidgetColor: Colors.white,
          initAspectRatio: CropAspectRatioPreset.square,
          lockAspectRatio: true,
          statusBarColor: AppColors.primary,
          activeControlsWidgetColor: AppColors.primary,
        ),
        IOSUiSettings(title: 'Crop Image', rectX: 0, rectY: topPadding + 10),
      ],
    );

    return croppedFile != null ? File(croppedFile.path) : null;
  }

  // Future<void> _save() async {
  //   if (!_formKey.currentState!.validate()) return;
  //   setState(() => _saving = true);
  //   try {
  //     // Fetch latest user details to check if profile exists
  //     await UserService.fetchAndStoreUserDetails();
  //     final latestUser = SharedPrefsService.getUser();

  //     MultipartFile? file;
  //     if (_pickedImage != null) {
  //       file = await MultipartFile.fromFile(
  //         _pickedImage!.path,
  //         filename: _pickedImage!.path.split(Platform.pathSeparator).last,
  //       );
  //     }

  //     final isProfileEmpty =
  //         latestUser?.firstName == null &&
  //         latestUser?.lastName == null &&
  //         latestUser?.profilePictureUrl == null;

  //     if (isProfileEmpty) {
  //       await UserService.createUserProfile(
  //         firstName:
  //             _firstController.text.trim().isEmpty
  //                 ? null
  //                 : _firstController.text.trim(),
  //         lastName:
  //             _lastController.text.trim().isEmpty
  //                 ? null
  //                 : _lastController.text.trim(),
  //         profilePicture: file,
  //       );
  //     } else {
  //       await UserService.updateUserProfile(
  //         firstName:
  //             _firstController.text.trim().isEmpty
  //                 ? null
  //                 : _firstController.text.trim(),
  //         lastName:
  //             _lastController.text.trim().isEmpty
  //                 ? null
  //                 : _lastController.text.trim(),
  //         profilePicture: file,
  //       );
  //     }

  //     if (mounted) Navigator.pop(context, true); // indicate success
  //   } catch (e) {
  //     if (mounted) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(
  //           content: Text('Update failed: $e'),
  //           backgroundColor: AppColors.rejected,
  //         ),
  //       );
  //     }
  //   } finally {
  //     if (mounted) setState(() => _saving = false);
  //   }
  // }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      MultipartFile? file;
      if (_pickedImage != null) {
        file = await MultipartFile.fromFile(
          _pickedImage!.path,
          filename: _pickedImage!.path.split(Platform.pathSeparator).last,
        );
      }

      final user = SharedPrefsService.getUser();
      final hasNoProfile =
          user?.firstName == null &&
          user?.lastName == null &&
          user?.profilePictureUrl == null;

      UserModel? updatedUser;
      if (hasNoProfile) {
        updatedUser = await UserService.createUserProfile(
          firstName:
              _firstController.text.trim().isNotEmpty
                  ? _firstController.text.trim()
                  : null,
          lastName:
              _lastController.text.trim().isNotEmpty
                  ? _lastController.text.trim()
                  : null,
          profilePicture: file,
        );
      } else {
        updatedUser = await UserService.updateUserProfile(
          firstName:
              _firstController.text.trim().isNotEmpty
                  ? _firstController.text.trim()
                  : null,
          lastName:
              _lastController.text.trim().isNotEmpty
                  ? _lastController.text.trim()
                  : null,
          profilePicture: file,
        );
      }

      if (updatedUser != null && mounted) {
        Navigator.pop(context, true); // indicate success
      } else {
        throw Exception('Update failed – no user data returned');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Update failed: $e'),
            backgroundColor: AppColors.rejected,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileUrl =
        _currentUser?.profilePictureUrl ?? widget.user?.profilePictureUrl;
    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: Text(
          'Edit Profile',
          style: mediumStyle.copyWith(fontSize: 18.sp, color: AppColors.white),
        ),
        iconTheme: IconThemeData(color: AppColors.white),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 24.h),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 60.r,
                      backgroundColor: AppColors.customCardBackgroundColor,
                      backgroundImage:
                          _pickedImage != null
                              ? FileImage(_pickedImage!)
                              : (profileUrl != null
                                  ? NetworkImage(profileUrl) as ImageProvider
                                  : null),
                      child:
                          (_pickedImage == null && profileUrl == null)
                              ? Icon(Icons.camera_alt, size: 36.sp)
                              : null,
                    ),
                    Positioned(
                      bottom: 4,
                      right: 4,
                      child: Container(
                        padding: EdgeInsets.all(6.w),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.edit,
                          size: 18.sp,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 28.h),
              TextFormField(
                controller: _firstController,
                style: normalTextStyle.copyWith(color: AppColors.white),
                decoration: InputDecoration(
                  labelText: 'First Name',
                  labelStyle: normalTextStyle.copyWith(
                    color: AppColors.greyTextColor,
                  ),
                ),
                validator: (v) => null,
              ),
              SizedBox(height: 16.h),
              TextFormField(
                controller: _lastController,
                style: normalTextStyle.copyWith(color: AppColors.white),
                decoration: InputDecoration(
                  labelText: 'Last Name',
                  labelStyle: normalTextStyle.copyWith(
                    color: AppColors.greyTextColor,
                  ),
                ),
                validator: (v) => null,
              ),
              SizedBox(height: 32.h),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.white,
                    foregroundColor: AppColors.primary,
                    padding: EdgeInsets.symmetric(vertical: 14.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  child:
                      _saving
                          ? SizedBox(
                            height: 22.sp,
                            width: 22.sp,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.primary,
                            ),
                          )
                          : Text(
                            'Save Changes',
                            style: mediumStyle.copyWith(
                              fontSize: 14.sp,
                              color: AppColors.primary,
                            ),
                          ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// import 'dart:io';
// import 'package:dio/dio.dart' show MultipartFile;
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:image_cropper/image_cropper.dart';
// import 'package:zkutz_barber/core/themes/font_styles.dart';
// import 'package:zkutz_barber/core/themes/themes.dart';
// import 'package:zkutz_barber/shared/models/user_model.dart';
// import 'package:zkutz_barber/shared/services/shared_prefs_service.dart';
// import 'package:zkutz_barber/shared/services/user_service.dart';

// class EditProfileScreen extends StatefulWidget {
//   final UserModel? user;
//   const EditProfileScreen({super.key, this.user});

//   @override
//   State<EditProfileScreen> createState() => _EditProfileScreenState();
// }

// class _EditProfileScreenState extends State<EditProfileScreen> {
//   final _formKey = GlobalKey<FormState>();
//   late TextEditingController _firstController;
//   late TextEditingController _lastController;
//   final _picker = ImagePicker();
//   File? _pickedImage;
//   bool _saving = false;
//   UserModel? _currentUser;

//   @override
//   void initState() {
//     super.initState();
//     _firstController = TextEditingController();
//     _lastController = TextEditingController();
//     _loadUserData();
//   }

//   /// Loads user data from widget.user or from SharedPrefs (no API call)
//   void _loadUserData() {
//     final user = widget.user ?? SharedPrefsService.getUser();
//     if (user != null) {
//       _currentUser = user;
//       _firstController.text = user.firstName ?? '';
//       _lastController.text = user.lastName ?? '';
//     }
//   }

//   @override
//   void dispose() {
//     _firstController.dispose();
//     _lastController.dispose();
//     super.dispose();
//   }

//   Future<void> _pickImage() async {
//     final source = await _showImageSourceDialog();
//     if (source == null) return;

//     try {
//       final pickedFile = await _picker.pickImage(source: source);
//       if (pickedFile == null) return;

//       // Crop the image
//       final croppedFile = await _cropImage(File(pickedFile.path));
//       if (croppedFile == null) return;

//       setState(() => _pickedImage = croppedFile);
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Error picking image: $e'),
//             backgroundColor: AppColors.rejected,
//           ),
//         );
//       }
//     }
//   }

//   Future<ImageSource?> _showImageSourceDialog() async {
//     return showDialog<ImageSource>(
//       context: context,
//       builder:
//           (context) => AlertDialog(
//             backgroundColor: AppColors.primary,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(16.r),
//             ),
//             title: Text(
//               'Select Image Source',
//               style: mediumStyle.copyWith(color: AppColors.white),
//             ),
//             content: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 ListTile(
//                   leading: Icon(Icons.camera_alt, color: AppColors.primary),
//                   title: Text(
//                     'Camera',
//                     style: smallStyle.copyWith(color: AppColors.white),
//                   ),
//                   onTap: () => Navigator.of(context).pop(ImageSource.camera),
//                 ),
//                 ListTile(
//                   leading: Icon(Icons.photo_library, color: AppColors.primary),
//                   title: Text(
//                     'Gallery',
//                     style: smallStyle.copyWith(color: AppColors.white),
//                   ),
//                   onTap: () => Navigator.of(context).pop(ImageSource.gallery),
//                 ),
//               ],
//             ),
//             actions: [
//               TextButton(
//                 onPressed: () => Navigator.of(context).pop(),
//                 child: Text(
//                   'Cancel',
//                   style: smallStyle.copyWith(color: AppColors.greyTextColor),
//                 ),
//               ),
//             ],
//           ),
//     );
//   }

//   Future<File?> _cropImage(File imageFile) async {
//     final topPadding = MediaQuery.of(context).padding.top;
//     final croppedFile = await ImageCropper().cropImage(
//       sourcePath: imageFile.path,
//       uiSettings: [
//         AndroidUiSettings(
//           toolbarTitle: 'Crop Image',
//           toolbarColor: AppColors.primary,
//           toolbarWidgetColor: Colors.white,
//           initAspectRatio: CropAspectRatioPreset.square,
//           lockAspectRatio: true,
//           statusBarColor: AppColors.primary,
//           activeControlsWidgetColor: AppColors.primary,
//         ),
//         IOSUiSettings(title: 'Crop Image', rectX: 0, rectY: topPadding + 10),
//       ],
//     );

//     return croppedFile != null ? File(croppedFile.path) : null;
//   }

//   Future<void> _save() async {
//     if (!_formKey.currentState!.validate()) return;
//     setState(() => _saving = true);
//     try {
//       MultipartFile? file;
//       if (_pickedImage != null) {
//         file = await MultipartFile.fromFile(
//           _pickedImage!.path,
//           filename: _pickedImage!.path.split(Platform.pathSeparator).last,
//         );
//       }

//       final user = SharedPrefsService.getUser();
//       final hasNoProfile =
//           user?.firstName == null &&
//           user?.lastName == null &&
//           user?.profilePictureUrl == null;

//       UserModel? updatedUser;
//       if (hasNoProfile) {
//         updatedUser = await UserService.createUserProfile(
//           firstName:
//               _firstController.text.trim().isNotEmpty
//                   ? _firstController.text.trim()
//                   : null,
//           lastName:
//               _lastController.text.trim().isNotEmpty
//                   ? _lastController.text.trim()
//                   : null,
//           profilePicture: file,
//         );
//       } else {
//         updatedUser = await UserService.updateUserProfile(
//           firstName:
//               _firstController.text.trim().isNotEmpty
//                   ? _firstController.text.trim()
//                   : null,
//           lastName:
//               _lastController.text.trim().isNotEmpty
//                   ? _lastController.text.trim()
//                   : null,
//           profilePicture: file,
//         );
//       }

//       if (updatedUser != null && mounted) {
//         Navigator.pop(context, true); // indicate success
//       } else {
//         throw Exception('Update failed – no user data returned');
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Update failed: $e'),
//             backgroundColor: AppColors.rejected,
//           ),
//         );
//       }
//     } finally {
//       if (mounted) setState(() => _saving = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final profileUrl = _currentUser?.profilePictureUrl;
//     return Scaffold(
//       backgroundColor: AppColors.primary,
//       appBar: AppBar(
//         backgroundColor: AppColors.primary,
//         title: Text(
//           'Edit Profile',
//           style: mediumStyle.copyWith(fontSize: 18.sp, color: AppColors.white),
//         ),
//         iconTheme: IconThemeData(color: AppColors.white),
//       ),
//       body: SingleChildScrollView(
//         padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 24.h),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.center,
//             children: [
//               GestureDetector(
//                 onTap: _pickImage,
//                 child: Stack(
//                   children: [
//                     CircleAvatar(
//                       radius: 60.r,
//                       backgroundColor: AppColors.customCardBackgroundColor,
//                       backgroundImage:
//                           _pickedImage != null
//                               ? FileImage(_pickedImage!)
//                               : (profileUrl != null
//                                   ? NetworkImage(profileUrl) as ImageProvider
//                                   : null),
//                       child:
//                           (_pickedImage == null && profileUrl == null)
//                               ? Icon(Icons.camera_alt, size: 36.sp)
//                               : null,
//                     ),
//                     Positioned(
//                       bottom: 4,
//                       right: 4,
//                       child: Container(
//                         padding: EdgeInsets.all(6.w),
//                         decoration: BoxDecoration(
//                           color: AppColors.white,
//                           shape: BoxShape.circle,
//                         ),
//                         child: Icon(
//                           Icons.edit,
//                           size: 18.sp,
//                           color: AppColors.primary,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               SizedBox(height: 28.h),
//               TextFormField(
//                 controller: _firstController,
//                 style: normalTextStyle.copyWith(color: AppColors.white),
//                 decoration: InputDecoration(
//                   labelText: 'First Name',
//                   labelStyle: normalTextStyle.copyWith(
//                     color: AppColors.greyTextColor,
//                   ),
//                 ),
//                 validator: (v) => null,
//               ),
//               SizedBox(height: 16.h),
//               TextFormField(
//                 controller: _lastController,
//                 style: normalTextStyle.copyWith(color: AppColors.white),
//                 decoration: InputDecoration(
//                   labelText: 'Last Name',
//                   labelStyle: normalTextStyle.copyWith(
//                     color: AppColors.greyTextColor,
//                   ),
//                 ),
//                 validator: (v) => null,
//               ),
//               SizedBox(height: 32.h),
//               SizedBox(
//                 width: double.infinity,
//                 child: ElevatedButton(
//                   onPressed: _saving ? null : _save,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: AppColors.white,
//                     foregroundColor: AppColors.primary,
//                     padding: EdgeInsets.symmetric(vertical: 14.h),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12.r),
//                     ),
//                   ),
//                   child:
//                       _saving
//                           ? SizedBox(
//                             height: 22.sp,
//                             width: 22.sp,
//                             child: CircularProgressIndicator(
//                               strokeWidth: 2,
//                               color: AppColors.primary,
//                             ),
//                           )
//                           : Text(
//                             'Save Changes',
//                             style: mediumStyle.copyWith(
//                               fontSize: 14.sp,
//                               color: AppColors.primary,
//                             ),
//                           ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
