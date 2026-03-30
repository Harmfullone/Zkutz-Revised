import 'package:flutter/material.dart';
import 'package:zkutz_barber/core/themes/themes.dart';
import 'package:zkutz_barber/modules/shop/presentation/widgets/shop_profile_form.dart';

class EditMyShopScreen extends StatelessWidget {
  final String token;
  final String userId;
  final Map<String, dynamic>? shopDetails;
  const EditMyShopScreen({
    super.key,
    required this.token,
    required this.userId,
    this.shopDetails,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 20, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Edit My Shop',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: false,
      ),
      body: ShopProfileForm(
        mode: ShopFormMode.edit,
        token: token,
        userId: userId,
        initialDetails: shopDetails,
      ),
    );
  }
}
