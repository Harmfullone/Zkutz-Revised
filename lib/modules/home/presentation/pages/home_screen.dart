import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:page_transition/page_transition.dart';
import 'package:zkutz_customer/config/logger.dart';
import 'package:zkutz_customer/core/themes/app_colors.dart';
import 'package:zkutz_customer/core/themes/font_styles.dart';
import 'package:zkutz_customer/modules/auth/presentation/bloc/auth_bloc.dart';
import 'package:zkutz_customer/modules/barber_details/presentation/barber_details_screen.dart';
import 'package:zkutz_customer/modules/home/bloc/home_bloc.dart';
import 'package:zkutz_customer/modules/home/presentation/pages/notifications_screen.dart';
import 'package:zkutz_customer/modules/home/presentation/pages/search_screen.dart';
import 'package:zkutz_customer/modules/home/presentation/pages/edit_location_screen.dart';
import 'package:zkutz_customer/modules/home/widgets/greet_widget.dart';
import 'package:zkutz_customer/modules/home/widgets/search_field.dart';
import 'package:zkutz_customer/modules/home/widgets/shop_card.dart';
import 'package:zkutz_customer/modules/home/widgets/style_card.dart';
import 'package:zkutz_customer/shared/services/shared_prefs_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isAppBarExpanded = true;
  bool _hasLoadedShops = false;

  // void _showNotifications() {
  //   // No API available – show a placeholder dialog
  //   showDialog(
  //     context: context,
  //     builder: (ctx) => AlertDialog(
  //       backgroundColor: AppColors.primary,
  //       title: Text('Notifications', style: mediumStyle),
  //       content: Text(
  //         'Notifications feature coming soon!',
  //         style: normalTextStyle,
  //       ),
  //       actions: [
  //         TextButton(
  //           onPressed: () => Navigator.pop(ctx),
  //           child: Text('OK', style: normalTitleStyle),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  // Remove the old _showNotifications method and replace with:
  void _openNotifications() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const NotificationsScreen()),
    );
  }

  @override
  void initState() {
    super.initState();
    // Location initialization is handled by MainNavigationScreen
    // No need to initialize again here
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) {
          // Debug: Log the current state
          AppLogger.info('HomeScreen - Current state: ${state.runtimeType}');
          if (state is HomeShopsLoaded) {
            AppLogger.info(
              'HomeScreen - Nearby shops count: ${state.nearbyShops.length}',
            );
          }

          String locationText = "Getting location...";
          double latitude = 0;
          double longitude = 0;

          // Handle different states properly
          if (state is HomeLocationLoaded) {
            locationText = state.locationText;
            latitude = state.latitude;
            longitude = state.longitude;

            // Only load shops once when location is first loaded or when explicitly refreshing
            if (!_hasLoadedShops) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  context.read<HomeBloc>().add(
                    LoadNearbyShops(
                      latitude: latitude,
                      longitude: longitude,
                      page: 1,
                      perPage: 10,
                    ),
                  );
                  context.read<HomeBloc>().add(
                    LoadFeaturedShops(
                      latitude: latitude,
                      longitude: longitude,
                      page: 1,
                      perPage: 10,
                    ),
                  );
                }
              });
              _hasLoadedShops = true;
            }
          } else if (state is HomeLocationLoading) {
            locationText = "Getting location...";
            // Don't reset _hasLoadedShops here to prevent flickering
          } else if (state is HomeError) {
            // In case of error, try to use saved location
            final savedLocation = SharedPrefsService.getSavedLocation();
            if (savedLocation != null) {
              locationText =
                  savedLocation['address'] ??
                  "Saved Location (${savedLocation['latitude'].toStringAsFixed(4)}, ${savedLocation['longitude'].toStringAsFixed(4)})";
              latitude = savedLocation['latitude'];
              longitude = savedLocation['longitude'];
            } else {
              locationText = "Location not available";
            }
          }
          return NotificationListener<ScrollNotification>(
            onNotification: (ScrollNotification scrollInfo) {
              // Only respond to vertical scrolls from the main scroll view
              if (scrollInfo is ScrollUpdateNotification &&
                  scrollInfo.metrics.axis == Axis.vertical &&
                  scrollInfo.depth == 0) {
                final double offset = scrollInfo.metrics.pixels;
                final double maxExtent =
                    180.h - 80.h; // expandedHeight - toolbarHeight
                bool isExpanded = offset < maxExtent * 0.5;
                if (isExpanded != _isAppBarExpanded) {
                  setState(() {
                    _isAppBarExpanded = isExpanded;
                  });
                }
              }
              return false;
            },
            child: RefreshIndicator(
              onRefresh: () async {
                // Use current location for refresh instead of re-initializing
                final currentState = context.read<HomeBloc>().state;
                if (currentState is HomeLocationLoaded) {
                  context.read<HomeBloc>().add(
                    RefreshShops(
                      latitude: currentState.latitude,
                      longitude: currentState.longitude,
                    ),
                  );
                } else {
                  // Only initialize location if not already loaded
                  context.read<HomeBloc>().add(InitializeLocation());
                }
              },
              color: AppColors.white,
              backgroundColor: AppColors.primary,
              child: CustomScrollView(
                slivers: [
                  _buildAppBar(locationText),
                  _buildPopularStylesSection(),
                  _buildPopularStylesList(),
                  _buildNearbyShopsHeader(),
                  _buildNearbyShopsList(state, latitude, longitude),
                  const SliverToBoxAdapter(
                    child: SizedBox(height: 100), // Add space at the bottom
                  ),
                ],
              ),
            ),
          );
        },
      ),
      extendBody: true,
    );
  }

  Widget _buildAppBar(String locationText) {
    // Get user name from AuthBloc
    final authState = context.watch<AuthBloc>().state;
    String userName = "";
    if (authState is AuthLoggedIn) {
      if (authState.user.firstName != null &&
          authState.user.firstName!.isNotEmpty) {
        userName = authState.user.firstName!;
        if (authState.user.lastName != null &&
            authState.user.lastName!.isNotEmpty) {
          userName += ' ${authState.user.lastName}';
        }
      } else if (authState.user.email.isNotEmpty) {
        // Extract name from email if first name is not available
        String emailUsername = authState.user.email.split('@')[0];
        // Remove numbers from username
        String nameWithoutNumbers = emailUsername.replaceAll(
          RegExp(r'[0-9]'),
          '',
        );
        // Replace underscores and dots with spaces
        String withSpaces = nameWithoutNumbers.replaceAll(RegExp(r'[_.]'), ' ');
        // Insert space before capital letters
        String formatted = withSpaces.replaceAllMapped(
          RegExp(r'([a-z])([A-Z])'),
          (match) => '${match.group(1)} ${match.group(2)}',
        );
        // Capitalize first letter of each word and trim extra spaces
        userName = formatted
            .split(' ')
            .where((word) => word.isNotEmpty)
            .map((word) => word[0].toUpperCase() + word.substring(1))
            .join(' ');
      }
    }

    return SliverAppBar(
      leading: const SizedBox(width: 0),
      leadingWidth: 0,
      backgroundColor: AppColors.primary,
      elevation: 0,
      expandedHeight: 220.h,
      floating: false,
      pinned: true,
      toolbarHeight: 110.h,
      flexibleSpace: FlexibleSpaceBar(
        background: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 130.h),
                GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    PageTransition(
                      type: PageTransitionType.fade,
                      child: const SearchScreen(),
                    ),
                  ),
                  child: SizedBox(
                    height: 80.h,
                    child: AbsorbPointer(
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
                  ),
                ),
              ],
            ),
          ),
        ),
        collapseMode: CollapseMode.parallax,
      ),
      // Always visible content in the app bar
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: 30.h),
          const WelcomeGreetingWidget(),
          SizedBox(height: 4.h),
          Text(userName, style: mediumStyle.copyWith(fontSize: 18.sp)),
          SizedBox(height: 10.h),
          AnimatedOpacity(
            opacity: _isAppBarExpanded ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 300),
            curve: Curves.ease,
            child: IgnorePointer(
              ignoring: !_isAppBarExpanded,
              child: GestureDetector(
                onTap: () {
                  final state = context.read<HomeBloc>().state;
                  if (state is HomeLocationLoaded) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EditLocationScreen(
                          initialLatitude: state.latitude,
                          initialLongitude: state.longitude,
                          initialAddress: state.locationText,
                        ),
                      ),
                    );
                  }
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SvgPicture.asset("assets/icons/pin.svg", height: 20.sp),
                    SizedBox(width: 6.w),
                    Flexible(
                      child: Text(
                        locationText,
                        style: normalTextStyle,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(width: 6.w),
                    SvgPicture.asset("assets/icons/edit.svg", height: 14.sp),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      titleSpacing: 16.w,
      actions: [
        // Location button when collapsed
        if (!_isAppBarExpanded)
          Padding(
            padding: EdgeInsets.only(right: 8.w),
            child: GestureDetector(
              onTap: () {
                final state = context.read<HomeBloc>().state;
                if (state is HomeLocationLoaded) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => EditLocationScreen(
                        initialLatitude: state.latitude,
                        initialLongitude: state.longitude,
                        initialAddress: state.locationText,
                      ),
                    ),
                  );
                }
              },
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset("assets/icons/pin.svg", height: 16.sp),
                  SizedBox(width: 4.w),
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: 120.w),
                    child: Text(
                      locationText
                          .split(',')
                          .first, // Show only first part when collapsed
                      style: normalTextStyle.copyWith(fontSize: 12.sp),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  SizedBox(width: 4.w),
                  SvgPicture.asset("assets/icons/edit.svg", height: 12.sp),
                ],
              ),
            ),
          ),
        // Search Icon - only show when collapsed
        if (!_isAppBarExpanded)
          Container(
            margin: EdgeInsets.only(right: 8.w),
            alignment: Alignment.center,
            width: 48.w,
            height: 48.w,
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            decoration: ShapeDecoration(
              color: const Color(0xFF201F1F),
              shape: RoundedRectangleBorder(
                side: BorderSide(width: 1, color: AppColors.greyBorder),
                borderRadius: BorderRadius.circular(80.r),
              ),
            ),
            child: SvgPicture.asset("assets/icons/search.svg", height: 20.h),
          ),
        // Notification Icon - always visible
        GestureDetector(
          onTap: _openNotifications,
          child: Container(
            margin: EdgeInsets.only(right: 16.w),
            alignment: Alignment.center,
            width: 48.w,
            height: 48.w,
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            decoration: ShapeDecoration(
              color: const Color(0xFF201F1F),
              shape: RoundedRectangleBorder(
                side: BorderSide(width: 1, color: AppColors.greyBorder),
                borderRadius: BorderRadius.circular(80.r),
              ),
            ),
            child: SvgPicture.asset(
              "assets/icons/notification.svg",
              width: 20.w,
              height: 20.h,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPopularStylesSection() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Popular Style",
                  style: smallStyle.copyWith(fontSize: 15.sp),
                ),
                Text(
                  "See All",
                  style: smallStyle.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            SizedBox(height: 20.h),
          ],
        ),
      ),
    );
  }

  Widget _buildPopularStylesList() {
    return SliverToBoxAdapter(
      child: SizedBox(
        height: 160.h,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: 5,
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          itemBuilder: (context, index) => Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: const StyleCard(title: "Hair Cut", imageUrl: ""),
          ),
        ),
      ),
    );
  }

  Widget _buildNearbyShopsHeader() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Nearby Barber shops",
                  style: smallStyle.copyWith(fontSize: 15.sp),
                ),
                GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    PageTransition(
                      type: PageTransitionType.fade,
                      child: const SearchScreen(),
                    ),
                  ),
                  child: Text(
                    "See All",
                    style: smallStyle.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.white,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 10.h),
          ],
        ),
      ),
    );
  }

  Widget _buildNearbyShopsList(
    HomeState state,
    double latitude,
    double longitude,
  ) {
    if (state is HomeLoading) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 50.h),
          child: const Center(
            child: CircularProgressIndicator(color: AppColors.white),
          ),
        ),
      );
    }

    if (state is HomeError) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 50.h),
          child: Column(
            children: [
              Text(
                'Failed to load shops',
                style: smallStyle.copyWith(
                  color: AppColors.white,
                  fontSize: 16.sp,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 16.h),
              ElevatedButton(
                onPressed: () {
                  context.read<HomeBloc>().add(
                    LoadNearbyShops(latitude: latitude, longitude: longitude),
                  );
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (state is HomeShopsLoaded || state is HomeLoadingMore) {
      final shops = state is HomeShopsLoaded
          ? state.nearbyShops
          : (state as HomeLoadingMore).nearbyShops;

      if (shops.isEmpty) {
        return SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 50.h),
            child: Text(
              'No nearby shops found',
              style: smallStyle.copyWith(
                color: AppColors.white,
                fontSize: 16.sp,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        );
      }

      return SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            if (index < shops.length) {
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
                child: BuildShopsCard(
                  shop: shops[index],
                  onTap: () {
                    Navigator.push(
                      context,
                      PageTransition(
                        type: PageTransitionType.fade,
                        child: BarberDetailsScreen(shop: shops[index]),
                      ),
                    );
                  },
                  onBookmarkTap: () {
                    // Handle bookmark tap
                    AppLogger.info("bookmark tapped");
                    context.read<HomeBloc>().add(
                      ToggleBookmark(shop: shops[index]),
                    );
                  },
                ),
              );
            } else if (state is HomeShopsLoaded && state.hasMoreNearbyShops) {
              // Load more button
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                child: ElevatedButton(
                  onPressed: () {
                    context.read<HomeBloc>().add(
                      LoadMoreShops(
                        latitude: latitude,
                        longitude: longitude,
                        page: state.currentNearbyPage + 1,
                      ),
                    );
                  },
                  child: const Text('Load More'),
                ),
              );
            } else if (state is HomeLoadingMore) {
              // Loading indicator for load more
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 16.h),
                child: const Center(
                  child: CircularProgressIndicator(color: AppColors.white),
                ),
              );
            }
            return const SizedBox.shrink();
          },
          childCount: state is HomeShopsLoaded
              ? shops.length + (state.hasMoreNearbyShops ? 1 : 0)
              : shops.length + 1, // +1 for loading indicator
        ),
      );
    }

    // Default case - show empty state
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 50.h),
        child: Text(
          'Welcome! Pull down to refresh and load shops.',
          style: smallStyle.copyWith(color: AppColors.white, fontSize: 16.sp),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
