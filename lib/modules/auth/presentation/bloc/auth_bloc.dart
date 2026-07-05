import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';
import 'package:zkutz_customer/modules/auth/data/repositories/auth_repository.dart';
import 'package:zkutz_customer/shared/models/auth_models.dart';
import 'package:zkutz_customer/shared/models/user_model.dart';
import 'package:zkutz_customer/config/logger.dart';
import 'package:zkutz_customer/shared/services/shared_prefs_service.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;

  AuthBloc({required AuthRepository authRepository})
    : _authRepository = authRepository,
      super(const AuthInitial()) {
    on<AuthInitializeEvent>(_onInitialize);
    on<AuthRegisterEvent>(_onRegister);
    on<AuthLoginStep1Event>(_onLoginStep1);
    on<AuthLoginStep2Event>(_onLoginStep2);
    on<AuthVerifyEmailEvent>(_onVerifyEmail);
    on<AuthVerifyMobileEvent>(_onVerifyMobile);
    on<AuthGenerateEmailOtpEvent>(_onGenerateEmailOtp);
    on<AuthGenerateMobileOtpEvent>(_onGenerateMobileOtp);
    on<AuthCheckSessionEvent>(_onCheckSession);
    on<AuthLogoutEvent>(_onLogout);
  }

  Future<void> _onInitialize(
    AuthInitializeEvent event,
    Emitter<AuthState> emit,
  ) async {
    try {
      emit(const AuthLoading());

      await _authRepository.initializeAuth();

      if (_authRepository.isLoggedIn()) {
        final user = _authRepository.getCurrentUser();
        if (user != null) {
          emit(AuthLoggedIn(user: user));
        } else {
          emit(const AuthLoggedOut());
        }
      } else {
        emit(const AuthLoggedOut());
      }
    } catch (e) {
      AppLogger.error('Auth initialization error', e);
      emit(const AuthLoggedOut());
    }
  }

  Future<void> _onRegister(
    AuthRegisterEvent event,
    Emitter<AuthState> emit,
  ) async {
    try {
      emit(const AuthLoading());

      final request = RegisterRequest(
        email: event.email,
        mobileNumber: event.mobileNumber,
      );

      final response = await _authRepository.register(request);

      if (response.success) {
        // Check if we have user data saved locally
        final user = _authRepository.getCurrentUser();
        if (user != null) {
          emit(AuthRegistrationSuccess(message: response.message, user: user));
        } else {
          emit(AuthRegistered(message: response.message));
        }
      } else {
        emit(AuthError(message: response.message));
      }
    } catch (e) {
      AppLogger.error('Register error', e);
      emit(const AuthError(message: 'Failed to register. Please try again.'));
    }
  }

  Future<void> _onLoginStep1(
    AuthLoginStep1Event event,
    Emitter<AuthState> emit,
  ) async {
    try {
      emit(const AuthSendingOtp());

      final request = LoginStep1Request(username: event.username);
      final response = await _authRepository.loginStep1(request);

      AppLogger.info(
        '📋 LoginStep1 response - Success: ${response.success}, Message: ${response.message}',
      );

      if (response.success) {
        final isEmail = event.username.contains('@');
        AppLogger.info(
          '🎯 Emitting AuthOtpSent state for username: ${event.username}, isEmail: $isEmail',
        );
        emit(
          AuthOtpSent(
            message: response.message,
            username: event.username,
            isEmail: isEmail,
          ),
        );
      } else {
        AppLogger.error('❌ Login step 1 failed: ${response.message}');
        emit(AuthError(message: response.message));
      }
    } catch (e) {
      AppLogger.error('Login step 1 error', e);
      emit(const AuthError(message: 'Failed to send OTP. Please try again.'));
    }
  }

  Future<void> _onLoginStep2(
    AuthLoginStep2Event event,
    Emitter<AuthState> emit,
  ) async {
    try {
      emit(const AuthLoading());

      final request = LoginStep2Request(
        username: event.username,
        otpValue: event.otpValue,
        isLoginMethodEmail: event.isLoginMethodEmail,
      );

      final response = await _authRepository.loginStep2(request);

      if (response.success && response.token != null) {
        AppLogger.info('Login step 2 successful, getting current user...');
        final user = _authRepository.getCurrentUser();
        if (user != null) {
          // ✅ CRITICAL: Check onboarding flag before emitting
          final hasSeenOnboarding = SharedPrefsService.hasSeenOnboarding();
          if (!hasSeenOnboarding) {
            AppLogger.info('First login – showing onboarding');
            emit(AuthOnboardingRequired(user: user)); // ✅ Emit this
          } else {
            AppLogger.info('Onboarding already seen – go to home');
            emit(AuthLoggedIn(user: user));
          }
        } else {
          AppLogger.error('User not found after login');
          emit(AuthError(message: 'Failed to load user data'));
        }
      } else {
        AppLogger.error('Login step 2 failed: ${response.message}');
        emit(AuthError(message: response.message));
      }
    } catch (e) {
      AppLogger.error('Login step 2 error', e);
      emit(const AuthError(message: 'Failed to verify OTP. Please try again.'));
    }
  }

  Future<void> _onVerifyEmail(
    AuthVerifyEmailEvent event,
    Emitter<AuthState> emit,
  ) async {
    try {
      emit(const AuthLoading());

      final request = VerifyEmailRequest(email: event.email, otp: event.otp);

      final response = await _authRepository.verifyEmail(request);

      if (response.success) {
        emit(AuthEmailVerified(message: response.message));
      } else {
        emit(AuthError(message: response.message));
      }
    } catch (e) {
      AppLogger.error('Verify email error', e);
      emit(
        const AuthError(message: 'Failed to verify email. Please try again.'),
      );
    }
  }

  Future<void> _onVerifyMobile(
    AuthVerifyMobileEvent event,
    Emitter<AuthState> emit,
  ) async {
    try {
      emit(const AuthLoading());

      final request = VerifyMobileRequest(
        mobileNumber: event.mobileNumber,
        otp: event.otp,
      );

      final response = await _authRepository.verifyMobile(request);

      if (response.success) {
        emit(AuthMobileVerified(message: response.message));
      } else {
        emit(AuthError(message: response.message));
      }
    } catch (e) {
      AppLogger.error('Verify mobile error', e);
      emit(
        const AuthError(message: 'Failed to verify mobile. Please try again.'),
      );
    }
  }

  Future<void> _onGenerateEmailOtp(
    AuthGenerateEmailOtpEvent event,
    Emitter<AuthState> emit,
  ) async {
    try {
      emit(const AuthSendingOtp());

      final request = GenerateEmailOtpRequest(email: event.email);
      final response = await _authRepository.generateEmailOtp(request);

      if (response.success) {
        emit(AuthSuccess(message: response.message));
      } else {
        emit(AuthError(message: response.message));
      }
    } catch (e) {
      AppLogger.error('Generate email OTP error', e);
      emit(
        const AuthError(message: 'Failed to send email OTP. Please try again.'),
      );
    }
  }

  Future<void> _onGenerateMobileOtp(
    AuthGenerateMobileOtpEvent event,
    Emitter<AuthState> emit,
  ) async {
    try {
      emit(const AuthSendingOtp());

      final request = GenerateMobileOtpRequest(
        mobileNumber: event.mobileNumber,
      );
      final response = await _authRepository.generateMobileOtp(request);

      if (response.success) {
        emit(AuthSuccess(message: response.message));
      } else {
        emit(AuthError(message: response.message));
      }
    } catch (e) {
      AppLogger.error('Generate mobile OTP error', e);
      emit(
        const AuthError(
          message: 'Failed to send mobile OTP. Please try again.',
        ),
      );
    }
  }

  Future<void> _onCheckSession(
    AuthCheckSessionEvent event,
    Emitter<AuthState> emit,
  ) async {
    try {
      final response = await _authRepository.checkSession();

      if (response.success) {
        final user = _authRepository.getCurrentUser();
        if (user != null) {
          emit(AuthSessionValid(user: user));
        } else {
          emit(const AuthLoggedOut());
        }
      } else {
        emit(const AuthLoggedOut());
      }
    } catch (e) {
      AppLogger.error('Check session error', e);
      emit(const AuthLoggedOut());
    }
  }

  Future<void> _onLogout(AuthLogoutEvent event, Emitter<AuthState> emit) async {
    try {
      emit(const AuthLoading());

      final success = await _authRepository.logout();

      if (success) {
        emit(const AuthLoggedOut());
      } else {
        emit(const AuthError(message: 'Failed to logout. Please try again.'));
      }
    } catch (e) {
      AppLogger.error('Logout error', e);
      emit(const AuthError(message: 'Failed to logout. Please try again.'));
    }
  }
}
