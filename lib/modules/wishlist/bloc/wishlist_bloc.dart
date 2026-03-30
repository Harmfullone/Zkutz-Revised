import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:zkutz_customer/shared/models/shop_model.dart';
import 'package:zkutz_customer/shared/services/shops_service.dart';
import 'package:zkutz_customer/config/logger.dart';

part 'wishlist_event.dart';
part 'wishlist_state.dart';

class WishlistBloc extends Bloc<WishlistEvent, WishlistState> {
  final ShopsService _shopsService;

  WishlistBloc({required ShopsService shopsService})
      : _shopsService = shopsService,
        super(WishlistInitial()) {
    on<LoadBookmarkedShops>(_onLoadBookmarkedShops);
    on<RefreshBookmarkedShops>(_onRefreshBookmarkedShops);
    on<LoadMoreBookmarkedShops>(_onLoadMoreBookmarkedShops);
    on<RemoveFromWishlist>(_onRemoveFromWishlist);
    on<ToggleWishlistBookmark>(_onToggleWishlistBookmark);
  }

  Future<void> _onLoadBookmarkedShops(
    LoadBookmarkedShops event,
    Emitter<WishlistState> emit,
  ) async {
    try {
      emit(WishlistLoading());

      final response = await _shopsService.getBookmarkedShops(
        page: event.page,
        perPage: event.perPage,
      );

      if (response.success) {
        if (response.shops.isEmpty) {
          emit(WishlistEmpty());
        } else {
          emit(
            WishlistLoaded(
              bookmarkedShops: response.shops,
              hasMoreShops: response.hasNextPage ?? false,
              currentPage: event.page,
            ),
          );
        }
      } else {
        emit(WishlistError(message: response.message));
      }
    } catch (e) {
      AppLogger.error('Load bookmarked shops error', e);
      emit(WishlistError(message: 'Failed to load bookmarked shops'));
    }
  }

  Future<void> _onRefreshBookmarkedShops(
    RefreshBookmarkedShops event,
    Emitter<WishlistState> emit,
  ) async {
    try {
      emit(WishlistLoading());

      final response = await _shopsService.getBookmarkedShops(
        page: 1,
        perPage: 10,
      );

      if (response.success) {
        if (response.shops.isEmpty) {
          emit(WishlistEmpty());
        } else {
          emit(
            WishlistLoaded(
              bookmarkedShops: response.shops,
              hasMoreShops: response.hasNextPage ?? false,
              currentPage: 1,
            ),
          );
        }
      } else {
        emit(WishlistError(message: response.message));
      }
    } catch (e) {
      AppLogger.error('Refresh bookmarked shops error', e);
      emit(WishlistError(message: 'Failed to refresh bookmarked shops'));
    }
  }

  Future<void> _onLoadMoreBookmarkedShops(
    LoadMoreBookmarkedShops event,
    Emitter<WishlistState> emit,
  ) async {
    try {
      final currentState = state;
      if (currentState is! WishlistLoaded) return;

      emit(
        WishlistLoadingMore(
          bookmarkedShops: currentState.bookmarkedShops,
          hasMoreShops: currentState.hasMoreShops,
          currentPage: currentState.currentPage,
        ),
      );

      final response = await _shopsService.getBookmarkedShops(
        page: event.page,
        perPage: 10,
      );

      if (response.success) {
        final updatedShops = [...currentState.bookmarkedShops, ...response.shops];
        emit(
          currentState.copyWith(
            bookmarkedShops: updatedShops,
            hasMoreShops: response.hasNextPage ?? false,
            currentPage: event.page,
          ),
        );
      } else {
        emit(currentState); // Return to previous state if error
      }
    } catch (e) {
      AppLogger.error('Load more bookmarked shops error', e);
      final currentState = state;
      if (currentState is WishlistLoadingMore) {
        emit(
          WishlistLoaded(
            bookmarkedShops: currentState.bookmarkedShops,
            hasMoreShops: currentState.hasMoreShops,
            currentPage: currentState.currentPage,
          ),
        );
      }
    }
  }

  Future<void> _onRemoveFromWishlist(
    RemoveFromWishlist event,
    Emitter<WishlistState> emit,
  ) async {
    try {
      final currentState = state;
      if (currentState is! WishlistLoaded) return;

      // Call API to remove bookmark
      final success = await _shopsService.createBookmark(
        shopId: event.shopId,
        bookmarkFlag: false,
      );

      if (success) {
        // Remove shop from local list
        final updatedShops = currentState.bookmarkedShops
            .where((shop) => shop.id != event.shopId)
            .toList();

        if (updatedShops.isEmpty) {
          emit(WishlistEmpty());
        } else {
          emit(currentState.copyWith(bookmarkedShops: updatedShops));
        }
      } else {
        emit(WishlistError(message: 'Failed to remove from wishlist'));
        // Return to previous state after showing error
        Future.delayed(const Duration(seconds: 2), () {
          if (!emit.isDone) {
            emit(currentState);
          }
        });
      }
    } catch (e) {
      AppLogger.error('Remove from wishlist error', e);
      emit(WishlistError(message: 'Failed to remove from wishlist'));
    }
  }

  Future<void> _onToggleWishlistBookmark(
    ToggleWishlistBookmark event,
    Emitter<WishlistState> emit,
  ) async {
    try {
      final currentState = state;
      if (currentState is! WishlistLoaded) return;

      // Call API to toggle bookmark
      final success = await _shopsService.createBookmark(
        shopId: event.shopId,
        bookmarkFlag: event.isBookmark,
      );

      if (success) {
        if (!event.isBookmark) {
          // Remove from wishlist if unbookmarked
          final updatedShops = currentState.bookmarkedShops
              .where((shop) => shop.id != event.shopId)
              .toList();

          if (updatedShops.isEmpty) {
            emit(WishlistEmpty());
          } else {
            emit(currentState.copyWith(bookmarkedShops: updatedShops));
          }
        } else {
          // Update bookmark status in local list
          final updatedShops = currentState.bookmarkedShops.map((shop) {
            if (shop.id == event.shopId) {
              return shop.copyWith(isBookmark: event.isBookmark);
            }
            return shop;
          }).toList();

          emit(currentState.copyWith(bookmarkedShops: updatedShops));
        }
      }
    } catch (e) {
      AppLogger.error('Toggle wishlist bookmark error', e);
      emit(WishlistError(message: 'Failed to update bookmark'));
    }
  }
}
