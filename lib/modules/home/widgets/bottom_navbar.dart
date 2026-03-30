import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:zkutz_customer/core/themes/app_colors.dart';

class FloatingBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const FloatingBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        height: 64,
        margin: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.customCardBackgroundColor,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: AppColors.greyBorder, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _NavBarButton(
              icon: 'home',
              label: 'home',
              selected: currentIndex == 0,
              onTap: () => onTap(0),
            ),
            _NavBarButton(
              icon: 'calendar',
              label: 'calendar',
              selected: currentIndex == 1,
              onTap: () => onTap(1),
            ),
            _NavBarButton(
              icon: 'bookmark',
              label: 'bookmark',
              selected: currentIndex == 2,
              onTap: () => onTap(2),
            ),
            _NavBarButton(
              icon: 'profile',
              label: 'profile',
              selected: currentIndex == 3,
              onTap: () => onTap(3),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavBarButton extends StatelessWidget {
  final String icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavBarButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.white : AppColors.greyTextColor;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 26,
        color: Colors.transparent,
        width: 30,
        child: SvgPicture.asset(
          'assets/icons/$icon.svg',
          color: color,
          width: 25,
          height: 25,
        ),
      ),
    );
  }
}
