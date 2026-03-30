import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:latlong2/latlong.dart';
import 'package:zkutz_barber/core/themes/font_styles.dart';
import 'package:zkutz_barber/core/themes/themes.dart';

class MapPreviewWidget extends StatefulWidget {
  final LatLng? selectedLocation;
  final LatLng? currentLocation;
  final List<Map<String, dynamic>>? nearbyShops;
  final VoidCallback onTap;
  final double height;

  const MapPreviewWidget({
    super.key,
    this.selectedLocation,
    this.currentLocation,
    this.nearbyShops,
    required this.onTap,
    this.height = 200.0,
  });

  @override
  State<MapPreviewWidget> createState() => _MapPreviewWidgetState();
}

class _MapPreviewWidgetState extends State<MapPreviewWidget> {
  final MapController _mapController = MapController();

  @override
  Widget build(BuildContext context) {
    // Use current location or fallback to default Bangalore coordinates
    final center =
        widget.currentLocation ??
        widget.selectedLocation ??
        LatLng(12.9716, 77.5946);

    // Use provided nearby shops or fallback to empty list
    final nearbyShops = widget.nearbyShops ?? [];

    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        height: widget.height.h,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: AppColors.greyBorder),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12.r),
          child: Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: center,
                  initialZoom: 13.0,
                  interactionOptions: InteractionOptions(
                    flags:
                        InteractiveFlag.none, // Disable interaction for preview
                  ),
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.zkutz.barber',
                  ),
                  // Show nearby barber shops and current location
                  MarkerLayer(
                    markers: [
                      // Current location marker
                      if (widget.currentLocation != null)
                        Marker(
                          point: widget.currentLocation!,
                          width: 30.w,
                          height: 30.w,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.blue,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 3),
                            ),
                            child: Icon(
                              Icons.my_location,
                              color: Colors.white,
                              size: 16.sp,
                            ),
                          ),
                        ),
                      // Nearby barber shops
                      ...nearbyShops.map(
                        (shop) => Marker(
                          point: LatLng(shop['latitude'], shop['longitude']),
                          width: 30.w,
                          height: 30.w,
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.primary,
                                width: 2,
                              ),
                            ),
                            child: Padding(
                              padding: EdgeInsets.all(6.w),
                              child: SvgPicture.asset(
                                'assets/icons/shop.svg',
                                colorFilter: ColorFilter.mode(
                                  AppColors.primary,
                                  BlendMode.srcIn,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Selected location (user's shop)
                      if (widget.selectedLocation != null)
                        Marker(
                          point: widget.selectedLocation!,
                          width: 40.w,
                          height: 40.w,
                          child: Icon(
                            Icons.location_pin,
                            color: AppColors.rejected,
                            size: 40.sp,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              // Overlay to show it's tappable
              Container(
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Center(
                  child:
                      widget.selectedLocation == null
                          ? Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 8.h,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.white.withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.location_on,
                                  color: AppColors.primary,
                                  size: 20.sp,
                                ),
                                SizedBox(width: 8.w),
                                Text(
                                  'Tap to select location',
                                  style: smallStyle.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          )
                          : Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 6.h,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.completed.withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.check_circle,
                                  color: AppColors.white,
                                  size: 16.sp,
                                ),
                                SizedBox(width: 4.w),
                                Text(
                                  'Location Selected',
                                  style: smallStyle.copyWith(
                                    color: AppColors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 10.sp,
                                  ),
                                ),
                              ],
                            ),
                          ),
                ),
              ),
              // Find now button in bottom right
              Positioned(
                bottom: 12.h,
                right: 12.w,
                child: GestureDetector(
                  onTap: widget.onTap,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 10.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Find now',
                          style: smallStyle.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(width: 6.w),
                        Icon(Icons.search, color: Colors.white, size: 16.sp),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void didUpdateWidget(MapPreviewWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedLocation != oldWidget.selectedLocation &&
        widget.selectedLocation != null) {
      _mapController.move(widget.selectedLocation!, 15.0);
    }
  }
}
