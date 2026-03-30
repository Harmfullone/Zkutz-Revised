import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zkutz_customer/core/themes/app_colors.dart';
import 'package:zkutz_customer/core/themes/font_styles.dart';
import 'package:zkutz_customer/core/widgets/country_code_selector.dart';
import 'package:zkutz_customer/shared/services/shared_prefs_service.dart';

class CountryScreen extends StatelessWidget {
  const CountryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: Text(
          'Select Country',
          style: mediumStyle.copyWith(color: AppColors.white),
        ),
        iconTheme: IconThemeData(color: AppColors.white),
      ),
      body: ListView.builder(
        padding: EdgeInsets.all(16.w),
        itemCount: CountryCodeSelector.countries.length,
        itemBuilder: (context, index) {
          final country = CountryCodeSelector.countries[index];
          return ListTile(
            leading: Text(country.flag, style: TextStyle(fontSize: 24.sp)),
            title: Text(country.name, style: normalTitleStyle),
            trailing: Text(
              country.code,
              style: smallStyle.copyWith(color: AppColors.greyTextColor),
            ),
            onTap: () async {
              await SharedPrefsService.saveSelectedCountry(
                country.code,
                country.name,
                country.flag,
              );
              Navigator.pop(context, true);
            },
          );
        },
      ),
    );
  }
}
