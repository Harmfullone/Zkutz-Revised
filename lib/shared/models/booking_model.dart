class BookingModel {
  final String bookingId;
  final int status;
  final String bookingDate;
  final String bookingTime;
  final String createdAt;
  final String updatedAt;
  final String shopName;
  final int totalPrice;
  final List<String> services;

  BookingModel({
    required this.bookingId,
    required this.status,
    required this.bookingDate,
    required this.bookingTime,
    required this.createdAt,
    required this.updatedAt,
    required this.shopName,
    required this.totalPrice,
    required this.services,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      bookingId: (json['booking_id'] ?? '').toString(),
      status: json['status'] ?? 0,
      bookingDate: (json['booking_date'] ?? '').toString(),
      bookingTime: (json['booking_time'] ?? '').toString(),
      createdAt: (json['created_at'] ?? '').toString(),
      updatedAt: (json['updated_at'] ?? '').toString(),
      shopName: (json['shop_name'] ?? '').toString(),
      totalPrice: json['total_price'] ?? 0,
      services: List<String>.from(json['services'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'booking_id': bookingId,
      'status': status,
      'booking_date': bookingDate,
      'booking_time': bookingTime,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'shop_name': shopName,
      'total_price': totalPrice,
      'services': services,
    };
  }
}