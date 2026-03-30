import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zkutz_barber/core/themes/app_colors.dart';
  import 'package:zkutz_barber/core/themes/font_styles.dart';

class CustomTextfield extends StatelessWidget {
  final String hint;
  final bool isPassword;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final int? maxLength;
  final int? maxLines;
  final String? Function(String?)? validator;
  final List<TextInputFormatter>? inputFormatters;

  const CustomTextfield({
    super.key,
    this.isPassword = false,
    required this.hint,
    required this.controller,
    this.keyboardType,
    this.maxLength,
    this.maxLines = 1,
    this.validator,
    this.inputFormatters,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: validator != null ? null : 58.h,
      child:
          validator != null
              ? TextFormField(
                controller: controller,
                obscureText: isPassword,
                keyboardType: keyboardType,
                maxLength: maxLength,
                maxLines: maxLines,
                inputFormatters: inputFormatters,
                validator: validator,
                decoration: _buildDecoration(),
                cursorColor: Colors.white,
                style: normalTextStyle,
              )
              : TextField(
                controller: controller,
                obscureText: isPassword,
                keyboardType: keyboardType,
                maxLength: maxLength,
                maxLines: maxLines,
                inputFormatters: inputFormatters,
                decoration: _buildDecoration(),
                cursorColor: Colors.white,
                style: normalTextStyle,
              ),
    );
  }

  InputDecoration _buildDecoration() {
    return InputDecoration(
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide(color: AppColors.greyBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide(color: AppColors.white),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide(color: AppColors.rejected),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide(color: AppColors.rejected),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide(color: AppColors.greyBorder),
      ),
      contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 18.h),
      hintStyle: TextStyle(color: Color(0xff8F8F8F), fontSize: 14.sp),
      hintText: hint,
      counterText: maxLength != null ? null : "",
    );
  }
}
