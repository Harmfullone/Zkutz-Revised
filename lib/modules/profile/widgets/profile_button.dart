import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:zkutz_barber/core/themes/font_styles.dart';
import 'package:zkutz_barber/core/themes/themes.dart';

class ProfileButton extends StatelessWidget {
  final VoidCallback? onTap;
  final String? title;
  final String iconPath;
  final String? suffixIconPath;
  const ProfileButton({
    super.key,
    this.onTap,
    this.title,
    required this.iconPath,
    this.suffixIconPath,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        print('ProfileButton InkWell tapped: $title');
        if (onTap != null) {
          print('Calling onTap callback');
          onTap!();
        } else {
          print('onTap is null');
        }
      },
      borderRadius: BorderRadius.circular(50),
      child: Container(
        height: 52.h,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: AppColors.customCardBackgroundColor,
          borderRadius: BorderRadius.circular(50),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                SvgPicture.asset(iconPath, height: 20.h),
                SizedBox(width: 15.w),
                Text(title ?? "", style: mediumStyle.copyWith(fontSize: 16.sp)),
              ],
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              color: AppColors.white,
              size: 16.sp,
            ),
          ],
        ),
      ),
    );
  }
}
