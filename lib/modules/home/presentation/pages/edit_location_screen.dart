import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:zkutz_customer/core/themes/app_colors.dart';
import 'package:zkutz_customer/core/themes/font_styles.dart';
import 'package:zkutz_customer/shared/services/location_service.dart';
import 'package:zkutz_customer/shared/services/shared_prefs_service.dart';
import 'package:zkutz_customer/modules/home/bloc/home_bloc.dart';
import 'package:zkutz_customer/config/logger.dart';

class EditLocationScreen extends StatefulWidget {
  final double initialLatitude;
  final double initialLongitude;
  final String initialAddress;

  const EditLocationScreen({
    super.key,
    required this.initialLatitude,
    required this.initialLongitude,
    required this.initialAddress,
  });

  @override
  State<EditLocationScreen> createState() => _EditLocationScreenState();
}

class _EditLocationScreenState extends State<EditLocationScreen> {
  late TextEditingController _addressController;
  late TextEditingController _latitudeController;
  late TextEditingController _longitudeController;
  bool _isLoadingLocation = false;

  @override
  void initState() {
    super.initState();
    _addressController = TextEditingController(text: widget.initialAddress);
    _latitudeController = TextEditingController(
      text: widget.initialLatitude.toStringAsFixed(4),
    );
    _longitudeController = TextEditingController(
      text: widget.initialLongitude.toStringAsFixed(4),
    );
  }

  @override
  void dispose() {
    _addressController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    super.dispose();
  }

  Future<void> _useCurrentLocation() async {
    setState(() => _isLoadingLocation = true);
    try {
      // Get fresh location from device
      final position = await LocationService.instance.getCurrentLocation();

      if (position != null) {
        // Get address from coordinates
        final address = await LocationService.instance.getAddressFromCoordinates(
          position.latitude,
          position.longitude,
        );

        setState(() {
          _latitudeController.text = position.latitude.toStringAsFixed(4);
          _longitudeController.text = position.longitude.toStringAsFixed(4);
          _addressController.text =
              address ?? 'Location (${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)})';
        });

        AppLogger.info('Current location updated successfully');
      } else {
        _showErrorSnackBar('Failed to get current location');
      }
    } catch (e) {
      AppLogger.error('Error getting current location', e);
      _showErrorSnackBar('Error getting location: $e');
    } finally {
      setState(() => _isLoadingLocation = false);
    }
  }

  Future<void> _saveLocation() async {
    try {
      final latitude = double.tryParse(_latitudeController.text);
      final longitude = double.tryParse(_longitudeController.text);
      final address = _addressController.text.trim();

      if (latitude == null || longitude == null) {
        _showErrorSnackBar('Please enter valid latitude and longitude');
        return;
      }

      if (address.isEmpty) {
        _showErrorSnackBar('Please enter a location name');
        return;
      }

      // Save to SharedPrefs
      await SharedPrefsService.saveLocation(latitude, longitude, address);

      // Update HomeBloc with new location
      if (!mounted) return;
      context.read<HomeBloc>().add(
            UpdateLocation(
              latitude: latitude,
              longitude: longitude,
              address: address,
            ),
          );

      AppLogger.info('Location saved successfully');
      _showSuccessSnackBar('Location updated successfully');

      // Pop after a short delay to show success message
      await Future.delayed(const Duration(milliseconds: 500));
      if (mounted) Navigator.pop(context);
    } catch (e) {
      AppLogger.error('Error saving location', e);
      _showErrorSnackBar('Error saving location: $e');
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: Text(
          'Edit Location',
          style: mediumStyle.copyWith(color: AppColors.white),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close, color: AppColors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Location Name / Address
              Text(
                'Location Name',
                style: normalTextStyle.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: _addressController,
                style: normalTextStyle.copyWith(color: AppColors.white),
                decoration: InputDecoration(
                  hintText: 'e.g., Home, Office, Gym',
                  hintStyle: normalTextStyle.copyWith(
                    color: AppColors.greyTextColor,
                  ),
                  filled: true,
                  fillColor: AppColors.customCardBackgroundColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 16.h,
                  ),
                ),
              ),
              SizedBox(height: 32.h),

              // Latitude
              Text(
                'Latitude',
                style: normalTextStyle.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: _latitudeController,
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                style: normalTextStyle.copyWith(color: AppColors.white),
                decoration: InputDecoration(
                  hintText: '0.0000',
                  hintStyle: normalTextStyle.copyWith(
                    color: AppColors.greyTextColor,
                  ),
                  filled: true,
                  fillColor: AppColors.customCardBackgroundColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 16.h,
                  ),
                ),
              ),
              SizedBox(height: 20.h),

              // Longitude
              Text(
                'Longitude',
                style: normalTextStyle.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: _longitudeController,
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                style: normalTextStyle.copyWith(color: AppColors.white),
                decoration: InputDecoration(
                  hintText: '0.0000',
                  hintStyle: normalTextStyle.copyWith(
                    color: AppColors.greyTextColor,
                  ),
                  filled: true,
                  fillColor: AppColors.customCardBackgroundColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 16.h,
                  ),
                ),
              ),
              SizedBox(height: 32.h),

              // Use Current Location Button
              SizedBox(
                width: double.infinity,
                height: 50.h,
                child: ElevatedButton.icon(
                  onPressed: _isLoadingLocation ? null : _useCurrentLocation,
                  icon: _isLoadingLocation
                      ? SizedBox(
                          height: 20.h,
                          width: 20.h,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(AppColors.primary),
                          ),
                        )
                      : SvgPicture.asset(
                          'assets/icons/pin.svg',
                          colorFilter: const ColorFilter.mode(
                            AppColors.primary,
                            BlendMode.srcIn,
                          ),
                        ),
                  label: Text(
                    _isLoadingLocation ? 'Getting Location...' : 'Use Current Location',
                    style: normalTextStyle.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    disabledBackgroundColor: AppColors.greyTextColor,
                  ),
                ),
              ),
              SizedBox(height: 32.h),

              // Save and Cancel Buttons
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 50.h,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.customCardBackgroundColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                        child: Text(
                          'Cancel',
                          style: normalTextStyle.copyWith(
                            color: AppColors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: SizedBox(
                      height: 50.h,
                      child: ElevatedButton(
                        onPressed: _saveLocation,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                        child: Text(
                          'Save',
                          style: normalTextStyle.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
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
