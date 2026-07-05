// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:zkutz_barber/core/navigation/shop_profile_navigation.dart';
// import 'package:zkutz_barber/core/themes/font_styles.dart';
// import 'package:zkutz_barber/core/themes/themes.dart';
// import 'package:zkutz_barber/core/utils/jwt_utils.dart';
// import 'package:zkutz_barber/modules/shop/presentation/pages/edit_my_shop_screen.dart';
// import 'package:zkutz_barber/modules/shop/presentation/pages/create_shop_profile_screen.dart';
// import 'package:zkutz_barber/modules/shop/presentation/pages/add_barber_screen.dart';
// import 'package:zkutz_barber/modules/shop/presentation/pages/edit_business_hours_screen.dart';
// import 'package:zkutz_barber/modules/shop/presentation/pages/add_service_screen.dart';
// import 'package:zkutz_barber/modules/shop/widgets/shop_header.dart';
// import 'package:zkutz_barber/modules/shop/widgets/service_card_widget.dart';
// import 'package:zkutz_barber/modules/shop/widgets/shop_info_section.dart';
// import 'package:zkutz_barber/modules/shop/widgets/shop_error_state.dart';
// import 'package:zkutz_barber/modules/shop/widgets/shop_empty_state.dart';
// import 'package:zkutz_barber/modules/shop/widgets/shop_loading_state.dart';
// import 'package:zkutz_barber/shared/services/shop_service.dart';
// import 'package:zkutz_barber/shared/services/shared_prefs_service.dart';

// class ShopContent extends StatefulWidget {
//   const ShopContent({super.key});

//   @override
//   State<ShopContent> createState() => _ShopContentState();
// }

// class _ShopContentState extends State<ShopContent>
//     with SingleTickerProviderStateMixin {
//   bool _isLoading = true;
//   bool _hasShopProfile = false;
//   String? _token;
//   String? _userId;
//   Map<String, dynamic>? _shopDetails;
//   String? _shopId; // persisted shop id if different from user id
//   String? _errorMessage;
//   bool _disposed = false;
//   late TabController _tabController;

//   // Services-related state
//   List<Map<String, dynamic>> _services = [];
//   bool _isLoadingServices = false;
//   String? _servicesError;

//   // Barbers-related state
//   List<Map<String, dynamic>> _barbers = [];
//   bool _isLoadingBarbers = false;
//   String? _barbersError;

//   void _safeSetState(VoidCallback fn) {
//     if (!mounted || _disposed) return;
//     try {
//       setState(fn);
//     } catch (_) {
//       // Fallback: schedule for next frame if immediate setState fails
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         if (!mounted || _disposed) return;
//         setState(fn);
//       });
//     }
//   }

//   @override
//   void initState() {
//     super.initState();
//     _tabController = TabController(length: 4, vsync: this);
//     _tabController.addListener(_onTabChanged);
//     _initializeShopData();
//   }

//   void _onTabChanged() {
//     if (_tabController.index == 1 && _services.isEmpty && !_isLoadingServices) {
//       // Services tab selected and not loaded yet
//       _fetchServices();
//     } else if (_tabController.index == 3 &&
//         _barbers.isEmpty &&
//         !_isLoadingBarbers) {
//       // Barbers tab selected and not loaded yet
//       _fetchBarbers();
//     }
//     // Update the FAB visibility
//     setState(() {});
//   }

//   @override
//   void dispose() {
//     _disposed = true;
//     _tabController.dispose();
//     super.dispose();
//   }

//   Future<void> _initializeShopData() async {
//     try {
//       // Get token from SharedPreferences
//       final prefs = await SharedPreferences.getInstance();
//       _token = prefs.getString('auth_token');

//       if (_token == null) {
//         _safeSetState(() {
//           _errorMessage = 'No authentication token found';
//           _isLoading = false;
//         });
//         return;
//       }

//       // Extract user ID from token (merchant id)
//       _userId = JwtUtils.getUserId(_token!);

//       // Try getting persisted shop id
//       _shopId = SharedPrefsService.getShopId();

//       if (_userId == null) {
//         _safeSetState(() {
//           _errorMessage = 'Invalid token - unable to extract user ID';
//           _isLoading = false;
//         });
//         return;
//       }

//       // Check if shop profile exists
//       await _checkShopProfile();
//     } catch (e) {
//       _safeSetState(() {
//         _errorMessage = 'Error initializing shop data: $e';
//         _isLoading = false;
//       });
//     }
//   }

//   Future<void> _checkShopProfile() async {
//     try {
//       _safeSetState(() {
//         _isLoading = true;
//         _errorMessage = null;
//       });

//       final String targetShopId = _shopId ?? _userId!;
//       final shopDetails = await ShopService.getShopDetails(
//         shopId: targetShopId,
//         token: _token!,
//       );

//       _safeSetState(() {
//         if (shopDetails != null) {
//           _hasShopProfile = true;
//           _shopDetails = shopDetails;
//           final fetchedId = shopDetails['shop_id'] ?? shopDetails['id'];
//           if (fetchedId != null && _shopId == null) {
//             SharedPrefsService.saveShopId(fetchedId.toString());
//             _shopId = fetchedId.toString();
//           }
//         } else {
//           _hasShopProfile = false;
//           _shopDetails = null;
//         }
//         _isLoading = false;
//       });
//     } catch (e) {
//       _safeSetState(() {
//         _errorMessage = 'Error checking shop profile: $e';
//         _hasShopProfile = false;
//         _isLoading = false;
//       });
//     }
//   }

