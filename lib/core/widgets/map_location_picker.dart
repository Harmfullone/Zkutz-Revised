import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:zkutz_barber/core/themes/font_styles.dart';
import 'package:zkutz_barber/core/themes/themes.dart';
import 'package:zkutz_barber/core/widgets/custom_text_button.dart';

class MapLocationPicker extends StatefulWidget {
  final LatLng? initialLocation;
  final LatLng? currentLocation;
  final List<Map<String, dynamic>>? nearbyShops;
  final Function(LatLng) onLocationSelected;

  const MapLocationPicker({
    super.key,
    this.initialLocation,
    this.currentLocation,
    this.nearbyShops,
    required this.onLocationSelected,
  });

  @override
  State<MapLocationPicker> createState() => _MapLocationPickerState();
}

class _MapLocationPickerState extends State<MapLocationPicker> {
  final MapController _mapController = MapController();
  LatLng? _selectedLocation;
  LatLng _currentCenter = LatLng(12.9716, 77.5946); // Default to Bangalore
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _selectedLocation = widget.initialLocation;

    // Use current location if provided, otherwise use initial location, otherwise get current location
    if (widget.currentLocation != null) {
      _currentCenter = widget.currentLocation!;
    } else if (widget.initialLocation != null) {
      _currentCenter = widget.initialLocation!;
    } else {
      _getCurrentLocation();
    }
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoading = true;
    });

    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Location permissions are permanently denied'),
            backgroundColor: AppColors.rejected,
          ),
        );
        return;
      }

      if (permission == LocationPermission.denied) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Location permission denied'),
            backgroundColor: AppColors.rejected,
          ),
        );
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _currentCenter = LatLng(position.latitude, position.longitude);
      });

      _mapController.move(_currentCenter, 15.0);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error getting location: $e'),
          backgroundColor: AppColors.rejected,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _onMapTap(TapPosition tapPosition, LatLng point) {
    setState(() {
      _selectedLocation = point;
    });
  }

  void _confirmLocation() {
    if (_selectedLocation != null) {
      widget.onLocationSelected(_selectedLocation!);
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select a location on the map'),
          backgroundColor: AppColors.rejected,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: Text(
          'Select Shop Location',
          style: mediumStyle.copyWith(fontSize: 18.sp),
        ),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.my_location, color: AppColors.white),
            onPressed: _getCurrentLocation,
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _currentCenter,
              initialZoom: 15.0,
              onTap: _onMapTap,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.zkutz.barber',
              ),
              // Show current location and nearby barber shops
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
                  if (widget.nearbyShops != null)
                    ...widget.nearbyShops!.map(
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
                  if (_selectedLocation != null)
                    Marker(
                      point: _selectedLocation!,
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
          if (_isLoading)
            Container(
              color: Colors.black26,
              child: Center(
                child: CircularProgressIndicator(color: AppColors.white),
              ),
            ),
          Positioned(
            top: 20.h,
            left: 20.w,
            right: 20.w,
            child: Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(12.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 8.r,
                    offset: Offset(0, 2.h),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tap on the map to select your shop location',
                    style: smallStyle.copyWith(color: AppColors.primary),
                  ),
                  if (_selectedLocation != null) ...[
                    SizedBox(height: 8.h),
                    Text(
                      'Selected: ${_selectedLocation!.latitude.toStringAsFixed(6)}, ${_selectedLocation!.longitude.toStringAsFixed(6)}',
                      style: smallStyle.copyWith(
                        color: AppColors.greyTextColor,
                        fontSize: 10.sp,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          // Find now button in bottom right (above the confirm button)
          Positioned(
            bottom: 100.h,
            right: 20.w,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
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
          Positioned(
            bottom: 30.h,
            left: 20.w,
            right: 20.w,
            child: CustomTextButton(
              title: 'Confirm Location',
              onPressed: _confirmLocation,
            ),
          ),
        ],
      ),
    );
  }
}
