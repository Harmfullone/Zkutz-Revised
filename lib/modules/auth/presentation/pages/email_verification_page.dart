import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:page_transition/page_transition.dart';
import 'package:zkutz_barber/core/themes/app_colors.dart';
import 'package:zkutz_barber/core/themes/font_styles.dart';
import 'package:zkutz_barber/core/widgets/custom_text_button.dart';
import 'package:zkutz_barber/core/widgets/custom_textfield.dart';
import 'package:zkutz_barber/modules/auth/presentation/bloc/auth_bloc.dart';
import 'package:zkutz_barber/modules/auth/presentation/pages/mobile_verification_page.dart';
import 'package:zkutz_barber/modules/auth/presentation/pages/enhanced_login_page.dart';

class EmailVerificationPage extends StatefulWidget {
  final String email;
  final bool isFromRegistration;

  const EmailVerificationPage({
    super.key,
    required this.email,
    this.isFromRegistration = false,
  });

  @override
  State<EmailVerificationPage> createState() => _EmailVerificationPageState();
}

class _EmailVerificationPageState extends State<EmailVerificationPage> {
  final TextEditingController _otpController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    // Automatically send OTP when page loads
    _sendOtp();
  }

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  void _sendOtp() {
    context.read<AuthBloc>().add(
      AuthGenerateEmailOtpEvent(email: widget.email),
    );
  }

  void _verifyOtp() {
    if (_formKey.currentState!.validate()) {
      context.read<AuthBloc>().add(
        AuthVerifyEmailEvent(
          email: widget.email,
          otp: _otpController.text.trim(),
        ),
      );
    }
  }

  void _resendOtp() {
    _otpController.clear();
    _sendOtp();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      // Prevent going back to signup page during registration
      onWillPop: () async => !widget.isFromRegistration,
      child: Scaffold(
        backgroundColor: AppColors.primary,
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          elevation: 0,
          // Hide back button during registration
          automaticallyImplyLeading: !widget.isFromRegistration,
          title: Text(
            "Verify Email",
            style: mediumStyle.copyWith(color: AppColors.white),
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
            } else if (state is AuthEmailVerified) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: AppColors.completed,
                ),
              );

              if (widget.isFromRegistration) {
                // Get user data to navigate to mobile verification
                final user = context.read<AuthBloc>().state;
                if (user is AuthRegistrationSuccess) {
                  Navigator.pushAndRemoveUntil(
                    context,
                    PageTransition(
                      type: PageTransitionType.rightToLeft,
                      child: MobileVerificationPage(
                        mobileNumber: user.user.mobileNumber ?? '',
                        isFromRegistration: true,
                      ),
                    ),
                    (route) => false,
                  );
                } else {
                  // Fallback - try to get mobile from saved user data
                  // For now, navigate to login
                  Navigator.pushAndRemoveUntil(
                    context,
                    PageTransition(
                      type: PageTransitionType.leftToRight,
                      child: const EnhancedLoginPage(),
                    ),
                    (route) => false,
                  );
                }
              } else {
                Navigator.pop(context);
              }
            } else if (state is AuthSuccess) {
              // Handle OTP sent successfully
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
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 20.h),
                  Text("Email Verification", style: titleStyle),
                  SizedBox(height: 16.h),
                  Text(
                    "We've sent a verification code to:",
                    style: normalTitleStyle,
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    widget.email,
                    style: mediumStyle.copyWith(color: AppColors.completed),
                  ),
                  SizedBox(height: 40.h),

                  Text("Enter 6-digit OTP", style: normalTitleStyle),
                  SizedBox(height: 10.h),
                  CustomTextfield(
                    hint: "Enter OTP",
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
                      final isVerifying = state is AuthLoading;
                      final isSendingOtp = state is AuthSendingOtp;
                      return CustomTextButton(
                        title: isVerifying ? "Verifying..." : "Verify OTP",
                        onPressed:
                            (isVerifying || isSendingOtp) ? null : _verifyOtp,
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
                            isSendingOtp ? "Sending OTP..." : "Resend OTP",
                            style: smallStyle.copyWith(
                              color:
                                  isSendingOtp
                                      ? AppColors.greyTextColor
                                      : AppColors.white,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  const Spacer(),
                  if (widget.isFromRegistration) ...[
                    Container(
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: AppColors.white.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.greyBorder),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: AppColors.white,
                            size: 20.w,
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Text(
                              "After email verification, you'll need to verify your mobile number too.",
                              style: smallStyle.copyWith(
                                color: AppColors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 20.h),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
