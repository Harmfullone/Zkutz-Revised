import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zkutz_customer/core/themes/app_colors.dart';
import 'package:zkutz_customer/core/themes/font_styles.dart';

class StyleCard extends StatelessWidget {
  final String title;
  final String imageUrl;
  const StyleCard({super.key, required this.title, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 120,
          width: 120,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            color: AppColors.customCardBackgroundColor,
          ),
        ),
        SizedBox(height: 8.h),

        Text(title, style: smallStyle),
      ],
    );
  }
}
