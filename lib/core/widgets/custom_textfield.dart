import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zkutz_customer/core/themes/app_colors.dart';
import 'package:zkutz_customer/core/themes/font_styles.dart';

class CustomTextfield extends StatelessWidget {
  final String hint;
  final bool isPassword;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final int? maxLength;
  final String? Function(String?)? validator;
  final List<TextInputFormatter>? inputFormatters;

  const CustomTextfield({
    super.key,
    this.isPassword = false,
    required this.hint,
    required this.controller,
    this.keyboardType,
    this.maxLength,
    this.validator,
    this.inputFormatters,
  });

  // ✅ Safe text style – ensures fontSize > 0
  TextStyle _safeTextStyle(TextStyle style) {
    final fontSize = style.fontSize;
    if (fontSize != null && fontSize <= 0) {
      return style.copyWith(fontSize: 14.0);
    }
    return style;
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: validator != null ? null : 58.h,
      child: validator != null
          ? TextFormField(
              controller: controller,
              obscureText: isPassword,
              keyboardType: keyboardType,
              maxLength: maxLength,
              inputFormatters: inputFormatters,
              validator: validator,
              decoration: _buildDecoration(),
              cursorColor: Colors.white,
              // style: normalTextStyle,
              style: _safeTextStyle(normalTextStyle),
            )
          : TextField(
              controller: controller,
              obscureText: isPassword,
              keyboardType: keyboardType,
              maxLength: maxLength,
              inputFormatters: inputFormatters,
              decoration: _buildDecoration(),
              cursorColor: Colors.white,
              // style: normalTextStyle,
              style: _safeTextStyle(normalTextStyle),
            ),
    );
  }

  InputDecoration _buildDecoration() {
    double safeSp(double size) {
      final result = size.sp;
      // If result is <= 0, return a safe fallback (12 is a common base)
      return result > 0 ? result : 12.0;
    }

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
      hintStyle: TextStyle(color: Color(0xff8F8F8F), fontSize: safeSp(14)),
      hintText: hint,
      counterText: maxLength != null ? null : "",
    );
  }
}