//   Future<void> _editVenueAmenities() async {
//     if (_shopId == null || _token == null) return;

//     final updatedAmenities =
//         await ShopProfileNavigation.navigateToVenueAmenities(
//           context,
//           initialAmenities: List<String>.from(
//             _shopDetails?['venue_amenities'] ?? [],
//           ),
//         );

//     if (updatedAmenities != null) {
//       // Call API to update amenities (placeholder – you'll integrate later)
//       // For now, just refresh the whole shop data to reflect changes.
//       _checkShopProfile(); // This will fetch fresh shop details.
//     }
//   }

//   Future<void> _fetchServices() async {
//     if (_shopId == null || _token == null) return;

//     setState(() {
//       _isLoadingServices = true;
//       _servicesError = null;
//     });

//     try {
//       final services = await ShopService.getAllShopServices(
//         shopId: _shopId!,
//         token: _token!,
//       );

//       _safeSetState(() {
//         _services = services;
//         _isLoadingServices = false;
//       });
//     } catch (e) {
//       _safeSetState(() {
//         _servicesError = 'Error loading services: $e';
//         _isLoadingServices = false;
//       });
//     }
//   }

//   Future<void> _fetchBarbers() async {
//     if (_shopId == null || _token == null) return;

//     setState(() {
//       _isLoadingBarbers = true;
//       _barbersError = null;
//     });

//     try {
//       final barbers = await ShopService.getShopBarbers(
//         shopId: _shopId!,
//         token: _token!,
//       );

//       _safeSetState(() {
//         _barbers = barbers;
//         _isLoadingBarbers = false;
//       });
//     } catch (e) {
//       _safeSetState(() {
//         _barbersError = 'Error loading barbers: $e';
//         _isLoadingBarbers = false;
//       });
//     }
//   }

//   void _navigateToCreateShop() {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder:
//             (context) =>
//                 CreateShopProfileScreen(token: _token!, userId: _userId!),
//       ),
//     ).then((_) {
//       // Refresh shop data when returning from create screen
//       _checkShopProfile();
//     });
//   }

//   void _navigateToEditBusinessHours() {
//     if (_shopId == null || _token == null) return;

//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder:
//             (context) => EditBusinessHoursScreen(
//               token: _token!,
//               shopId: _shopId!,
//               currentPreferences:
//                   _shopDetails?['preferences'] is Map<String, dynamic>
//                       ? _shopDetails!['preferences']
//                       : null,
//             ),
//       ),
//     ).then((result) {
//       // Refresh shop data when returning from edit screen
//       if (result == true) {
//         _checkShopProfile();
//       }
//     });
//   }

//   void _navigateToEditShop() {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder:
//             (context) => EditMyShopScreen(
//               token: _token!,
//               userId: _userId!,
//               shopDetails: _shopDetails,
//             ),
//       ),
//     ).then((_) {
//       // Refresh shop data when returning from edit screen
//       _checkShopProfile();
//     });
//   }

//   void _navigateToAddService() {
//     if (_shopId == null || _token == null) return;

//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder:
//             (context) => AddServiceScreen(shopId: _shopId!, token: _token!),
//       ),
//     ).then((result) {
//       // Refresh services if service was added successfully
//       if (result == true) {
//         _fetchServices();
//       }
//     });
//   }

//   void _navigateToAddBarber() {
//     if (_shopId == null || _token == null) return;

//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => AddBarberScreen(shopId: _shopId!, token: _token!),
//       ),
//     ).then((result) {
//       // Refresh barbers if barber was added successfully
//       if (result == true) {
//         _fetchBarbers();
//       }
//     });
//   }

//   Widget _buildComingSoonTab(String tabName) {
//     return Container(
//       color: AppColors.primary,
//       child: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(
//               Icons.construction,
//               size: 64.sp,
//               color: AppColors.white.withValues(alpha: 0.5),
//             ),
//             SizedBox(height: 16.h),
//             Text(
//               '$tabName Coming Soon',
//               style: TextStyle(
//                 fontSize: 18.sp,
//                 fontWeight: FontWeight.w600,
//                 color: AppColors.white,
//               ),
//             ),
//             SizedBox(height: 8.h),
//             Text(
//               'This feature is under development',
//               style: TextStyle(
//                 fontSize: 14.sp,
//                 color: AppColors.white.withValues(alpha: 0.7),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildServicesTab() {
//     if (_isLoadingServices) {
//       return Container(
//         color: AppColors.primary,
//         child: Center(child: CircularProgressIndicator(color: AppColors.white)),
//       );
//     }

//     if (_servicesError != null) {
//       return Container(
//         color: AppColors.primary,
//         child: Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Icon(Icons.error, size: 64.sp, color: AppColors.rejected),
//               SizedBox(height: 16.h),
//               Text(
//                 'Error Loading Services',
//                 style: TextStyle(
//                   fontSize: 18.sp,
//                   fontWeight: FontWeight.w600,
//                   color: AppColors.white,
//                 ),
//               ),
//               SizedBox(height: 8.h),
//               Padding(
//                 padding: EdgeInsets.symmetric(horizontal: 32.w),
//                 child: Text(
//                   _servicesError!,
//                   style: TextStyle(
//                     fontSize: 14.sp,
//                     color: AppColors.white.withValues(alpha: 0.7),
//                   ),
//                   textAlign: TextAlign.center,
//                 ),
//               ),
//               SizedBox(height: 16.h),
//               ElevatedButton(
//                 onPressed: _fetchServices,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: AppColors.white,
//                   foregroundColor: AppColors.primary,
//                 ),
//                 child: Text('Retry'),
//               ),
//             ],
//           ),
//         ),
//       );
//     }

