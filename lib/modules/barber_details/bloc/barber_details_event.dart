part of 'barber_details_bloc.dart';

@immutable
abstract class BarberDetailsEvent {}

class LoadShopServices extends BarberDetailsEvent {
  final String shopId;

  LoadShopServices({required this.shopId});
}

class RefreshShopData extends BarberDetailsEvent {
  final String shopId;

  RefreshShopData({required this.shopId});
}
class LoadShopReviews extends BarberDetailsEvent {
  final String shopId;

  LoadShopReviews({required this.shopId});
}
class LoadShopDetailedInfo extends BarberDetailsEvent {
  final String shopId;

  LoadShopDetailedInfo({required this.shopId});
}
class ToggleShopBookmark extends BarberDetailsEvent {
  final String shopId;
  final bool isBookmark;

  ToggleShopBookmark({
    required this.shopId,
    required this.isBookmark,
  });
}

class AddShopReview extends BarberDetailsEvent {
  final String shopId;
  final String userId;
  final String reviewBody;
  final int rating;
  final String token;

  AddShopReview({
    required this.shopId,
    required this.userId,
    required this.reviewBody,
    required this.rating,
    required this.token,
  });
}

class AddShopServiceReview extends BarberDetailsEvent {
  final String serviceId;
  final String userId;
  final String reviewBody;
  final int rating;
  final String token;

  AddShopServiceReview({
    required this.serviceId,
    required this.userId,
    required this.reviewBody,
    required this.rating,
    required this.token,
  });
}

final class LoadShopDetails extends BarberDetailsEvent {
  final String shopId;

  LoadShopDetails({required this.shopId});
}
