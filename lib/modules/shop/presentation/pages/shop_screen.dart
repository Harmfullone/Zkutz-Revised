import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zkutz_barber/core/themes/font_styles.dart';
import 'package:zkutz_barber/modules/home/widgets/shop_card.dart';

class ShopScreen extends StatelessWidget {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Shop', style: mediumStyle)),
      body: ListView.builder(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        itemCount: 10,
        itemBuilder: (context, index) => BuildShopsCard(),
      ),
    );
  }
}
