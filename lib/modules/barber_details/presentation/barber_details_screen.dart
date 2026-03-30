import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:page_transition/page_transition.dart';
import 'package:zkutz_customer/core/themes/app_colors.dart';
import 'package:zkutz_customer/core/themes/font_styles.dart';
import 'package:zkutz_customer/shared/models/shop_model.dart';
import 'package:zkutz_customer/shared/models/shop_reviews_model.dart';
import 'package:zkutz_customer/modules/bookings/presentation/pages/book_appointment_screen.dart';
import 'package:zkutz_customer/modules/barber_details/bloc/barber_details_bloc.dart';
import 'package:zkutz_customer/config/injection.dart';
import 'package:zkutz_customer/shared/services/shared_prefs_service.dart';

class ReviewItem {
  final String name;
  final String customerType;
  final double rating;
  final int likes;
  final String review;
  final String avatar;
  final bool isVerified;

  ReviewItem({
    required this.name,
    required this.customerType,
    required this.rating,
    required this.likes,
    required this.review,
    required this.avatar,
    required this.isVerified,
  });
}

class BarberDetailsScreen extends StatelessWidget {
  final Shop shop;
  const BarberDetailsScreen({super.key, required this.shop});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create:
          (context) =>
              sl<BarberDetailsBloc>()
                ..add(LoadShopServices(shopId: shop.id))
                ..add(LoadShopDetailedInfo(shopId: shop.id)),
      child: BarberDetailsView(shop: shop),
    );
  }
}

class BarberDetailsView extends StatefulWidget {
  final Shop shop;
  const BarberDetailsView({super.key, required this.shop});

  @override
  State<BarberDetailsView> createState() => _BarberDetailsViewState();
}

class _BarberDetailsViewState extends State<BarberDetailsView> {
  int _selectedTabIndex = 0;
  int _selectedImageIndex = 0;

  final List<String> _tabTitles = ['Services', 'Reviews', 'Details'];

