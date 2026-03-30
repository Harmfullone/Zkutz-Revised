import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:page_transition/page_transition.dart';
import 'package:zkutz_customer/core/themes/app_colors.dart';
import 'package:zkutz_customer/core/themes/font_styles.dart';
import 'package:zkutz_customer/core/widgets/custom_text_button.dart';
import 'package:zkutz_customer/core/widgets/custom_textfield.dart';
import 'package:zkutz_customer/core/widgets/phone_number_input.dart';
import 'package:zkutz_customer/modules/auth/presentation/bloc/auth_bloc.dart';
import 'package:zkutz_customer/modules/auth/presentation/pages/enhanced_login_page.dart';
import 'package:zkutz_customer/modules/auth/presentation/pages/email_verification_page.dart';

class EnhancedSignupPage extends StatefulWidget {
  const EnhancedSignupPage({super.key});

  @override
  State<EnhancedSignupPage> createState() => _EnhancedSignupPageState();
}

class _EnhancedSignupPageState extends State<EnhancedSignupPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final GlobalKey<PhoneNumberInputState> _phoneInputKey =
      GlobalKey<PhoneNumberInputState>();

  @override
  void dispose() {
    _emailController.dispose();
    _mobileController.dispose();
    super.dispose();
  }

  // void _register() {
  //   if (_formKey.currentState!.validate()) {
  //     context.read<AuthBloc>().add(
  //       AuthRegisterEvent(
  //         email: _emailController.text.trim(),
  //         mobileNumber: _mobileController.text.trim(),
  //       ),
  //     );
  //   }
  // }

  void _register() {
    if (_formKey.currentState!.validate()) {
      final fullMobile =
          _phoneInputKey.currentState?.getFullPhoneNumber() ?? '';
      if (fullMobile.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Please select a country code and enter your mobile number',
            ),
          ),
        );
        return;
      }
      context.read<AuthBloc>().add(
        AuthRegisterEvent(
          email: _emailController.text.trim(),
          mobileNumber: fullMobile, // ✅ now includes +91 etc.
        ),
      );
    }
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email);
  }

  bool _isValidMobile(String mobile) {
    return RegExp(r'^\+[1-9]\d{1,14}$').hasMatch(mobile);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.rejected,
              ),
            );
          } else if (state is AuthRegistrationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.completed,
              ),
            );
            // Navigate to email verification page
            Navigator.push(
              context,
              PageTransition(
                type: PageTransitionType.rightToLeft,
                child: EmailVerificationPage(
                  email: state.user.email,
                  isFromRegistration: true,
                ),
              ),
            );
          } else if (state is AuthRegistered) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.completed,
              ),
            );
            // Navigate to email verification page with email from form
            Navigator.push(
              context,
              PageTransition(
                type: PageTransitionType.rightToLeft,
                child: EmailVerificationPage(
                  email: _emailController.text.trim(),
                  isFromRegistration: true,
                ),
              ),
            );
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
                      Text("Welcome!", style: mediumStyle),
                      Text(
                        "Create your account to get started",
                        style: smallStyle,
                      ),

                      SizedBox(height: 40.h),
                      Text("Email", style: normalTitleStyle),
                      SizedBox(height: 10.h),
                      CustomTextfield(
                        hint: "Enter your email",
                        controller: _emailController,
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
                      ),

                      SizedBox(height: 20.h),
                      Text("Mobile Number", style: normalTitleStyle),
                      SizedBox(height: 10.h),
                      PhoneNumberInput(
                        key: _phoneInputKey,
                        controller: _mobileController,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter your mobile number';
                          }
                          if (value.trim().length < 8) {
                            return 'Mobile number must be at least 8 digits';
                          }
                          return null;
                        },
                      ),

                      SizedBox(height: 30.h),
                      BlocBuilder<AuthBloc, AuthState>(
                        builder: (context, state) {
                          final isLoading = state is AuthLoading;
                          return CustomTextButton(
                            title: isLoading
                                ? "Creating Account..."
                                : "Sign Up",
                            onPressed: isLoading ? null : _register,
                          );
                        },
                      ),

                      SizedBox(height: 30.h),
                      Center(
                        // child: Column(
                        //   children: [
                        //     Text(
                        //       "OR",
                        //       style: smallStyle.copyWith(
                        //         color: AppColors.greyTextColor,
                        //       ),
                        //     ),
                        //     SizedBox(height: 20.h),

                        //     // Social login buttons
                        //     // Row(
                        //     //   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        //     //   children: [
                        //     //     _buildSocialButton(
                        //     //       "assets/icons/google.svg",
                        //     //       "Google",
                        //     //     ),
                        //     //     _buildSocialButton(
                        //     //       "assets/icons/apple.svg",
                        //     //       "Apple",
                        //     //     ),
                        //     //   ],
                        //     // ),
                        //   ],
                        // ),
                      ),

                      SizedBox(height: 40.h),
                      Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Already have an account? ",
                              style: smallStyle.copyWith(
                                color: AppColors.greyTextColor,
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                Navigator.pushReplacement(
                                  context,
                                  PageTransition(
                                    type: PageTransitionType.leftToRight,
                                    child: const EnhancedLoginPage(),
                                  ),
                                );
                              },
                              child: Text(
                                "Log In",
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
                      SizedBox(height: 20.h),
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

  Widget _buildSocialButton(String iconPath, String label) {
    return GestureDetector(
      onTap: () {
        // TODO: Implement social login
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$label login coming soon!'),
            backgroundColor: AppColors.upcoming,
          ),
        );
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: AppColors.textFieldGrey,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: AppColors.greyBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(iconPath, width: 20.w, height: 20.h),
            SizedBox(width: 8.w),
            Text(label, style: normalTitleStyle.copyWith(fontSize: 12.sp)),
          ],
        ),
      ),
    );
  }
}
