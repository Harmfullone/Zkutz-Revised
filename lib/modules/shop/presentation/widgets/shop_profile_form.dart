import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:logger/logger.dart';
import 'package:zkutz_barber/core/themes/font_styles.dart';
import 'package:zkutz_barber/core/themes/themes.dart';
import 'package:zkutz_barber/core/widgets/custom_text_button.dart';
import 'package:zkutz_barber/core/widgets/custom_textfield.dart';
import 'package:zkutz_barber/core/widgets/map_location_picker.dart';
import 'package:zkutz_barber/core/widgets/map_preview_widget.dart';
import 'package:zkutz_barber/modules/shop/presentation/widgets/business_hours_widget.dart';
import 'package:zkutz_barber/shared/services/shop_service.dart';
import 'package:zkutz_barber/shared/services/shared_prefs_service.dart';
import 'package:zkutz_barber/shared/services/image_compression_service.dart';

enum ShopFormMode { create, edit }

class ShopProfileForm extends StatefulWidget {
  final ShopFormMode mode;
  final String token;
  final String userId;
  final Map<String, dynamic>? initialDetails; // Only for edit
  final VoidCallback? onCompleted; // call after success

  const ShopProfileForm({
    super.key,
    required this.mode,
    required this.token,
    required this.userId,
    this.initialDetails,
    this.onCompleted,
  });

  @override
  State<ShopProfileForm> createState() => _ShopProfileFormState();
}

class _ShopProfileFormState extends State<ShopProfileForm> {
  final _formKey = GlobalKey<FormState>();
  final _shopNameController = TextEditingController();
  final _aboutUsController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _amenitiesController = TextEditingController();
  final _landmarkController = TextEditingController();
  final _shopNumberController = TextEditingController();

  final List<File> _newImages = []; // images selected in session
  List<String> _existingImageUrls = []; // existing images (edit)
  List<String> _venueAmenities = [];
  LatLng? _selectedLocation;
  LatLng? _currentLocation;
  List<Map<String, dynamic>> _nearbyBarberShops = [];
  bool _isLoading = false;
  bool _isLoadingLocation = false;

  String _country = '';
  String _state = '';
  String _pinCode = '';
  String _detectedAddress = '';

  // Business hours and booking preferences
  List<Map<String, dynamic>> _businessHours = [];
  bool _bookingEnable = true;
  bool _confirmationRequired = true;
  bool _disableWeekend = false;
  int _availableBookingMonths = 1;
  int _maxBookingPerDay = 5;
  int _periodOfEachBooking = 30;
  int _maxBookingPerTime = 3;