//     if (_services.isEmpty) {
//       return Container(
//         color: AppColors.primary,
//         child: Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Icon(
//                 Icons.design_services,
//                 size: 64.sp,
//                 color: AppColors.white.withValues(alpha: 0.5),
//               ),
//               SizedBox(height: 16.h),
//               Text(
//                 'No Services Added',
//                 style: TextStyle(
//                   fontSize: 18.sp,
//                   fontWeight: FontWeight.w600,
//                   color: AppColors.white,
//                 ),
//               ),
//               SizedBox(height: 8.h),
//               Text(
//                 'Add services to your shop to start receiving bookings',
//                 style: TextStyle(
//                   fontSize: 14.sp,
//                   color: AppColors.white.withValues(alpha: 0.7),
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//             ],
//           ),
//         ),
//       );
//     }

//     // Display services list in the tab
//     return Container(
//       color: AppColors.primary,
//       child: Padding(
//         padding: EdgeInsets.only(left: 16.w, right: 16.w),
//         child: GridView.builder(
//           gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//             crossAxisCount: 2,
//             crossAxisSpacing: 12.w,
//             mainAxisSpacing: 16.h,
//             childAspectRatio: 0.7,
//           ),
//           itemCount: _services.length,
//           itemBuilder: (context, index) {
//             final service = _services[index];
//             return ServiceCardWidget(service: service);
//           },
//         ),
//       ),
//     );
//   }

//   Widget _buildBarbersTab() {
//     if (_isLoadingBarbers) {
//       return Container(
//         color: AppColors.primary,
//         child: Center(child: CircularProgressIndicator(color: AppColors.white)),
//       );
//     }

//     if (_barbersError != null) {
//       return Container(
//         color: AppColors.primary,
//         child: Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Icon(Icons.error, size: 64.sp, color: AppColors.rejected),
//               SizedBox(height: 16.h),
//               Text(
//                 'Error Loading Barbers',
//                 style: TextStyle(
//                   fontSize: 18.sp,
//                   fontWeight: FontWeight.w600,
//                   color: AppColors.white,
//                 ),
//               ),
//               SizedBox(height: 8.h),
//               Padding(
//                 padding: EdgeInsets.symmetric(horizontal: 32.w),
//                 child: Text(
//                   _barbersError!,
//                   style: TextStyle(
//                     fontSize: 14.sp,
//                     color: AppColors.white.withValues(alpha: 0.7),
//                   ),
//                   textAlign: TextAlign.center,
//                 ),
//               ),
//               SizedBox(height: 16.h),
//               ElevatedButton(
//                 onPressed: _fetchBarbers,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: AppColors.white,
//                   foregroundColor: AppColors.primary,
//                 ),
//                 child: Text('Retry'),
//               ),
//             ],
//           ),
//         ),
//       );
//     }

//     if (_barbers.isEmpty) {
//       return Container(
//         color: AppColors.primary,
//         child: Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Icon(
//                 Icons.person,
//                 size: 64.sp,
//                 color: AppColors.white.withValues(alpha: 0.5),
//               ),
//               SizedBox(height: 16.h),
//               Text(
//                 'No Barbers Added',
//                 style: TextStyle(
//                   fontSize: 18.sp,
//                   fontWeight: FontWeight.w600,
//                   color: AppColors.white,
//                 ),
//               ),
//               SizedBox(height: 8.h),
//               Text(
//                 'Add barbers to your shop to manage your team',
//                 style: TextStyle(
//                   fontSize: 14.sp,
//                   color: AppColors.white.withValues(alpha: 0.7),
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//             ],
//           ),
//         ),
//       );
//     }

//     // Display barbers list
//     return Container(
//       color: AppColors.primary,
//       child: Padding(
//         padding: EdgeInsets.only(left: 16.w, right: 16.w),
//         child: ListView.builder(
//           itemCount: _barbers.length,
//           itemBuilder: (context, index) {
//             final barber = _barbers[index];
//             return _buildBarberCard(barber);
//           },
//         ),
//       ),
//     );
//   }

//   Widget _buildBarberCard(Map<String, dynamic> barber) {
//     final barberName = barber['barber_name'] ?? 'Unknown Barber';
//     final phoneNumber = barber['phone_number'] ?? '';

