import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:zkutz_customer/shared/models/shop_model.dart';
import 'package:zkutz_customer/shared/models/shop_reviews_model.dart';
import 'package:zkutz_customer/shared/services/shops_service.dart';
import 'package:zkutz_customer/modules/barber_details/data/barber_details_repo.dart';
import 'package:zkutz_customer/config/logger.dart';
import 'dart:developer' as developer;

part 'barber_details_event.dart';
part 'barber_details_state.dart';

class BarberDetailsBloc extends Bloc<BarberDetailsEvent, BarberDetailsState> {
  final ShopsService _shopsService;
  final BarberDetailsRepo _barberDetailsRepo;

  BarberDetailsBloc({
    required ShopsService shopsService,
    required BarberDetailsRepo barberDetailsRepo,
  }) : _shopsService = shopsService,
       _barberDetailsRepo = barberDetailsRepo,
       super(BarberDetailsInitial()) {
    on<LoadShopServices>(_onLoadShopServices);
    on<RefreshShopData>(_onRefreshShopData);
    on<ToggleShopBookmark>(_onToggleShopBookmark);
    on<LoadShopDetails>(_onLoadShopDetails);
    on<LoadShopReviews>(_onLoadShopReviews);
    on<AddShopReview>(_onAddShopReview);
    on<AddShopServiceReview>(_onAddShopServiceReview);
    on<LoadShopDetailedInfo>(_onLoadShopDetailedInfo);
  }

  Future<void> _onLoadShopDetails(
    LoadShopDetails event,
    Emitter<BarberDetailsState> emit,
  ) async {
    BarberDetailsLoaded? current;
    if (state is BarberDetailsLoaded) {
      current = state as BarberDetailsLoaded;
      emit(current.copyWith(isLoadingDetails: true, errorDetails: null));
    } else {
      emit(
        BarberDetailsLoaded(
          shop: Shop(id: event.shopId, name: '', isOpen: false, services: []),
          services: [],
          reviews: [],
          isBookmarked: false,
          isLoadingDetails: true,
        ),
      );
    }
    try {
      final shop = await _shopsService.getShopDetails(event.shopId);
      if (shop != null) {
        emit(
          (state as BarberDetailsLoaded).copyWith(
            shop: shop,
            isBookmarked: shop.isBookmark,
            isLoadingDetails: false,
            errorDetails: null,
          ),
        );
      } else {
        emit(
          (state as BarberDetailsLoaded).copyWith(
            isLoadingDetails: false,
            errorDetails: 'Failed to load shop details',
          ),
        );
      }
    } catch (e) {
      AppLogger.error('Load shop details error', e);
      emit(
        (state as BarberDetailsLoaded).copyWith(
          isLoadingDetails: false,
          errorDetails: 'Failed to load shop details',
        ),
      );
    }
  }

  Future<void> _onLoadShopServices(
    LoadShopServices event,
    Emitter<BarberDetailsState> emit,
  ) async {
    BarberDetailsLoaded? current;
    if (state is BarberDetailsLoaded) {
      current = state as BarberDetailsLoaded;
      emit(current.copyWith(isLoadingServices: true, errorServices: null));
    } else {
      emit(
        BarberDetailsLoaded(
          shop: Shop(id: event.shopId, name: '', isOpen: false, services: []),
          services: [],
          reviews: [],
          isBookmarked: false,
          isLoadingServices: true,
        ),
      );
    }
    try {
      developer.log(
        "loading services for shop id: ${event.shopId}",
        name: 'BarberDetailsBloc',
      );
      final servicesResponse = await _shopsService.getShopServices(
        event.shopId,
      );
      AppLogger.info("the response is $servicesResponse");

      if (servicesResponse != null) {
        emit(
          (state as BarberDetailsLoaded).copyWith(
            services: servicesResponse.services,
            isLoadingServices: false,
            errorServices: null,
          ),
        );
      } else {
        emit(
          (state as BarberDetailsLoaded).copyWith(
            isLoadingServices: false,
            errorServices: 'Failed to load shop services',
          ),
        );
      }
    } catch (e) {
      AppLogger.error('Load shop services error', e);
      emit(
        (state as BarberDetailsLoaded).copyWith(
          isLoadingServices: false,
          errorServices: 'Failed to load shop services',
        ),
      );
    }
  }

  Future<void> _onRefreshShopData(
    RefreshShopData event,
    Emitter<BarberDetailsState> emit,
  ) async {
    add(LoadShopServices(shopId: event.shopId));
  }

