import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zkutz_customer/core/themes/app_colors.dart';
import 'package:zkutz_customer/core/themes/font_styles.dart';
import 'package:zkutz_customer/modules/home/widgets/shop_card.dart';
import 'package:zkutz_customer/modules/wishlist/bloc/wishlist_bloc.dart';
import 'package:zkutz_customer/modules/barber_details/presentation/barber_details_screen.dart';


class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return  const WishlistView();
    
  }
}

class WishlistView extends StatelessWidget {
  const WishlistView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: AppBar(
        leading: const SizedBox(width: 0),
        leadingWidth: 0,
        backgroundColor: AppColors.primary,
        title: Text('Wishlist', style: mediumStyle),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.white),
            onPressed: () {
              context.read<WishlistBloc>().add(RefreshBookmarkedShops());
            },
          ),
        ],
      ),
      body: BlocBuilder<WishlistBloc, WishlistState>(
        builder: (context, state) {
          if (state is WishlistLoading) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColors.white,
              ),
            );
          }

          if (state is WishlistError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64.sp,
                    color: AppColors.greyTextColor,
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    'Error',
                    style: mediumStyle.copyWith(fontSize: 18.sp),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    state.message,
                    style: normalTextStyle.copyWith(
                      color: AppColors.greyTextColor,
                      fontSize: 14.sp,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 24.h),
                  ElevatedButton(
                    onPressed: () {
                      context.read<WishlistBloc>().add(LoadBookmarkedShops());
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.white,
                      foregroundColor: AppColors.primary,
                    ),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state is WishlistEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.bookmark_border,
                    size: 64.sp,
                    color: AppColors.greyTextColor,
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    'No Bookmarks Yet',
                    style: mediumStyle.copyWith(fontSize: 18.sp),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'Start exploring and bookmark your favorite shops',
                    style: normalTextStyle.copyWith(
                      color: AppColors.greyTextColor,
                      fontSize: 14.sp,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          if (state is WishlistLoaded || state is WishlistLoadingMore) {
            final shops = state is WishlistLoaded 
                ? state.bookmarkedShops 
                : (state as WishlistLoadingMore).bookmarkedShops;
            final hasMore = state is WishlistLoaded 
                ? state.hasMoreShops 
                : (state as WishlistLoadingMore).hasMoreShops;
            final currentPage = state is WishlistLoaded 
                ? state.currentPage 
                : (state as WishlistLoadingMore).currentPage;

            return RefreshIndicator(
              onRefresh: () async {
                context.read<WishlistBloc>().add(RefreshBookmarkedShops());
              },
              color: AppColors.white,
              backgroundColor: AppColors.primary,
              child: ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                itemCount: shops.length + (hasMore ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index >= shops.length) {
                    // Load more indicator
                    if (state is! WishlistLoadingMore) {
                      // Trigger load more
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        context.read<WishlistBloc>().add(
                          LoadMoreBookmarkedShops(page: currentPage + 1),
                        );
                      });
                    }
                    return Container(
                      padding: EdgeInsets.all(16.h),
                      child: const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.white,
                        ),
                      ),
                    );
                  }

                  final shop = shops[index];
                  
                  return BuildShopsCard(
                    shop: shop,
                    isBookMark: true,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => BarberDetailsScreen(shop: shop),
                        ),
                      );
                    },
                    onBookmarkTap: () {
                      context.read<WishlistBloc>().add(
                        RemoveFromWishlist(shopId: shop.id),
                      );
                    },
                  );
                },
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}