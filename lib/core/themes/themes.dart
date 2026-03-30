import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zkutz_customer/core/themes/app_colors.dart';


final ThemeData appTheme = ThemeData(
  brightness: Brightness.light,
  primaryColor: AppColors.white,

  scaffoldBackgroundColor: AppColors.primary,
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: AppColors.textFieldGrey,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide.none,
    ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.white,
      foregroundColor: AppColors.primary,
      textStyle: const TextStyle(fontWeight: FontWeight.bold),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  ),
  colorScheme: ColorScheme.light(
    primary: AppColors.primary,
    secondary: AppColors.primary,
  ),
  textTheme: GoogleFonts.urbanistTextTheme(
    
    ).apply(
      bodyColor: Colors.white,
      displayColor: Colors.white,
    ),
);
