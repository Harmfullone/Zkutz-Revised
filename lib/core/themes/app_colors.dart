import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF0E0D0D); // Main color
  static const Color white = Color(0xFFFFFFFF); // Button & minor white
  static const Color textFieldGrey = Color(0xFF201F1F);
  static const Color customCardBackgroundColor = Color(
    0xFF201F1F,
  ); // Card background
  static const Color conBgColor = Color(0xFFD9D9D9); // Container background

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
