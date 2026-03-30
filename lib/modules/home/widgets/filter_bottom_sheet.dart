import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zkutz_customer/core/themes/app_colors.dart';
import 'package:zkutz_customer/core/themes/font_styles.dart';
import 'package:zkutz_customer/core/widgets/custom_text_button.dart';

class FilterBottomSheet extends StatefulWidget {
  final String? initialDistanceRange;
  final String? initialCostRange;
  final String? initialShopName;

  const FilterBottomSheet({
    super.key,
    this.initialDistanceRange,
    this.initialCostRange,
    this.initialShopName,
  });

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  String? _selectedDistanceRange;
  String? _selectedCostRange;
  final TextEditingController _shopNameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedDistanceRange = widget.initialDistanceRange;
    _selectedCostRange = widget.initialCostRange;
    _shopNameController.text = widget.initialShopName ?? '';
  }

  void _apply() {
    Navigator.pop(context, {
      'distanceRange': _selectedDistanceRange,
      'costRange': _selectedCostRange,
      'shopName': _shopNameController.text.trim().isEmpty
          ? null
          : _shopNameController.text.trim(),
    });
  }

  void _clear() {
    setState(() {
      _selectedDistanceRange = null;
      _selectedCostRange = null;
      _shopNameController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.r),
          topRight: Radius.circular(20.r),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(20.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Filter', style: mediumStyle.copyWith(fontSize: 18.sp)),
                  if (_selectedDistanceRange != null ||
                      _selectedCostRange != null ||
                      _shopNameController.text.isNotEmpty)
                    GestureDetector(
                      onTap: _clear,
                      child: Text(
                        'Clear All',
                        style: normalTitleStyle.copyWith(
                          color: AppColors.greyTextColor,
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: 20.h),
              Text('Distance (km)', style: normalTitleStyle),
              SizedBox(height: 8.h),
              Wrap(
                spacing: 8.w,
                children: [
                  _buildChip('Any', null),
                  _buildChip('0-2', '0,2'),
                  _buildChip('2-5', '2,5'),
                  _buildChip('5-10', '5,10'),
                  _buildChip('10+', '10,100'),
                ],
              ),
              SizedBox(height: 20.h),
              Text('Price Range (\$)', style: normalTitleStyle),
              SizedBox(height: 8.h),
              Wrap(
                spacing: 8.w,
                children: [
                  _buildChip('Any', null, isPrice: true),
                  _buildChip('0-20', '0,20', isPrice: true),
                  _buildChip('20-50', '20,50', isPrice: true),
                  _buildChip('50-100', '50,100', isPrice: true),
                  _buildChip('100+', '100,1000', isPrice: true),
                ],
              ),
              SizedBox(height: 20.h),
              Text('Shop Name', style: normalTitleStyle),
              SizedBox(height: 8.h),
              TextField(
                controller: _shopNameController,
                style: normalTextStyle.copyWith(color: AppColors.white),
                decoration: InputDecoration(
                  hintText: 'Enter shop name',
                  hintStyle: smallStyle.copyWith(
                    color: AppColors.greyTextColor,
                  ),
                  filled: true,
                  fillColor: AppColors.textFieldGrey,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              SizedBox(height: 24.h),
              CustomTextButton(title: 'APPLY', onPressed: _apply),
              SizedBox(height: 20.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChip(String label, String? value, {bool isPrice = false}) {
    final selected = isPrice
        ? _selectedCostRange == value
        : _selectedDistanceRange == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (sel) {
        setState(() {
          if (isPrice) {
            _selectedCostRange = sel ? value : null;
          } else {
            _selectedDistanceRange = sel ? value : null;
          }
        });
      },
      selectedColor: AppColors.white,
      backgroundColor: AppColors.textFieldGrey,
      labelStyle: smallStyle.copyWith(
        color: selected ? AppColors.primary : AppColors.white,
      ),
    );
  }
}
