import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zkutz_barber/core/themes/app_colors.dart';
import 'package:zkutz_barber/core/themes/font_styles.dart';
import 'package:zkutz_barber/shared/services/user_service.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<Map<String, dynamic>> _bookmarks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBookmarks();
  }

  Future<void> _loadBookmarks() async {
    setState(() => _isLoading = true);
    try {
      final bookmarks = await UserService.getUserBookmarks();
      setState(() {
        _bookmarks = bookmarks;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load bookmarks: $e'),
            backgroundColor: AppColors.rejected,
          ),
        );
      }
    }
  }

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
        iconTheme: IconThemeData(color: AppColors.white),
      ),
      body:
          _isLoading
              ? Center(child: CircularProgressIndicator(color: AppColors.white))
              : _bookmarks.isEmpty
              ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.favorite_border,
                      size: 64.sp,
                      color: AppColors.greyTextColor,
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      'No favorites yet',
                      style: mediumStyle.copyWith(
                        color: AppColors.greyTextColor,
                      ),
                    ),
                  ],
                ),
              )
              : ListView.builder(
                padding: EdgeInsets.all(16.w),
                itemCount: _bookmarks.length,
                itemBuilder: (context, index) {
                  final shop = _bookmarks[index];
                  return Card(
                    color: AppColors.customCardBackgroundColor,
                    margin: EdgeInsets.only(bottom: 12.h),
                    child: ListTile(
                      leading:
                          shop['shop_image'] != null
                              ? Image.network(
                                shop['shop_image'],
                                width: 50.w,
                                height: 50.w,
                                fit: BoxFit.cover,
                              )
                              : Container(
                                width: 50.w,
                                height: 50.w,
                                color: AppColors.greyBorder,
                                child: Icon(
                                  Icons.store,
                                  color: AppColors.white,
                                ),
                              ),
                      title: Text(
                        shop['shop_name'] ?? 'Shop',
                        style: normalTitleStyle,
                      ),
                      subtitle: Text(shop['address'] ?? '', style: smallStyle),
                      trailing: Text(
                        '⭐ ${shop['rating'] ?? 'N/A'}',
                        style: smallStyle,
                      ),
                    ),
                  );
                },
              ),
    );
  }
}
