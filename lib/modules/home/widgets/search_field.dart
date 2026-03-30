import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zkutz_customer/core/themes/app_colors.dart';
import 'package:zkutz_customer/core/themes/font_styles.dart';



class SearchField extends StatelessWidget {
  const SearchField({
    required this.hintText,
    required this.label,
    this.controller,
    this.onSubmitCallcak,
    this.prefixIcon,
    super.key,
  });
  final String? label;
  final String? hintText;
  final Widget? prefixIcon;
  final TextEditingController? controller;
  final Function(String)? onSubmitCallcak;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60.h,
      child: Column(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 335.w,
              
                child: TextFormField(
                  onTapOutside: (event) {
                    FocusScope.of(context).unfocus();
                  },
                  controller: controller,
                  onFieldSubmitted: (value) {
                    onSubmitCallcak?.call(value);
                  },
                  decoration: InputDecoration(
                    prefixIcon: prefixIcon != null
                        ? Padding(
                            padding: EdgeInsets.only(left: 16.w, right: 4.w),
                            child: prefixIcon,
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: AppColors.greyBorder,
                      ),
                      borderRadius: BorderRadius.circular(
                        80.r,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: AppColors.greyBorder,
                      ),
                      borderRadius: BorderRadius.circular(
                        80.r,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: AppColors.greyBorder,
                      ),
                      borderRadius: BorderRadius.circular(
                        80.r,
                      ),
                    ),
                    filled: true,
                    hintStyle:
                        smallStyle.copyWith(
                              color: AppColors.greyTextColor,
                              fontSize: 15.sp
                            ),
                    hintText: hintText,
                    fillColor: AppColors.customCardBackgroundColor,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
