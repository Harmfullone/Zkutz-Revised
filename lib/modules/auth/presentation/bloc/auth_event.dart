part of 'auth_bloc.dart';

@immutable
sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

// Authentication Events
class AuthRegisterEvent extends AuthEvent {
  final String email;
  final String mobileNumber;

  const AuthRegisterEvent({required this.email, required this.mobileNumber});

  @override
  List<Object?> get props => [email, mobileNumber];
}

class AuthLoginStep1Event extends AuthEvent {
  final String username;

  const AuthLoginStep1Event({required this.username});

  @override
  List<Object?> get props => [username];
}

class AuthLoginStep2Event extends AuthEvent {
  final String username;
  final String otpValue;
  final bool isLoginMethodEmail;

  const AuthLoginStep2Event({
    required this.username,
    required this.otpValue,
    required this.isLoginMethodEmail,
  });

  @override
  List<Object?> get props => [username, otpValue, isLoginMethodEmail];
}

class AuthVerifyEmailEvent extends AuthEvent {
  final String email;
  final String otp;

  const AuthVerifyEmailEvent({required this.email, required this.otp});

  @override
  List<Object?> get props => [email, otp];
}

class AuthVerifyMobileEvent extends AuthEvent {
  final String mobileNumber;
  final String otp;

  const AuthVerifyMobileEvent({required this.mobileNumber, required this.otp});

  @override
  List<Object?> get props => [mobileNumber, otp];
}

class AuthGenerateEmailOtpEvent extends AuthEvent {
  final String email;

  const AuthGenerateEmailOtpEvent({required this.email});

  @override
  List<Object?> get props => [email];
}

class AuthGenerateMobileOtpEvent extends AuthEvent {
  final String mobileNumber;

  const AuthGenerateMobileOtpEvent({required this.mobileNumber});

  @override
  List<Object?> get props => [mobileNumber];
}

class AuthCheckSessionEvent extends AuthEvent {
  const AuthCheckSessionEvent();
}

class AuthLogoutEvent extends AuthEvent {
  const AuthLogoutEvent();
}

class AuthInitializeEvent extends AuthEvent {
  const AuthInitializeEvent();
}

class AuthRegisterUserEvent extends AuthEvent {
  final String email;
  final String mobileNumber;
  const AuthRegisterUserEvent({
    required this.email,
    required this.mobileNumber,
  });
  @override
  List<Object> get props => [email, mobileNumber];
}
