import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:zkutz_customer/core/themes/app_colors.dart';
import 'package:zkutz_customer/core/themes/font_styles.dart';
import 'package:zkutz_customer/shared/models/shop_model.dart';

class BuildShopsCard extends StatelessWidget {
  const BuildShopsCard({
    super.key,
    this.shop,
    this.isBookMark,
    this.onTap,
    this.onBookmarkTap,
  });

  final Shop? shop;
  final bool? isBookMark;
  final VoidCallback? onTap;
  final VoidCallback? onBookmarkTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: GestureDetector(
        onTap: onTap ?? () {},
        child: Container(
          width: double.infinity,
          // height: 92.h,
          margin: EdgeInsets.only(top: 0.h),
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
          decoration: ShapeDecoration(
            color: AppColors.customCardBackgroundColor,
            shape: RoundedRectangleBorder(
              side: BorderSide(
                width: 1,
                color: AppColors.white.withValues(alpha: 0.11999999731779099),
              ),
              borderRadius: BorderRadius.circular(12.r),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 78.sp,
                height: 78.sp,
                decoration: BoxDecoration(
                  color: AppColors.customCardBackgroundColor,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  // child: shop?.profileImage != null
                  //     ? Image.network(
                  //         shop!.profileImage!,
                  //         fit: BoxFit.cover,
                  //         errorBuilder: (context, error, stackTrace) {
                  //           return Image.asset(
                  //             'assets/images/barber.png',
                  //             fit: BoxFit.cover,
                  //           );
                  //         },
                  //       )
                  //     : Image.asset(
                  //         'assets/images/barber.png',
                  //         fit: BoxFit.cover,
                  //       ),
                  child: () {
                    final imageUrl = shop?.profileImage;
                    if (imageUrl != null && imageUrl.isNotEmpty) {
                      // Check if it's a local asset (starts with 'assets/')
                      if (imageUrl.startsWith('assets/')) {
                        return Image.asset(
                          imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Image.asset(
                              'assets/images/barber.png',
                              fit: BoxFit.cover,
                            );
                          },
                        );
                      } else {
                        return Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Image.asset(
                              'assets/images/barber.png',
                              fit: BoxFit.cover,
                            );
                          },
                        );
                      }
                    } else {
                      return Image.asset(
                        'assets/images/barber.png',
                        fit: BoxFit.cover,
                      );
                    }
                  }(),
                ),
              ),
              SizedBox(width: 10.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    shop?.name ?? 'Shop Name',
                    style: normalTextStyle.copyWith(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  // const Spacer(),
                  SizedBox(height: 8.h),
                  Text(
                    shop?.workingHours ?? "Open Now - 9:00 - 21:00",
                    style: normalTextStyle.copyWith(fontSize: 10.sp),
                  ),
                  // SizedBox(
                  //   height: 4.h,
                  // ),
                  Row(
                    children: [
                      SvgPicture.asset(
                        "assets/icons/distance.svg",
                        height: 12.h,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        shop?.distance != null
                            ? '${shop!.distance!.toStringAsFixed(2)} KM'
                            : '2 KM',
                        style: smallStyle.copyWith(fontSize: 10.sp),
                      ),
                    ],
                  ),
                  // SizedBox(
                  //   height: 6.h,
                  // ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Text(
                        // barbersListEntity?.location
                        'Starting from ',
                        style: smallStyle,
                        maxLines: 2,
                      ),
                      Container(
                        height: 4.h,
                        width: 4.h,
                        margin: EdgeInsets.symmetric(horizontal: 4.w),

                        decoration: BoxDecoration(
                          color: AppColors.greyTextColor,
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                      ),
                      Text(
                        shop != null && shop!.services.isNotEmpty
                            ? '\$${shop!.services.first.price.toStringAsFixed(0)}'
                            : '\$30',
                        style: smallStyle.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 12.sp,
                        ),
                        maxLines: 2,
                      ),
                    ],
                  ),
                ],
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SaveWidget(
                    status: isBookMark ?? shop!.isBookmark,
                    onTap: onBookmarkTap ?? () {},
                  ),
                  SizedBox(height: 33.h),
                  Row(
                    children: [
                      Icon(Icons.star, color: AppColors.white, size: 16.sp),
                      const SizedBox(width: 2),
                      Text(
                        shop?.rating?.toStringAsFixed(1) ?? '5.0',
                        style: smallStyle.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SaveWidget extends StatelessWidget {
  final bool status;
  final Function()? onTap;
  const SaveWidget({super.key, this.status = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28.sp,
        height: 28.sp,
        padding: EdgeInsets.symmetric(horizontal: 7.w),
        decoration: ShapeDecoration(
          color: status ? AppColors.white : null,
          shape: RoundedRectangleBorder(
            side: BorderSide(width: 0.5.w, color: AppColors.white),
            borderRadius: BorderRadius.circular(80.r),
          ),
        ),
        child: SvgPicture.asset(
          "assets/icons/bookmark.svg",
          color: status ? AppColors.primary : Colors.white,
        ),
      ),
    );
  }
}
