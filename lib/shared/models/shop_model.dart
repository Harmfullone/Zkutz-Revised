import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:zkutz_customer/config/logger.dart';

class Shop extends Equatable {
  final String id;
  final String name;
  final String? description;
  final String? address;
  final double? latitude;
  final double? longitude;
  final String? contactNumber;
  final String? email;
  final String? website;
  final double? rating;
  final int? reviewCount;
  final String? profileImage;
  final List<String>? images;
  final String? workingHours;
  final bool isOpen;
  final bool isBookmark;
  final double? distance;
  final List<Service> services;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Shop({
    required this.id,
    required this.name,
    this.description,
    this.address,
    this.latitude,
    this.longitude,
    this.contactNumber,
    this.email,
    this.website,
    this.rating,
    this.reviewCount,
    this.profileImage,
    this.images,
    this.workingHours,
    required this.isOpen,
    this.isBookmark = false,
    this.distance,
    required this.services,
    this.createdAt,
    this.updatedAt,
  });
  Shop copyWith({
    String? id,
    String? name,
    String? description,
    String? address,
    double? latitude,
    double? longitude,
    String? contactNumber,
    String? email,
    String? website,
    double? rating,
    int? reviewCount,
    String? profileImage,
    List<String>? images,
    String? workingHours,
    bool? isOpen,
    bool? isBookmark,
    double? distance,
    List<Service>? services,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Shop(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      contactNumber: contactNumber ?? this.contactNumber,
      email: email ?? this.email,
      website: website ?? this.website,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      profileImage: profileImage ?? this.profileImage,
      images: images ?? this.images,
      workingHours: workingHours ?? this.workingHours,
      isOpen: isOpen ?? this.isOpen,
      isBookmark: isBookmark ?? this.isBookmark,
      distance: distance ?? this.distance,
      services: services ?? this.services,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory Shop.fromJson(Map<String, dynamic> json) {
    try {
      return Shop(
        id: json['shop_id']?.toString() ?? json['id']?.toString() ?? '',
        name: json['shop_name'] ?? json['name'] ?? '',
        description: json['description'],
        address: json['address'],
        latitude: json['latitude']?.toDouble(),
        longitude: json['longitude']?.toDouble(),
        contactNumber: json['contact_number'],
        email: json['email'],
        website: json['website'],
        rating: json['rating']?.toDouble() ?? 0.0,
        reviewCount: json['review_count'],
        profileImage: json['shop_image'],
        images: json['images'] != null
            ? List<String>.from(json['images'])
            : null,
        workingHours: _parseWorkingHours(
          json['opening_time'],
          json['ending_time'],
        ),
        isOpen: _determineIfOpen(
          json['opening_time'],
          json['ending_time'],
          json['is_booking_enabled'],
        ),
        isBookmark: json['is_bookmark'] ?? false,
        distance:
            json['distance_km']?.toDouble() ?? json['distance']?.toDouble(),
        services: json['services'] != null
            ? (json['services'] as List)
                  .map((service) => Service.fromJson(service))
                  .toList()
            : [],
        createdAt: json['created_at'] != null
            ? DateTime.parse(json['created_at'])
            : null,
        updatedAt: json['updated_at'] != null
            ? DateTime.parse(json['updated_at'])
            : null,
      );
    } catch (e) {
      AppLogger.error('Error parsing Shop from JSON: $e');
      AppLogger.error('JSON data: $json');
      rethrow;
    }
  }

  static String? _parseWorkingHours(String? openingTime, String? endingTime) {
    if (openingTime != null && endingTime != null) {
      return '$openingTime - $endingTime';
    }
    return null;
  }

  static bool _determineIfOpen(
    String? openingTime,
    String? endingTime,
    bool? isBookingEnabled,
  ) {
    if (isBookingEnabled == false) return false;

    if (openingTime != null && endingTime != null) {
      try {
        final now = DateTime.now();
        final currentTime = TimeOfDay(hour: now.hour, minute: now.minute);

        // Parse opening time
        final openingParts = openingTime.split(':');
        final openingTimeOfDay = TimeOfDay(
          hour: int.parse(openingParts[0]),
          minute: int.parse(openingParts[1]),
        );

        // Parse ending time
        final endingParts = endingTime.split(':');
        final endingTimeOfDay = TimeOfDay(
          hour: int.parse(endingParts[0]),
          minute: int.parse(endingParts[1]),
        );

        // Convert to minutes for easier comparison
        final currentMinutes = currentTime.hour * 60 + currentTime.minute;
        final openingMinutes =
            openingTimeOfDay.hour * 60 + openingTimeOfDay.minute;
        final endingMinutes =
            endingTimeOfDay.hour * 60 + endingTimeOfDay.minute;

        // Handle overnight hours (e.g., 22:00 - 06:00)
        if (endingMinutes < openingMinutes) {
          return currentMinutes >= openingMinutes ||
              currentMinutes <= endingMinutes;
        } else {
          return currentMinutes >= openingMinutes &&
              currentMinutes <= endingMinutes;
        }
      } catch (e) {
        AppLogger.error('Error parsing working hours: $e');
        return true; // Default to open if parsing fails
      }
    }

    return true; // Default to open if no hours specified
  }

  Map<String, dynamic> toJson() {
    return {
      'shop_id': id,
      'name': name,
      'description': description,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'contact_number': contactNumber,
      'email': email,
      'website': website,
      'rating': rating,
      'review_count': reviewCount,
      'shop_image': profileImage,
      'images': images,
      'working_hours': workingHours,
      'is_open': isOpen,
      'is_bookmark': isBookmark,
      'distance': distance,
      'services': services.map((service) => service.toJson()).toList(),
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    address,
    latitude,
    longitude,
    contactNumber,
    email,
    website,
    rating,
    reviewCount,
    profileImage,
    images,
    workingHours,
    isOpen,
    isBookmark,
    distance,
    services,
    createdAt,
    updatedAt,
  ];
}

class Service extends Equatable {
  final String id;
  final String name;
  final String? description;
  final double price;
  final double? durationInSecs;
  final List<String>? images;
  final String? category;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Service({
    required this.id,
    required this.name,
    this.description,
    required this.price,
    this.durationInSecs,
    this.images,
    this.category,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
  });

  // Helper getter to get duration in minutes
  int? get durationMinutes {
    if (durationInSecs != null) {
      return (durationInSecs! / 60).round();
    }
    return null;
  }

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: (json['service_id'] ?? json['id'])?.toString() ?? '',
      name: (json['service_name'] ?? json['name']) is String
          ? (json['service_name'] ?? json['name']) as String
          : '',
      description: json['description'] is String
          ? json['description'] as String
          : null,
      price: double.tryParse((json['price'] ?? 0).toString()) ?? 0.0,
      durationInSecs: json['duration_in_secs'] != null
          ? double.tryParse(json['duration_in_secs'].toString())
          : null,
      images: json['images'] is List
          ? (json['images'] as List)
                .where((img) => img is Map && img['image_url'] is String)
                .map((img) => img['image_url'] as String)
                .toList()
          : null,
      category: json['category'] is String ? json['category'] as String : null,
      isActive: json['is_active'] is bool ? json['is_active'] as bool : true,
      createdAt: json['created_at'] is String
          ? DateTime.tryParse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] is String
          ? DateTime.tryParse(json['updated_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'service_id': id,
      'service_name': name,
      'description': description,
      'price': price.toString(),
      'duration_in_secs': durationInSecs?.toString(),
      'images': images,
      'category': category,
      'is_active': isActive,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    price,
    durationInSecs,
    images,
    category,
    isActive,
    createdAt,
    updatedAt,
  ];
}

class ServicesResponse extends Equatable {
  final int count;
  final int totalPages;
  final int currentPage;
  final int perPage;
  final List<Service> services;

  const ServicesResponse({
    required this.count,
    required this.totalPages,
    required this.currentPage,
    required this.perPage,
    required this.services,
  });

  factory ServicesResponse.fromJson(Map<String, dynamic> json) {
    return ServicesResponse(
      count: json['count'] is int ? json['count'] as int : 0,
      totalPages: json['total_pages'] is int ? json['total_pages'] as int : 1,
      currentPage: json['current_page'] is int
          ? json['current_page'] as int
          : 1,
      perPage: json['per_page'] is int ? json['per_page'] as int : 10,
      services: json['results'] is List
          ? (json['results'] as List)
                .whereType<Map<String, dynamic>>()
                .map((service) => Service.fromJson(service))
                .toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'count': count,
      'total_pages': totalPages,
      'current_page': currentPage,
      'per_page': perPage,
      'results': services.map((service) => service.toJson()).toList(),
    };
  }

  @override
  List<Object?> get props => [
    count,
    totalPages,
    currentPage,
    perPage,
    services,
  ];
}

class NearbyShopsResponse extends Equatable {
  final bool success;
  final String message;
  final List<Shop> shops;
  final int? totalCount;
  final int? currentPage;
  final int? totalPages;
  final bool? hasNextPage;
  final bool? hasPreviousPage;

  const NearbyShopsResponse({
    required this.success,
    required this.message,
    required this.shops,
    this.totalCount,
    this.currentPage,
    this.totalPages,
    this.hasNextPage,
    this.hasPreviousPage,
  });

  factory NearbyShopsResponse.fromJson(Map<String, dynamic> json) {
    List<Shop> shops = [];

    // Handle the pagination response structure
    if (json['results'] != null) {
      shops = (json['results'] as List)
          .map((shop) => Shop.fromJson(shop))
          .toList();
    } else if (json['data'] != null && json['data']['shops'] != null) {
      shops = (json['data']['shops'] as List)
          .map((shop) => Shop.fromJson(shop))
          .toList();
    }

    return NearbyShopsResponse(
      success: json['success'] ?? true,
      message: json['message'] ?? '',
      shops: shops,
      totalCount: json['data']?['pagination']?['total_count'],
      currentPage: json['data']?['pagination']?['current_page'],
      totalPages: json['data']?['pagination']?['total_pages'],
      hasNextPage: json['data']?['pagination']?['has_next_page'],
      hasPreviousPage: json['data']?['pagination']?['has_previous_page'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': {
        'shops': shops.map((shop) => shop.toJson()).toList(),
        'pagination': {
          'total_count': totalCount,
          'current_page': currentPage,
          'total_pages': totalPages,
          'has_next_page': hasNextPage,
          'has_previous_page': hasPreviousPage,
        },
      },
    };
  }

  @override
  List<Object?> get props => [
    success,
    message,
    shops,
    totalCount,
    currentPage,
    totalPages,
    hasNextPage,
    hasPreviousPage,
  ];
}

class NearbyShopsRequest extends Equatable {
  final double latitude;
  final double longitude;
  final int page;
  final int perPage;
  final double? radius; // in kilometers
  final String? category;

  const NearbyShopsRequest({
    required this.latitude,
    required this.longitude,
    this.page = 1,
    this.perPage = 10,
    this.radius,
    this.category,
  });

  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'page': page,
      'per_page': perPage,
      if (radius != null) 'radius': radius,
      if (category != null) 'category': category,
    };
  }

  @override
  List<Object?> get props => [
    latitude,
    longitude,
    page,
    perPage,
    radius,
    category,
  ];
}

class ShopDetails extends Equatable {
  final String shopName;
  final String? aboutUs;
  final String? phoneNumber;
  final String? shopAddress;
  final String? shopEmail;
  final double? shopRating;
  final List<String>? venueAmenities;
  final List<Map<String, String>>? businessHours;
  final double? latitude;
  final double? longitude;
  final List<Map<String, String>>? shopImages;

  const ShopDetails({
    required this.shopName,
    this.aboutUs,
    this.phoneNumber,
    this.shopAddress,
    this.shopEmail,
    this.shopRating,
    this.venueAmenities,
    this.businessHours,
    this.latitude,
    this.longitude,
    this.shopImages,
  });

  factory ShopDetails.fromJson(Map<String, dynamic> json) {
    return ShopDetails(
      shopName: json['shop_name'] is String ? json['shop_name'] as String : '',
      aboutUs: json['about_us'] is String ? json['about_us'] as String : null,
      phoneNumber: json['phone_number'] is String
          ? json['phone_number'] as String
          : null,
      shopAddress: json['shop_address'] is String
          ? json['shop_address'] as String
          : null,
      shopEmail: json['shop_email'] is String
          ? json['shop_email'] as String
          : null,
      shopRating: json['shop_rating']?.toDouble(),
      venueAmenities: json['venue_amenities'] is List
          ? List<String>.from(json['venue_amenities'])
          : null,
      businessHours: json['business_hours'] is List
          ? (json['business_hours'] as List)
                .whereType<Map<String, dynamic>>()
                .map((hour) => (hour).cast<String, String>())
                .toList()
          : null,
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
      shopImages: json['shop_images'] is List
          ? (json['shop_images'] as List)
                .whereType<Map<String, dynamic>>()
                .map((img) => (img).cast<String, String>())
                .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'shop_name': shopName,
      'about_us': aboutUs,
      'phone_number': phoneNumber,
      'shop_address': shopAddress,
      'shop_email': shopEmail,
      'shop_rating': shopRating,
      'venue_amenities': venueAmenities,
      'business_hours': businessHours,
      'latitude': latitude,
      'longitude': longitude,
      'shop_images': shopImages,
    };
  }

  @override
  List<Object?> get props => [
    shopName,
    aboutUs,
    phoneNumber,
    shopAddress,
    shopEmail,
    shopRating,
    venueAmenities,
    businessHours,
    latitude,
    longitude,
    shopImages,
  ];
}
