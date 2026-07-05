import 'package:flutter/material.dart';
import 'package:zkutz_barber/core/themes/app_colors.dart';
import 'package:zkutz_barber/core/themes/font_styles.dart';
import 'package:zkutz_barber/core/widgets/custom_button.dart';

class CustomTextButton extends StatelessWidget {
  final String title;
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color? textColor;

  const CustomTextButton({
    super.key,
    required this.title,
    required this.onPressed,
    this.backgroundColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return CustomButton(
      onPressed: onPressed ?? () {},
      backgroundColor: backgroundColor ?? AppColors.white,
      child: Text(
        title,
        style: normalTitleStyle.copyWith(
          color: textColor ?? AppColors.primary,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
    );
  }
}
