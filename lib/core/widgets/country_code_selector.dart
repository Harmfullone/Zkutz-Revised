import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zkutz_barber/core/themes/app_colors.dart';
import 'package:zkutz_barber/core/themes/font_styles.dart';

class Country {
  final String name;
  final String code;
  final String flag;

  const Country({required this.name, required this.code, required this.flag});
}

class CountryCodeSelector extends StatelessWidget {
  final Country selectedCountry;
  final ValueChanged<Country> onCountryChanged;

  const CountryCodeSelector({
    super.key,
    required this.selectedCountry,
    required this.onCountryChanged,
  });

  static const List<Country> countries = [
    Country(name: 'India', code: '+91', flag: '🇮🇳'),
    Country(name: 'United States', code: '+1', flag: '🇺🇸'),
    Country(name: 'United Kingdom', code: '+44', flag: '🇬🇧'),
    Country(name: 'Canada', code: '+1', flag: '🇨🇦'),
    Country(name: 'Australia', code: '+61', flag: '🇦🇺'),
    Country(name: 'Germany', code: '+49', flag: '🇩🇪'),
    Country(name: 'France', code: '+33', flag: '🇫🇷'),
    Country(name: 'Japan', code: '+81', flag: '🇯🇵'),
    Country(name: 'Singapore', code: '+65', flag: '🇸🇬'),
    Country(name: 'UAE', code: '+971', flag: '🇦🇪'),
    Country(name: 'Saudi Arabia', code: '+966', flag: '🇸🇦'),
    Country(name: 'Nepal', code: '+977', flag: '🇳🇵'),
    Country(name: 'Bangladesh', code: '+880', flag: '🇧🇩'),
    Country(name: 'Pakistan', code: '+92', flag: '🇵🇰'),
    Country(name: 'Sri Lanka', code: '+94', flag: '🇱🇰'),
  ];

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _showCountryPicker(context),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
        decoration: BoxDecoration(
          color: AppColors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: AppColors.greyBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(selectedCountry.flag, style: TextStyle(fontSize: 18.sp)),
            SizedBox(width: 6.w),
            Text(
              selectedCountry.code,
              style: normalTitleStyle.copyWith(
                color: AppColors.white,
                fontSize: 14.sp,
              ),
            ),
            SizedBox(width: 4.w),
            Icon(Icons.arrow_drop_down, color: AppColors.white, size: 20.sp),
          ],
        ),
      ),
    );
  }

  void _showCountryPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.primary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder:
          (context) => Container(
            height: 400.h,
            padding: EdgeInsets.all(16.w),
            child: Column(
              children: [
                // Handle bar
                Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: AppColors.greyBorder,
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  'Select Country',
                  style: mediumStyle.copyWith(
                    color: AppColors.white,
                    fontSize: 18.sp,
                  ),
                ),
                SizedBox(height: 16.h),
                Expanded(
                  child: ListView.builder(
                    itemCount: countries.length,
                    itemBuilder: (context, index) {
                      final country = countries[index];
                      final isSelected = country.code == selectedCountry.code;

                      return ListTile(
                        leading: Text(
                          country.flag,
                          style: TextStyle(fontSize: 24.sp),
                        ),
                        title: Text(
                          country.name,
                          style: normalTitleStyle.copyWith(
                            color: AppColors.white,
                            fontSize: 16.sp,
                          ),
                        ),
                        trailing: Text(
                          country.code,
                          style: smallStyle.copyWith(
                            color: AppColors.greyTextColor,
                            fontSize: 14.sp,
                          ),
                        ),
                        selected: isSelected,
                        selectedTileColor: AppColors.white.withValues(
                          alpha: 0.1,
                        ),
                        onTap: () {
                          onCountryChanged(country);
                          Navigator.pop(context);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
    );
  }
}