//     return Container(
//       margin: EdgeInsets.only(bottom: 12.h),
//       padding: EdgeInsets.all(16.w),
//       decoration: BoxDecoration(
//         color: Colors.white.withValues(alpha: 0.1),
//         borderRadius: BorderRadius.circular(12.r),
//         border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
//       ),
//       child: Row(
//         children: [
//           // Barber Info
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   barberName,
//                   style: TextStyle(
//                     fontSize: 16.sp,
//                     fontWeight: FontWeight.w600,
//                     color: Colors.white,
//                   ),
//                 ),
//                 if (phoneNumber.isNotEmpty) ...[
//                   SizedBox(height: 4.h),
//                   Text(
//                     phoneNumber,
//                     style: TextStyle(
//                       fontSize: 14.sp,
//                       color: Colors.white.withValues(alpha: 0.7),
//                     ),
//                   ),
//                 ],
//               ],
//             ),
//           ),
//           // Status indicator (Available/Unavailable - can be enhanced later)
//           Container(
//             padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
//             decoration: BoxDecoration(
//               color: AppColors.completed,
//               borderRadius: BorderRadius.circular(12.r),
//             ),
//             child: Text(
//               'Available',
//               style: TextStyle(
//                 fontSize: 12.sp,
//                 fontWeight: FontWeight.w500,
//                 color: AppColors.primary,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.primary,
//       body: Stack(
//         children: [
//           _buildBody(),
//           if (_shouldShowFloatingActionButton())
//             Positioned(
//               bottom: 80.h,
//               right: 20.w,
//               child: GestureDetector(
//                 onTap: () {
//                   if (_tabController.index == 1) {
//                     _navigateToAddService();
//                   } else if (_tabController.index == 3) {
//                     _navigateToAddBarber();
//                   }
//                 },
//                 child: Container(
//                   padding: EdgeInsets.all(16.w),
//                   decoration: BoxDecoration(
//                     shape: BoxShape.circle,
//                     color: AppColors.white,
//                   ),
//                   child: Icon(Icons.add, color: AppColors.primary, size: 30.sp),
//                 ),
//               ),
//             ),
//         ],
//       ),
//     );
//   }

//   bool _shouldShowFloatingActionButton() {
//     // Show FAB on Services tab (index 1) or Barbers tab (index 3) when shop profile exists
//     return _hasShopProfile &&
//         (_tabController.index == 1 || _tabController.index == 3);
//   }

//   Widget _buildBody() {
//     if (_isLoading) {
//       return const ShopLoadingState();
//     }

//     if (_errorMessage != null) {
//       return ShopErrorState(
//         errorMessage: _errorMessage!,
//         onRetry: _checkShopProfile,
//       );
//     }

//     if (!_hasShopProfile) {
//       return ShopEmptyState(onCreateShop: _navigateToCreateShop);
//     }

//     // Shop profile exists - show shop details
//     return Column(
//       children: [
//         ShopHeader(
//           shopDetails: _shopDetails,
//           onEditPressed: _navigateToEditShop,
//         ),
//         // Tab Bar
//         Container(
//           height: 36.h,
//           padding: EdgeInsets.symmetric(horizontal: 10.w),
//           color: AppColors.primary,
//           margin: EdgeInsets.only(left: 1.w, right: 1.w, top: 10.h),
//           child: TabBar(
//             controller: _tabController,
//             labelColor: AppColors.primary,
//             unselectedLabelColor: AppColors.white.withValues(alpha: 0.6),
//             indicator: BoxDecoration(
//               color: AppColors.white,
//               borderRadius: BorderRadius.circular(25.r),
//             ),
//             indicatorSize: TabBarIndicatorSize.tab,
//             labelStyle: normalTextStyle.copyWith(fontWeight: FontWeight.w600),
//             unselectedLabelStyle: normalTitleStyle,
//             tabs: const [
//               Tab(text: 'Details'),
//               Tab(text: 'Services'),
//               Tab(text: 'Reviews'),
//               Tab(text: 'Barbers'),
//             ],
//           ),
//         ),
//         // Tab Bar View
//         Expanded(
//           child: TabBarView(
//             controller: _tabController,
//             children: [
//               // Details Tab
//               SingleChildScrollView(
//                 padding: EdgeInsets.all(16.w),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     ShopInfoSection(
//                       shopDetails: _shopDetails,
//                       onEditPressed: _navigateToEditShop,
//                       onBusinessHoursEditPressed: _navigateToEditBusinessHours,
//                       onVenueAmenitiesEditPressed:
//                           _editVenueAmenities, // New callback
//                     ),
//                     SizedBox(height: 50.h),
//                   ],
//                 ),
//               ),
//               // Services Tab
//               _buildServicesTab(),
//               // Reviews Tab
//               _buildComingSoonTab('Reviews'),
//               // Barbers Tab
//               _buildBarbersTab(),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
// }

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:latlong2/latlong.dart';
import 'package:zkutz_barber/config/logger.dart';
import 'package:zkutz_barber/core/navigation/shop_profile_navigation.dart';
import 'package:zkutz_barber/core/themes/font_styles.dart';
import 'package:zkutz_barber/core/themes/themes.dart';
import 'package:zkutz_barber/core/utils/jwt_utils.dart';
import 'package:zkutz_barber/core/widgets/map_location_picker.dart';
import 'package:zkutz_barber/modules/shop/presentation/pages/edit_my_shop_screen.dart';
import 'package:zkutz_barber/modules/shop/presentation/pages/create_shop_profile_screen.dart';
import 'package:zkutz_barber/modules/shop/presentation/pages/add_barber_screen.dart';
import 'package:zkutz_barber/modules/shop/presentation/pages/edit_business_hours_screen.dart';
import 'package:zkutz_barber/modules/shop/presentation/pages/add_service_screen.dart';
import 'package:zkutz_barber/modules/shop/presentation/pages/edit_service_screen.dart';
import 'package:zkutz_barber/modules/shop/widgets/shop_header.dart';
import 'package:zkutz_barber/modules/shop/widgets/service_card_widget.dart';
import 'package:zkutz_barber/modules/shop/widgets/shop_info_section.dart';
import 'package:zkutz_barber/modules/shop/widgets/shop_error_state.dart';
import 'package:zkutz_barber/modules/shop/widgets/shop_empty_state.dart';
import 'package:zkutz_barber/modules/shop/widgets/shop_loading_state.dart';
import 'package:zkutz_barber/shared/services/shop_service.dart';
import 'package:zkutz_barber/shared/services/shared_prefs_service.dart';

