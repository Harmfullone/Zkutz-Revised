import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zkutz_customer/core/themes/app_colors.dart';
import 'package:zkutz_customer/core/themes/font_styles.dart';
import 'package:zkutz_customer/core/widgets/country_code_selector.dart';

class PhoneNumberInput extends StatefulWidget {
  final TextEditingController controller;
  final String? hint;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<Country>? onCountryChanged;
  final Country? initialCountry;

  const PhoneNumberInput({
    super.key,
    required this.controller,
    this.hint,
    this.validator,
    this.onChanged,
    this.onCountryChanged,
    this.initialCountry,
  });

  @override
  State<PhoneNumberInput> createState() => PhoneNumberInputState();
}

class PhoneNumberInputState extends State<PhoneNumberInput> {
  late Country _selectedCountry;

  @override
  void initState() {
    super.initState();
    _selectedCountry =
        widget.initialCountry ??
        const Country(name: 'India', code: '+91', flag: '🇮🇳');
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            // Country code selector
            CountryCodeSelector(
              selectedCountry: _selectedCountry,
              onCountryChanged: (country) {
                setState(() {
                  _selectedCountry = country;
                });
                widget.onCountryChanged?.call(country);
              },
            ),
            SizedBox(width: 12.w),
            // Phone number input
            Expanded(
              child: TextFormField(
                controller: widget.controller,
                keyboardType: TextInputType.phone,
                style: normalTitleStyle.copyWith(
                  color: AppColors.white,
                  fontSize: 14.sp,
                ),
                decoration: InputDecoration(
                  hintText: widget.hint ?? "Enter phone number",
                  hintStyle: smallStyle.copyWith(
                    color: AppColors.greyTextColor,
                    fontSize: 14.sp,
                  ),
                  filled: true,
                  fillColor: AppColors.white.withValues(alpha: 0.1),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: BorderSide(
                      color: AppColors.greyBorder,
                      width: 1.w,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: BorderSide(
                      color: AppColors.greyBorder,
                      width: 1.w,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: BorderSide(color: AppColors.white, width: 1.w),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: BorderSide(
                      color: AppColors.rejected,
                      width: 1.w,
                    ),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: BorderSide(
                      color: AppColors.rejected,
                      width: 1.w,
                    ),
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 16.h,
                  ),
                ),
                validator: widget.validator,
                onChanged: widget.onChanged,
              ),
            ),
          ],
        ),
      ],
    );
  }

  String getFullPhoneNumber() {
    return '${_selectedCountry.code}${widget.controller.text.trim()}';
  }

  Country get selectedCountry => _selectedCountry;
}
