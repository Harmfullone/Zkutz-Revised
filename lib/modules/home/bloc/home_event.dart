part of 'home_bloc.dart';

@immutable
sealed class HomeEvent {}

class InitializeLocation extends HomeEvent {}

class LoadNearbyShops extends HomeEvent {
  final double latitude;
  final double longitude;
  final int page;
  final int perPage;
  final String? distanceRange;
  final String? costRange;
  final String? sortType;

  LoadNearbyShops({
    required this.latitude,
    required this.longitude,
    this.page = 1,
    this.perPage = 10,
    this.distanceRange,
    this.costRange,
    this.sortType,
  });

  @override
  List<Object?> get props => [
    latitude,
    longitude,
    page,
    perPage,
    distanceRange,
    costRange,
    sortType,
  ];
}

class LoadFeaturedShops extends HomeEvent {
  final double latitude;
  final double longitude;
  final int page;
  final int perPage;

  LoadFeaturedShops({
    required this.latitude,
    required this.longitude,
    this.page = 1,
    this.perPage = 10,
  });
}

class SearchShops extends HomeEvent {
  final String query;
  final double latitude;
  final double longitude;
  final int page;
  final int perPage;

  SearchShops({
    required this.query,
    required this.latitude,
    required this.longitude,
    this.page = 1,
    this.perPage = 10,
  });
}

class RefreshShops extends HomeEvent {
  final double latitude;
  final double longitude;

  RefreshShops({required this.latitude, required this.longitude});
}

class LoadMoreShops extends HomeEvent {
  final double latitude;
  final double longitude;
  final int page;

  LoadMoreShops({
    required this.latitude,
    required this.longitude,
    required this.page,
  });
}

class ToggleBookmark extends HomeEvent {
  final Shop shop;

  ToggleBookmark({required this.shop});
}

class UpdateLocation extends HomeEvent {
  final double latitude;
  final double longitude;
  final String address;

  UpdateLocation({
    required this.latitude,
    required this.longitude,
    required this.address,
  });
}

class SortShops extends HomeEvent {
  final double latitude;
  final double longitude;
  final String sortType;
  final int page;

  SortShops({
    required this.latitude,
    required this.longitude,
    required this.sortType,
    this.page = 1,
  });

  List<Object> get props => [latitude, longitude, sortType, page];
}

class FilterShops extends HomeEvent {
  final double latitude;
  final double longitude;
  final String? distanceRange;
  final String? costRange;
  final String? shopName;
  final int page;

  FilterShops({
    required this.latitude,
    required this.longitude,
    this.distanceRange,
    this.costRange,
    this.shopName,
    this.page = 1,
  });

  List<Object?> get props => [
    latitude,
    longitude,
    distanceRange,
    costRange,
    shopName,
    page,
  ];
}

class UpdateSearchResults extends HomeEvent {
  final List<Shop> results;
  UpdateSearchResults(this.results);
}
