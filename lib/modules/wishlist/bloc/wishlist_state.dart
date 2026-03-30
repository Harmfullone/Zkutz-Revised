part of 'wishlist_bloc.dart';

@immutable
abstract class WishlistState {}

class WishlistInitial extends WishlistState {}

class WishlistLoading extends WishlistState {}

class WishlistLoaded extends WishlistState {
  final List<Shop> bookmarkedShops;
  final bool hasMoreShops;
  final int currentPage;

  WishlistLoaded({
    required this.bookmarkedShops,
    this.hasMoreShops = false,
    this.currentPage = 1,
  });

  WishlistLoaded copyWith({
    List<Shop>? bookmarkedShops,
    bool? hasMoreShops,
    int? currentPage,
  }) {
    return WishlistLoaded(
      bookmarkedShops: bookmarkedShops ?? this.bookmarkedShops,
      hasMoreShops: hasMoreShops ?? this.hasMoreShops,
      currentPage: currentPage ?? this.currentPage,
    );
  }
}

class WishlistLoadingMore extends WishlistState {
  final List<Shop> bookmarkedShops;
  final bool hasMoreShops;
  final int currentPage;

  WishlistLoadingMore({
    required this.bookmarkedShops,
    this.hasMoreShops = false,
    this.currentPage = 1,
  });
}

class WishlistEmpty extends WishlistState {}

class WishlistError extends WishlistState {
  final String message;

  WishlistError({required this.message});
}
