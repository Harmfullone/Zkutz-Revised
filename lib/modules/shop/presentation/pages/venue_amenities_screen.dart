import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zkutz_barber/core/themes/themes.dart';
import 'package:zkutz_barber/core/themes/font_styles.dart';
import 'package:zkutz_barber/core/widgets/custom_app_bar.dart';
import 'package:zkutz_barber/core/widgets/custom_text_button.dart';

/// Screen to edit venue amenities (checklist)
class VenueAmenitiesScreen extends StatefulWidget {
  final List<String> initialAmenities;

  const VenueAmenitiesScreen({super.key, required this.initialAmenities});

  @override
  State<VenueAmenitiesScreen> createState() => _VenueAmenitiesScreenState();
}

class _VenueAmenitiesScreenState extends State<VenueAmenitiesScreen> {
  // Predefined list of all possible amenities
  static const List<String> _allAmenities = [
    'Parking Space',
    'Credit cards accepted',
    'Accessible for people with disabilities',
    'Child-friendly',
    'Wi-Fi',
    'AC Lounge',
    'Refreshments',
  ];

  late Set<String> _selectedAmenities;

  @override
  void initState() {
    super.initState();
    // Convert initial list to a set for quick lookup
    _selectedAmenities = Set.from(widget.initialAmenities);
  }

  void _toggleAmenity(String amenity) {
    setState(() {
      if (_selectedAmenities.contains(amenity)) {
        _selectedAmenities.remove(amenity);
      } else {
        _selectedAmenities.add(amenity);
      }
    });
  }

  void _save() {
    // Return the selected list to the previous screen
    Navigator.pop(context, _selectedAmenities.toList());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: CustomAppBarStyles.primary(
        title: 'Venue Amenities',
        showBackButton: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.separated(
              padding: EdgeInsets.all(16.w),
              itemCount: _allAmenities.length,
              separatorBuilder: (_, __) => SizedBox(height: 12.h),
              itemBuilder: (context, index) {
                final amenity = _allAmenities[index];
                final isSelected = _selectedAmenities.contains(amenity);
                return GestureDetector(
                  onTap: () => _toggleAmenity(amenity),
                  child: Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: AppColors.textFieldGrey,
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color:
                            isSelected
                                ? AppColors.completed
                                : AppColors.greyBorder,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isSelected
                              ? Icons.check_circle
                              : Icons.circle_outlined,
                          color:
                              isSelected
                                  ? AppColors.completed
                                  : AppColors.greyTextColor,
                          size: 24.sp,
                        ),
                        SizedBox(width: 16.w),
                        Expanded(
                          child: Text(
                            amenity,
                            style: normalTitleStyle.copyWith(
                              fontSize: 14.sp,
                              color:
                                  isSelected
                                      ? AppColors.white
                                      : AppColors.greyTextColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: EdgeInsets.all(16.w),
            child: CustomTextButton(title: 'SAVE', onPressed: _save),
          ),
        ],
      ),
    );
  }
}
