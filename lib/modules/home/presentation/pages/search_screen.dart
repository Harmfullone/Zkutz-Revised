import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:zkutz_barber/core/themes/font_styles.dart';
import 'package:zkutz_barber/core/themes/themes.dart';
import 'package:zkutz_barber/modules/home/widgets/search_field.dart';
import 'package:zkutz_barber/modules/home/widgets/shop_card.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,

      appBar: AppBar(
        toolbarHeight: 60.h,

        backgroundColor: AppColors.primary,
        elevation: 0,
        leadingWidth: 0,
        leading: SizedBox(width: 0),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => Navigator.of(context).maybePop(),
              child: Container(
                margin: EdgeInsets.only(left: 0),
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  color: const Color(0xFF201F1F),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.greyBorder, width: 1),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.arrow_back_ios_new,
                  color: AppColors.white,
                  size: 20.h,
                ),
              ),
            ),
            SizedBox(width: 20.w),
            Text(
              "Nearby Barber shops",
              style: mediumStyle.copyWith(fontSize: 18.sp),
            ),
          ],
        ),
      ),
      body: Padding(
        padding: EdgeInsetsGeometry.symmetric(horizontal: 16.w),
        child: Column(
          children: [
            SizedBox(height: 15.h),
            Align(
              alignment: Alignment.center,
              child: SearchField(
                hintText: 'Search',
                label: 'label',
                prefixIcon: SvgPicture.asset(
                  "assets/icons/search.svg",
                  height: 12.sp,
                  width: 12.sp,
                ),
              ),
            ),
            SizedBox(height: 10.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("23 Shops", style: normalTextStyle),
                Row(
                  children: [
                    rowWithIcon("assets/icons/filter.svg", "Filter"),
                    SizedBox(width: 18.w),
                    rowWithIcon("assets/icons/sort.svg", "Sort By"),
                  ],
                ),
              ],
            ),
            SizedBox(height: 10.h),

            Expanded(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: 6,
                itemBuilder:
                    (context, index) => Padding(
                      padding: EdgeInsets.symmetric(vertical: 4.h),
                      child: BuildShopsCard(),
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  rowWithIcon(String iconPath, String text) {
    return Row(
      children: [
        SvgPicture.asset(iconPath, height: 20.h),
        SizedBox(width: 4.w),
        Text(text, style: smallStyle),
      ],
    );
  }
}
