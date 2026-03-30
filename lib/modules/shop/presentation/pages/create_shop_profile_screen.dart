import 'package:flutter/material.dart';
import 'package:zkutz_barber/core/themes/themes.dart';
import 'package:zkutz_barber/core/widgets/custom_app_bar.dart';
import 'package:zkutz_barber/modules/shop/presentation/widgets/shop_profile_form.dart';

class CreateShopProfileScreen extends StatelessWidget {
  final String token;
  final String userId;
  final VoidCallback? onShopCreated;
  const CreateShopProfileScreen({
    super.key,
    required this.token,
    required this.userId,
    this.onShopCreated,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: const CustomAppBar(title: 'Create Shop Profile'),
      body: ShopProfileForm(
        mode: ShopFormMode.create,
        token: token,
        userId: userId,
        onCompleted: onShopCreated,
      ),
    );
  }
}