  static const int _maxImages = 10;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _prefillFromInitial();
    _requestLocationPermissionAndGetLocation();
  }

  /// Convert API business hours format to widget format
  /// API format: [{"Monday": "06:00am - 10:00pm"}, ...]
  /// Widget format: [{"day": 1, "start_time": "06:00", "end_time": "22:00"}, ...]
  List<Map<String, dynamic>> _convertApiBusinessHoursToWidgetFormat(
    List<dynamic> apiBusinessHours,
  ) {
    final Map<String, int> dayNameToNumber = {
      'Monday': 1,
      'Tuesday': 2,
      'Wednesday': 3,
      'Thursday': 4,
      'Friday': 5,
      'Saturday': 6,
      'Sunday': 7,
    };

    final List<Map<String, dynamic>> converted = [];

    for (final dayEntry in apiBusinessHours) {
      if (dayEntry is! Map) continue;

      // Get the day name and time range
      final dayName = dayEntry.keys.first;
      final timeRange = dayEntry[dayName] as String?;

      if (timeRange == null || !dayNameToNumber.containsKey(dayName)) continue;

      // Parse time range like "06:00am - 10:00pm"
      final parts = timeRange.split(' - ');
      if (parts.length != 2) continue;

      final startTime = _convertTo24HourFormat(parts[0].trim());
      final endTime = _convertTo24HourFormat(parts[1].trim());

      if (startTime != null && endTime != null) {
        converted.add({
          'day': dayNameToNumber[dayName]!,
          'start_time': startTime,
          'end_time': endTime,
        });
      }
    }

    return converted;
  }

  /// Convert 12-hour format to 24-hour format
  /// "06:00am" -> "06:00", "10:00pm" -> "22:00"
  String? _convertTo24HourFormat(String time12) {
    try {
      final regex = RegExp(r'(\d{1,2}):(\d{2})(am|pm)', caseSensitive: false);
      final match = regex.firstMatch(time12.toLowerCase());

      if (match == null) return null;

      int hour = int.parse(match.group(1)!);
      final minute = match.group(2)!;
      final period = match.group(3)!;

      if (period == 'pm' && hour != 12) {
        hour += 12;
      } else if (period == 'am' && hour == 12) {
        hour = 0;
      }

      return '${hour.toString().padLeft(2, '0')}:$minute';
    } catch (e) {
      Logger().e('❌ Failed to convert time format: $time12 - $e');
      return null;
    }
  }

  void _prefillFromInitial() async {
    if (widget.mode == ShopFormMode.edit && widget.initialDetails != null) {
      final d = widget.initialDetails!;

      // Debug logging for phone number issue
      Logger().i('📱 Debug: Shop details for edit mode:');
      Logger().i('Phone number in data: "${d['phone_number']}"');
      Logger().i('All keys in shop details: ${d.keys.toList()}');
      Logger().i('Full shop details: $d');

      _shopNameController.text = d['shop_name'] ?? '';
      _aboutUsController.text = d['about_us'] ?? '';
      _emailController.text = d['email'] ?? d['shop_email'] ?? '';
      _phoneController.text = d['phone_number'] ?? '';
      _addressController.text = d['address'] ?? '';
      _country = d['country'] ?? '';
      _state = d['state'] ?? '';
      _pinCode = d['pin_code'] ?? d['pincode'] ?? '';
      _landmarkController.text = d['landmark'] ?? '';
      _shopNumberController.text = d['shopnumber'] ?? '';

      // Additional debug for phone field after assignment
      Logger().i(
        '📱 Phone controller text after assignment: "${_phoneController.text}"',
      );
      final lat = d['latitude'];
      final lng = d['longitude'];
      if (lat != null && lng != null) {
        _selectedLocation = LatLng(
          double.tryParse(lat.toString()) ?? 0.0,
          double.tryParse(lng.toString()) ?? 0.0,
        );
      }
      final amenities = d['venue_amenities'];
      if (amenities is List) {
        _venueAmenities = amenities.map((e) => e.toString()).toList();
      }
      final images = d['shop_images'];
      if (images is List) {
        _existingImageUrls =
            images.map((e) => e['image_url'] as String).toList();
      }

      // Load business hours from shop details directly
      final businessHours = d['business_hours'];
      if (businessHours is List && businessHours.isNotEmpty) {
        Logger().i('📅 Raw business hours from API: $businessHours');
        _businessHours = _convertApiBusinessHoursToWidgetFormat(businessHours);
        Logger().i('📅 Converted business hours: $_businessHours');
      }

      // Load business hours and preferences if available
      final shopId = d['shop_id'] ?? d['id'];
      if (shopId != null) {
        try {
          // Fetch shop preferences to get business hours
          final prefs = d['preferences']; // Check if preferences are included
          if (prefs != null && prefs is Map) {
            _loadPreferencesFromData(Map<String, dynamic>.from(prefs));
          } else {
            // Preferences might need to be fetched separately
            Logger().i('📅 Preferences not included in shop details');
          }
        } catch (e) {
          Logger().e('❌ Failed to load business preferences: $e');
        }
      }
    } else {
      // // Force refresh user details to ensure we have latest data
      // Logger().i('🔄 Starting user details refresh...');
      // try {
      //   Logger().i('📡 Calling UserService.fetchAndStoreUserDetails()');
      //   await UserService.fetchAndStoreUserDetails();
      //   Logger().i('✅ User details refreshed successfully');
      // } catch (e) {
      //   Logger().e('❌ Failed to refresh user details: $e');
      // }

      // Logger().i('📱 Retrieving user from SharedPrefs...');

      // Try prefill email & phone from saved user
      final user = SharedPrefsService.getUser();
      if (user != null) {
        Logger().i('Retrieved user from SharedPrefs: ${user.toJson()}');
        Logger().i('User email: "${user.email}"');
        Logger().i('User mobile: "${user.mobileNumber}"');

        if (user.email.isNotEmpty) {
          _emailController.text = user.email;
          Logger().i('Email filled: ${user.email}');
        } else {
          Logger().w('Email is empty in stored user data');
        }

        if (user.mobileNumber != null && user.mobileNumber!.isNotEmpty) {
          _phoneController.text = user.mobileNumber!;
          Logger().i('Phone filled: ${user.mobileNumber}');
        } else {
          Logger().w('Mobile number is empty in stored user data');
        }
      } else {
        Logger().w('No user found in SharedPrefs');
      }
    }
  }

  void _loadPreferencesFromData(Map<String, dynamic> prefs) {
    setState(() {
      _bookingEnable = prefs['booking_enable'] ?? true;
      _confirmationRequired = prefs['confirmation_required'] ?? true;
      _disableWeekend = prefs['disable_weekend'] ?? false;
      _availableBookingMonths = prefs['available_booking_months'] ?? 1;
      _maxBookingPerDay = prefs['max_booking_per_day'] ?? 5;
      _maxBookingPerTime = prefs['max_booking_per_time'] ?? 3;

      // Handle period_of_each_booking which could be string or int
      final period = prefs['period_of_each_booking'];
      if (period is int) {
        _periodOfEachBooking = period;
      } else if (period is String) {
        _periodOfEachBooking = int.tryParse(period) ?? 30;
      }

      // Load business hours
      final businessHours = prefs['business_hours'];
      if (businessHours is List) {
        _businessHours = businessHours.cast<Map<String, dynamic>>();
        Logger().i('📅 Loaded ${_businessHours.length} business hours');
      }
    });
  }

  @override
  void dispose() {
    _shopNameController.dispose();
    _aboutUsController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _amenitiesController.dispose();
    _landmarkController.dispose();
    _shopNumberController.dispose();
    super.dispose();
  }

  Future<void> _requestLocationPermissionAndGetLocation() async {
    setState(() => _isLoadingLocation = true);
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever ||
          permission == LocationPermission.denied) {
        _useDefaultLocation();
        return;
      }
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      _currentLocation = LatLng(position.latitude, position.longitude);
      _selectedLocation ??= _currentLocation;
      await _fetchNearbyBarberShops();
      await _getAddressFromLocation(_currentLocation!);
    } catch (_) {
      _useDefaultLocation();
    } finally {
      if (mounted) setState(() => _isLoadingLocation = false);
    }
  }

  void _useDefaultLocation() async {
    _currentLocation = LatLng(12.9716, 77.5946);
    _selectedLocation ??= _currentLocation;
    await _fetchNearbyBarberShops();
    await _getAddressFromLocation(_currentLocation!);
  }

  Future<void> _fetchNearbyBarberShops() async {
    if (_currentLocation == null) return;
    // Placeholder mock (same as create screen)
    final base = _currentLocation!;
    _nearbyBarberShops = List.generate(
      5,
      (i) => {
        'id': '$i',
        'name': 'Barber ${(i + 1)}',
        'latitude': base.latitude + (i + 1) * 0.001,
        'longitude': base.longitude + (i + 1) * 0.001,
        'rating': 4.0 + (i * 0.1),
        'distance': 0.1 * (i + 1),
      },
    );
    if (mounted) setState(() {});
  }

  Future<void> _getAddressFromLocation(LatLng location) async {
    // Mock address (same as create screen logic)
    if (location.latitude >= 12.8 &&
        location.latitude <= 13.2 &&
        location.longitude >= 77.4 &&
        location.longitude <= 77.8) {
      _country = 'India';
      _state = 'Karnataka';
      _pinCode = '560001';
      _detectedAddress =
          '${location.latitude.toStringAsFixed(4)}, ${location.longitude.toStringAsFixed(4)}';
      _addressController.text = 'Bangalore, $_state $_pinCode, $_country';
    } else {
      _country = 'India';
      _state = 'Unknown';
      _pinCode = '000000';
      _detectedAddress =
          '${location.latitude.toStringAsFixed(4)}, ${location.longitude.toStringAsFixed(4)}';
      _addressController.text =
          '$_detectedAddress, $_state $_pinCode, $_country';
    }
    if (mounted) setState(() {});
  }

  Future<void> _pickImages() async {
    if (_newImages.length + _existingImageUrls.length >= _maxImages) {
      _showSnack('Maximum $_maxImages images allowed', AppColors.rejected);
      return;
    }

    Logger().i('🖼️ Starting image pick process');

    // Show camera/gallery selection dialog
    final source = await _showImageSourceDialog();
    if (source == null) {
      Logger().i('🖼️ Image source dialog canceled');
      return;
    }

    Logger().i('🖼️ Selected source: $source');

    try {
      final pickedFile = await _picker.pickImage(source: source);
      if (pickedFile == null) {
        Logger().i('🖼️ No image picked');
        return;
      }

      Logger().i('🖼️ Image picked: ${pickedFile.path}');

      // Crop the image
      final croppedFile = await _cropImage(File(pickedFile.path));
      if (croppedFile == null) {
        Logger().i('🖼️ Cropping failed or canceled');
        _showSnack('Cropping canceled or failed', AppColors.rejected);
        return;
      }

      Logger().i('🖼️ Image cropped: ${croppedFile.path}');

      // Compress the image to reduce file size
      Logger().i('🖼️ Compressing image...');
      final compressedFile = await ImageCompressionService.compressImage(
        croppedFile,
        quality: 80,
        maxWidth: 1000,
        maxHeight: 1000,
      );

      if (compressedFile == null) {
        Logger().w('🖼️ Compression failed, using original image');
      }

      final imageToAdd = compressedFile ?? croppedFile;
      setState(() => _newImages.add(imageToAdd));
      _showSnack('Image added successfully', AppColors.completed);
    } catch (e) {
      Logger().e('❌ Error picking image: $e');
      _showSnack('Error picking image: $e', AppColors.rejected);
    }
  }

  Future<ImageSource?> _showImageSourceDialog() async {
    Logger().i('🖼️ Showing image source dialog');
    return showDialog<ImageSource>(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: AppColors.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.r),
            ),
            title: Text(
              'Select Image Source',
              style: mediumStyle.copyWith(
                color: AppColors.white,
                fontSize: 24.sp,
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: Icon(Icons.camera_alt, color: AppColors.primary),
                  title: Text(
                    'Camera',
                    style: smallStyle.copyWith(
                      color: AppColors.white,
                      fontSize: 12.sp,
                    ),
                  ),
                  onTap: () {
                    Logger().i('🖼️ Camera selected');
                    Navigator.of(context).pop(ImageSource.camera);
                  },
                ),
                ListTile(
                  leading: Icon(Icons.photo_library, color: AppColors.primary),
                  title: Text(
                    'Gallery',
                    style: smallStyle.copyWith(
                      color: AppColors.white,
                      fontSize: 12.sp,
                    ),
                  ),
                  onTap: () {
                    Logger().i('🖼️ Gallery selected');
                    Navigator.of(context).pop(ImageSource.gallery);
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Logger().i('🖼️ Dialog canceled');
                  Navigator.of(context).pop();
                },
                child: Text(
                  'Cancel',
                  style: smallStyle.copyWith(
                    color: AppColors.greyTextColor,
                    fontSize: 12.sp,
                  ),
                ),
              ),
            ],
          ),
    );
  }

  Future<File?> _cropImage(File imageFile) async {
    Logger().i('🖼️ Starting crop for: ${imageFile.path}');
    try {
      final topPadding = MediaQuery.of(context).padding.top;
      final croppedFile = await ImageCropper().cropImage(
        sourcePath: imageFile.path,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop Image',
            toolbarColor: AppColors.primary,
            toolbarWidgetColor: Colors.white,
            initAspectRatio: CropAspectRatioPreset.original,
            lockAspectRatio: false,
            statusBarColor: AppColors.primary,
            activeControlsWidgetColor: AppColors.primary,
          ),
          IOSUiSettings(title: 'Crop Image', rectX: 0, rectY: topPadding + 10),
        ],
      );

      if (croppedFile != null) {
        Logger().i('🖼️ Cropped successfully: ${croppedFile.path}');
      } else {
        Logger().i('🖼️ Crop canceled by user');
      }

      return croppedFile != null ? File(croppedFile.path) : null;
    } catch (e) {
      Logger().e('❌ Cropping failed: $e');
      return null;
    }
  }

  void _removeExistingImage(int index) {
    setState(() => _existingImageUrls.removeAt(index));
  }

  void _removeNewImage(int index) {
    setState(() => _newImages.removeAt(index));
  }

  void _addAmenity() {
    final val = _amenitiesController.text.trim();
    if (val.isNotEmpty) {
      setState(() {
        _venueAmenities.add(val);
        _amenitiesController.clear();
      });
    }
  }

  void _removeAmenity(int index) {
    setState(() => _venueAmenities.removeAt(index));
  }

  void _openLocationPicker() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (_) => MapLocationPicker(
              initialLocation: _selectedLocation,
              currentLocation: _currentLocation,
              nearbyShops: _nearbyBarberShops,
              onLocationSelected: (loc) {
                setState(() => _selectedLocation = loc);
                _getAddressFromLocation(loc);
              },
            ),
      ),
    );
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: color));
  }

  void _showErrorDialog(String message, {int? statusCode}) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            backgroundColor: AppColors.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.r),
            ),
            title: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(8.w),
                  decoration: BoxDecoration(
                    color: AppColors.rejected.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.error_outline_rounded,
                    color: AppColors.rejected,
                    size: 24.sp,
                  ),
                ),
                SizedBox(width: 12.w),
                Flexible(
                  child: Text(
                    statusCode == 502 ? 'Server Unavailable' : 'Error',
                    style: mediumStyle.copyWith(
                      color: AppColors.rejected,
                      fontSize: 18.sp,
                    ),
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message,
                  style: normalTextStyle.copyWith(
                    color: Colors.white70,
                    fontSize: 14.sp,
                  ),
                ),
                if (statusCode == 502) ...[
                  SizedBox(height: 12.h),
                  Text(
                    'This error is from the server, not your device. Please try again later or contact support.',
                    style: smallStyle.copyWith(
                      color: Colors.white38,
                      fontSize: 12.sp,
                    ),
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  'OK',
                  style: mediumStyle.copyWith(
                    color: AppColors.white,
                    fontSize: 14.sp,
                  ),
                ),
              ),
              if (statusCode == 502 || statusCode == 500 || statusCode == 503)
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    _submit(); // Retry
                  },
                  child: Text(
                    'Retry',
                    style: mediumStyle.copyWith(
                      color: AppColors.completed,
                      fontSize: 14.sp,
                    ),
                  ),
                ),
            ],
          ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedLocation == null) {
      _showSnack('Please select shop location', AppColors.rejected);
      return;
    }
    if (widget.mode == ShopFormMode.create && _newImages.isEmpty) {
      _showSnack('Please select at least one image', AppColors.rejected);
      return;
    }
    if (widget.mode == ShopFormMode.create && _businessHours.isEmpty) {
      _showSnack('Please set business hours', AppColors.rejected);
      return;
    }

    setState(() => _isLoading = true);
    try {
      if (widget.mode == ShopFormMode.create) {
        final resp = await ShopService.createShopProfile(
          token: widget.token,
          shopName: _shopNameController.text.trim(),
          aboutUs: _aboutUsController.text.trim(),
          email: _emailController.text.trim(),
          phoneNumber: _phoneController.text.trim(),
          address: _addressController.text.trim(),
          latitude: _selectedLocation!.latitude,
          longitude: _selectedLocation!.longitude,
          images: _newImages,
          venueAmenities: _venueAmenities,
          country: _country.isEmpty ? null : _country,
          state: _state.isEmpty ? null : _state,
          pincode: _pinCode.isEmpty ? null : _pinCode,
          landmark:
              _landmarkController.text.trim().isEmpty
                  ? null
                  : _landmarkController.text.trim(),
          shopnumber:
              _shopNumberController.text.trim().isEmpty
                  ? null
                  : _shopNumberController.text.trim(),
        );
        _showSnack('Shop profile created successfully', AppColors.completed);
        if (resp['shop_id'] != null) {
          final shopId = resp['shop_id'] as String;
          await SharedPrefsService.saveShopId(shopId);

          try {
            // Create business hours and preferences
            await ShopService.createShopPreferences(
              shopId: shopId,
              token: widget.token,
              bookingEnable: _bookingEnable,
              confirmationRequired: _confirmationRequired,
              disableWeekend: _disableWeekend,
              availableBookingMonths: _availableBookingMonths,
              maxBookingPerDay: _maxBookingPerDay,
              periodOfEachBooking: _periodOfEachBooking,
              maxBookingPerTime: _maxBookingPerTime,
              businessHours: _businessHours,
            );
            Logger().i('✅ Business preferences created successfully');
          } catch (e) {
            Logger().e('❌ Failed to create business preferences: $e');
            _showSnack(
              'Shop created but failed to set business hours',
              AppColors.rejected,
            );
          }

          try {
            final details = await ShopService.getShopDetails(
              shopId: shopId,
              token: widget.token,
            );
            if (details != null && mounted) {
              _showResultDialog(details, created: true);
              return;
            }
          } catch (e) {
            Logger().e('Fetch after create failed: $e');
          }
        }
      } else {
        // EDIT
        final shopId =
            widget.initialDetails?['shop_id'] ??
            widget.initialDetails?['id'] ??
            SharedPrefsService.getShopId() ??
            widget.userId;

        // Ensure we always send country, state, and pincode (even if empty)
        final country = _country.isNotEmpty ? _country : null;
        final state = _state.isNotEmpty ? _state : null;
        final pincode = _pinCode.isNotEmpty ? _pinCode : null;

        final resp = await ShopService.updateShopProfile(
          token: widget.token,
          shopId: shopId,
          userId: widget.userId,
          shopName: _shopNameController.text.trim(),
          aboutUs: _aboutUsController.text.trim(),
          email: _emailController.text.trim(),
          phoneNumber: _phoneController.text.trim(),
          address: _addressController.text.trim(),
          country: country,
          state: state,
          pincode: pincode,
          latitude: _selectedLocation!.latitude,
          longitude: _selectedLocation!.longitude,
          newImages: _newImages,
          existingImageUrls: _existingImageUrls,
          venueAmenities: _venueAmenities,
          landmark:
              _landmarkController.text.trim().isEmpty
                  ? null
                  : _landmarkController.text.trim(),
          shopnumber:
              _shopNumberController.text.trim().isEmpty
                  ? null
                  : _shopNumberController.text.trim(),
        );
        _showSnack('Shop profile updated', AppColors.completed);

        // Update business hours if they have been set
        if (_businessHours.isNotEmpty) {
          try {
            await ShopService.updateShopPreferences(
              shopId: shopId,
              token: widget.token,
              bookingEnable: _bookingEnable,
              confirmationRequired: _confirmationRequired,
              maxBookingPerDay: _maxBookingPerDay,
              periodOfEachBooking: _periodOfEachBooking.toString(),
              businessHours: _businessHours,
              disableWeekend: _disableWeekend,
              availableBookingMonths: _availableBookingMonths,
              maxBookingPerTime: _maxBookingPerTime,
            );
            Logger().i('✅ Business preferences updated successfully');
          } catch (e) {
            Logger().e('❌ Failed to update business preferences: $e');
            _showSnack(
              'Shop updated but failed to update business hours',
              AppColors.rejected,
            );
          }
        }

        final details = resp; // assuming API returns updated details
        _showResultDialog(details, created: false);
        return;
      }
      widget.onCompleted?.call();
      if (mounted) Navigator.of(context).pop();
    } on ShopServiceException catch (e) {
      _showErrorDialog(e.message, statusCode: e.statusCode);
    } catch (e) {
      _showSnack('Something went wrong. Please try again.', AppColors.rejected);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showResultDialog(
    Map<String, dynamic> details, {
    required bool created,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (_) => AlertDialog(
            backgroundColor: AppColors.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.r),
            ),
            title: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(8.w),
                  decoration: BoxDecoration(
                    color: AppColors.completed.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    created ? Icons.store_rounded : Icons.check_circle,
                    color: AppColors.completed,
                    size: 24.sp,
                  ),
                ),
                SizedBox(width: 12.w),
                Flexible(
                  child: Text(
                    created ? 'Shop Created' : 'Shop Updated',
                    style: mediumStyle.copyWith(
                      color: AppColors.completed,
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    created
                        ? 'Your shop profile has been created.'
                        : 'Your shop profile changes are saved.',
                    style: normalTitleStyle.copyWith(
                      color: AppColors.white,
                      fontSize: 14.sp,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  _detailBox(details),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(); // dialog
                  widget.onCompleted?.call();
                  // if (Navigator.of(context).canPop()) {
                  //   Navigator.of(context).pop();
                  // }
                },
                child: Text(
                  'Continue',
                  style: normalTitleStyle.copyWith(
                    color: AppColors.completed,
                    fontWeight: FontWeight.w700,
                    fontSize: 14.sp,
                  ),
                ),
              ),
            ],
          ),
    );
  }

  Widget _detailBox(Map<String, dynamic> details) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppColors.textFieldGrey.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.completed.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _detailRow('Name', details['shop_name'] ?? 'N/A'),
          _detailRow(
            'Email',
            details['email'] ?? details['shop_email'] ?? 'N/A',
          ),
          _detailRow('Phone', details['phone_number'] ?? 'N/A'),
          _detailRow('Address', details['address'] ?? 'N/A'),
          if (details['about_us'] != null &&
              details['about_us'].toString().isNotEmpty)
            _detailRow('About', details['about_us']),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) => Padding(
    padding: EdgeInsets.symmetric(vertical: 2.h),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 70.w,
          child: Text(
            '$label:',
            style: smallStyle.copyWith(
              color: AppColors.white.withValues(alpha: 0.7),
              fontWeight: FontWeight.w600,
              fontSize: 12.sp,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: smallStyle.copyWith(color: AppColors.white),
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildImagesSection(),
            SizedBox(height: 20.h),
            _label('Shop Name'),
            SizedBox(height: 10.h),
            CustomTextfield(
              hint: 'Enter shop name',
              controller: _shopNameController,
              validator: (v) => v?.isEmpty == true ? 'Required' : null,
            ),
            SizedBox(height: 20.h),
            _label('About Us'),
            SizedBox(height: 10.h),
            CustomTextfield(
              hint: 'Tell us about your shop',
              controller: _aboutUsController,
              maxLines: 3,
              validator: (v) => v?.isEmpty == true ? 'Required' : null,
            ),
            SizedBox(height: 20.h),
            _label('Email'),
            SizedBox(height: 10.h),
            CustomTextfield(
              hint: 'Enter email',
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              validator: (v) => v?.isEmpty == true ? 'Required' : null,
            ),
            SizedBox(height: 20.h),
            _label('Phone Number'),
            SizedBox(height: 10.h),
            CustomTextfield(
              hint: 'Enter phone number',
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              validator: (v) => v?.isEmpty == true ? 'Required' : null,
            ),
            SizedBox(height: 20.h),
            Row(
              children: [
                Expanded(child: _label('Complete Address')),
                if (_currentLocation != null)
                  TextButton.icon(
                    onPressed: () => _getAddressFromLocation(_currentLocation!),
                    icon: Icon(
                      Icons.my_location,
                      size: 16.sp,
                      color: AppColors.primary,
                    ),
                    label: Text(
                      'Auto-fill',
                      style: smallStyle.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 12.sp,
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(height: 10.h),
            CustomTextfield(
              hint: 'Enter complete address with city, state, PIN, country',
              controller: _addressController,
              maxLines: 3,
              validator: (v) => v?.isEmpty == true ? 'Required' : null,
            ),
            SizedBox(height: 20.h),
            _label('Landmark'),
            SizedBox(height: 10.h),
            CustomTextfield(
              hint: 'Enter landmark',
              controller: _landmarkController,
            ),
            SizedBox(height: 20.h),
            _label('Shop Number'),
            SizedBox(height: 10.h),
            CustomTextfield(
              hint: 'Enter shop number',
              controller: _shopNumberController,
            ),
            SizedBox(height: 20.h),
            _label('Shop Location'),
            SizedBox(height: 10.h),
            _isLoadingLocation
                ? _loadingLocationBox()
                : MapPreviewWidget(
                  selectedLocation: _selectedLocation,
                  currentLocation: _currentLocation,
                  nearbyShops: _nearbyBarberShops,
                  onTap: _openLocationPicker,
                  height: 200,
                ),
            if (_selectedLocation != null) ...[
              SizedBox(height: 8.h),
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: AppColors.textFieldGrey,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.location_on,
                      color: AppColors.white,
                      size: 16.sp,
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        'Lat: ${_selectedLocation!.latitude.toStringAsFixed(6)}, Lng: ${_selectedLocation!.longitude.toStringAsFixed(6)}',
                        style: smallStyle.copyWith(
                          color: AppColors.greyTextColor,
                          fontSize: 10.sp,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: _openLocationPicker,
                      child: Text(
                        'Change',
                        style: smallStyle.copyWith(
                          color: AppColors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 10.sp,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            SizedBox(height: 20.h),
            _label('Venue Amenities'),
            SizedBox(height: 10.h),
            Row(
              children: [
                Expanded(
                  child: CustomTextfield(
                    hint: 'Add amenity',
                    controller: _amenitiesController,
                  ),
                ),
                SizedBox(width: 8.w),
                GestureDetector(
                  onTap: _addAmenity,
                  child: Container(
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Icon(Icons.add, color: AppColors.primary),
                  ),
                ),
              ],
            ),
            if (_venueAmenities.isNotEmpty) ...[
              SizedBox(height: 10.h),
              Wrap(
                spacing: 8.w,
                children:
                    _venueAmenities
                        .asMap()
                        .entries
                        .map(
                          (e) => Chip(
                            label: Text(e.value),
                            onDeleted: () => _removeAmenity(e.key),
                            backgroundColor: AppColors.textFieldGrey,
                            labelStyle: smallStyle.copyWith(
                              color: AppColors.white,
                              fontSize: 12.sp,
                            ),
                          ),
                        )
                        .toList(),
              ),
            ],

            // Business hours and booking preferences for both create and edit mode
            SizedBox(height: 30.h),
            Divider(color: AppColors.greyBorder, thickness: 1),
            SizedBox(height: 20.h),

            // Booking Preferences Section
            Text(
              'Booking Preferences',
              style: normalTitleStyle.copyWith(
                color: AppColors.white,
                fontSize: 14.sp,
              ),
            ),
            SizedBox(height: 16.h),

            _buildToggleTile(
              title: 'Enable Online Booking',
              subtitle: 'Allow customers to book appointments online',
              value: _bookingEnable,
              onChanged: (value) => setState(() => _bookingEnable = value),
            ),

            _buildToggleTile(
              title: 'Confirmation Required',
              subtitle: 'Require manual confirmation for bookings',
              value: _confirmationRequired,
              onChanged:
                  (value) => setState(() => _confirmationRequired = value),
            ),

            _buildToggleTile(
              title: 'Disable Weekends',
              subtitle: 'Disable booking on Saturdays and Sundays',
              value: _disableWeekend,
              onChanged: (value) => setState(() => _disableWeekend = value),
            ),

            SizedBox(height: 20.h),

            // Booking Limits
            Text('Booking Limits', style: normalTitleStyle),
            SizedBox(height: 16.h),

            _buildNumberInput(
              title: 'Available Booking Months',
              subtitle: 'How many months in advance can customers book?',
              value: _availableBookingMonths,
              min: 1,
              max: 12,
              onChanged:
                  (value) => setState(() => _availableBookingMonths = value),
            ),

            _buildNumberInput(
              title: 'Max Bookings Per Day',
              subtitle: 'Maximum number of bookings allowed per day',
              value: _maxBookingPerDay,
              min: 1,
              max: 50,
              onChanged: (value) => setState(() => _maxBookingPerDay = value),
            ),

            _buildDropdownInput(
              title: 'Booking Duration',
              subtitle: 'Duration of each booking slot',
              value: _periodOfEachBooking,
              items: [15, 30, 45, 60, 90, 120],
              itemLabels: [
                '15 minutes',
                '30 minutes',
                '45 minutes',
                '1 hour',
                '1.5 hours',
                '2 hours',
              ],
              onChanged:
                  (value) => setState(() => _periodOfEachBooking = value!),
            ),

            _buildNumberInput(
              title: 'Max Bookings Per Time Slot',
              subtitle: 'Maximum bookings allowed for each time slot',
              value: _maxBookingPerTime,
              min: 1,
              max: 10,
              onChanged: (value) => setState(() => _maxBookingPerTime = value),
            ),

            SizedBox(height: 30.h),

            // Business Hours Widget
            BusinessHoursWidget(
              initialBusinessHours:
                  _businessHours.isEmpty ? null : _businessHours,
              onBusinessHoursChanged: (hours) {
                setState(() => _businessHours = hours);
              },
            ),

            SizedBox(height: 30.h),

            SizedBox(height: 40.h),
            CustomTextButton(
              title:
                  _isLoading
                      ? (widget.mode == ShopFormMode.create
                          ? 'Creating Profile...'
                          : 'Saving...')
                      : (widget.mode == ShopFormMode.create
                          ? 'Create Shop Profile'
                          : 'Save Changes'),
              onPressed: _isLoading ? null : _submit,
            ),
            SizedBox(height: 20.h),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Text(text, style: normalTitleStyle);

  Widget _loadingLocationBox() => Container(
    height: 200.h,
    decoration: BoxDecoration(
      color: AppColors.textFieldGrey,
      borderRadius: BorderRadius.circular(12.r),
      border: Border.all(color: AppColors.greyBorder),
    ),
    child: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: AppColors.primary),
          SizedBox(height: 12.h),
          Text(
            'Getting your location...',
            style: smallStyle.copyWith(
              color: AppColors.greyTextColor,
              fontSize: 12.sp,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _buildImagesSection() {
    final totalImages = _existingImageUrls.length + _newImages.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Shop Images',
          style: normalTitleStyle.copyWith(
            color: AppColors.white,
            fontSize: 14.sp,
          ),
        ),
        SizedBox(height: 10.h),
        GestureDetector(
          onTap: _pickImages,
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: AppColors.textFieldGrey,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: AppColors.greyBorder),
            ),
            child:
                totalImages == 0
                    ? _emptyImagePicker()
                    : _imagesGrid(totalImages),
          ),
        ),
      ],
    );
  }

  Widget _emptyImagePicker() => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.file_upload_outlined,
          color: AppColors.greyTextColor,
          size: 32.sp,
        ),
      ),
      SizedBox(height: 12.h),
      Text(
        'Upload Images',
        style: mediumStyle.copyWith(
          color: AppColors.greyTextColor,
          fontSize: 16.sp,
        ),
      ),
    ],
  );

  Widget _imagesGrid(int total) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Upload Images',
            style: mediumStyle.copyWith(
              color: AppColors.greyTextColor,
              fontSize: 16.sp,
            ),
          ),
          GestureDetector(
            onTap:
                () => setState(() {
                  _newImages.clear();
                  _existingImageUrls.clear();
                }),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: AppColors.rejected,
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Text(
                'Clear All',
                style: smallStyle.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 10.sp,
                ),
              ),
            ),
          ),
        ],
      ),
      SizedBox(height: 12.h),
      GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 8.w,
          mainAxisSpacing: 8.h,
          childAspectRatio: 1,
        ),
        itemCount: total,
        itemBuilder: (_, index) {
          final isExisting = index < _existingImageUrls.length;
          return Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8.r),
                child:
                    isExisting
                        ? Image.network(
                          _existingImageUrls[index],
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                        )
                        : Image.file(
                          _newImages[index - _existingImageUrls.length],
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                        ),
              ),
              Positioned(
                top: 4.h,
                right: 4.w,
                child: GestureDetector(
                  onTap:
                      () =>
                          isExisting
                              ? _removeExistingImage(index)
                              : _removeNewImage(
                                index - _existingImageUrls.length,
                              ),
                  child: Container(
                    padding: EdgeInsets.all(2.w),
                    decoration: BoxDecoration(
                      color: AppColors.rejected,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close,
                      color: AppColors.white,
                      size: 16.sp,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    ],
  );

  Widget _buildToggleTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.textFieldGrey,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: mediumStyle.copyWith(
                    color: AppColors.white,
                    fontSize: 14.sp,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  subtitle,
                  style: smallStyle.copyWith(
                    color: AppColors.greyTextColor,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.primary,
            activeTrackColor: AppColors.greyBorder,
          ),
        ],
      ),
    );
  }

  Widget _buildNumberInput({
    required String title,
    required String subtitle,
    required int value,
    required int min,
    required int max,
    required ValueChanged<int> onChanged,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.textFieldGrey,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: mediumStyle.copyWith(
              color: AppColors.white,
              fontSize: 16.sp,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            subtitle,
            style: smallStyle.copyWith(
              color: AppColors.greyTextColor,
              fontSize: 12.sp,
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              IconButton(
                onPressed: value > min ? () => onChanged(value - 1) : null,
                icon: Icon(
                  Icons.remove,
                  color:
                      value > min
                          ? AppColors.greyBorder
                          : AppColors.greyTextColor,
                ),
              ),
              Expanded(
                child: Text(
                  value.toString(),
                  textAlign: TextAlign.center,
                  style: mediumStyle.copyWith(
                    color: AppColors.white,
                    fontSize: 18.sp,
                  ),
                ),
              ),
              IconButton(
                onPressed: value < max ? () => onChanged(value + 1) : null,
                icon: Icon(
                  Icons.add,
                  color:
                      value < max
                          ? AppColors.greyBorder
                          : AppColors.greyTextColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownInput({
    required String title,
    required String subtitle,
    required int value,
    required List<int> items,
    required List<String> itemLabels,
    required ValueChanged<int?> onChanged,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.textFieldGrey,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: mediumStyle.copyWith(
              color: AppColors.white,
              fontSize: 16.sp,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            subtitle,
            style: smallStyle.copyWith(
              color: AppColors.greyTextColor,
              fontSize: 12.sp,
            ),
          ),
          SizedBox(height: 12.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: AppColors.greyBorder),
            ),
            child: DropdownButton<int>(
              value: value,
              isExpanded: true,
              dropdownColor: AppColors.textFieldGrey,
              style: smallStyle.copyWith(
                color: AppColors.white,
                fontSize: 12.sp,
              ),
              underline: SizedBox(),
              items:
                  items.map((item) {
                    final index = items.indexOf(item);
                    return DropdownMenuItem(
                      value: item,
                      child: Text(itemLabels[index]),
                    );
                  }).toList(),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}
