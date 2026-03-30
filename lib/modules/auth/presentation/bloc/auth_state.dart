part of 'auth_bloc.dart';

@immutable
sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

// Initial state
class AuthInitial extends AuthState {
  const AuthInitial();
}

// Loading states
class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthSendingOtp extends AuthState {
  const AuthSendingOtp();
}

// Success states
class AuthSuccess extends AuthState {
  final String message;
  final dynamic data;

  const AuthSuccess({required this.message, this.data});

  @override
  List<Object?> get props => [message, data];
}

class AuthLoggedIn extends AuthState {
  final UserModel user;

  const AuthLoggedIn({required this.user});

  @override
  List<Object?> get props => [user];
}

class AuthLoggedOut extends AuthState {
  const AuthLoggedOut();
}

class AuthOtpSent extends AuthState {
  final String message;
  final String username;
  final bool isEmail;

  const AuthOtpSent({
    required this.message,
    required this.username,
    required this.isEmail,
  });

  @override
  List<Object?> get props => [message, username, isEmail];
}

class AuthEmailVerified extends AuthState {
  final String message;

  const AuthEmailVerified({required this.message});

  @override
  List<Object?> get props => [message];
}

class AuthMobileVerified extends AuthState {
  final String message;

  const AuthMobileVerified({required this.message});

  @override
  List<Object?> get props => [message];
}

class AuthRegistered extends AuthState {
  final String message;
  final UserModel? user;

  const AuthRegistered({required this.message, this.user});

  @override
  List<Object?> get props => [message, user];
}

class AuthRegistrationSuccess extends AuthState {
  final String message;
  final UserModel user;

  const AuthRegistrationSuccess({required this.message, required this.user});

  @override
  List<Object?> get props => [message, user];
}

class AuthSessionValid extends AuthState {
  final UserModel user;

  const AuthSessionValid({required this.user});

  @override
  List<Object?> get props => [user];
}

class AuthShopProfileFound extends AuthState {
  final UserModel user;
  final Map<String, dynamic> shopDetails;

  const AuthShopProfileFound({required this.user, required this.shopDetails});

  @override
  List<Object?> get props => [user, shopDetails];
}

class AuthShopProfileNotFound extends AuthState {
  final UserModel user;
  final String token;
  final String userId;

  const AuthShopProfileNotFound({
    required this.user,
    required this.token,
    required this.userId,
  });

  @override
  List<Object?> get props => [user, token, userId];
}

// Error state
class AuthError extends AuthState {
  final String message;

  const AuthError({required this.message});

  @override
  List<Object?> get props => [message];
}
