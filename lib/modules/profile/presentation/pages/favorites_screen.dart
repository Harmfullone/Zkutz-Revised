// Temporary static UI for favorites
import 'package:flutter/material.dart';
import 'package:zkutz_customer/core/themes/app_colors.dart';
import 'package:zkutz_customer/core/themes/font_styles.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: Text(
          'Favorites',
          style: mediumStyle.copyWith(color: AppColors.white),
        ),
        iconTheme: const IconThemeData(color: AppColors.white),
      ),
      body: Center(
        child: Text(
          'No favorites yet',
          style: mediumStyle.copyWith(color: AppColors.greyTextColor),
        ),
      ),
    );
  }
}
