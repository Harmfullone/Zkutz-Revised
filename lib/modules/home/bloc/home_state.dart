part of 'home_bloc.dart';

@immutable

sealed class HomeState {}

final class HomeLocationLoading extends HomeState {}

final class HomeLocationLoaded extends HomeState {
  final double latitude;
  final double longitude;
  final String locationText;
  HomeLocationLoaded({required this.latitude, required this.longitude, required this.locationText});
}

final class HomeInitial extends HomeState {}

final class HomeLoading extends HomeState {}

final class HomeShopsLoaded extends HomeState {
  final List<Shop> nearbyShops;
  final List<Shop> featuredShops;
  final bool hasMoreNearbyShops;
  final bool hasMoreFeaturedShops;
  final int currentNearbyPage;
  final int currentFeaturedPage;

  HomeShopsLoaded({
    required this.nearbyShops,
    required this.featuredShops,
    this.hasMoreNearbyShops = false,
    this.hasMoreFeaturedShops = false,
    this.currentNearbyPage = 1,
    this.currentFeaturedPage = 1,
  });

  HomeShopsLoaded copyWith({
    List<Shop>? nearbyShops,
    List<Shop>? featuredShops,
    bool? hasMoreNearbyShops,
    bool? hasMoreFeaturedShops,
    int? currentNearbyPage,
    int? currentFeaturedPage,
  }) {
    return HomeShopsLoaded(
      nearbyShops: nearbyShops ?? this.nearbyShops,
      featuredShops: featuredShops ?? this.featuredShops,
      hasMoreNearbyShops: hasMoreNearbyShops ?? this.hasMoreNearbyShops,
      hasMoreFeaturedShops: hasMoreFeaturedShops ?? this.hasMoreFeaturedShops,
      currentNearbyPage: currentNearbyPage ?? this.currentNearbyPage,
      currentFeaturedPage: currentFeaturedPage ?? this.currentFeaturedPage,
    );
  }
}

final class HomeLoadingMore extends HomeState {
  final List<Shop> nearbyShops;
  final List<Shop> featuredShops;
  final bool hasMoreNearbyShops;
  final bool hasMoreFeaturedShops;
  final int currentNearbyPage;
  final int currentFeaturedPage;

  HomeLoadingMore({
    required this.nearbyShops,
    required this.featuredShops,
    this.hasMoreNearbyShops = false,
    this.hasMoreFeaturedShops = false,
    this.currentNearbyPage = 1,
    this.currentFeaturedPage = 1,
  });
}

final class HomeError extends HomeState {
  final String message;
  final List<Shop>? nearbyShops;
  final List<Shop>? featuredShops;

  HomeError({required this.message, this.nearbyShops, this.featuredShops});
}

final class HomeSearchResults extends HomeState {
  final List<Shop> searchResults;
  final String query;
  final bool hasMoreResults;
  final int currentPage;

  HomeSearchResults({
    required this.searchResults,
    required this.query,
    this.hasMoreResults = false,
    this.currentPage = 1,
  });

  HomeSearchResults copyWith({
    List<Shop>? searchResults,
    String? query,
    bool? hasMoreResults,
    int? currentPage,
  }) {
    return HomeSearchResults(
      searchResults: searchResults ?? this.searchResults,
      query: query ?? this.query,
      hasMoreResults: hasMoreResults ?? this.hasMoreResults,
      currentPage: currentPage ?? this.currentPage,
    );
  }
}
