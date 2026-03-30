part of 'barber_details_bloc.dart';

@immutable
abstract class BarberDetailsState {}

class BarberDetailsInitial extends BarberDetailsState {}

class BarberDetailsLoading extends BarberDetailsState {
  final Shop shop;

  BarberDetailsLoading({required this.shop});
}

class BarberDetailsLoaded extends BarberDetailsState {
  final Shop shop;
  final List<Service> services;
  final List<ShopReview> reviews;
  final ShopDetails? shopDetails;
  final bool isBookmarked;
  final bool isLoadingDetails;
  final bool isLoadingServices;
  final bool isLoadingReviews;
  final bool isLoadingShopDetails;
  final String? errorDetails;
  final String? errorServices;
  final String? errorReviews;
  final String? errorShopDetails;

  BarberDetailsLoaded({
    required this.shop,
    required this.services,
    required this.reviews,
    this.shopDetails,
    required this.isBookmarked,
    this.isLoadingDetails = false,
    this.isLoadingServices = false,
    this.isLoadingReviews = false,
    this.isLoadingShopDetails = false,
    this.errorDetails,
    this.errorServices,
    this.errorReviews,
    this.errorShopDetails,
  });

  BarberDetailsLoaded copyWith({
    Shop? shop,
    List<Service>? services,
    List<ShopReview>? reviews,
    ShopDetails? shopDetails,
    bool? isBookmarked,
    bool? isLoadingDetails,
    bool? isLoadingServices,
    bool? isLoadingReviews,
    bool? isLoadingShopDetails,
    String? errorDetails,
    String? errorServices,
    String? errorReviews,
    String? errorShopDetails,
  }) {
    return BarberDetailsLoaded(
      shop: shop ?? this.shop,
      services: services ?? this.services,
      reviews: reviews ?? this.reviews,
      shopDetails: shopDetails ?? this.shopDetails,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      isLoadingDetails: isLoadingDetails ?? this.isLoadingDetails,
      isLoadingServices: isLoadingServices ?? this.isLoadingServices,
      isLoadingReviews: isLoadingReviews ?? this.isLoadingReviews,
      isLoadingShopDetails: isLoadingShopDetails ?? this.isLoadingShopDetails,
      errorDetails: errorDetails ?? this.errorDetails,
      errorServices: errorServices ?? this.errorServices,
      errorReviews: errorReviews ?? this.errorReviews,
      errorShopDetails: errorShopDetails ?? this.errorShopDetails,
    );
  }
}

class BarberDetailsError extends BarberDetailsState {
  final Shop shop;
  final String message;

  BarberDetailsError({
    required this.shop,
    required this.message,
  });
}
