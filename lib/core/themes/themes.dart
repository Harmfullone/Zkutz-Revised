import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color primary = Color(0xFF0E0D0D); // Main color
  static const Color white = Color(0xFFFFFFFF); // Button & minor white
  static const Color whiteGrey = Color(0xFFFFFEFD); // White grey in text field
  static const Color textFieldGrey = Color(0xFF201F1F);
  static const Color primaryBottomsheetColor = Color(0xFF1C1C1E); // Black text
  static const Color customCardBackgroundColor = Color(
    0xFF201F1F,
  ); // Card background

  static const Color greyTextColor = Color(
    0xFF8F8F8F,
  ); // Grey text in text field

  static Color greyBorder = Color(
    0xffFFFFFF,
  ).withValues(alpha: 0.12); // White grey in text field

  static const Color completed = Color(0xFF9DFF62);
  static const Color rejected = Color(0xFFF36D6D);
  static const Color upcoming = Color(0xFFFFE350);
}

final ThemeData appTheme = ThemeData(
  brightness: Brightness.light,
  primaryColor: AppColors.primary,
  scaffoldBackgroundColor: AppColors.white,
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
  textTheme: GoogleFonts.urbanistTextTheme(),
);
