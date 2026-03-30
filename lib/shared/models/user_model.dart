import 'package:equatable/equatable.dart';

class UserModel extends Equatable {
  final String? id;
  final String email;
  final String? mobileNumber;
  final String userRole;
  final bool? isEmailVerified;
  final bool? isMobileVerified;
  final String? token;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? firstName;
  final String? lastName;
  final String? profilePictureUrl;

  const UserModel({
    this.id,
    required this.email,
    this.mobileNumber,
    required this.userRole,
    this.isEmailVerified,
    this.isMobileVerified,
    this.token,
    this.createdAt,
    this.updatedAt,
    this.firstName,
    this.lastName,
    this.profilePictureUrl,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['user_id']?.toString() ?? json['id']?.toString(),
      email: json['email'] ?? '',
      mobileNumber: json['mobile_number'],
      userRole: json['user_role'] ?? 'merchant',
      isEmailVerified: json['is_email_verified'],
      isMobileVerified: json['is_phone_verified'] ?? json['is_mobile_verified'],
      token: json['token'],
      createdAt:
          json['created_at'] != null
              ? DateTime.parse(json['created_at'])
              : null,
      updatedAt:
          json['updated_at'] != null
              ? DateTime.parse(json['updated_at'])
              : null,
      firstName: json['first_name'],
      lastName: json['last_name'],
      profilePictureUrl: json['profile_picture_url'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'mobile_number': mobileNumber,
      'user_role': userRole,
      'is_email_verified': isEmailVerified,
      'is_mobile_verified': isMobileVerified,
      'token': token,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'first_name': firstName,
      'last_name': lastName,
      'profile_picture_url': profilePictureUrl,
    };
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? mobileNumber,
    String? userRole,
    bool? isEmailVerified,
    bool? isMobileVerified,
    String? token,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? firstName,
    String? lastName,
    String? profilePictureUrl,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      userRole: userRole ?? this.userRole,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      isMobileVerified: isMobileVerified ?? this.isMobileVerified,
      token: token ?? this.token,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      profilePictureUrl: profilePictureUrl ?? this.profilePictureUrl,
    );
  }

  @override
  List<Object?> get props => [
    id,
    email,
    mobileNumber,
    userRole,
    isEmailVerified,
    isMobileVerified,
    token,
    createdAt,
    updatedAt,
    firstName,
    lastName,
    profilePictureUrl,
  ];
}
