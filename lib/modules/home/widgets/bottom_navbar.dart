import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:zkutz_barber/core/themes/themes.dart';

class FloatingBottomNavBar extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const FloatingBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  State<FloatingBottomNavBar> createState() => _FloatingBottomNavBarState();
}

class _FloatingBottomNavBarState extends State<FloatingBottomNavBar>
    with SingleTickerProviderStateMixin {
  @override
  void initState() {
    super.initState();
  }

  void _onTap(int index) {
    widget.onTap(index);
  }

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
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _NavBarButton(
              icon: 'home',
              label: 'Home',
              selected: widget.currentIndex == 0,
              onTap: () => _onTap(0),
            ),
            _NavBarButton(
              icon: 'calendar',
              label: 'Bookings',
              selected: widget.currentIndex == 1,
              onTap: () => _onTap(1),
            ),
            _NavBarButton(
              icon: 'shop',
              label: 'Shop',
              selected: widget.currentIndex == 2,
              onTap: () => _onTap(2),
            ),
            _NavBarButton(
              icon: 'profile',
              label: 'Profile',
              selected: widget.currentIndex == 3,
              onTap: () => _onTap(3),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavBarButton extends StatefulWidget {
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
  State<_NavBarButton> createState() => _NavBarButtonState();
}

class _NavBarButtonState extends State<_NavBarButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Color?> _colorAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _colorAnimation = ColorTween(
      begin: AppColors.greyTextColor,
      end: AppColors.white,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    if (widget.selected) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(_NavBarButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected != oldWidget.selected) {
      if (widget.selected) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(
                'assets/icons/${widget.icon}.svg',
                color: _colorAnimation.value,
                width: 24.w,
                height: 24.h,
              ),
            ],
          );
        },
      ),
    );
  }
}
