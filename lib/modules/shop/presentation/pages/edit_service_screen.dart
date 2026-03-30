import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:zkutz_barber/core/themes/app_colors.dart';
import 'package:zkutz_barber/core/themes/font_styles.dart';
import 'package:zkutz_barber/core/widgets/custom_text_button.dart';
import 'package:zkutz_barber/core/widgets/custom_textfield.dart';
import 'package:zkutz_barber/shared/services/shop_service.dart';

class EditServiceScreen extends StatefulWidget {
  final String shopId;
  final String token;
  final Map<String, dynamic> service;

  const EditServiceScreen({
    super.key,
    required this.shopId,
    required this.token,
    required this.service,
  });

  @override
  State<EditServiceScreen> createState() => _EditServiceScreenState();
}

class _EditServiceScreenState extends State<EditServiceScreen> {
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _priceController;
  late TextEditingController _durationController;
  File? _newImage;
  bool _isLoading = false;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.service['service_name'] ?? '',
    );
    _descriptionController = TextEditingController(
      text: widget.service['description'] ?? '',
    );
    _priceController = TextEditingController(
      text: widget.service['price']?.toString() ?? '',
    );
    _durationController = TextEditingController(
      text: widget.service['duration_in_secs']?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) setState(() => _newImage = File(image.path));
  }

  Future<void> _updateService() async {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Service name is required')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      await ShopService.updateShopService(
        shopId: widget.shopId,
        serviceId: widget.service['service_id'],
        token: widget.token,
        name: _nameController.text,
        description: _descriptionController.text,
        price: double.parse(_priceController.text),
        duration: int.parse(_durationController.text),
        newImage: _newImage,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Service updated successfully'),
            backgroundColor: AppColors.completed,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.rejected,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Edit Service',
          style: mediumStyle.copyWith(color: AppColors.white),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Service Image
            Text('Service Image', style: normalTitleStyle),
            SizedBox(height: 8.h),
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 180.h,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.textFieldGrey,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: AppColors.greyBorder),
                ),
                child:
                    _newImage != null
                        ? ClipRRect(
                          borderRadius: BorderRadius.circular(12.r),
                          child: Image.file(
                            _newImage!,
                            fit: BoxFit.cover,
                            width: double.infinity,
                          ),
                        )
                        : (widget.service['images'] != null &&
                            widget.service['images'].isNotEmpty)
                        ? ClipRRect(
                          borderRadius: BorderRadius.circular(12.r),
                          child: Image.network(
                            widget.service['images'][0]['image_url'],
                            fit: BoxFit.cover,
                            width: double.infinity,
                            errorBuilder:
                                (_, __, ___) => Icon(
                                  Icons.image,
                                  size: 48.sp,
                                  color: AppColors.greyTextColor,
                                ),
                          ),
                        )
                        : Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add_photo_alternate,
                                size: 48.sp,
                                color: AppColors.greyTextColor,
                              ),
                              SizedBox(height: 8.h),
                              Text('Tap to change image', style: smallStyle),
                            ],
                          ),
                        ),
              ),
            ),
            SizedBox(height: 24.h),

            // Service Name
            Text('Service Name *', style: normalTitleStyle),
            SizedBox(height: 8.h),
            CustomTextfield(
              hint: 'Enter service name',
              controller: _nameController,
              validator: (v) => v?.isEmpty == true ? 'Required' : null,
            ),
            SizedBox(height: 16.h),

            // Description
            Text('Description', style: normalTitleStyle),
            SizedBox(height: 8.h),
            CustomTextfield(
              hint: 'Describe your service',
              controller: _descriptionController,
              maxLines: 3,
            ),
            SizedBox(height: 16.h),

            // Price and Duration
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Price (\$) *', style: normalTitleStyle),
                      SizedBox(height: 8.h),
                      CustomTextfield(
                        hint: '0.00',
                        controller: _priceController,
                        keyboardType: TextInputType.number,
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Duration (sec) *', style: normalTitleStyle),
                      SizedBox(height: 8.h),
                      CustomTextfield(
                        hint: 'seconds',
                        controller: _durationController,
                        keyboardType: TextInputType.number,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 32.h),

            CustomTextButton(
              title: _isLoading ? 'Updating...' : 'Update Service',
              onPressed: _isLoading ? null : _updateService,
            ),
            SizedBox(height: 20.h),
          ],
        ),
      ),
    );
  }
}
