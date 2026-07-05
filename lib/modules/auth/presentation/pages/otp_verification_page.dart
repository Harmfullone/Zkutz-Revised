import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:zkutz_customer/core/themes/app_colors.dart';
import 'package:zkutz_customer/core/themes/font_styles.dart';
import 'package:zkutz_customer/core/widgets/custom_text_button.dart';
import 'package:zkutz_customer/core/widgets/custom_textfield.dart';
import 'package:zkutz_customer/modules/auth/presentation/bloc/auth_bloc.dart';
import 'package:zkutz_customer/config/logger.dart';
import 'package:zkutz_customer/modules/home/presentation/main_navigation_screen.dart';

class OtpVerificationPage extends StatefulWidget {
  final String username;
  final bool isEmail;

  const OtpVerificationPage({
    super.key,
    required this.username,
    required this.isEmail,
  });

  @override
  State<OtpVerificationPage> createState() => _OtpVerificationPageState();
}

class _OtpVerificationPageState extends State<OtpVerificationPage> {
  final TextEditingController _otpController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  void _verifyOtp() {
    if (_formKey.currentState!.validate()) {
      context.read<AuthBloc>().add(
        AuthLoginStep2Event(
          username: widget.username,
          otpValue: _otpController.text.trim(),
          isLoginMethodEmail: widget.isEmail,
        ),
      );
    }
  }

  void _resendOtp() {
    context.read<AuthBloc>().add(
      AuthLoginStep1Event(username: widget.username),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.rejected,
              ),
            );
          } else if (state is AuthOnboardingRequired) {
            // ✅ Navigate to onboarding
            AppLogger.info(
              '🎯 Onboarding required – navigating from home screen',
            );
            // Navigate to home screen directly
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
              (route) => false,
            );
            //Navigator.popUntil(context, (route) => route.isFirst);
          } else if (state is AuthLoggedIn) {
            AppLogger.info(
              '🎉 AuthLoggedIn state received in OTP page, navigating to dashboard...',
            );
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Login successful! Welcome ${state.user.email}'),
                backgroundColor: AppColors.completed,
                duration: const Duration(seconds: 1),
              ),
            );
            // Navigate to MainNavigationScreen and remove all previous routes
            Future.delayed(const Duration(milliseconds: 500), () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (context) => const MainNavigationScreen(),
                ),
                (route) => false,
              );
            });
          } else if (state is AuthOtpSent) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.completed,
              ),
            );
          }
        },
        child: SafeArea(
          minimum: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 20.h),
                  Text("Verify OTP", style: titleStyle),
                  SizedBox(height: 16.h),
                  Text(
                    "Enter the OTP sent to ${widget.isEmail ? 'your email' : 'your mobile'}:",
                    style: normalTitleStyle,
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    widget.username,
                    style: mediumStyle.copyWith(color: AppColors.completed),
                  ),
                  SizedBox(height: 40.h),
                  Text("OTP", style: normalTitleStyle),
                  SizedBox(height: 10.h),
                  CustomTextfield(
                    hint: "Enter 6-digit OTP",
                    controller: _otpController,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter OTP';
                      }
                      if (value.length != 6) {
                        return 'OTP must be 6 digits';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 20.h),
                  BlocBuilder<AuthBloc, AuthState>(
                    builder: (context, state) {
                      final isLoading = state is AuthLoading;
                      return CustomTextButton(
                        title: isLoading ? "Verifying..." : "Verify OTP",
                        onPressed: isLoading ? null : _verifyOtp,
                      );
                    },
                  ),
                  SizedBox(height: 20.h),
                  BlocBuilder<AuthBloc, AuthState>(
                    builder: (context, state) {
                      final isSendingOtp = state is AuthSendingOtp;
                      return Center(
                        child: TextButton(
                          onPressed: isSendingOtp ? null : _resendOtp,
                          child: Text(
                            isSendingOtp
                                ? "Sending OTP..."
                                : "Didn't receive OTP? Resend",
                            style: smallStyle.copyWith(
                              color: isSendingOtp
                                  ? AppColors.greyTextColor
                                  : AppColors.white,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
