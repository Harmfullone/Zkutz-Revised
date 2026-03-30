class BookingModel {
  final String id;
  final String clientName;
  final String? barberName;
  final double price;
  final String service;
  final DateTime dateTime;
  final int status; // 0 = pending, 1 = accepted, 2 = rejected
  final String? shopId;
  final String? clientId;
  final String? notes;

  BookingModel({
    required this.id,
    required this.clientName,
    this.barberName,
    required this.price,
    required this.service,
    required this.dateTime,
    required this.status,
    this.shopId,
    this.clientId,
    this.notes,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['id']?.toString() ?? '',
      clientName: json['client_name']?.toString() ?? 'Unknown Client',
      barberName: json['barber_name']?.toString(),
      price: _parseDouble(json['price']),
      service: json['service']?.toString() ?? 'Service',
      dateTime:
          DateTime.tryParse(json['date_time']?.toString() ?? '') ??
          DateTime.now(),
      status: _parseInt(json['status']),
      shopId: json['shop_id']?.toString(),
      clientId: json['client_id']?.toString(),
      notes: json['notes']?.toString(),
    );
  }

  /// Helper method to safely parse double values
  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      return double.tryParse(value) ?? 0.0;
    }
    return 0.0;
  }

  /// Helper method to safely parse int values
  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) {
      return int.tryParse(value) ?? 0;
    }
    return 0;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'client_name': clientName,
      'barber_name': barberName,
      'price': price,
      'service': service,
      'date_time': dateTime.toIso8601String(),
      'status': status,
      'shop_id': shopId,
      'client_id': clientId,
      'notes': notes,
    };
  }

  BookingModel copyWith({
    String? id,
    String? clientName,
    String? barberName,
    double? price,
    String? service,
    DateTime? dateTime,
    int? status,
    String? shopId,
    String? clientId,
    String? notes,
  }) {
    return BookingModel(
      id: id ?? this.id,
      clientName: clientName ?? this.clientName,
      barberName: barberName ?? this.barberName,
      price: price ?? this.price,
      service: service ?? this.service,
      dateTime: dateTime ?? this.dateTime,
      status: status ?? this.status,
      shopId: shopId ?? this.shopId,
      clientId: clientId ?? this.clientId,
      notes: notes ?? this.notes,
    );
  }
}
