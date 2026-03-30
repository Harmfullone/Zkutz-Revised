import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:page_transition/page_transition.dart';
import 'package:zkutz_barber/core/themes/app_colors.dart';
import 'package:zkutz_barber/core/themes/font_styles.dart';
import 'package:zkutz_barber/core/widgets/custom_text_button.dart';
import 'package:zkutz_barber/core/widgets/custom_textfield.dart';
import 'package:zkutz_barber/modules/auth/presentation/bloc/auth_bloc.dart';
import 'package:zkutz_barber/modules/auth/presentation/pages/enhanced_login_page.dart';

class MobileVerificationPage extends StatefulWidget {
  final String mobileNumber;
  final bool isFromRegistration;

  const MobileVerificationPage({
    super.key,
    required this.mobileNumber,
    this.isFromRegistration = false,
  });

  @override
  State<MobileVerificationPage> createState() => _MobileVerificationPageState();
}

class _MobileVerificationPageState extends State<MobileVerificationPage> {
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
      AuthGenerateMobileOtpEvent(mobileNumber: widget.mobileNumber),
    );
  }

  void _verifyOtp() {
    if (_formKey.currentState!.validate()) {
      context.read<AuthBloc>().add(
        AuthVerifyMobileEvent(
          mobileNumber: widget.mobileNumber,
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
      // Prevent going back during registration
      onWillPop: () async => !widget.isFromRegistration,
      child: Scaffold(
        backgroundColor: AppColors.primary,
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          elevation: 0,
          // Hide back button during registration
          automaticallyImplyLeading: !widget.isFromRegistration,
          title: Text(
            "Verify Mobile",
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
            } else if (state is AuthMobileVerified) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    "${state.message} Registration completed successfully!",
                  ),
                  backgroundColor: AppColors.completed,
                  duration: const Duration(seconds: 3),
                ),
              );

              // Navigate to login page after successful registration
              Future.delayed(const Duration(seconds: 2), () {
                Navigator.pushAndRemoveUntil(
                  context,
                  PageTransition(
                    type: PageTransitionType.leftToRight,
                    child: const EnhancedLoginPage(),
                  ),
                  (route) => false,
                );
              });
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
                  Text("Mobile Verification", style: titleStyle),
                  SizedBox(height: 16.h),
                  Text(
                    "We've sent a verification code to:",
                    style: normalTitleStyle,
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    widget.mobileNumber,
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
                        color: AppColors.completed.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.completed),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_circle_outline,
                            color: AppColors.completed,
                            size: 20.w,
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Text(
                              "This is the final step! After mobile verification, your account will be ready to use.",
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
