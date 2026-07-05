import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zkutz_customer/core/themes/app_colors.dart';
import 'package:zkutz_customer/modules/profile/presentation/bloc/user_bloc.dart';
import 'package:zkutz_customer/shared/services/image_picker_service.dart';
import 'package:zkutz_customer/shared/services/shared_prefs_service.dart';

class EditProfileScreen extends StatefulWidget {
  final String? initialFirstName;
  final String? initialLastName;
  final String? initialAvatarUrl;

  const EditProfileScreen({
    super.key,
    this.initialFirstName,
    this.initialLastName,
    this.initialAvatarUrl,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  String? _avatarUrl;

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController(
      text: widget.initialFirstName ?? '',
    );
    _lastNameController = TextEditingController(
      text: widget.initialLastName ?? '',
    );
    _avatarUrl = widget.initialAvatarUrl;
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    super.dispose();
  }

  void _pickAvatar() async {
    final pickerService = ImagePickerService();
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Choose Image Source',
                style: GoogleFonts.urbanist(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.white,
                ),
              ),
              SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    icon: Icon(Icons.camera_alt),
                    label: Text('Camera'),
                    onPressed: () async {
                      Navigator.pop(context);
                      final imageFile = await pickerService.pickImage(
                        fromCamera: true,
                      );
                      if (imageFile != null) {
                        setState(() => _avatarUrl = imageFile.path);
                      }
                    },
                  ),
                  ElevatedButton.icon(
                    icon: Icon(Icons.photo_library),
                    label: Text('Gallery'),
                    onPressed: () async {
                      Navigator.pop(context);
                      final imageFile = await pickerService.pickImage(
                        fromCamera: false,
                      );
                      if (imageFile != null) {
                        setState(() => _avatarUrl = imageFile.path);
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _saveProfile() {
    final userBloc = context.read<UserBloc>();
    final currentUser = SharedPrefsService.getUser();
    if (currentUser != null) {
      final updatedUser = currentUser.copyWith(
        firstName: _firstNameController.text,
        lastName: _lastNameController.text,
        profilePicture: _avatarUrl,
      );
      userBloc.add(EditUserEvent(user: updatedUser));
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<UserBloc, UserState>(
      listener: (context, state) {
        if (state is UserError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        } else if (state is UserLoaded) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Profile updated successfully'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          title: Text(
            'Edit Profile',
            style: GoogleFonts.urbanist(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.white,
            ),
          ),
          leading: IconButton(
            icon: const Icon(Icons.close, color: AppColors.white),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        backgroundColor: AppColors.primary,
        body: SafeArea(
          child: SingleChildScrollView(
            // 👈 FIX: Added to prevent overflow
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
            child: Column(
              children: [
                GestureDetector(
                  onTap: _pickAvatar,
                  child: CircleAvatar(
                    radius: 48.w,
                    backgroundColor: AppColors.white,
                    backgroundImage:
                        _avatarUrl != null && _avatarUrl!.isNotEmpty
                        ? (_avatarUrl!.startsWith('http')
                              ? NetworkImage(_avatarUrl!)
                              : FileImage(File(_avatarUrl!)))
                        : null,
                    child: (_avatarUrl == null || _avatarUrl!.isEmpty)
                        ? Icon(
                            Icons.person,
                            size: 48.w,
                            color: AppColors.primary,
                          )
                        : null,
                  ),
                ),
                SizedBox(height: 32.h),
                TextField(
                  controller: _firstNameController,
                  style: GoogleFonts.urbanist(
                    fontSize: 16.sp,
                    color: AppColors.white,
                  ),
                  decoration: InputDecoration(
                    labelText: 'First Name',
                    labelStyle: GoogleFonts.urbanist(
                      fontSize: 14.sp,
                      color: AppColors.greyTextColor,
                    ),
                    filled: true,
                    fillColor: AppColors.customCardBackgroundColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30.r),
                    ),
                  ),
                ),
                SizedBox(height: 20.h),
                TextField(
                  controller: _lastNameController,
                  style: GoogleFonts.urbanist(
                    fontSize: 16.sp,
                    color: AppColors.white,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Last Name',
                    labelStyle: GoogleFonts.urbanist(
                      fontSize: 14.sp,
                      color: AppColors.greyTextColor,
                    ),
                    filled: true,
                    fillColor: AppColors.customCardBackgroundColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30.r),
                    ),
                  ),
                ),
                SizedBox(height: 32.h),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.greyTextColor,
                          foregroundColor: AppColors.white,
                          padding: EdgeInsets.symmetric(vertical: 16.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                        child: const Text('Cancel'),
                      ),
                    ),
                    SizedBox(width: 16.w),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _saveProfile,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.white,
                          foregroundColor: AppColors.primary,
                          padding: EdgeInsets.symmetric(vertical: 16.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                        child: const Text('Save'),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20.h), // extra bottom padding
              ],
            ),
          ),
        ),
      ),
    );
  }
}
