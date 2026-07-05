import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:zkutz_customer/shared/models/shop_model.dart';
import 'package:zkutz_customer/shared/services/shops_service.dart';
import 'package:zkutz_customer/shared/services/location_service.dart';
import 'package:zkutz_customer/shared/services/shared_prefs_service.dart';
import 'package:zkutz_customer/config/logger.dart';

part 'home_event.dart';
part 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final ShopsService _shopsService;

  HomeBloc({required ShopsService shopsService})
    : _shopsService = shopsService,
      super(HomeInitial()) {
    on<InitializeLocation>(_onInitializeLocation);
    on<LoadNearbyShops>(_onLoadNearbyShops);
    on<LoadFeaturedShops>(_onLoadFeaturedShops);
    on<SearchShops>(_onSearchShops);
    on<RefreshShops>(_onRefreshShops);
    on<LoadMoreShops>(_onLoadMoreShops);
    on<ToggleBookmark>(_toggleBookmark);
    on<UpdateLocation>(_onUpdateLocation);
  }

  Future<void> _onInitializeLocation(
    InitializeLocation event,
    Emitter<HomeState> emit,
  ) async {
    try {
      emit(HomeLocationLoading());

      // Use the fallback method which includes persistent storage
      final position = await LocationService.instance.getLocationWithFallback();

      // Get address only if we have a valid position
      String? address;
      try {
        address = await LocationService.instance.getAddressFromCoordinates(
          position.latitude,
          position.longitude,
        );
      } catch (addressError) {
        AppLogger.error('Error getting address from coordinates', addressError);
        // Continue without address, we'll use coordinates
      }

      // Save location to persistent storage for future use
      try {
        await SharedPrefsService.saveLocation(
          position.latitude,
          position.longitude,
          address,
        );
      } catch (saveError) {
        AppLogger.error('Error saving location to storage', saveError);
        // Continue even if save fails
      }

      emit(
        HomeLocationLoaded(
          latitude: position.latitude,
          longitude: position.longitude,
          locationText:
              address ??
              "Current Location (${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)})",
        ),
      );
    } catch (e) {
      AppLogger.error('Error initializing location', e);

      // Try to use saved location from storage on error
      try {
        final savedLocation = SharedPrefsService.getSavedLocation();
        if (savedLocation != null) {
          AppLogger.info('Using saved location from storage after error');
          emit(
            HomeLocationLoaded(
              latitude: savedLocation['latitude'],
              longitude: savedLocation['longitude'],
              locationText:
                  savedLocation['address'] ??
                  "Saved Location (${savedLocation['latitude'].toStringAsFixed(4)}, ${savedLocation['longitude'].toStringAsFixed(4)})",
            ),
          );
        } else {
          // No saved location and current location fetch failed
          AppLogger.info(
            'No location available - prompting user to enable location',
          );
          emit(
            HomeError(
              message: 'Please enable location services to use the app.',
            ),
          );
        }
      } catch (fallbackError) {
        AppLogger.error('Error in fallback location loading', fallbackError);
        // No fallback - user must enable location services
        emit(
          HomeError(
            message:
                'Unable to get your location. Please enable location services in your device settings and try again.',
          ),
        );
      }
    }
  }

  // Future<void> _toggleBookmark(
  //   ToggleBookmark event,
  //   Emitter<HomeState> emit,
  // ) async {
  //   try {
  //     final currentState = state;
  //     if (currentState is HomeShopsLoaded) {
  //       await _shopsService.createBookmark(
  //         shopId: event.shop.id,
  //         bookmarkFlag: !event.shop.isBookmark,
  //       );
  //       final updatedShops = currentState.nearbyShops.map((shop) {
  //         if (shop.id == event.shop.id) {
  //           return shop.copyWith(isBookmark: !shop.isBookmark);
  //         }
  //         return shop;
  //       }).toList();

  //       emit(currentState.copyWith(nearbyShops: updatedShops));
  //     }
  //   } catch (e) {
  //     AppLogger.error('Toggle bookmark error', e);
  //     emit(HomeError(message: 'Failed to toggle bookmark'));
  //   }
  // }

  Future<void> _toggleBookmark(
    ToggleBookmark event,
    Emitter<HomeState> emit,
  ) async {
    final currentState = state;
    if (currentState is! HomeShopsLoaded) return;

    // Save original list for rollback
    final originalShops = currentState.nearbyShops;
    final shopId = event.shop.id;
    final newBookmarkStatus = !event.shop.isBookmark;

    // 1. Optimistically update UI
    final updatedShops = originalShops.map((shop) {
      if (shop.id == shopId) {
        return shop.copyWith(isBookmark: newBookmarkStatus);
      }
      return shop;
    }).toList();
    emit(currentState.copyWith(nearbyShops: updatedShops));

    try {
      final success = await _shopsService.createBookmark(
        shopId: shopId,
        bookmarkFlag: newBookmarkStatus,
      );
      if (!success) {
        // 2. API failed → revert to original state
        emit(currentState.copyWith(nearbyShops: originalShops));
        AppLogger.error('Failed to toggle bookmark');
      }
    } catch (e) {
      // 3. Exception → revert
      emit(currentState.copyWith(nearbyShops: originalShops));
      AppLogger.error('Toggle bookmark error', e);
    }
  }

  // Future<void> _onUpdateLocation(
  //   UpdateLocation event,
  //   Emitter<HomeState> emit,
  // ) async {
  //   try {
  //     // Emit location loaded state with new coordinates and address
  //     emit(
  //       HomeLocationLoaded(
  //         latitude: event.latitude,
  //         longitude: event.longitude,
  //         locationText: event.address,
  //       ),
  //     );

  //     // Load nearby shops with new location
  //     emit(HomeLoading());

  //     final request = NearbyShopsRequest(
  //       latitude: event.latitude,
  //       longitude: event.longitude,
  //       page: 1,
  //       perPage: 10,
  //     );

  //     final response = await _shopsService.getNearbyShops(request);

  //     if (response.success) {
  //       emit(
  //         HomeShopsLoaded(nearbyShops: response.shops, featuredShops: const []),
  //       );
  //     } else {
  //       emit(HomeError(message: response.message));
  //     }
  //   } catch (e) {
  //     AppLogger.error('Update location error', e);
  //     emit(HomeError(message: 'Failed to update location'));
  //   }
  // }
  Future<void> _onUpdateLocation(
    UpdateLocation event,
    Emitter<HomeState> emit,
  ) async {
    try {
      emit(
        HomeLocationLoaded(
          latitude: event.latitude,
          longitude: event.longitude,
          locationText: event.address,
        ),
      );
      emit(HomeLoading());

      // Use the unified getNearbyShops with parameters
      final response = await _shopsService.getNearbyShops(
        latitude: event.latitude,
        longitude: event.longitude,
        page: 1,
        perPage: 10,
      );

      if (response.success) {
        emit(
          HomeShopsLoaded(
            nearbyShops: response.shops,
            featuredShops: const [],
            hasMoreNearbyShops: response.hasNextPage ?? false,
            currentNearbyPage: 1,
          ),
        );
      } else {
        emit(HomeError(message: response.message));
      }
    } catch (e) {
      AppLogger.error('Update location error', e);
      emit(HomeError(message: 'Failed to update location'));
    }
  }

  // Future<void> _onLoadNearbyShops(
  //   LoadNearbyShops event,
  //   Emitter<HomeState> emit,
  // ) async {
  //   try {
  //     emit(HomeLoading());

  //     final request = NearbyShopsRequest(
  //       latitude: event.latitude,
  //       longitude: event.longitude,
  //       page: event.page,
  //       perPage: event.perPage,
  //     );

  //     final response = await _shopsService.getNearbyShops(request);

  //     if (response.success) {
  //       emit(
  //         HomeShopsLoaded(
  //           nearbyShops: response.shops,
  //           featuredShops: const [],
  //           hasMoreNearbyShops: response.hasNextPage ?? false,
  //           currentNearbyPage: event.page,
  //         ),
  //       );
  //     } else {
  //       emit(HomeError(message: response.message));
  //     }
  //   } catch (e) {
  //     AppLogger.error('Load nearby shops error', e);
  //     emit(HomeError(message: 'Failed to load nearby shops'));
  //   }
  // }
  Future<void> _onLoadNearbyShops(
    LoadNearbyShops event,
    Emitter<HomeState> emit,
  ) async {
    try {
      emit(HomeLoading());
      final response = await _shopsService.getNearbyShops(
        latitude: event.latitude,
        longitude: event.longitude,
        page: event.page,
        perPage: event.perPage,
        distanceRange: event.distanceRange,
        costRange: event.costRange,
        sortType: event.sortType,
      );
      if (response.success) {
        emit(
          HomeShopsLoaded(
            nearbyShops: response.shops,
            featuredShops: const [],
            hasMoreNearbyShops: response.hasNextPage ?? false,
            currentNearbyPage: event.page,
          ),
        );
      } else {
        emit(HomeError(message: response.message));
      }
    } catch (e) {
      AppLogger.error('Load nearby shops error', e);
      emit(HomeError(message: 'Failed to load shops'));
    }
  }

  Future<void> _onLoadFeaturedShops(
    LoadFeaturedShops event,
    Emitter<HomeState> emit,
  ) async {
    try {
      final response = await _shopsService.getFeaturedShops(
        latitude: event.latitude,
        longitude: event.longitude,
        page: event.page,
        perPage: event.perPage,
      );

      if (response.success) {
        final currentState = state;
        if (currentState is HomeShopsLoaded) {
          emit(
            currentState.copyWith(
              featuredShops: response.shops,
              hasMoreFeaturedShops: response.hasNextPage ?? false,
              currentFeaturedPage: event.page,
            ),
          );
        } else {
          emit(
            HomeShopsLoaded(
              nearbyShops: const [],
              featuredShops: response.shops,
              hasMoreFeaturedShops: response.hasNextPage ?? false,
              currentFeaturedPage: event.page,
            ),
          );
        }
      } else {
        AppLogger.error('Load featured shops failed: ${response.message}');
      }
    } catch (e) {
      AppLogger.error('Load featured shops error', e);
    }
  }

  Future<void> _onSearchShops(
    SearchShops event,
    Emitter<HomeState> emit,
  ) async {
    try {
      emit(HomeLoading());

      final response = await _shopsService.searchShops(
        query: event.query,
        latitude: event.latitude,
        longitude: event.longitude,
        page: event.page,
        perPage: event.perPage,
      );

      if (response.success) {
        emit(
          HomeSearchResults(
            searchResults: response.shops,
            query: event.query,
            hasMoreResults: response.hasNextPage ?? false,
            currentPage: event.page,
          ),
        );
      } else {
        emit(HomeError(message: response.message));
      }
    } catch (e) {
      AppLogger.error('Search shops error', e);
      emit(HomeError(message: 'Failed to search shops'));
    }
  }

  // Future<void> _onRefreshShops(
  //   RefreshShops event,
  //   Emitter<HomeState> emit,
  // ) async {
  //   try {
  //     // Don't emit HomeLoading to prevent location text from flickering
  //     // Keep current location state and just refresh the shops data

  //     // Load both nearby and featured shops
  //     final nearbyRequest = NearbyShopsRequest(
  //       latitude: event.latitude,
  //       longitude: event.longitude,
  //       page: 1,
  //       perPage: 10,
  //     );

  //     final nearbyResponse = await _shopsService.getNearbyShops(nearbyRequest);
  //     final featuredResponse = await _shopsService.getFeaturedShops(
  //       latitude: event.latitude,
  //       longitude: event.longitude,
  //       page: 1,
  //       perPage: 10,
  //     );

  //     if (nearbyResponse.success || featuredResponse.success) {
  //       emit(
  //         HomeShopsLoaded(
  //           nearbyShops: nearbyResponse.success ? nearbyResponse.shops : [],
  //           featuredShops: featuredResponse.success
  //               ? featuredResponse.shops
  //               : [],
  //           hasMoreNearbyShops: nearbyResponse.hasNextPage ?? false,
  //           hasMoreFeaturedShops: featuredResponse.hasNextPage ?? false,
  //           currentNearbyPage: 1,
  //           currentFeaturedPage: 1,
  //         ),
  //       );
  //     } else {
  //       emit(
  //         HomeError(
  //           message: nearbyResponse.message.isNotEmpty
  //               ? nearbyResponse.message
  //               : featuredResponse.message,
  //         ),
  //       );
  //     }
  //   } catch (e) {
  //     AppLogger.error('Refresh shops error', e);
  //     emit(HomeError(message: 'Failed to refresh shops'));
  //   }
  // }
  Future<void> _onRefreshShops(
    RefreshShops event,
    Emitter<HomeState> emit,
  ) async {
    try {
      // Refresh both nearby and featured shops using the unified method
      final nearbyResponse = await _shopsService.getNearbyShops(
        latitude: event.latitude,
        longitude: event.longitude,
        page: 1,
        perPage: 10,
      );
      final featuredResponse = await _shopsService.getFeaturedShops(
        latitude: event.latitude,
        longitude: event.longitude,
        page: 1,
        perPage: 10,
      );

      if (nearbyResponse.success || featuredResponse.success) {
        emit(
          HomeShopsLoaded(
            nearbyShops: nearbyResponse.success ? nearbyResponse.shops : [],
            featuredShops: featuredResponse.success
                ? featuredResponse.shops
                : [],
            hasMoreNearbyShops: nearbyResponse.hasNextPage ?? false,
            hasMoreFeaturedShops: featuredResponse.hasNextPage ?? false,
            currentNearbyPage: 1,
            currentFeaturedPage: 1,
          ),
        );
      } else {
        emit(
          HomeError(
            message: nearbyResponse.message.isNotEmpty
                ? nearbyResponse.message
                : featuredResponse.message,
          ),
        );
      }
    } catch (e) {
      AppLogger.error('Refresh shops error', e);
      emit(HomeError(message: 'Failed to refresh shops'));
    }
  }

  Future<void> _onLoadMoreShops(
    LoadMoreShops event,
    Emitter<HomeState> emit,
  ) async {
    try {
      final currentState = state;
      if (currentState is! HomeShopsLoaded) return;

      emit(
        HomeLoadingMore(
          nearbyShops: currentState.nearbyShops,
          featuredShops: currentState.featuredShops,
          hasMoreNearbyShops: currentState.hasMoreNearbyShops,
          hasMoreFeaturedShops: currentState.hasMoreFeaturedShops,
          currentNearbyPage: currentState.currentNearbyPage,
          currentFeaturedPage: currentState.currentFeaturedPage,
        ),
      );

      final response = await _shopsService.getNearbyShops(
        latitude: event.latitude,
        longitude: event.longitude,
        page: event.page,
        perPage: 10,
      );

      if (response.success) {
        final updatedShops = [...currentState.nearbyShops, ...response.shops];
        emit(
          currentState.copyWith(
            nearbyShops: updatedShops,
            hasMoreNearbyShops: response.hasNextPage ?? false,
            currentNearbyPage: event.page,
          ),
        );
      } else {
        emit(currentState);
      }
    } catch (e) {
      AppLogger.error('Load more shops error', e);
      final currentState = state;
      if (currentState is HomeLoadingMore) {
        emit(
          HomeShopsLoaded(
            nearbyShops: currentState.nearbyShops,
            featuredShops: currentState.featuredShops,
            hasMoreNearbyShops: currentState.hasMoreNearbyShops,
            hasMoreFeaturedShops: currentState.hasMoreFeaturedShops,
            currentNearbyPage: currentState.currentNearbyPage,
            currentFeaturedPage: currentState.currentFeaturedPage,
          ),
        );
      }
    }
  }

  // Future<void> _onLoadMoreShops(
  //   LoadMoreShops event,
  //   Emitter<HomeState> emit,
  // ) async {
  //   try {
  //     final currentState = state;
  //     if (currentState is! HomeShopsLoaded) return;

  //     emit(
  //       HomeLoadingMore(
  //         nearbyShops: currentState.nearbyShops,
  //         featuredShops: currentState.featuredShops,
  //         hasMoreNearbyShops: currentState.hasMoreNearbyShops,
  //         hasMoreFeaturedShops: currentState.hasMoreFeaturedShops,
  //         currentNearbyPage: currentState.currentNearbyPage,
  //         currentFeaturedPage: currentState.currentFeaturedPage,
  //       ),
  //     );

  //     final request = NearbyShopsRequest(
  //       latitude: event.latitude,
  //       longitude: event.longitude,
  //       page: event.page,
  //       perPage: 10,
  //     );

  //     final response = await _shopsService.getNearbyShops(request);

  //     if (response.success) {
  //       final updatedShops = [...currentState.nearbyShops, ...response.shops];
  //       emit(
  //         currentState.copyWith(
  //           nearbyShops: updatedShops,
  //           hasMoreNearbyShops: response.hasNextPage ?? false,
  //           currentNearbyPage: event.page,
  //         ),
  //       );
  //     } else {
  //       emit(currentState); // Return to previous state if error
  //     }
  //   } catch (e) {
  //     AppLogger.error('Load more shops error', e);
  //     final currentState = state;
  //     if (currentState is HomeLoadingMore) {
  //       emit(
  //         HomeShopsLoaded(
  //           nearbyShops: currentState.nearbyShops,
  //           featuredShops: currentState.featuredShops,
  //           hasMoreNearbyShops: currentState.hasMoreNearbyShops,
  //           hasMoreFeaturedShops: currentState.hasMoreFeaturedShops,
  //           currentNearbyPage: currentState.currentNearbyPage,
  //           currentFeaturedPage: currentState.currentFeaturedPage,
  //         ),
  //       );
  //     }
  //   }
  // }

  // Future<void> _onSortShops(SortShops event, Emitter<HomeState> emit) async {
  //   emit(HomeLoading());
  //   try {
  //     final response = await _shopsService.sortShops(
  //       latitude: event.latitude,
  //       longitude: event.longitude,
  //       sortType: event.sortType,
  //       page: event.page,
  //       perPage: 10,
  //     );
  //     if (response.success) {
  //       emit(
  //         HomeSearchResults(
  //           searchResults: response.shops,
  //           query: '',
  //           hasMoreResults: response.hasNextPage ?? false,
  //           currentPage: event.page,
  //         ),
  //       );
  //     } else {
  //       emit(HomeError(message: response.message));
  //     }
  //   } catch (e) {
  //     emit(HomeError(message: 'Failed to sort shops: $e'));
  //   }
  // }

  // Future<void> _onFilterShops(
  //   FilterShops event,
  //   Emitter<HomeState> emit,
  // ) async {
  //   emit(HomeLoading());
  //   try {
  //     final response = await _shopsService.filterShops(
  //       latitude: event.latitude,
  //       longitude: event.longitude,
  //       distanceRange: event.distanceRange,
  //       costRange: event.costRange,
  //       shopName: event.shopName,
  //       page: event.page,
  //       perPage: 10,
  //     );
  //     if (response.success) {
  //       emit(
  //         HomeSearchResults(
  //           searchResults: response.shops,
  //           query: event.shopName ?? '',
  //           hasMoreResults: response.hasNextPage ?? false,
  //           currentPage: event.page,
  //         ),
  //       );
  //     } else {
  //       emit(HomeError(message: response.message));
  //     }
  //   } catch (e) {
  //     emit(HomeError(message: 'Failed to filter shops: $e'));
  //   }
  // }
}