  Future<void> _onToggleShopBookmark(
    ToggleShopBookmark event,
    Emitter<BarberDetailsState> emit,
  ) async {
    try {
      final currentState = state;
      if (currentState is! BarberDetailsLoaded) return;

      // Call API to toggle bookmark
      final success = await _shopsService.createBookmark(
        shopId: event.shopId,
        bookmarkFlag: event.isBookmark,
      );

      if (success) {
        // Update the shop with new bookmark status
        final updatedShop = currentState.shop.copyWith(
          isBookmark: event.isBookmark,
        );

        emit(
          currentState.copyWith(
            shop: updatedShop,
            isBookmarked: event.isBookmark,
          ),
        );
      }
    } catch (e) {
      AppLogger.error('Toggle shop bookmark error', e);
    }
  }

  Future<void> _onLoadShopReviews(
    LoadShopReviews event,
    Emitter<BarberDetailsState> emit,
  ) async {
    BarberDetailsLoaded? current;
    if (state is BarberDetailsLoaded) {
      current = state as BarberDetailsLoaded;
      emit(current.copyWith(isLoadingReviews: true, errorReviews: null));
    } else {
      emit(
        BarberDetailsLoaded(
          shop: Shop(id: event.shopId, name: '', isOpen: false, services: []),
          services: [],
          reviews: [],
          isBookmarked: false,
          isLoadingReviews: true,
        ),
      );
    }
    try {
      final reviewsResponse = await _barberDetailsRepo.fetchShopReviews(
        shopId: event.shopId,
        page: 1,
        perPage: 10,
      );
      final shopReviewsResponse = ShopReviewsResponse.fromJson(reviewsResponse);
      emit(
        (state as BarberDetailsLoaded).copyWith(
          reviews: shopReviewsResponse.results,
          isLoadingReviews: false,
          errorReviews: null,
        ),
      );
    } catch (e) {
      AppLogger.error('Load shop reviews error', e);
      emit(
        (state as BarberDetailsLoaded).copyWith(
          isLoadingReviews: false,
          errorReviews: 'Failed to load shop reviews',
        ),
      );
    }
  }

  Future<void> _onAddShopReview(
    AddShopReview event,
    Emitter<BarberDetailsState> emit,
  ) async {
    try {
      await _barberDetailsRepo.addShopReview(
        shopId: event.shopId,
        userId: event.userId,
        reviewBody: event.reviewBody,
        rating: event.rating,
        token: event.token,
      );

      // Refresh reviews after successful submission
      add(LoadShopReviews(shopId: event.shopId));
    } catch (e) {
      AppLogger.error('Add shop review error', e);
      // Could emit an error state here if needed
    }
  }

  Future<void> _onAddShopServiceReview(
    AddShopServiceReview event,
    Emitter<BarberDetailsState> emit,
  ) async {
    try {
      await _barberDetailsRepo.addShopServiceReview(
        serviceId: event.serviceId,
        userId: event.userId,
        reviewBody: event.reviewBody,
        rating: event.rating,
        token: event.token,
      );

      // Refresh reviews after successful submission
      add(LoadShopReviews(shopId: event.serviceId));
    } catch (e) {
      AppLogger.error('Add shop service review error', e);
      // Could emit an error state here if needed
    }
  }

  Future<void> _onLoadShopDetailedInfo(
    LoadShopDetailedInfo event,
    Emitter<BarberDetailsState> emit,
  ) async {
    BarberDetailsLoaded? current;
    if (state is BarberDetailsLoaded) {
      current = state as BarberDetailsLoaded;
      emit(
        current.copyWith(isLoadingShopDetails: true, errorShopDetails: null),
      );
    } else {
      emit(
        BarberDetailsLoaded(
          shop: Shop(id: event.shopId, name: '', isOpen: false, services: []),
          services: [],
          reviews: [],
          shopDetails: null,
          isBookmarked: false,
          isLoadingShopDetails: true,
        ),
      );
    }
    try {
      final shopDetails = await _shopsService.getDetailedShopInfo(event.shopId);
      if (shopDetails != null) {
        emit(
          (state as BarberDetailsLoaded).copyWith(
            shopDetails: shopDetails,
            isLoadingShopDetails: false,
            errorShopDetails: null,
          ),
        );
      } else {
        emit(
          (state as BarberDetailsLoaded).copyWith(
            isLoadingShopDetails: false,
            errorShopDetails: 'Failed to load shop detailed info',
          ),
        );
      }
    } catch (e) {
      AppLogger.error('Load shop detailed info error', e);
      emit(
        (state as BarberDetailsLoaded).copyWith(
          isLoadingShopDetails: false,
          errorShopDetails: 'Failed to load shop detailed info',
        ),
      );
    }
  }
}
