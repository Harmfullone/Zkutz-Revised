import 'package:equatable/equatable.dart';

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
    this.distance,
    required this.services,
    this.createdAt,
    this.updatedAt,
  });

  factory Shop.fromJson(Map<String, dynamic> json) {
    return Shop(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      description: json['description'],
      address: json['address'],
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
      contactNumber: json['contact_number'],
      email: json['email'],
      website: json['website'],
      rating: json['rating']?.toDouble(),
      reviewCount: json['review_count'],
      profileImage: json['profile_image'],
      images: json['images'] != null ? List<String>.from(json['images']) : null,
      workingHours: json['working_hours'],
      isOpen: json['is_open'] ?? false,
      distance: json['distance']?.toDouble(),
      services:
          json['services'] != null
              ? (json['services'] as List)
                  .map((service) => Service.fromJson(service))
                  .toList()
              : [],
      createdAt:
          json['created_at'] != null
              ? DateTime.parse(json['created_at'])
              : null,
      updatedAt:
          json['updated_at'] != null
              ? DateTime.parse(json['updated_at'])
              : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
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
      'profile_image': profileImage,
      'images': images,
      'working_hours': workingHours,
      'is_open': isOpen,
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
  final int? durationMinutes;
  final String? category;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Service({
    required this.id,
    required this.name,
    this.description,
    required this.price,
    this.durationMinutes,
    this.category,
    required this.isActive,
    this.createdAt,
    this.updatedAt,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      description: json['description'],
      price: json['price']?.toDouble() ?? 0.0,
      durationMinutes: json['duration_minutes'],
      category: json['category'],
      isActive: json['is_active'] ?? true,
      createdAt:
          json['created_at'] != null
              ? DateTime.parse(json['created_at'])
              : null,
      updatedAt:
          json['updated_at'] != null
              ? DateTime.parse(json['updated_at'])
              : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'duration_minutes': durationMinutes,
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
    durationMinutes,
    category,
    isActive,
    createdAt,
    updatedAt,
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
    return NearbyShopsResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      shops:
          json['data'] != null && json['data']['shops'] != null
              ? (json['data']['shops'] as List)
                  .map((shop) => Shop.fromJson(shop))
                  .toList()
              : [],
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
