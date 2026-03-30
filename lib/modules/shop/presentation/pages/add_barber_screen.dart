import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zkutz_barber/core/themes/themes.dart';
import 'package:zkutz_barber/core/widgets/custom_button.dart';
import 'package:zkutz_barber/core/widgets/custom_textfield.dart';
import 'package:zkutz_barber/shared/services/shop_service.dart';

class AddBarberScreen extends StatefulWidget {
  final String shopId;
  final String token;

  const AddBarberScreen({super.key, required this.shopId, required this.token});

  @override
  State<AddBarberScreen> createState() => _AddBarberScreenState();
}

class _AddBarberScreenState extends State<AddBarberScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _addBarber() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      await ShopService.addShopBarber(
        shopId: widget.shopId,
        token: widget.token,
        barberName: _nameController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Barber added successfully!'),
            backgroundColor: AppColors.completed,
          ),
        );
        Navigator.pop(context, true); // Return true to indicate success
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error adding barber: $e'),
            backgroundColor: AppColors.rejected,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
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
          'Add Barber',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 20.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // // Barber Icon
              // Center(
              //   child: Container(
              //     width: 120.w,
              //     height: 120.h,
              //     decoration: BoxDecoration(
              //       color: AppColors.textFieldGrey.withOpacity(0.3),
              //       borderRadius: BorderRadius.circular(60.r),
              //       border: Border.all(
              //         color: AppColors.greyBorder.withOpacity(0.3),
              //       ),
              //     ),
              //     child: Icon(
              //       Icons.person,
              //       size: 60.sp,
              //       color: AppColors.white.withOpacity(0.6),
              //     ),
              //   ),
              // ),
              // SizedBox(height: 32.h),

              // Barber Name
              Text(
                'Barber Name *',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 8.h),
              CustomTextfield(
                controller: _nameController,
                hint: 'Enter barber name (e.g., John Doe)',
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Barber name is required';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16.h),

              // Phone Number
              Text(
                'Phone Number *',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 8.h),
              CustomTextfield(
                controller: _phoneController,
                hint: '+123456780',
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Phone number is required';
                  }
                  // Basic phone validation (you can enhance this)
                  if (value.length < 10) {
                    return 'Enter a valid phone number';
                  }
                  return null;
                },
              ),
              SizedBox(height: 32.h),

              // Add Barber Button
              CustomButton(
                onPressed: _isLoading ? () {} : _addBarber,
                backgroundColor: AppColors.white,
                child:
                    _isLoading
                        ? SizedBox(
                          width: 20.w,
                          height: 20.h,
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                            strokeWidth: 2,
                          ),
                        )
                        : Text(
                          'Add Barber',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
