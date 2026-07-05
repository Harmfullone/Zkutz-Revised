// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:zkutz_barber/core/themes/app_colors.dart';
// import 'package:zkutz_barber/core/themes/font_styles.dart';
// import 'package:zkutz_barber/core/widgets/country_code_selector.dart';

// import 'package:zkutz_barber/shared/services/shared_prefs_service.dart';

// class CountryScreen extends StatelessWidget {
//   const CountryScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.primary,
//       appBar: AppBar(
//         backgroundColor: AppColors.primary,
//         title: Text(
//           'Select Country',
//           style: mediumStyle.copyWith(color: AppColors.white),
//         ),
//         iconTheme: IconThemeData(color: AppColors.white),
//       ),
//       body: ListView.builder(
//         padding: EdgeInsets.all(16.w),
//         itemCount: CountryCodeSelector.countries.length,
//         itemBuilder: (context, index) {
//           final country = CountryCodeSelector.countries[index];
//           return ListTile(
//             leading: Text(country.flag, style: TextStyle(fontSize: 24.sp)),
//             title: Text(country.name, style: normalTitleStyle),
//             trailing: Text(
//               country.code,
//               style: smallStyle.copyWith(color: AppColors.greyTextColor),
//             ),
//             onTap: () async {
//               await SharedPrefsService.saveSelectedCountry(
//                 country.code,
//                 country.name,
//                 country.flag,
//               );
//               Navigator.pop(context, true);
//             },
//           );
//         },
//       ),
//     );
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:zkutz_customer/core/themes/app_colors.dart';
// import 'package:zkutz_customer/core/themes/font_styles.dart';
// import 'package:zkutz_customer/core/widgets/country_code_selector.dart';
// import 'package:zkutz_customer/shared/services/shared_prefs_service.dart';

// class CountryScreen extends StatelessWidget {
//   const CountryScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.primary,
//       appBar: AppBar(
//         backgroundColor: AppColors.primary,
//         title: Text(
//           'Select Country',
//           style: mediumStyle.copyWith(color: AppColors.white),
//         ),
//         iconTheme: IconThemeData(color: AppColors.white),
//       ),
//       body: ListView.builder(
//         padding: EdgeInsets.all(16.w),
//         itemCount: CountryCodeSelector.countries.length,
//         itemBuilder: (context, index) {
//           final country = CountryCodeSelector.countries[index];
//           return ListTile(
//             leading: Text(country.flag, style: TextStyle(fontSize: 24.sp)),
//             title: Text(
//               country.name,
//               style: normalTitleStyle.copyWith(
//                 color: AppColors.white, // ✅ white text
//                 fontSize: 16.sp,
//               ),
//             ),
//             trailing: Text(
//               country.code,
//               style: smallStyle.copyWith(
//                 color: AppColors.greyTextColor,
//                 fontSize: 14.sp,
//               ),
//             ),
//             onTap: () async {
//               await SharedPrefsService.saveSelectedCountry(
//                 country.code,
//                 country.name,
//                 country.flag,
//               );
//               Navigator.pop(context, true);
//             },
//           );
//         },
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zkutz_barber/core/themes/app_colors.dart';
import 'package:zkutz_barber/core/themes/font_styles.dart';
import 'package:zkutz_barber/core/widgets/country_code_selector.dart';
import 'package:zkutz_barber/shared/services/shared_prefs_service.dart';

class CountryScreen extends StatefulWidget {
  const CountryScreen({super.key});

  @override
  State<CountryScreen> createState() => _CountryScreenState();
}

class _CountryScreenState extends State<CountryScreen> {
  String? _selectedCountryCode;
  late List<Country> countries;

  @override
  void initState() {
    super.initState();
    countries = CountryCodeSelector.countries; // use existing list
    _loadSelectedCountry();
  }

  Future<void> _loadSelectedCountry() async {
    final saved = SharedPrefsService.getSelectedCountry();
    if (saved != null) {
      setState(() => _selectedCountryCode = saved['code']);
    }
  }

  Future<void> _selectCountry(Country country) async {
    await SharedPrefsService.saveSelectedCountry(
      country.code,
      country.name,
      country.flag,
    );
    setState(() => _selectedCountryCode = country.code);
    Navigator.pop(context, true); // return success
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: Text(
          'Country Selection',
          style: mediumStyle.copyWith(color: AppColors.white, fontSize: 18.sp),
        ),
        iconTheme: const IconThemeData(color: AppColors.white),
      ),
      body: ListView.builder(
        padding: EdgeInsets.all(16.w),
        itemCount: countries.length,
        itemBuilder: (context, index) {
          final country = countries[index];
          final isSelected = _selectedCountryCode == country.code;
          return RadioListTile<Country>(
            value: country,
            groupValue: countries.firstWhere(
              (c) => c.code == _selectedCountryCode,
              orElse: () => countries[0],
            ),
            onChanged: (selected) => _selectCountry(selected!),
            activeColor: AppColors.white,
            fillColor: WidgetStateProperty.resolveWith<Color?>((states) {
              if (states.contains(WidgetState.selected)) {
                return AppColors.white; // selected inner color
              }
              return AppColors
                  .white; // unselected outer border color? Actually fillColor controls the fill of the radio when selected and the border color when unselected? We'll use overlayColor instead.
            }),
            title: Row(
              children: [
                Text(country.flag, style: TextStyle(fontSize: 24.sp)),
                SizedBox(width: 12.w),
                Text(
                  country.name,
                  style: normalTitleStyle.copyWith(
                    color: AppColors.white,
                    fontSize: 16.sp,
                  ),
                ),
              ],
            ),
            controlAffinity: ListTileControlAffinity.trailing,
            tileColor:
                isSelected
                    ? AppColors.white.withOpacity(0.1)
                    : Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
          );
        },
      ),
    );
  }
}