  // Mock services data
  final List<ServiceItem> _services = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [_buildSliverAppBar(), _buildStickyTabSection()];
        },
        body: _getSelectedTabContent(),
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 320.h,
      pinned: true,
      backgroundColor: AppColors.primary,
      leadingWidth: 60,
      leading: Container(
        height: 44.h,
        width: 44.h,
        margin: EdgeInsets.all(8.w),

        decoration: BoxDecoration(
          color: AppColors.customCardBackgroundColor,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.greyBorder),
        ),
        alignment: Alignment.center,
        child: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.white,
            size: 20.sp,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      title: Text(
        "Barber Details",
        style: mediumStyle.copyWith(fontSize: 18.sp, color: AppColors.white),
      ),
      actions: [
        Container(
          margin: EdgeInsets.all(8.w),
          decoration: BoxDecoration(
            color: AppColors.customCardBackgroundColor,
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: SvgPicture.asset(
              'assets/icons/bookmark.svg',
              color: AppColors.white,
              width: 20.w,
              height: 20.h,
            ),
            onPressed: () {},
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Background image
            CarouselSlider.builder(
              options: CarouselOptions(
                viewportFraction: 1,
                height: 320.h,
                onPageChanged: (index, reason) {
                  setState(() {
                    _selectedImageIndex = index;
                  });
                },
              ),
              itemCount: 3,
              itemBuilder:
                  (context, index, realIndex) => Container(
                    width: MediaQuery.of(context).size.width,
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage('assets/images/barber.jpg'),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
            ),

            Positioned(
              bottom: 20.h,
              left: 16.w,
              right: 16.w,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.shop.name,
                    style: titleStyle.copyWith(fontSize: 28.sp),
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    children: [
                      SvgPicture.asset(
                        "assets/icons/pin_filled.svg",
                        color: AppColors.white,
                        width: 16.w,
                        height: 16.h,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        '${widget.shop.address} (${widget.shop.distance?.toStringAsFixed(1) ?? "0.0"} km)',
                        style: smallStyle.copyWith(fontSize: 12.sp),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    children: [
                      SvgPicture.asset(
                        "assets/icons/star_filled.svg",
                        color: AppColors.white,
                        width: 16.w,
                        height: 16.h,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        widget.shop.rating?.toStringAsFixed(1) ?? "0.0",
                        style: smallStyle.copyWith(fontSize: 12.sp),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Page indicator dots
            Positioned(
              bottom: 30.h,
              right: 20.w,
              child: Row(
                children: List.generate(
                  3,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: EdgeInsets.symmetric(horizontal: 2.w),
                    width: 8.w,
                    height: 8.h,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color:
                          index == _selectedImageIndex
                              ? AppColors.white
                              : AppColors.greyTextColor,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStickyTabSection() {
    return SliverPersistentHeader(
      pinned: true,
      delegate: _TabHeaderDelegate(
        child: Container(
          color: AppColors.primary,
          padding: EdgeInsets.all(16.w),
          child: Row(
            children: List.generate(_tabTitles.length, (index) {
              final isSelected = index == _selectedTabIndex;
              return Padding(
                padding: EdgeInsets.only(right: 18.w),
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedTabIndex = index;
                    });
                    // Load reviews when reviews tab is selected
                    if (index == 1) {
                      context.read<BarberDetailsBloc>().add(
                        LoadShopReviews(shopId: widget.shop.id),
                      );
                    }
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      vertical: 6.h,
                      horizontal: 8.w,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.white : Colors.transparent,
                      borderRadius: BorderRadius.circular(25.r),
                    ),
                    child: Center(
                      child: Text(
                        _tabTitles[index],
                        style: normalTitleStyle.copyWith(
                          color:
                              isSelected ? AppColors.primary : AppColors.white,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _getSelectedTabContent() {
    switch (_selectedTabIndex) {
      case 0:
        return _buildServicesTab();
      case 1:
        return _buildReviewsTab();
      case 2:
        return _buildDetailsTab();
      default:
        return _buildServicesTab();
    }
  }

  Widget _buildServicesTab() {
    return BlocBuilder<BarberDetailsBloc, BarberDetailsState>(
      builder: (context, state) {
        if (state is BarberDetailsLoading) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.white),
          );
        }

        if (state is BarberDetailsError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 48.sp,
                  color: AppColors.greyTextColor,
                ),
                SizedBox(height: 16.h),
                Text(
                  'Failed to load services',
                  style: mediumStyle.copyWith(fontSize: 16.sp),
                ),
                SizedBox(height: 8.h),
                Text(
                  state.message,
                  style: normalTextStyle.copyWith(
                    color: AppColors.greyTextColor,
                    fontSize: 12.sp,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 16.h),
                ElevatedButton(
                  onPressed: () {
                    context.read<BarberDetailsBloc>().add(
                      LoadShopServices(shopId: widget.shop.id),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.white,
                    foregroundColor: AppColors.primary,
                  ),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        if (state is BarberDetailsLoaded) {
          if (state.services.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.build_outlined,
                    size: 48.sp,
                    color: AppColors.greyTextColor,
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    'No Services Available',
                    style: mediumStyle.copyWith(fontSize: 16.sp),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'This shop hasn\'t added any services yet',
                    style: normalTextStyle.copyWith(
                      color: AppColors.greyTextColor,
                      fontSize: 12.sp,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: GridView.builder(
              padding: EdgeInsets.only(top: 16.h, bottom: 100.h),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisExtent: 230.h,
                crossAxisSpacing: 12.w,
                mainAxisSpacing: 12.h,
              ),
              itemCount: state.services.length,
              itemBuilder: (context, index) {
                final service = state.services[index];
                return _buildServiceCardFromService(service);
              },
            ),
          );
        }

        // Fallback to mock data for other states
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: GridView.builder(
            padding: EdgeInsets.only(top: 16.h, bottom: 100.h),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisExtent: 210.h,
              crossAxisSpacing: 12.w,
              mainAxisSpacing: 12.h,
            ),
            itemCount: _services.length,
            itemBuilder: (context, index) {
              final service = _services[index];
              return _buildServiceCard(service);
            },
          ),
        );
      },
    );
  }

  Widget _buildServiceCard(ServiceItem service) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          PageTransition(
            type: PageTransitionType.fade,
            child: BookAppointmentScreen(
              shop: widget.shop,
              selectedServiceName: service.name,
              selectedServicePrice: service.price,
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(12.r)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Service image
            Container(
              width: double.infinity,
              height: 160.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.vertical(top: Radius.circular(12.r)),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: Image.asset(
                  service.image,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: AppColors.greyTextColor.withValues(alpha: 0.3),
                      child: Center(
                        child: Icon(
                          Icons.image,
                          color: AppColors.greyTextColor,
                          size: 32.sp,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            // Service details
            Padding(
              padding: EdgeInsets.only(top: 4.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            service.name,
                            style: normalTitleStyle.copyWith(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '\$${service.price.toStringAsFixed(2)}',
                            style: normalTitleStyle.copyWith(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.white,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        service.duration,
                        style: smallStyle.copyWith(
                          color: AppColors.greyTextColor,
                          fontSize: 10.sp,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceCardFromService(Service service) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          PageTransition(
            type: PageTransitionType.fade,
            child: BookAppointmentScreen(
              shop: widget.shop,
              selectedServiceName: service.name,
              selectedServicePrice: service.price,
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(12.r)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Service image
            Container(
              width: double.infinity,
              height: 160.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.vertical(top: Radius.circular(12.r)),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child:
                    service.images != null && service.images!.isNotEmpty
                        ? Image.network(
                          service.images!.first,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: AppColors.greyTextColor.withValues(
                                alpha: 0.3,
                              ),
                              child: Center(
                                child: Icon(
                                  Icons.image,
                                  color: AppColors.greyTextColor,
                                  size: 32.sp,
                                ),
                              ),
                            );
                          },
                        )
                        : Container(
                          color: AppColors.greyTextColor.withValues(alpha: 0.3),
                          child: Center(
                            child: Icon(
                              Icons.image,
                              color: AppColors.greyTextColor,
                              size: 32.sp,
                            ),
                          ),
                        ),
              ),
            ),

            // Service details
            Padding(
              padding: EdgeInsets.only(top: 4.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              service.name,
                              style: normalTitleStyle.copyWith(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            '\$${service.price.toStringAsFixed(2)}',
                            style: normalTitleStyle.copyWith(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.white,
                            ),
                          ),
                        ],
                      ),
                      if (service.durationMinutes != null)
                        Text(
                          '${service.durationMinutes}min',
                          style: smallStyle.copyWith(
                            color: AppColors.greyTextColor,
                            fontSize: 10.sp,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewsTab() {
    return BlocBuilder<BarberDetailsBloc, BarberDetailsState>(
      builder: (context, state) {
        if (state is BarberDetailsLoaded && state.isLoadingReviews) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.white),
          );
        }

        if (state is BarberDetailsLoaded && state.errorReviews != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 48.sp,
                  color: AppColors.greyTextColor,
                ),
                SizedBox(height: 16.h),
                Text(
                  'Failed to load reviews',
                  style: mediumStyle.copyWith(fontSize: 16.sp),
                ),
                SizedBox(height: 8.h),
                Text(
                  state.errorReviews!,
                  style: normalTextStyle.copyWith(
                    color: AppColors.greyTextColor,
                    fontSize: 12.sp,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 16.h),
                ElevatedButton(
                  onPressed: () {
                    context.read<BarberDetailsBloc>().add(
                      LoadShopReviews(shopId: widget.shop.id),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.white,
                    foregroundColor: AppColors.primary,
                  ),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        final reviews = (state is BarberDetailsLoaded) ? state.reviews : [];

        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: ListView.builder(
            itemCount:
                reviews.length + 2, // +2 for header and write review button
            itemBuilder: (context, index) {
              if (index == 0) {
                return Padding(
                  padding: EdgeInsets.only(bottom: 16.h),
                  child: Text(
                    "${widget.shop.rating?.toStringAsFixed(1) ?? "0.0"} (${reviews.length} reviews)",
                    style: mediumStyle.copyWith(fontSize: 18.sp),
                  ),
                );
              }
              if (index == 1) {
                return _buildWriteReviewButton();
              }
              final review = reviews[index - 2];
              return _buildReviewCardFromReview(review);
            },
          ),
        );
      },
    );
  }

  Widget _buildWriteReviewButton() {
    return GestureDetector(
      onTap: () => _showReviewDialog(context),
      child: Container(
        margin: EdgeInsets.only(bottom: 16.h),
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: AppColors.customCardBackgroundColor,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: AppColors.white.withValues(alpha: 0.1),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40.w,
              height: 40.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.white.withValues(alpha: 0.1),
              ),
              child: Icon(Icons.edit, color: AppColors.white, size: 20.sp),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                'Write a Review',
                style: normalTextStyle.copyWith(
                  color: AppColors.white,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: AppColors.greyTextColor,
              size: 16.sp,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewCardFromReview(ShopReview review) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.customCardBackgroundColor,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // User info row - Since we don't have user info, show generic user
          Row(
            children: [
              // Avatar
              Container(
                width: 40.w,
                height: 40.h,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.greyTextColor.withValues(alpha: 0.3),
                ),
                child: Icon(
                  Icons.person,
                  color: AppColors.greyTextColor,
                  size: 20.sp,
                ),
              ),
              SizedBox(width: 12.w),
              // Name and customer type
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Customer',
                      style: normalTitleStyle.copyWith(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Verified Customer',
                      style: smallStyle.copyWith(
                        color: AppColors.greyTextColor,
                        fontSize: 11.sp,
                      ),
                    ),
                  ],
                ),
              ),
              // Verified user badge
              Row(
                children: [
                  Text('Verified', style: smallStyle.copyWith(fontSize: 12.sp)),
                  SizedBox(width: 4.w),
                  Icon(Icons.verified, color: Colors.blue, size: 17.sp),
                ],
              ),
            ],
          ),
          SizedBox(height: 12.h),
          // Review text
          Text(
            review.reviewBody,
            style: normalTextStyle.copyWith(
              color: AppColors.white,
              fontSize: 13.sp,
              height: 1.4,
            ),
          ),
          SizedBox(height: 12.h),
          // Bottom row with rating
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              // Rating
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      review.reviewRating.toString(),
                      style: smallStyle.copyWith(
                        color: AppColors.primary,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(width: 3.w),
                    SvgPicture.asset(
                      "assets/icons/star.svg",
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showReviewDialog(BuildContext context) {
    final barberDetailsBloc = context.read<BarberDetailsBloc>();
    final TextEditingController reviewController = TextEditingController();
    int selectedRating = 5;

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.r),
              ),
              title: Text(
                'Write a Review',
                style: mediumStyle.copyWith(
                  color: AppColors.white,
                  fontSize: 18.sp,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Rating',
                      style: normalTextStyle.copyWith(
                        color: AppColors.white,
                        fontSize: 14.sp,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Row(
                      children: List.generate(5, (index) {
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedRating = index + 1;
                            });
                          },
                          child: Icon(
                            index < selectedRating
                                ? Icons.star
                                : Icons.star_border,
                            color: AppColors.white,
                            size: 32.sp,
                          ),
                        );
                      }),
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      'Review',
                      style: normalTextStyle.copyWith(
                        color: AppColors.white,
                        fontSize: 14.sp,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    TextField(
                      controller: reviewController,
                      maxLines: 4,
                      style: normalTextStyle.copyWith(
                        color: AppColors.white,
                        fontSize: 14.sp,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Share your experience...',
                        hintStyle: normalTextStyle.copyWith(
                          color: AppColors.greyTextColor,
                          fontSize: 14.sp,
                        ),
                        filled: true,
                        fillColor: AppColors.customCardBackgroundColor,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: EdgeInsets.all(12.w),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    'Cancel',
                    style: normalTextStyle.copyWith(
                      color: AppColors.greyTextColor,
                      fontSize: 14.sp,
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (reviewController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Please enter a review'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    final user = SharedPrefsService.getUser();
                    if (user == null || user.token == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Please login to submit a review'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    // Submit review
                    barberDetailsBloc.add(
                      AddShopReview(
                        shopId: widget.shop.id,
                        userId: user.id ?? '',
                        reviewBody: reviewController.text.trim(),
                        rating: selectedRating,
                        token: user.token!,
                      ),
                    );

                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Review submitted successfully!'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.white,
                    foregroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  child: Text(
                    'Submit',
                    style: normalTextStyle.copyWith(
                      color: AppColors.primary,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildDetailsTab() {
    return BlocBuilder<BarberDetailsBloc, BarberDetailsState>(
      builder: (context, state) {
        if (state is BarberDetailsLoaded && state.isLoadingShopDetails) {
          return Center(child: CircularProgressIndicator());
        }

        if (state is BarberDetailsLoaded && state.errorShopDetails != null) {
          return Center(
            child: Text(
              state.errorShopDetails!,
              style: normalTextStyle.copyWith(color: AppColors.greyTextColor),
            ),
          );
        }

        final shopDetails =
            (state is BarberDetailsLoaded) ? state.shopDetails : null;

        return SingleChildScrollView(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('About Us', style: mediumStyle.copyWith(fontSize: 18.sp)),
              SizedBox(height: 12.h),
              Text(
                shopDetails?.aboutUs ??
                    widget.shop.description ??
                    'Professional barber shop offering quality haircuts and grooming services.',
                style: normalTextStyle.copyWith(
                  color: AppColors.greyTextColor,
                  fontSize: 13.sp,
                ),
              ),
              SizedBox(height: 24.h),
              Text(
                'Contact & Business Hours',
                style: mediumStyle.copyWith(fontSize: 18.sp),
              ),
              SizedBox(height: 12.h),
              if (shopDetails?.phoneNumber != null)
                _buildContactItem(shopDetails!.phoneNumber!, onTap: () {}),
              if (shopDetails?.phoneNumber != null) SizedBox(height: 12.h),
              if (shopDetails?.businessHours != null &&
                  shopDetails!.businessHours!.isNotEmpty)
                _buildBusinessHoursFromDetails(shopDetails.businessHours!)
              else
                _buildBusinessHoursSection(),
              SizedBox(height: 24.h),
              Text(
                'Venue Amenities',
                style: mediumStyle.copyWith(fontSize: 18.sp),
              ),
              SizedBox(height: 12.h),
              if (shopDetails?.venueAmenities != null &&
                  shopDetails!.venueAmenities!.isNotEmpty)
                _buildAmenitiesFromDetails(shopDetails.venueAmenities!)
              else
                _buildAmenitiesSection(),
              SizedBox(height: 100.h), // Bottom padding
            ],
          ),
        );
      },
    );
  }

  Widget _buildContactItem(String text, {void Function()? onTap}) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Container(
        height: 77.h,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        decoration: BoxDecoration(
          color: AppColors.customCardBackgroundColor,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Row(
          children: [
            SvgPicture.asset("assets/icons/phone.svg", height: 30.h),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                text,
                style: normalTextStyle.copyWith(color: AppColors.greyTextColor),
              ),
            ),
            SizedBox(width: 12),
            Container(
              width: 77.w,
              height: 40.h,
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(22),
              ),
              alignment: Alignment.center,
              child: Text(
                "Call",
                style: normalTextStyle.copyWith(
                  color: Colors.black,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBusinessHoursSection() {
    final businessHours = [
      {'day': 'Monday', 'hours': '10:00 PM - 08:00 AM'},
      {'day': 'Tuesday', 'hours': '10:00 PM - 08:00 AM'},
      {'day': 'Wednesday', 'hours': 'Closed'},
      {'day': 'Thursday', 'hours': '10:00 PM - 08:00 AM'},
      {'day': 'Friday', 'hours': 'Closed'},
    ];

    return Column(
      children:
          businessHours
              .map(
                (item) => _buildBusinessHourRow(item['day']!, item['hours']!),
              )
              .toList(),
    );
  }

  Widget _buildBusinessHourRow(String day, String hours) {
    final bool isClosed = hours == 'Closed';
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            day,
            style: normalTextStyle.copyWith(
              color: AppColors.white,
              fontSize: 14.sp,
            ),
          ),
          Text(
            hours,
            style: normalTextStyle.copyWith(
              color: isClosed ? AppColors.greyTextColor : AppColors.white,
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAmenitiesSection() {
    String path = "assets/icons/";
    final amenities = [
      {'icon': "${path}parking.svg", 'text': 'Parking Space'},
      {'icon': "${path}card.svg", 'text': 'Credit cards accepted'},
      {
        'icon': "${path}disabled.svg",
        'text': 'Accessible for people with disabilities',
      },
      {'icon': "${path}children.svg", 'text': 'Child-friendly'},
    ];

    return Column(
      children:
          amenities
              .map(
                (item) => _buildAmenityRow(
                  item['icon'] as String,
                  item['text'] as String,
                ),
              )
              .toList(),
    );
  }

  Widget _buildBusinessHoursFromDetails(
    List<Map<String, String>> businessHours,
  ) {
    return Column(
      children:
          businessHours.map((hourMap) {
            final day = hourMap.keys.first;
            final hours = hourMap.values.first;
            return _buildBusinessHourRow(day, hours);
          }).toList(),
    );
  }

  Widget _buildAmenitiesFromDetails(List<String> amenities) {
    // Map amenity strings to icons and display names
    final amenityMap = {
      'ac': {'icon': 'assets/icons/ac.svg', 'text': 'Air Conditioning'},
      'parking': {'icon': 'assets/icons/parking.svg', 'text': 'Parking Space'},
      'card': {
        'icon': 'assets/icons/card.svg',
        'text': 'Credit cards accepted',
      },
      'disabled': {
        'icon': 'assets/icons/disabled.svg',
        'text': 'Accessible for people with disabilities',
      },
      'children': {
        'icon': 'assets/icons/children.svg',
        'text': 'Child-friendly',
      },
    };

    return Column(
      children:
          amenities.map((amenity) {
            final amenityData = amenityMap[amenity.toLowerCase()];
            if (amenityData != null) {
              return _buildAmenityRow(
                amenityData['icon']!,
                amenityData['text']!,
              );
            } else {
              // Fallback for unknown amenities
              return _buildAmenityRow('assets/icons/default.svg', amenity);
            }
          }).toList(),
    );
  }

  Widget _buildAmenityRow(String icon, String text) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: Row(
        children: [
          SvgPicture.asset(icon, height: 20.h),
          SizedBox(width: 12.w),
          Text(
            text,
            style: normalTextStyle.copyWith(
              color: AppColors.white,
              fontSize: 14.sp,
            ),
          ),
        ],
      ),
    );
  }
}

class _TabHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;

  _TabHeaderDelegate({required this.child});

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primary,
        boxShadow:
            shrinkOffset > 0
                ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ]
                : null,
      ),
      child: child,
    );
  }

  @override
  double get maxExtent => 70.0;

  @override
  double get minExtent => 70.0;

  @override
  bool shouldRebuild(SliverPersistentHeaderDelegate oldDelegate) {
    return true;
  }
}

class ServiceItem {
  final String name;
  final String duration;
  final double price;
  final String image;

  ServiceItem({
    required this.name,
    required this.duration,
    required this.price,
    required this.image,
  });
}
