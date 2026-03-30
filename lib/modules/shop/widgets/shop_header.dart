import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zkutz_barber/core/themes/font_styles.dart';
import 'package:zkutz_barber/core/themes/themes.dart';

class ShopHeader extends StatefulWidget {
  final Map<String, dynamic>? shopDetails;
  final VoidCallback? onEditPressed;

  const ShopHeader({super.key, required this.shopDetails, this.onEditPressed});

  @override
  State<ShopHeader> createState() => _ShopHeaderState();
}

class _ShopHeaderState extends State<ShopHeader> {
  late PageController _pageController;
  int _currentPage = 0;
  Timer? _autoSlideTimer;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _startAutoSlide();
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _startAutoSlide() {
    _autoSlideTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (_pageController.hasClients) {
        final shopImages = _getShopImages();
        if (shopImages.length > 1) {
          final nextPage = (_currentPage + 1) % shopImages.length;
          _pageController.animateToPage(
            nextPage,
            duration: const Duration(milliseconds: 500),
            curve: Curves.linear,
          );
        }
      }
    });
  }

  void _resetAutoSlideTimer() {
    _autoSlideTimer?.cancel();
    _startAutoSlide();
  }

  List<String> _getShopImages() {
    List<String> shopImages = [];
    if (widget.shopDetails?['shop_images'] is List &&
        (widget.shopDetails!['shop_images'] as List).isNotEmpty) {
      // Extract image_url from each image map
      shopImages =
          (widget.shopDetails!['shop_images'] as List<dynamic>)
              .map((image) => image['image_url'] as String)
              .toList();
    } else {
      shopImages = [
        'assets/images/barber.jpg',
        'assets/images/barber.jpg',
        'assets/images/barber.jpg',
      ]; // Default fallback
    }
    return shopImages;
  }

  @override
  Widget build(BuildContext context) {
    final shopImages = _getShopImages();

    return SizedBox(
      height: 256.h,
      width: double.infinity,

      child: Stack(
        children: [
          // Background Image Slider
          ClipRRect(
            child: SizedBox(
              height: 256.h,
              width: double.infinity,
              child: GestureDetector(
                onPanDown: (_) {
                  // Pause auto-slide when user starts interacting
                  _autoSlideTimer?.cancel();
                },
                onPanEnd: (_) {
                  // Resume auto-slide after user interaction
                  _resetAutoSlideTimer();
                },
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: shopImages.length,
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                    });
                  },
                  itemBuilder: (context, index) {
                    final imageUrl = shopImages[index];
                    return imageUrl.startsWith('http')
                        ? Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Image.asset(
                              'assets/images/barber.jpg',
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: AppColors.primary,
                                  child: Icon(
                                    Icons.store,
                                    color: AppColors.white.withValues(
                                      alpha: 0.3,
                                    ),
                                    size: 64.sp,
                                  ),
                                );
                              },
                            );
                          },
                        )
                        : Image.asset(
                          imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: AppColors.primary,
                              child: Icon(
                                Icons.store,
                                color: AppColors.white.withValues(alpha: 0.3),
                                size: 64.sp,
                              ),
                            );
                          },
                        );
                  },
                ),
              ),
            ),
          ),

          // Gradient overlay for text readability
          Container(
            height: 256.h,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                // stops: [0.0, 1.0905],
                colors: [
                  Colors.black.withValues(alpha: 0.84), // rgba(0, 0, 0, 0.84)
                  Colors.black.withValues(alpha: 0.54), // rgba(0, 0, 0, 0.54)
                  Colors.black.withValues(alpha: 0.4), // rgba(0, 0, 0, 0.4)
                ],
              ),
            ),
          ),

          // Content
          Positioned(
            left: 20.w,
            top: 60.h,
            right: 20.w, // Leave space for indicator
            bottom: 20.h,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // "My Shop" title
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'My Shop',
                      style: mediumStyle.copyWith(
                        color: AppColors.white,
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    GestureDetector(
                      onTap: widget.onEditPressed,
                      child: Container(
                        padding: EdgeInsets.all(8.w),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.5),
                          shape: BoxShape.circle,

                          border: Border.all(
                            color: AppColors.white.withValues(alpha: 0.3),
                            width: 1,
                          ),
                        ),
                        child: Icon(
                          Icons.edit,
                          color: AppColors.white,
                          size: 20.sp,
                        ),
                      ),
                    ),
                  ],
                ),

                Spacer(),

                // Shop name
                Text(
                  widget.shopDetails?['shop_name'] ?? 'Shop Name',
                  style: mediumStyle.copyWith(
                    color: AppColors.white,
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),

                SizedBox(height: 4.h),
                // Address with location icon
                Row(
                  children: [
                    Icon(
                      Icons.location_on_rounded,
                      color: AppColors.white,
                      size: 16.sp,
                    ),
                    SizedBox(width: 4.w),
                    Expanded(
                      child: Text(
                        widget.shopDetails?['shop_address'] ??
                            'Address not provided',
                        style: normalTitleStyle.copyWith(
                          color: AppColors.white.withValues(alpha: 0.9),
                          fontSize: 14.sp,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4.h),
                // Rating
                Row(
                  children: [
                    Icon(
                      Icons.star_rounded,
                      color: AppColors.whiteGrey,
                      size: 16.sp,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      '${widget.shopDetails?['shop_rating'] ?? '--'}',
                      style: normalTitleStyle.copyWith(
                        color: AppColors.white,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Page indicator in bottom right corner
          if (shopImages.length > 1)
            Positioned(
              bottom: 16.h,
              right: 16.w,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(
                    shopImages.length,
                    (index) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.linear,
                      margin: EdgeInsets.symmetric(horizontal: 4.w),
                      width: _currentPage == index ? 12.w : 8.w,
                      height: _currentPage == index ? 12.h : 8.h,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color:
                            _currentPage == index
                                ? AppColors.white
                                : AppColors.white.withValues(alpha: 0.4),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
