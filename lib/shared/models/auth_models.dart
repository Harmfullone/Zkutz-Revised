import 'package:equatable/equatable.dart';

class AuthResponse extends Equatable {
  final bool success;
  final String message;
  final dynamic data;
  final String? token;
  final dynamic userId; // Added to handle registration response structure

  const AuthResponse({
    required this.success,
    required this.message,
    this.data,
    this.token,
    this.userId,
  });

  // factory AuthResponse.fromJson(Map<String, dynamic> json) {
  //   // Handle different response structures
  //   String messageText = '';
  //   bool isSuccess = false;

  //   // Check for nested message structure: { "message": { "message": "..." } }
  //   if (json['message'] is Map<String, dynamic>) {
  //     final messageObj = json['message'] as Map<String, dynamic>;
  //     messageText = messageObj['message'] ?? messageObj.toString();
  //     isSuccess =
  //         true; // If we get a response with nested message, assume success
  //   }
  //   // Handle direct message: { "message": "..." }
  //   else if (json['message'] is String) {
  //     messageText = json['message'] as String;
  //     isSuccess =
  //         json['success'] ??
  //         true; // Default to true if success field is missing
  //   }
  //   // Handle success field explicitly
  //   else {
  //     messageText = json['message']?.toString() ?? '';
  //     isSuccess = json['success'] ?? false;
  //   }

  //   return AuthResponse(
  //     success: isSuccess,
  //     message: messageText,
  //     data: json['data'],
  //     token: json['token'],
  //     userId: json['user_id'] ?? json['userId'] ?? json['data']?['user_id'],
  //     // userId: json['userId'], // Extract userId from registration response
  //   );
  // }
  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    // Handle different response structures
    String messageText = '';
    bool isSuccess = false;

    // Check for nested message structure: { "message": { "message": "..." } }
    if (json['message'] is Map<String, dynamic>) {
      final messageObj = json['message'] as Map<String, dynamic>;
      messageText = messageObj['message'] ?? messageObj.toString();
      isSuccess = true;
    } else if (json['message'] is String) {
      messageText = json['message'] as String;
      isSuccess = json['success'] ?? true;
    } else {
      messageText = json['message']?.toString() ?? '';
      isSuccess = json['success'] ?? false;
    }

    // Extract userId: could be a map or a string
    dynamic userIdValue;
    if (json['userId'] is Map) {
      userIdValue = json['userId'] as Map<String, dynamic>;
    } else if (json['user_id'] is Map) {
      userIdValue = json['user_id'] as Map<String, dynamic>;
    } else if (json['userId'] is String) {
      userIdValue = json['userId'];
    } else if (json['user_id'] is String) {
      userIdValue = json['user_id'];
    } else if (json['data'] is Map && json['data']['user_id'] != null) {
      userIdValue = json['data']['user_id'];
    }

    return AuthResponse(
      success: isSuccess,
      message: messageText,
      data: json['data'],
      token: json['token'],
      userId: userIdValue,
    );
  }

  @override
  List<Object?> get props => [success, message, data, token, userId];
}

class RegisterRequest extends Equatable {
  final String email;
  final String mobileNumber;
  final String userRole;

  const RegisterRequest({
    required this.email,
    required this.mobileNumber,
    this.userRole = 'user',
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'mobile_number': mobileNumber,
      'user_role': userRole,
    };
  }

  @override
  List<Object?> get props => [email, mobileNumber, userRole];
}

class LoginStep1Request extends Equatable {
  final String username;
  final String userRole;

  const LoginStep1Request({required this.username, this.userRole = 'user'});

  Map<String, dynamic> toJson() {
    return {'username': username, 'user_role': userRole};
  }

  @override
  List<Object?> get props => [username, userRole];
}

class LoginStep2Request extends Equatable {
  final String username;
  final String otpValue;
  final bool isLoginMethodEmail;

  const LoginStep2Request({
    required this.username,
    required this.otpValue,
    required this.isLoginMethodEmail,
  });

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'otp_value': otpValue,
      'isLoginMethodEmail': isLoginMethodEmail,
    };
  }

  @override
  List<Object?> get props => [username, otpValue, isLoginMethodEmail];
}

class VerifyEmailRequest extends Equatable {
  final String email;
  final String otp;

  const VerifyEmailRequest({required this.email, required this.otp});

  Map<String, dynamic> toJson() {
    return {'email': email, 'otp': otp};
  }

  @override
  List<Object?> get props => [email, otp];
}

class VerifyMobileRequest extends Equatable {
  final String mobileNumber;
  final String otp;

  const VerifyMobileRequest({required this.mobileNumber, required this.otp});

  Map<String, dynamic> toJson() {
    return {'mobile_number': mobileNumber, 'otp': otp};
  }

  @override
  List<Object?> get props => [mobileNumber, otp];
}

class GenerateEmailOtpRequest extends Equatable {
  final String email;

  const GenerateEmailOtpRequest({required this.email});

  Map<String, dynamic> toJson() {
    return {'email': email};
  }

  @override
  List<Object?> get props => [email];
}

class GenerateMobileOtpRequest extends Equatable {
  final String mobileNumber;

  const GenerateMobileOtpRequest({required this.mobileNumber});

  Map<String, dynamic> toJson() {
    return {'mobile_number': mobileNumber};
  }

  @override
  List<Object?> get props => [mobileNumber];
}
