import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:page_transition/page_transition.dart';
import 'package:zkutz_customer/config/logger.dart';
import 'package:zkutz_customer/core/themes/app_colors.dart';
import 'package:zkutz_customer/core/themes/font_styles.dart';
import 'package:zkutz_customer/modules/barber_details/presentation/barber_details_screen.dart';
import 'package:zkutz_customer/modules/home/bloc/home_bloc.dart';
import 'package:zkutz_customer/modules/home/widgets/filter_bottom_sheet.dart';
import 'package:zkutz_customer/modules/home/widgets/search_field.dart';
import 'package:zkutz_customer/modules/home/widgets/shop_card.dart';
import 'package:zkutz_customer/modules/home/widgets/sort_bottom_sheet.dart';
import 'package:zkutz_customer/shared/models/shop_model.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _currentSortType;
  String? _currentDistanceRange;
  String? _currentCostRange;
  String? _currentShopName;
  double _getLatitude() {
    final homeState = context.read<HomeBloc>().state;
    if (homeState is HomeLocationLoaded) return homeState.latitude;
    return 0.0;
  }

  double _getLongitude() {
    final homeState = context.read<HomeBloc>().state;
    if (homeState is HomeLocationLoaded) return homeState.longitude;
    return 0.0;
  }

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  // void _onSearchChanged() {
  //   setState(() {
  //     _searchQuery = _searchController.text.toLowerCase();
  //   });
  // }

  void _onSearchChanged() {
    final query = _searchController.text.trim();
    setState(() {
      _searchQuery = query;
    });
    final homeState = context.read<HomeBloc>().state;
    if (homeState is HomeLocationLoaded) {
      if (query.isNotEmpty) {
        context.read<HomeBloc>().add(
          SearchShops(
            query: query,
            latitude: homeState.latitude,
            longitude: homeState.longitude,
            page: 1,
          ),
        );
      } else {
        context.read<HomeBloc>().add(
          LoadNearbyShops(
            latitude: homeState.latitude,
            longitude: homeState.longitude,
            page: 1,
          ),
        );
      }
    }
  }

  void _showFilter() async {
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FilterBottomSheet(
        initialDistanceRange: _currentDistanceRange,
        initialCostRange: _currentCostRange,
        initialShopName: _currentShopName,
      ),
    );
    if (result != null && mounted) {
      setState(() {
        _currentDistanceRange = result['distanceRange'];
        _currentCostRange = result['costRange'];
        _currentShopName = result['shopName'];
      });
      _applyFilters();
    }
  }

  void _showSort() async {
    final sortType = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          SortBottomSheet(currentSortType: _currentSortType ?? 'distance'),
    );
    if (sortType != null && mounted) {
      setState(() {
        _currentSortType = sortType;
      });
      _applySort();
    }
  }

  void _applyFilters() {
    _loadShops();
  }

  void _applySort() {
    _loadShops();
  }

  void _loadShops() {
    final homeState = context.read<HomeBloc>().state;
    if (homeState is! HomeLocationLoaded) return;

    final lat = homeState.latitude;
    final lon = homeState.longitude;

    if (_currentSortType != null) {
      context.read<HomeBloc>().add(
        SortShops(
          latitude: lat,
          longitude: lon,
          sortType: _currentSortType!,
          page: 1,
        ),
      );
    } else if (_currentDistanceRange != null ||
        _currentCostRange != null ||
        _currentShopName != null) {
      context.read<HomeBloc>().add(
        FilterShops(
          latitude: lat,
          longitude: lon,
          distanceRange: _currentDistanceRange,
          costRange: _currentCostRange,
          shopName: _currentShopName,
          page: 1,
        ),
      );
    } else {
      // fallback to load nearby shops
      context.read<HomeBloc>().add(
        LoadNearbyShops(latitude: lat, longitude: lon, page: 1),
      );
    }
  }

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
      body: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) {
          // Debug: Log the current state
          AppLogger.info('SearchScreen - Current state: ${state.runtimeType}');
          if (state is HomeShopsLoaded) {
            AppLogger.info(
              'SearchScreen - Nearby shops count: ${state.nearbyShops.length}',
            );
          }

          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              children: [
                SizedBox(height: 15.h),
                Align(
                  alignment: Alignment.center,
                  child: SearchField(
                    hintText: 'Search shops...',
                    label: 'label',
                    controller: _searchController,
                    prefixIcon: SvgPicture.asset(
                      "assets/icons/search.svg",
                      height: 12.sp,
                      width: 12.sp,
                    ),
                    onSubmitCallcak: (value) {
                      setState(() {
                        _searchQuery = value.toLowerCase();
                      });
                    },
                  ),
                ),
                SizedBox(height: 10.h),
                _buildShopsHeader(state),
                SizedBox(height: 10.h),
                Expanded(child: _buildShopsList(context, state)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildShopsHeader(HomeState state) {
    final filteredShops = _getFilteredShops(state);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text("${filteredShops.length} Shops", style: normalTextStyle),
        // Row(
        //   children: [
        //     rowWithIcon("assets/icons/filter.svg", "Filter"),
        //     SizedBox(width: 18.w),
        //     rowWithIcon("assets/icons/sort.svg", "Sort By"),
        //   ],
        // ),
        Row(
          children: [
            GestureDetector(
              onTap: _showFilter,
              child: rowWithIcon("assets/icons/filter.svg", "Filter"),
            ),
            SizedBox(width: 18.w),
            GestureDetector(
              onTap: _showSort,
              child: rowWithIcon("assets/icons/sort.svg", "Sort By"),
            ),
          ],
        ),
      ],
    );
  }

  List<Shop> _getFilteredShops(HomeState state) {
    List<Shop> shops = [];
    if (state is HomeShopsLoaded) {
      shops = state.nearbyShops;
    } else if (state is HomeLoadingMore) {
      shops = state.nearbyShops;
    }

    if (_searchQuery.isEmpty) {
      return shops;
    }

    return shops.where((shop) {
      final name = shop.name.toLowerCase();
      final description = shop.description?.toLowerCase() ?? '';
      final address = shop.address?.toLowerCase() ?? '';

      return name.contains(_searchQuery) ||
          description.contains(_searchQuery) ||
          address.contains(_searchQuery);
    }).toList();
  }

  // Widget _buildShopsList(BuildContext context, HomeState state) {
  //   if (state is HomeLoading) {
  //     return const Center(
  //       child: CircularProgressIndicator(color: AppColors.white),
  //     );
  //   }

  //   if (state is HomeError) {
  //     return Center(
  //       child: Column(
  //         mainAxisAlignment: MainAxisAlignment.center,
  //         children: [
  //           Text(
  //             'Failed to load shops',
  //             style: normalTextStyle.copyWith(color: AppColors.white),
  //             textAlign: TextAlign.center,
  //           ),
  //           SizedBox(height: 16.h),
  //           ElevatedButton(
  //             onPressed: () {
  //               // You can trigger a refresh here if needed
  //               context.read<HomeBloc>().add(InitializeLocation());
  //             },
  //             child: const Text('Retry'),
  //           ),
  //         ],
  //       ),
  //     );
  //   }

  //   final filteredShops = _getFilteredShops(state);

  //   if (filteredShops.isEmpty) {
  //     if (_searchQuery.isNotEmpty) {
  //       return Center(
  //         child: Column(
  //           mainAxisAlignment: MainAxisAlignment.center,
  //           children: [
  //             Icon(
  //               Icons.search_off,
  //               size: 64.h,
  //               color: AppColors.greyTextColor,
  //             ),
  //             SizedBox(height: 16.h),
  //             Text(
  //               'No shops found matching "$_searchQuery"',
  //               style: normalTextStyle.copyWith(color: AppColors.white),
  //               textAlign: TextAlign.center,
  //             ),
  //             SizedBox(height: 8.h),
  //             Text(
  //               'Try a different search term',
  //               style: smallStyle.copyWith(color: AppColors.greyTextColor),
  //               textAlign: TextAlign.center,
  //             ),
  //           ],
  //         ),
  //       );
  //     }

  //     return Center(
  //       child: Text(
  //         'No nearby shops found',
  //         style: normalTextStyle.copyWith(color: AppColors.white),
  //         textAlign: TextAlign.center,
  //       ),
  //     );
  //   }

  //   return ListView.builder(
  //     itemCount: filteredShops.length,
  //     itemBuilder: (context, index) {
  //       final shop = filteredShops[index];
  //       return Padding(
  //         padding: EdgeInsets.symmetric(vertical: 4.h),
  //         child: BuildShopsCard(
  //           shop: shop,
  //           onTap: () {
  //             Navigator.push(
  //               context,
  //               PageTransition(
  //                 type: PageTransitionType.fade,
  //                 child: BarberDetailsScreen(shop: shop),
  //               ),
  //             );
  //           },
  //           onBookmarkTap: () {
  //             AppLogger.info("bookmark tapped");
  //             context.read<HomeBloc>().add(ToggleBookmark(shop: shop));
  //           },
  //         ),
  //       );
  //     },
  //   );
  // }
  Widget _buildShopsList(BuildContext context, HomeState state) {
    if (state is HomeLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.white),
      );
    }

    if (state is HomeError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Failed to load shops',
              style: normalTextStyle.copyWith(color: AppColors.white),
            ),
            SizedBox(height: 16.h),
            ElevatedButton(
              onPressed: () => _loadShops(),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    List<Shop> shops = [];
    bool hasMore = false;
    int currentPage = 1;

    if (state is HomeShopsLoaded) {
      shops = state.nearbyShops;
      hasMore = state.hasMoreNearbyShops;
      currentPage = state.currentNearbyPage;
    } else if (state is HomeSearchResults) {
      shops = state.searchResults;
      hasMore = state.hasMoreResults;
      currentPage = state.currentPage;
    }

    if (shops.isEmpty) {
      return Center(
        child: Text(
          _searchQuery.isEmpty
              ? 'No nearby shops found'
              : 'No shops match "$_searchQuery"',
          style: normalTextStyle.copyWith(color: AppColors.white),
          textAlign: TextAlign.center,
        ),
      );
    }

    return ListView.builder(
      itemCount: shops.length + (hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= shops.length) {
          if (state is HomeShopsLoaded && state.hasMoreNearbyShops) {
            // Load more nearby shops
            WidgetsBinding.instance.addPostFrameCallback((_) {
              context.read<HomeBloc>().add(
                LoadMoreShops(
                  latitude: _getLatitude(),
                  longitude: _getLongitude(),
                  page: state.currentNearbyPage + 1,
                ),
              );
            });
          } else if (state is HomeSearchResults && state.hasMoreResults) {
            // Load more search results – need to implement search pagination
            // For now, just show a loading indicator
          }
          return const Padding(
            padding: EdgeInsets.all(16.0),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final shop = shops[index];
        return BuildShopsCard(
          shop: shop,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BarberDetailsScreen(shop: shop),
              ),
            );
          },
          onBookmarkTap: () {
            context.read<HomeBloc>().add(ToggleBookmark(shop: shop));
          },
        );
      },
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
