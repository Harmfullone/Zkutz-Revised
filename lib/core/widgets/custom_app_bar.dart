import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zkutz_barber/core/themes/font_styles.dart';
import 'package:zkutz_barber/core/themes/themes.dart';

/// A customizable AppBar widget that provides flexible styling options
///
/// This widget allows you to:
/// - Show/hide back button
/// - Customize colors (background, title, icons)
/// - Add custom actions
/// - Control elevation and other properties
///
/// Example usage:
/// ```dart
/// // Basic usage with default styling
/// CustomAppBar(
///   title: 'My Screen',
///   showBackButton: true,
/// )
///
/// // Using factory constructors for common styles
/// CustomAppBarStyles.primary(
///   title: 'Create Profile',
///   showBackButton: true,
///   actions: [IconButton(icon: Icon(Icons.settings), onPressed: () {})],
/// )
///
/// // No back button
/// CustomAppBarStyles.light(
///   title: 'Home',
///   showBackButton: false,
/// )
/// ```

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showBackButton;
  final Color? backgroundColor;
  final Color? titleColor;
  final Color? iconColor;
  final List<Widget>? actions;
  final VoidCallback? onBackPressed;
  final double? elevation;
  final Widget? leading;
  final bool centerTitle;
  final TextStyle? titleStyle;
  final double? titleFontSize;
  final bool automaticallyImplyLeading;

  const CustomAppBar({
    super.key,
    required this.title,
    this.showBackButton = true,
    this.backgroundColor,
    this.titleColor,
    this.iconColor,
    this.actions,
    this.onBackPressed,
    this.elevation = 0,
    this.leading,
    this.centerTitle = false,
    this.titleStyle,
    this.titleFontSize,
    this.automaticallyImplyLeading = true,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: backgroundColor ?? AppColors.primary,
      elevation: elevation,
      centerTitle: centerTitle,
      automaticallyImplyLeading: automaticallyImplyLeading && showBackButton,
      leading: _buildLeading(context),
      title: Text(
        title,
        style:
            titleStyle ??
            mediumStyle.copyWith(
              fontSize: titleFontSize?.sp ?? 18.sp,
              color: titleColor ?? AppColors.white,
            ),
      ),
      actions: actions,
      iconTheme: IconThemeData(color: iconColor ?? AppColors.white),
    );
  }

  Widget? _buildLeading(BuildContext context) {
    // If a custom leading widget is provided, use it
    if (leading != null) {
      return leading;
    }

    // If showBackButton is false, return null (no leading widget)
    if (!showBackButton) {
      return null;
    }

    // If we should show back button and can pop, show custom back button
    if (Navigator.canPop(context)) {
      return Padding(
        padding: EdgeInsets.only(left: 12.w),
        child: GestureDetector(
          onTap: onBackPressed ?? () => Navigator.pop(context),
          child: Container(
            width: 45.w,
            height: 45.h,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.white.withValues(alpha: 0.2),
                  AppColors.white.withValues(alpha: 0.2),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(
                color: AppColors.white.withValues(alpha: 0.3),
                width: 1.5,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: Icon(
                Icons.arrow_back_ios_new,
                color: iconColor ?? AppColors.white,
                size: 18.sp,
              ),
            ),
          ),
        ),
      );
    }

    // If automaticallyImplyLeading is false, return null
    if (!automaticallyImplyLeading) {
      return null;
    }

    return null;
  }

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight);
}

