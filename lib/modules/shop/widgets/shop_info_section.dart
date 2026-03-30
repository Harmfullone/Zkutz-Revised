import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:latlong2/latlong.dart';
import 'package:zkutz_barber/core/themes/font_styles.dart';
import 'package:zkutz_barber/core/themes/themes.dart';
import 'package:zkutz_barber/core/widgets/map_preview_widget.dart';

class ShopInfoSection extends StatelessWidget {
  final Map<String, dynamic>? shopDetails;
  final VoidCallback? onEditPressed;
  final VoidCallback? onBusinessHoursEditPressed;
  final VoidCallback? onVenueAmenitiesEditPressed;
  final VoidCallback? onLocationEditPressed;

  const ShopInfoSection({
    super.key,
    required this.shopDetails,
    this.onEditPressed,
    this.onBusinessHoursEditPressed,
    this.onVenueAmenitiesEditPressed,
    this.onLocationEditPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Location Section
        _buildSectionCard(
          title: 'Location',
          child: _buildLocationContent(),
          onEditPressed: onEditPressed,
        ),
        SizedBox(height: 16.h),

        // About Us Section
        _buildSectionCard(
          title: 'About Us',
          child: _buildAboutUsContent(),
          onEditPressed: onEditPressed,
        ),
        SizedBox(height: 16.h),

        // Contact Section
        _buildSectionCard(
          title: 'Contact & Business Hours',
          child: _buildContactContent(),
          onEditPressed: onBusinessHoursEditPressed ?? onEditPressed,
        ),
        SizedBox(height: 16.h),

        // Venue Amenities Section
        if (shopDetails?['venue_amenities'] != null &&
            shopDetails!['venue_amenities'].isNotEmpty)
          _buildSectionCard(
            title: 'Venue Amenities',
            child: _buildVenueAmenitiesContent(),
            onEditPressed:
                onVenueAmenitiesEditPressed ??
                onEditPressed, // Use new callback
          ),
      ],
    );
  }

  Widget _buildSectionCard({
    required String title,
    required Widget child,
    VoidCallback? onEditPressed,
  }) {
    return SizedBox(
      width: double.infinity,

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: mediumStyle.copyWith(
                  color: AppColors.white,
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              GestureDetector(
                onTap: onEditPressed,
                child: Container(
                  padding: EdgeInsets.all(6.w),

                  child: Icon(
                    Icons.edit_outlined,
                    color: AppColors.white,
                    size: 20.sp,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          child,
        ],
      ),
    );
  }

  Widget _buildLocationContent() {
    // Get coordinates from shopDetails or use default
    double latitude = 23.0941; // Default latitude
    double longitude = 77.5172; // Default longitude

    if (shopDetails != null) {
      // Try to parse latitude
      if (shopDetails!['latitude'] != null) {
        latitude =
            double.tryParse(shopDetails!['latitude'].toString()) ?? 23.0941;
      }
      // Try to parse longitude
      if (shopDetails!['longitude'] != null) {
        longitude =
            double.tryParse(shopDetails!['longitude'].toString()) ?? 77.5172;
      }
    }

    final location = LatLng(latitude, longitude);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Map view with actual coordinates
        Container(
          height: 220.h,
          width: double.infinity,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(8.r)),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child: MapPreviewWidget(
              selectedLocation: location,
              height: 220.h,
              onTap: onLocationEditPressed ?? () {}, // <-- use callback
            ),
          ),
        ),
        // SizedBox(height: 12.h),
        // Text(
        //   shopDetails?['shop_address'] ?? 'No address provided',
        //   style: normalTitleStyle.copyWith(
        //     color: AppColors.white,
        //     fontSize: 14.sp,
        //   ),
        // ),
      ],
    );
  }

  Widget _buildAboutUsContent() {
    return Text(
      shopDetails?['about_us'] ?? 'No description available',
      style: normalTitleStyle.copyWith(
        color: AppColors.white,
        fontSize: 14.sp,
        height: 1.5,
      ),
    );
  }

  Widget _buildContactContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Phone number
        Container(
          padding: EdgeInsets.symmetric(horizontal: 25, vertical: 20),
          decoration: BoxDecoration(
            color: AppColors.textFieldGrey,
            borderRadius: BorderRadius.circular(11.r),
          ),
          child: Row(
            children: [
              Icon(
                Icons.phone_android_outlined,
                color: AppColors.white,
                size: 25.sp,
              ),
              SizedBox(width: 12.w),
              Text(
                shopDetails?['phone_number'] ?? 'No phone provided',
                style: normalTitleStyle.copyWith(
                  color: AppColors.white,
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 16.h),

        // Business Hours (placeholder - you can add actual hours logic)
        ..._buildBusinessHours(),
      ],
    );
  }

  List<Widget> _buildBusinessHours() {
    // Get business hours from API response
    if (shopDetails == null || shopDetails!['business_hours'] == null) {
      return [
        Text(
          'No business hours set',
          style: normalTitleStyle.copyWith(
            color: AppColors.greyTextColor,
            fontSize: 14.sp,
            fontStyle: FontStyle.italic,
          ),
        ),
      ];
    }

    final businessHours = shopDetails!['business_hours'] as List;

    if (businessHours.isEmpty) {
      return [
        Text(
          'No business hours set',
          style: normalTitleStyle.copyWith(
            color: AppColors.greyTextColor,
            fontSize: 14.sp,
            fontStyle: FontStyle.italic,
          ),
        ),
      ];
    }

    // Convert API format to display format
    // API format: [{"Monday": "09:00am - 06:00pm"}, {"Sunday": "Closed"}, ...]
    return businessHours.map<Widget>((hourEntry) {
      if (hourEntry is! Map) return SizedBox.shrink();

      final dayName = hourEntry.keys.first as String;
      final timeRange = hourEntry[dayName] as String;

      // Check if the day is closed
      final isClosed = timeRange.toLowerCase() == 'closed';

      return Padding(
        padding: EdgeInsets.only(bottom: 8.h),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              dayName,
              style: normalTitleStyle.copyWith(
                color: AppColors.white,
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              timeRange,
              style: normalTitleStyle.copyWith(
                color: isClosed ? AppColors.rejected : AppColors.white,
                fontSize: 14.sp,
                fontWeight: isClosed ? FontWeight.w500 : FontWeight.normal,
              ),
            ),
          ],
        ),
      );
    }).toList();
  }

  Widget _buildVenueAmenitiesContent() {
    final amenities = List<String>.from(shopDetails!['venue_amenities']);

    return Column(
      children:
          amenities
              .map(
                (amenity) => Padding(
                  padding: EdgeInsets.only(bottom: 12.h),
                  child: Row(
                    children: [
                      Icon(
                        _getAmenityIcon(amenity),
                        color: AppColors.white,
                        size: 20.sp,
                      ),
                      SizedBox(width: 12.w),
                      Text(
                        amenity,
                        style: normalTitleStyle.copyWith(
                          color: AppColors.white,
                          fontSize: 14.sp,
                        ),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
    );
  }

  IconData _getAmenityIcon(String amenity) {
    switch (amenity.toLowerCase()) {
      case 'parking space':
        return Icons.local_parking;
      case 'credit cards accepted':
        return Icons.credit_card;
      case 'accessible for people with disabilities':
        return Icons.accessible;
      case 'child-friendly':
        return Icons.child_friendly;
      default:
        return Icons.check_circle;
    }
  }
}
