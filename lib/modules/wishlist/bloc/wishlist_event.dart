part of 'wishlist_bloc.dart';

@immutable
abstract class WishlistEvent {}

class LoadBookmarkedShops extends WishlistEvent {
  final int page;
  final int perPage;

  LoadBookmarkedShops({
    this.page = 1,
    this.perPage = 10,
  });
}

class RefreshBookmarkedShops extends WishlistEvent {}

class LoadMoreBookmarkedShops extends WishlistEvent {
  final int page;

  LoadMoreBookmarkedShops({required this.page});
}

class RemoveFromWishlist extends WishlistEvent {
  final String shopId;

  RemoveFromWishlist({required this.shopId});
}

class ToggleWishlistBookmark extends WishlistEvent {
  final String shopId;
  final bool isBookmark;

  ToggleWishlistBookmark({
    required this.shopId,
    required this.isBookmark,
  });
}