class ShopContent extends StatefulWidget {
  const ShopContent({super.key});

  @override
  State<ShopContent> createState() => _ShopContentState();
}

class _ShopContentState extends State<ShopContent>
    with SingleTickerProviderStateMixin {
  bool _isLoading = true;
  bool _hasShopProfile = false;
  String? _token;
  String? _userId;
  Map<String, dynamic>? _shopDetails;
  String? _shopId;
  String? _errorMessage;
  bool _disposed = false;
  late TabController _tabController;

  // Services
  List<Map<String, dynamic>> _services = [];
  bool _isLoadingServices = false;
  String? _servicesError;

  // Barbers
  List<Map<String, dynamic>> _barbers = [];
  bool _isLoadingBarbers = false;
  String? _barbersError;

  // Reviews
  List<Map<String, dynamic>> _reviews = [];
  bool _isLoadingReviews = false;
  String? _reviewsError;

  void _safeSetState(VoidCallback fn) {
    if (!mounted || _disposed) return;
    try {
      setState(fn);
    } catch (_) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _disposed) return;
        setState(fn);
      });
    }
  }

  /// Creates a tiny 1x1 transparent PNG file to use as a dummy image when the shop has no images.
  Future<File> _createDummyImage() async {
    final tempDir = await getTemporaryDirectory();
    final dummyFile = File(
      '${tempDir.path}/dummy_${DateTime.now().millisecondsSinceEpoch}.png',
    );

    // Base64 encoded 1x1 transparent PNG
    const base64Str =
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==';
    final bytes = base64.decode(base64Str);
    await dummyFile.writeAsBytes(bytes);
    return dummyFile;
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(_onTabChanged);
    _initializeShopData();
  }

  void _onTabChanged() {
    if (_tabController.index == 1 && _services.isEmpty && !_isLoadingServices) {
      _fetchServices();
    } else if (_tabController.index == 3 &&
        _barbers.isEmpty &&
        !_isLoadingBarbers) {
      _fetchBarbers();
    } else if (_tabController.index == 2 &&
        _reviews.isEmpty &&
        !_isLoadingReviews) {
      _fetchReviews();
    }
    setState(() {});
  }

  @override
  void dispose() {
    _disposed = true;
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _initializeShopData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _token = prefs.getString('auth_token');

      if (_token == null) {
        _safeSetState(() {
          _errorMessage = 'No authentication token found';
          _isLoading = false;
        });
        return;
      }

      _userId = JwtUtils.getUserId(_token!);
      _shopId = SharedPrefsService.getShopId();

      if (_userId == null) {
        _safeSetState(() {
          _errorMessage = 'Invalid token - unable to extract user ID';
          _isLoading = false;
        });
        return;
      }

      await _checkShopProfile();
    } catch (e) {
      _safeSetState(() {
        _errorMessage = 'Error initializing shop data: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _checkShopProfile() async {
    try {
      _safeSetState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      final String targetShopId = _shopId ?? _userId!;
      final shopDetails = await ShopService.getShopDetails(
        shopId: targetShopId,
        token: _token!,
      );

      _safeSetState(() {
        if (shopDetails != null) {
          _hasShopProfile = true;
          _shopDetails = shopDetails;
          final fetchedId = shopDetails['shop_id'] ?? shopDetails['id'];
          if (fetchedId != null && _shopId == null) {
            SharedPrefsService.saveShopId(fetchedId.toString());
            _shopId = fetchedId.toString();
          }
        } else {
          _hasShopProfile = false;
          _shopDetails = null;
        }
        _isLoading = false;
      });
    } catch (e) {
      _safeSetState(() {
        _errorMessage = 'Error checking shop profile: $e';
        _hasShopProfile = false;
        _isLoading = false;
      });
    }
  }

  Future<void> _editVenueAmenities() async {
    if (_shopId == null || _token == null) return;

    final updatedAmenities =
        await ShopProfileNavigation.navigateToVenueAmenities(
          context,
          initialAmenities: List<String>.from(
            _shopDetails?['venue_amenities'] ?? [],
          ),
        );

    if (updatedAmenities != null) {
      _checkShopProfile();
    }
  }

  Future<void> _fetchServices() async {
    if (_shopId == null || _token == null) return;

    setState(() {
      _isLoadingServices = true;
      _servicesError = null;
    });

    try {
      final services = await ShopService.getAllShopServices(
        shopId: _shopId!,
        token: _token!,
      );

      _safeSetState(() {
        _services = services;
        _isLoadingServices = false;
      });
    } catch (e) {
      _safeSetState(() {
        _servicesError = 'Error loading services: $e';
        _isLoadingServices = false;
      });
    }
  }

  Future<void> _fetchBarbers() async {
    if (_shopId == null || _token == null) return;

    setState(() {
      _isLoadingBarbers = true;
      _barbersError = null;
    });

    try {
      final barbers = await ShopService.getShopBarbers(
        shopId: _shopId!,
        token: _token!,
      );

      _safeSetState(() {
        _barbers = barbers;
        _isLoadingBarbers = false;
      });
    } catch (e) {
      _safeSetState(() {
        _barbersError = 'Error loading barbers: $e';
        _isLoadingBarbers = false;
      });
    }
  }

  Future<void> _fetchReviews() async {
    if (_shopId == null || _token == null) return;

    setState(() {
      _isLoadingReviews = true;
      _reviewsError = null;
    });

    try {
      final response = await ShopService.getShopReviews(
        shopId: _shopId!,
        token: _token!,
        page: 1,
        perPage: 100,
      );

      List<dynamic> reviewsList = [];

      // Try common keys where the reviews list might be nested
      if (response['reviews'] != null && response['reviews'] is List) {
        reviewsList = response['reviews'] as List;
      } else if (response['data'] != null && response['data'] is List) {
        reviewsList = response['data'] as List;
      } else if (response['results'] != null && response['results'] is List) {
        reviewsList = response['results'] as List;
      } else if (response['items'] != null && response['items'] is List) {
        reviewsList = response['items'] as List;
      }

      _safeSetState(() {
        _reviews = reviewsList.cast<Map<String, dynamic>>();
        _isLoadingReviews = false;
      });
    } catch (e) {
      _safeSetState(() {
        _reviewsError = 'Error loading reviews: $e';
        _isLoadingReviews = false;
      });
    }
  }

  // Future<void> _openLocationPicker() async {
  //   if (_shopId == null || _token == null || _shopDetails == null) return;

  //   final LatLng? currentLocation =
  //       _shopDetails!['latitude'] != null && _shopDetails!['longitude'] != null
  //           ? LatLng(
  //             double.tryParse(_shopDetails!['latitude'].toString()) ?? 0,
  //             double.tryParse(_shopDetails!['longitude'].toString()) ?? 0,
  //           )
  //           : null;

  //   await Navigator.of(context).push(
  //     MaterialPageRoute(
  //       builder:
  //           (_) => MapLocationPicker(
  //             initialLocation: currentLocation,
  //             currentLocation: currentLocation,
  //             onLocationSelected: (newLocation) async {
  //               try {
  //                 await ShopService.updateShopProfile(
  //                   token: _token!,
  //                   shopId: _shopId!,
  //                   userId: _userId!,
  //                   shopName: _shopDetails!['shop_name'] ?? '',
  //                   aboutUs: _shopDetails!['about_us'] ?? '',
  //                   email: _shopDetails!['email'] ?? '',
  //                   phoneNumber: _shopDetails!['phone_number'] ?? '',
  //                   address: _shopDetails!['address'] ?? '',
  //                   latitude: newLocation.latitude,
  //                   longitude: newLocation.longitude,
  //                   newImages: [],
  //                   // existingImageUrls:
  //                   //     (_shopDetails!['shop_images'] as List?)
  //                   //         ?.map((e) => e['image_url'] as String)
  //                   //         .toList() ??
  //                   //     [],
  //                   existingImageUrls:
  //                       (_shopDetails!['shop_images'] as List?)
  //                           ?.map((e) => e['image_url'] as String)
  //                           .toList() ??
  //                       [],
  //                   venueAmenities: List<String>.from(
  //                     _shopDetails!['venue_amenities'] ?? [],
  //                   ),
  //                 );
  //                 await _checkShopProfile();
  //                 if (mounted) {
  //                   ScaffoldMessenger.of(context).showSnackBar(
  //                     SnackBar(
  //                       content: Text('Location updated'),
  //                       backgroundColor: AppColors.completed,
  //                     ),
  //                   );
  //                 }
  //               } catch (e) {
  //                 if (mounted) {
  //                   ScaffoldMessenger.of(context).showSnackBar(
  //                     SnackBar(
  //                       content: Text('Update failed: $e'),
  //                       backgroundColor: AppColors.rejected,
  //                     ),
  //                   );
  //                 }
  //               }
  //             },
  //           ),
  //     ),
  //   );
  // }
  Future<void> _openLocationPicker() async {
    if (_shopId == null || _token == null || _shopDetails == null) return;

    final LatLng? currentLocation =
        _shopDetails!['latitude'] != null && _shopDetails!['longitude'] != null
            ? LatLng(
              double.tryParse(_shopDetails!['latitude'].toString()) ?? 0,
              double.tryParse(_shopDetails!['longitude'].toString()) ?? 0,
            )
            : null;

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (_) => MapLocationPicker(
              initialLocation: currentLocation,
              currentLocation: currentLocation,
              onLocationSelected: (newLocation) async {
                try {
                  // Log the update attempt
                  AppLogger.info('Updating shop location:');
                  AppLogger.info('  shopId: $_shopId');
                  AppLogger.info('  userId: $_userId');
                  AppLogger.info('  latitude: ${newLocation.latitude}');
                  AppLogger.info('  longitude: ${newLocation.longitude}');

                  // Extract existing image URLs safely
                  final List<String> existingImageUrls = [];
                  if (_shopDetails!['shop_images'] != null) {
                    final images = _shopDetails!['shop_images'] as List?;
                    if (images != null) {
                      existingImageUrls.addAll(
                        images.map((e) => e['image_url'] as String).toList(),
                      );
                    }
                  }

                  // Start with empty new images list
                  List<File> newImages = [];

                  // If the shop has no images at all, we need to send a dummy image
                  // because the server requires at least one file in the multipart request.
                  if (existingImageUrls.isEmpty) {
                    AppLogger.info(
                      'No existing images – adding dummy image to satisfy server requirement',
                    );
                    final dummyImage = await _createDummyImage();
                    newImages = [dummyImage];
                  }

                  await ShopService.updateShopProfile(
                    token: _token!,
                    shopId: _shopId!,
                    userId: _userId!,
                    shopName: _shopDetails!['shop_name'] ?? '',
                    aboutUs: _shopDetails!['about_us'] ?? '',
                    email: _shopDetails!['email'] ?? '',
                    phoneNumber: _shopDetails!['phone_number'] ?? '',
                    address: _shopDetails!['address'] ?? '',
                    latitude: newLocation.latitude,
                    longitude: newLocation.longitude,
                    newImages: newImages, // ← dummy image if needed
                    existingImageUrls: existingImageUrls,
                    venueAmenities: List<String>.from(
                      _shopDetails!['venue_amenities'] ?? [],
                    ),
                  );

                  // Refresh shop details after successful update
                  await _checkShopProfile();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Location updated successfully'),
                        backgroundColor: AppColors.completed,
                      ),
                    );
                  }
                } on ShopServiceException catch (e) {
                  AppLogger.error(
                    'ShopServiceException: ${e.message}',
                    e.originalError,
                  );
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Update failed: ${e.message}'),
                        backgroundColor: AppColors.rejected,
                      ),
                    );
                  }
                } catch (e) {
                  AppLogger.error('Unexpected error in location update', e);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Update failed: ${e.toString()}'),
                        backgroundColor: AppColors.rejected,
                      ),
                    );
                  }
                }
              },
            ),
      ),
    );
  }

  void _navigateToCreateShop() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) =>
                CreateShopProfileScreen(token: _token!, userId: _userId!),
      ),
    ).then((_) => _checkShopProfile());
  }

  void _editService(Map<String, dynamic> service) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) => EditServiceScreen(
              shopId: _shopId!,
              token: _token!,
              service: service,
            ),
      ),
    );
    if (result == true) _fetchServices(); // refresh
  }

  void _deleteService(Map<String, dynamic> service) async {
    final success = await ShopService.deleteShopService(
      shopId: _shopId!,
      serviceId: service['service_id'],
      token: _token!,
    );
    if (success) {
      _fetchServices(); // refresh list
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Service deleted'),
          backgroundColor: AppColors.completed,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete service'),
          backgroundColor: AppColors.rejected,
        ),
      );
    }
  }

  void _navigateToEditBusinessHours() {
    if (_shopId == null || _token == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => EditBusinessHoursScreen(
              token: _token!,
              shopId: _shopId!,
              currentPreferences:
                  _shopDetails?['preferences'] is Map<String, dynamic>
                      ? _shopDetails!['preferences']
                      : null,
            ),
      ),
    ).then((result) {
      if (result == true) _checkShopProfile();
    });
  }

  void _navigateToEditShop() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => EditMyShopScreen(
              token: _token!,
              userId: _userId!,
              shopDetails: _shopDetails,
            ),
      ),
    ).then((_) => _checkShopProfile());
  }

  void _navigateToAddService() {
    if (_shopId == null || _token == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => AddServiceScreen(shopId: _shopId!, token: _token!),
      ),
    ).then((result) {
      if (result == true) _fetchServices();
    });
  }

  void _navigateToAddBarber() {
    if (_shopId == null || _token == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddBarberScreen(shopId: _shopId!, token: _token!),
      ),
    ).then((result) {
      if (result == true) _fetchBarbers();
    });
  }

  bool _shouldShowFloatingActionButton() {
    return _hasShopProfile &&
        (_tabController.index == 1 || _tabController.index == 3);
  }

  Widget _buildServicesTab() {
    if (_isLoadingServices) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.white),
      );
    }
    if (_servicesError != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error, size: 64.sp, color: AppColors.rejected),
            SizedBox(height: 16.h),
            Text('Error Loading Services', style: mediumStyle),
            SizedBox(height: 8.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 32.w),
              child: Text(
                _servicesError!,
                style: normalTextStyle.copyWith(
                  color: AppColors.white.withValues(alpha: 0.7),
                ),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 16.h),
            ElevatedButton(onPressed: _fetchServices, child: Text('Retry')),
          ],
        ),
      );
    }
    if (_services.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.design_services, size: 64.sp, color: Colors.white54),
            SizedBox(height: 16.h),
            Text('No Services Added', style: mediumStyle),
            SizedBox(height: 8.h),
            Text(
              'Add services to start receiving bookings',
              style: normalTextStyle,
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: EdgeInsets.all(16.w),
      child: GridView.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12.w,
          mainAxisSpacing: 16.h,
          childAspectRatio: 0.7,
        ),
        itemCount: _services.length,
        itemBuilder:
            (context, index) => ServiceCardWidget(
              service: _services[index],
              onEdit: () => _editService(_services[index]),
              onDelete: () => _deleteService(_services[index]),
            ),
      ),
    );
  }

  Widget _buildBarbersTab() {
    if (_isLoadingBarbers) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.white),
      );
    }
    if (_barbersError != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error, size: 64.sp, color: AppColors.rejected),
            SizedBox(height: 16.h),
            Text('Error Loading Barbers', style: mediumStyle),
            SizedBox(height: 8.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 32.w),
              child: Text(
                _barbersError!,
                style: normalTextStyle,
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 16.h),
            ElevatedButton(onPressed: _fetchBarbers, child: Text('Retry')),
          ],
        ),
      );
    }
    if (_barbers.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person, size: 64.sp, color: Colors.white54),
            SizedBox(height: 16.h),
            Text('No Barbers Added', style: mediumStyle),
            SizedBox(height: 8.h),
            Text('Add barbers to manage your team', style: normalTextStyle),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: EdgeInsets.all(16.w),
      itemCount: _barbers.length,
      itemBuilder: (context, index) {
        final barber = _barbers[index];
        return Container(
          margin: EdgeInsets.only(bottom: 12.h),
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: Colors.white10,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: Colors.white24),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      barber['barber_name'] ?? 'Unknown',
                      style: mediumStyle,
                    ),
                    if (barber['phone_number'] != null)
                      Padding(
                        padding: EdgeInsets.only(top: 4.h),
                        child: Text(
                          barber['phone_number'],
                          style: normalTextStyle,
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: AppColors.completed,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  'Available',
                  style: smallStyle.copyWith(color: AppColors.primary),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildReviewsTab() {
    if (_isLoadingReviews) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.white),
      );
    }
    if (_reviewsError != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error, size: 64.sp, color: AppColors.rejected),
            SizedBox(height: 16.h),
            Text('Error Loading Reviews', style: mediumStyle),
            SizedBox(height: 8.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 32.w),
              child: Text(
                _reviewsError!,
                style: normalTextStyle,
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 16.h),
            ElevatedButton(onPressed: _fetchReviews, child: Text('Retry')),
          ],
        ),
      );
    }
    if (_reviews.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.rate_review_outlined,
              size: 64.sp,
              color: Colors.white54,
            ),
            SizedBox(height: 16.h),
            Text('No Reviews Yet', style: mediumStyle),
            SizedBox(height: 8.h),
            Text(
              'Reviews from customers will appear here',
              style: normalTextStyle,
            ),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _fetchReviews,
      color: AppColors.primary,
      backgroundColor: AppColors.white,
      child: ListView.builder(
        padding: EdgeInsets.all(16.w),
        itemCount: _reviews.length,
        itemBuilder: (context, index) {
          final review = _reviews[index];
          final userName = review['user_name'] ?? 'Anonymous';
          final rating = review['review_rating'] ?? 0;
          final comment = review['comment'] ?? review['review_body'] ?? '';
          final date =
              review['created_at'] != null
                  ? DateTime.parse(review['created_at']).toLocal()
                  : null;
          final formattedDate =
              date != null ? '${date.day}/${date.month}/${date.year}' : '';

          return Container(
            margin: EdgeInsets.only(bottom: 12.h),
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: AppColors.customCardBackgroundColor,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: AppColors.greyBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      userName,
                      style: mediumStyle.copyWith(fontSize: 16.sp),
                    ),
                    Row(
                      children: [
                        Icon(Icons.star, color: Colors.amber, size: 16.sp),
                        SizedBox(width: 4.w),
                        Text(
                          rating.toString(),
                          style: smallStyle.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                if (formattedDate.isNotEmpty) ...[
                  SizedBox(height: 4.h),
                  Text(
                    formattedDate,
                    style: smallStyle.copyWith(color: AppColors.greyTextColor),
                  ),
                ],
                SizedBox(height: 8.h),
                Text(comment, style: normalTextStyle),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Stack(
        children: [
          _buildBody(),
          if (_shouldShowFloatingActionButton())
            Positioned(
              bottom: 80.h,
              right: 20.w,
              child: GestureDetector(
                onTap: () {
                  if (_tabController.index == 1) {
                    _navigateToAddService();
                  } else if (_tabController.index == 3)
                    _navigateToAddBarber();
                },
                child: Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.white,
                  ),
                  child: Icon(Icons.add, color: AppColors.primary, size: 30.sp),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const ShopLoadingState();
    if (_errorMessage != null) {
      return ShopErrorState(
        errorMessage: _errorMessage!,
        onRetry: _checkShopProfile,
      );
    }
    if (!_hasShopProfile) {
      return ShopEmptyState(onCreateShop: _navigateToCreateShop);
    }

    return Column(
      children: [
        ShopHeader(
          shopDetails: _shopDetails,
          onEditPressed: _navigateToEditShop,
        ),
        Container(
          height: 36.h,
          padding: EdgeInsets.symmetric(horizontal: 10.w),
          color: AppColors.primary,
          margin: EdgeInsets.only(left: 1.w, right: 1.w, top: 10.h),
          child: TabBar(
            controller: _tabController,
            labelColor: AppColors.primary,
            unselectedLabelColor: Colors.white60,

            indicator: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(25.r),
            ),
            indicatorSize: TabBarIndicatorSize.tab,
            labelStyle: normalTextStyle.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 14.sp,
            ),
            unselectedLabelStyle: normalTitleStyle.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 14.sp,
            ),
            tabs: const [
              Tab(text: 'Details'),
              Tab(text: 'Services'),
              Tab(text: 'Reviews'),
              Tab(text: 'Barbers'),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              // Details tab
              SingleChildScrollView(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShopInfoSection(
                      shopDetails: _shopDetails,
                      onEditPressed: _navigateToEditShop,
                      onBusinessHoursEditPressed: _navigateToEditBusinessHours,
                      onVenueAmenitiesEditPressed: _editVenueAmenities,
                      onLocationEditPressed: _openLocationPicker, // <-- new
                    ),
                    SizedBox(height: 50.h),
                  ],
                ),
              ),
              // Services tab
              _buildServicesTab(),
              // Reviews tab
              _buildReviewsTab(),
              // Barbers tab
              _buildBarbersTab(),
            ],
          ),
        ),
      ],
    );
  }
}
