import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:page_transition/page_transition.dart';
import 'package:zkutz_barber/core/themes/app_colors.dart';
import 'package:zkutz_barber/core/themes/font_styles.dart';
import 'package:zkutz_barber/core/widgets/custom_text_button.dart';
import 'package:zkutz_barber/core/widgets/custom_textfield.dart';
import 'package:zkutz_barber/core/widgets/phone_number_input.dart';
import 'package:zkutz_barber/core/widgets/country_code_selector.dart';
import 'package:zkutz_barber/modules/auth/presentation/bloc/auth_bloc.dart';
import 'package:zkutz_barber/modules/auth/presentation/pages/otp_verification_page.dart';
import 'package:zkutz_barber/modules/auth/presentation/pages/enhanced_signup_page.dart';
import 'package:zkutz_barber/config/logger.dart';

class EnhancedLoginPage extends StatefulWidget {
  const EnhancedLoginPage({super.key});

  @override
  State<EnhancedLoginPage> createState() => _EnhancedLoginPageState();
}

class _EnhancedLoginPageState extends State<EnhancedLoginPage> {
  final TextEditingController _usernameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isEmail = true;
  Country _selectedCountry = const Country(
    name: 'India',
    code: '+91',
    flag: '🇮🇳',
  );

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  void _sendOtp() {
    if (_formKey.currentState!.validate()) {
      final username =
          _isEmail
              ? _usernameController.text.trim()
              : '${_selectedCountry.code}${_usernameController.text.trim()}';

      AppLogger.info('🚀 Sending OTP for username: $username');
      context.read<AuthBloc>().add(AuthLoginStep1Event(username: username));
    } else {
      AppLogger.error('❌ Form validation failed in _sendOtp');
    }
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email);
  }

  bool _isValidMobile(String mobile) {
    // Validate mobile number without country code (user input only)
    return RegExp(r'^[1-9]\d{8,14}$').hasMatch(mobile);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          AppLogger.info(
            '🔄 Auth state changed in enhanced login page: ${state.runtimeType}',
          );

          if (state is AuthError) {
            AppLogger.error(
              '🚨 AuthError received in enhanced login page: ${state.message}',
            );
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.rejected,
                action:
                    (state.message.toLowerCase().contains('not found') ||
                            state.message.toLowerCase().contains(
                              'does not exist',
                            ) ||
                            state.message.toLowerCase().contains('user not') ||
                            state.message.toLowerCase().contains(
                              'failed to send',
                            ) ||
                            state.message.toLowerCase().contains(
                              'otp failed',
                            ) ||
                            state.message.toLowerCase().contains('send otp'))
                        ? SnackBarAction(
                          label: 'Sign Up',
                          onPressed: () {
                            Navigator.push(
                              context,
                              PageTransition(
                                type: PageTransitionType.rightToLeft,
                                child: const EnhancedSignupPage(),
                              ),
                            );
                          },
                        )
                        : null,
              ),
            );
          } else if (state is AuthOtpSent) {
            AppLogger.info(
              '📨 AuthOtpSent received in enhanced login page, showing success message and navigating to OTP page...',
            );
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.completed,
                duration: const Duration(seconds: 2),
              ),
            );

            // Navigate to OTP verification page and remove all previous routes
            Future.delayed(const Duration(milliseconds: 500), () {
              Navigator.push(
                context,
                PageTransition(
                  type: PageTransitionType.rightToLeft,
                  child: OtpVerificationPage(
                    username: state.username,
                    isEmail: state.isEmail,
                  ),
                ),
              );
            });
          }
        },
        child: Stack(
          children: [
            Positioned(
              right: 0,
              top: 0,
              child: ShaderMask(
                shaderCallback: (Rect bounds) {
                  return RadialGradient(
                    center: Alignment.centerRight,
                    radius: 3,
                    colors: [
                      Colors.white,
                      Colors.transparent,
                      Colors.transparent,
                    ],
                    stops: [0.0, 0.3, 0.7],
                  ).createShader(bounds);
                },
                blendMode: BlendMode.dstIn,
                child: Image.asset(
                  "assets/images/barber.jpg",
                  width: MediaQuery.of(context).size.width * 0.6,
                ),
              ),
            ),
            SafeArea(
              minimum: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 20.h),
                      Text("ZKUTZ", style: titleStyle),
                      SizedBox(height: 16.h),
                      Text("Welcome Back Merchant!", style: mediumStyle),
                      Text(
                        "Enter your email or mobile number to receive OTP",
                        style: smallStyle,
                      ),
                      SizedBox(height: 40.h),

                      // Email/Mobile toggle
                      Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _isEmail = true),
                              child: Container(
                                padding: EdgeInsets.symmetric(vertical: 12.h),
                                decoration: BoxDecoration(
                                  color:
                                      _isEmail
                                          ? AppColors.white.withValues(
                                            alpha: 0.1,
                                          )
                                          : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color:
                                        _isEmail
                                            ? AppColors.white
                                            : AppColors.greyBorder,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    "Email",
                                    style: normalTitleStyle.copyWith(
                                      color:
                                          _isEmail
                                              ? AppColors.white
                                              : AppColors.greyTextColor,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _isEmail = false),
                              child: Container(
                                padding: EdgeInsets.symmetric(vertical: 12.h),
                                decoration: BoxDecoration(
                                  color:
                                      !_isEmail
                                          ? AppColors.white.withValues(
                                            alpha: 0.1,
                                          )
                                          : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color:
                                        !_isEmail
                                            ? AppColors.white
                                            : AppColors.greyBorder,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    "Mobile",
                                    style: normalTitleStyle.copyWith(
                                      color:
                                          !_isEmail
                                              ? AppColors.white
                                              : AppColors.greyTextColor,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 20.h),
                      Text(
                        _isEmail ? "Email" : "Mobile Number",
                        style: normalTitleStyle,
                      ),
                      SizedBox(height: 10.h),
                      _isEmail
                          ? CustomTextfield(
                            hint: "Enter your email",
                            controller: _usernameController,
                            keyboardType: TextInputType.emailAddress,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your email';
                              }
                              if (!_isValidEmail(value)) {
                                return 'Please enter a valid email';
                              }
                              return null;
                            },
                          )
                          : PhoneNumberInput(
                            controller: _usernameController,
                            hint: "Enter mobile number",
                            initialCountry: _selectedCountry,
                            onCountryChanged: (country) {
                              setState(() {
                                _selectedCountry = country;
                              });
                            },
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your mobile number';
                              }
                              if (!_isValidMobile(value)) {
                                return 'Please enter a valid mobile number';
                              }
                              return null;
                            },
                          ),

                      SizedBox(height: 30.h),
                      BlocBuilder<AuthBloc, AuthState>(
                        builder: (context, state) {
                          final isSendingOtp = state is AuthSendingOtp;
                          return CustomTextButton(
                            title: isSendingOtp ? "Sending OTP..." : "Send OTP",
                            onPressed: isSendingOtp ? null : _sendOtp,
                          );
                        },
                      ),

                      SizedBox(height: 30.h),
                      Center(
                        child: Column(
                          children: [
                            Text(
                              "OR",
                              style: smallStyle.copyWith(
                                color: AppColors.greyTextColor,
                              ),
                            ),
                            // SizedBox(height: 20.h),

                            // // Social login buttons
                            // Row(
                            //   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            //   children: [
                            //     _buildSocialButton(
                            //       "assets/icons/google.svg",
                            //       "Google",
                            //     ),
                            //     _buildSocialButton(
                            //       "assets/icons/apple.svg",
                            //       "Apple",
                            //     ),
                            //   ],
                            // ),
                          ],
                        ),
                      ),

                      SizedBox(height: 40.h),
                      Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Don't have an account? ",
                              style: smallStyle.copyWith(
                                color: AppColors.greyTextColor,
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  PageTransition(
                                    type: PageTransitionType.rightToLeft,
                                    child: const EnhancedSignupPage(),
                                  ),
                                );
                              },
                              child: Text(
                                "Sign Up",
                                style: smallStyle.copyWith(
                                  color: AppColors.white,
                                  fontWeight: FontWeight.w600,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