// Alternative implementation with more customization options
class CustomAppBarAdvanced extends StatelessWidget
    implements PreferredSizeWidget {
  final String title;
  final bool showBackButton;
  final Color? backgroundColor;
  final Color? titleColor;
  final Color? iconColor;
  final List<Widget>? actions;
  final VoidCallback? onBackPressed;
  final double? elevation;
  final Widget? leading;
  final bool centerTitle;
  final TextStyle? titleStyle;
  final double? titleFontSize;
  final bool automaticallyImplyLeading;
  final PreferredSizeWidget? bottom;
  final Brightness? brightness;
  final double? leadingWidth;
  final double? toolbarHeight;
  final Widget? flexibleSpace;
  final IconData? backIcon;

  const CustomAppBarAdvanced({
    super.key,
    required this.title,
    this.showBackButton = true,
    this.backgroundColor,
    this.titleColor,
    this.iconColor,
    this.actions,
    this.onBackPressed,
    this.elevation = 0,
    this.leading,
    this.centerTitle = false,
    this.titleStyle,
    this.titleFontSize,
    this.automaticallyImplyLeading = true,
    this.bottom,
    this.brightness,
    this.leadingWidth,
    this.toolbarHeight,
    this.flexibleSpace,
    this.backIcon = Icons.arrow_back,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: backgroundColor ?? AppColors.primary,
      elevation: elevation,
      centerTitle: centerTitle,
      automaticallyImplyLeading: automaticallyImplyLeading && showBackButton,
      leading: _buildLeading(context),
      leadingWidth: leadingWidth,
      title: Text(
        title,
        style:
            titleStyle ??
            mediumStyle.copyWith(
              fontSize: titleFontSize?.sp ?? 18.sp,
              color: titleColor ?? AppColors.white,
            ),
      ),
      actions: actions,
      iconTheme: IconThemeData(color: iconColor ?? AppColors.white),
      bottom: bottom,
      toolbarHeight: toolbarHeight,
      flexibleSpace: flexibleSpace,
    );
  }

  Widget? _buildLeading(BuildContext context) {
    // If a custom leading widget is provided, use it
    if (leading != null) {
      return leading;
    }

    // If showBackButton is false, return null (no leading widget)
    if (!showBackButton) {
      return null;
    }

    // If we should show back button and can pop, show custom back button
    if (Navigator.canPop(context)) {
      return IconButton(
        icon: Icon(backIcon, color: iconColor ?? AppColors.white),
        onPressed: onBackPressed ?? () => Navigator.pop(context),
      );
    }

    // If automaticallyImplyLeading is false, return null
    if (!automaticallyImplyLeading) {
      return null;
    }

    return null;
  }

  @override
  Size get preferredSize => Size.fromHeight(toolbarHeight ?? kToolbarHeight);
}

// Factory constructors for common app bar styles
class CustomAppBarStyles {
  // Primary style app bar (default theme colors)
  static CustomAppBar primary({
    required String title,
    bool showBackButton = true,
    List<Widget>? actions,
    VoidCallback? onBackPressed,
    double? titleFontSize,
  }) {
    return CustomAppBar(
      title: title,
      showBackButton: showBackButton,
      backgroundColor: AppColors.primary,
      titleColor: AppColors.white,
      iconColor: AppColors.white,
      actions: actions,
      onBackPressed: onBackPressed,
      titleFontSize: titleFontSize,
    );
  }

  // Transparent app bar
  static CustomAppBar transparent({
    required String title,
    bool showBackButton = true,
    List<Widget>? actions,
    VoidCallback? onBackPressed,
    Color? titleColor,
    Color? iconColor,
    double? titleFontSize,
  }) {
    return CustomAppBar(
      title: title,
      showBackButton: showBackButton,
      backgroundColor: Colors.transparent,
      titleColor: titleColor ?? AppColors.primary,
      iconColor: iconColor ?? AppColors.primary,
      actions: actions,
      onBackPressed: onBackPressed,
      titleFontSize: titleFontSize,
    );
  }

  // White app bar with dark text
  static CustomAppBar light({
    required String title,
    bool showBackButton = true,
    List<Widget>? actions,
    VoidCallback? onBackPressed,
    double? titleFontSize,
  }) {
    return CustomAppBar(
      title: title,
      showBackButton: showBackButton,
      backgroundColor: AppColors.white,
      titleColor: AppColors.primary,
      iconColor: AppColors.primary,
      actions: actions,
      onBackPressed: onBackPressed,
      elevation: 1,
      titleFontSize: titleFontSize,
    );
  }

  // Custom colored app bar
  static CustomAppBar colored({
    required String title,
    required Color backgroundColor,
    bool showBackButton = true,
    Color? titleColor,
    Color? iconColor,
    List<Widget>? actions,
    VoidCallback? onBackPressed,
    double? titleFontSize,
  }) {
    return CustomAppBar(
      title: title,
      showBackButton: showBackButton,
      backgroundColor: backgroundColor,
      titleColor: titleColor ?? AppColors.white,
      iconColor: iconColor ?? AppColors.white,
      actions: actions,
      onBackPressed: onBackPressed,
      titleFontSize: titleFontSize,
    );
  }
}
