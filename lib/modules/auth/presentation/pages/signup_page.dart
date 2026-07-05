// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:page_transition/page_transition.dart';
// import 'package:zkutz_customer/core/themes/app_colors.dart';
// import 'package:zkutz_customer/core/themes/font_styles.dart';
// import 'package:zkutz_customer/modules/auth/presentation/pages/login_page.dart';
// import 'package:zkutz_customer/core/widgets/custom_button.dart';
// import 'package:zkutz_customer/core/widgets/custom_textfield.dart';
// import 'package:zkutz_customer/modules/home/presentation/main_navigation_screen.dart';

// class SignupPage extends StatefulWidget {
//   const SignupPage({super.key});

//   @override
//   State<SignupPage> createState() => _SignupPageState();
// }

// class _SignupPageState extends State<SignupPage> {
//   final TextEditingController _emailController = TextEditingController();
//   final TextEditingController _passwordController = TextEditingController();
//   final TextEditingController _confirmPasswordController =
//       TextEditingController();
//   @override
//   void dispose() {
//     _emailController.dispose();
//     _passwordController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.primary,

//       body: Stack(
//         children: [
//           Positioned(
//             right: 0,
//             top: 0,
//             child: ShaderMask(
//               shaderCallback: (Rect bounds) {
//                 return RadialGradient(
//                   center: Alignment
//                       .centerRight, // Center the gradient on the left side
//                   radius: 3, // End at right
//                   colors: [
//                     Colors.white, // Transparent at center (left side)
//                     Colors
//                         .transparent, // Keep transparent for smooth transition
//                     Colors
//                         .transparent, // Visible on the outer edge (right side)
//                   ],
//                   stops: [
//                     0.0,
//                     0.3,
//                     0.7,
//                   ], // Fade starts immediately and becomes visible at 30%
//                 ).createShader(bounds);
//               },
//               blendMode: BlendMode.dstIn,
//               child: Image.asset(
//                 "assets/images/barber.jpg",
//                 width: MediaQuery.of(context).size.width * 0.6,
//               ),
//             ),
//           ),
//           Center(
//             child: SafeArea(
//               minimum: const EdgeInsets.all(16.0),
//               child: SingleChildScrollView(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     SizedBox(height: 16.h),

//                     Text("ZKUTZ", style: titleStyle),
//                     SizedBox(height: 16.h),
//                     Text("Welcome !", style: mediumStyle),

//                     Text("Create your account", style: smallStyle),

//                     SizedBox(height: 40.h),
//                     Text("Email", style: smallStyle),
//                     SizedBox(height: 10.h),
//                     CustomTextfield(
//                       hint: "Email",
//                       controller: _emailController,
//                     ),

//                     SizedBox(height: 20.h),
//                     Text("Password", style: smallStyle),
//                     SizedBox(height: 10.h),
//                     CustomTextfield(
//                       hint: "Password",
//                       controller: _passwordController,
//                       isPassword: true,
//                     ),
//                     SizedBox(height: 20.h),
//                     Text("Confirm Password", style: smallStyle),
//                     SizedBox(height: 10.h),
//                     CustomTextfield(
//                       hint: "Confirm Password",
//                       controller: _confirmPasswordController,
//                       isPassword: true,
//                     ),

//                     SizedBox(height: 20.h),

//                     Center(
//                       child: CustomButton(
//                         onPressed: () {
//                           Navigator.push(
//                             context,
//                             PageTransition(
//                               type: PageTransitionType.fade,
//                               child: MainNavigationScreen(),
//                             ),
//                           );
//                         },
//                         backgroundColor: AppColors.white,
//                         textColor: AppColors.primary,
//                         child: Text(
//                           "Sign Up",
//                           style: mediumStyle.copyWith(
//                             fontSize: 14.sp,
//                             color: Colors.black,
//                             fontWeight: FontWeight.w800,
//                           ),
//                         ),
//                       ),
//                     ),

//                     SizedBox(height: 20.h),

//                     SizedBox(height: 20.h),

//                     Row(
//                       children: [
//                         Expanded(
//                           child: Divider(color: Colors.white, thickness: 1),
//                         ),
//                         Padding(
//                           padding: EdgeInsets.symmetric(horizontal: 8.0),
//                           child: Text("Or Access Quickly", style: smallStyle),
//                         ),
//                         Expanded(
//                           child: Divider(color: Colors.white, thickness: 1),
//                         ),
//                       ],
//                     ),

//                     SizedBox(height: 20.h),

//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         GestureDetector(
//                           child: Container(
//                             decoration: BoxDecoration(
//                               shape: BoxShape.circle,
//                               border: Border.all(
//                                 color: Colors.white,
//                                 width: 0.5,
//                               ),
//                             ),

//                             child: CircleAvatar(
//                               radius: 22.r,
//                               backgroundColor: Colors.transparent,
//                               child: SvgPicture.asset(
//                                 "assets/icons/google.svg",
//                               ),
//                             ),
//                           ),
//                         ),
//                         SizedBox(width: 20.w),
//                         GestureDetector(
//                           child: Container(
//                             decoration: BoxDecoration(
//                               shape: BoxShape.circle,
//                               border: Border.all(
//                                 color: Colors.white,
//                                 width: 0.5,
//                               ),
//                             ),
//                             child: CircleAvatar(
//                               radius: 22.r,
//                               backgroundColor: Colors.transparent,
//                               child: SvgPicture.asset("assets/icons/apple.svg"),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),

//                     SizedBox(height: 20.h),

//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Text("Already have an account ?", style: smallStyle),
//                         SizedBox(width: 5.w),
//                         GestureDetector(
//                           onTap: () => Navigator.pushReplacement(
//                             context,
//                             PageTransition(
//                               type: PageTransitionType.fade,
//                               child: LoginPage(),
//                             ),
//                           ),
//                           child: Text(
//                             "Login",
//                             style: smallStyle.copyWith(
//                               decoration: TextDecoration.underline,
//                               decorationColor: Colors.white,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                     SizedBox(height: 10.h),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
