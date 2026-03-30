// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:google_fonts/google_fonts.dart';

// FontWeight safeFontWeight(FontWeight weight) {
//   // Only allow weights that are commonly available in Urbanist
//   switch (weight) {
//     case FontWeight.w100:
//     case FontWeight.w200:
//     case FontWeight.w300:
//       return FontWeight.w400;
//     case FontWeight.w400:
//       return FontWeight.w400;
//     case FontWeight.w500:
//       return FontWeight.w500;
//     case FontWeight.w600:
//       return FontWeight.w600;
//     case FontWeight.w700:
//       return FontWeight.w700;
//     case FontWeight.w800:
//     case FontWeight.w900:
//       return FontWeight.w700;
//     default:
//       return FontWeight.w400;
//   }
// }

// const Color textColor = Color(0xffffffff);
// const Color backgroundColor = Color(0xff000000);

// const textFieldColor = Color(0xff201F1F);

// TextStyle titleStyle = GoogleFonts.urbanist(
//   color: textColor,
//   fontSize: _safeSp(28),
//   fontWeight: safeFontWeight(FontWeight.bold),
// );

// TextStyle mediumStyle = GoogleFonts.urbanist(
//   color: textColor,
//   fontSize: _safeSp(24),
//   fontWeight: safeFontWeight(FontWeight.w600),
// );

// TextStyle normalTitleStyle = GoogleFonts.urbanist(
//   color: textColor,
//   fontSize: _safeSp(14),
//   fontWeight: safeFontWeight(FontWeight.w500),
// );

// TextStyle normalTextStyle = GoogleFonts.urbanist(
//   color: textColor,
//   fontSize: _safeSp(16),
//   fontWeight: safeFontWeight(FontWeight.w400),
// );

// TextStyle smallStyle = GoogleFonts.urbanist(
//   color: textColor,
//   fontSize: _safeSp(12),
//   fontWeight: safeFontWeight(FontWeight.w400),
// );

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

FontWeight safeFontWeight(FontWeight weight) {
  // Only allow weights that are commonly available in Urbanist
  switch (weight) {
    case FontWeight.w100:
    case FontWeight.w200:
    case FontWeight.w300:
      return FontWeight.w400;
    case FontWeight.w400:
      return FontWeight.w400;
    case FontWeight.w500:
      return FontWeight.w500;
    case FontWeight.w600:
      return FontWeight.w600;
    case FontWeight.w700:
      return FontWeight.w700;
    case FontWeight.w800:
    case FontWeight.w900:
      return FontWeight.w700;
    default:
      return FontWeight.w400;
  }
}

const Color textColor = Color(0xffffffff);
const Color backgroundColor = Color(0xff000000);

const textFieldColor = Color(0xff201F1F);

TextStyle titleStyle = GoogleFonts.urbanist(
  color: textColor,
  fontSize: 28.sp,
  fontWeight: safeFontWeight(FontWeight.bold),
);

TextStyle mediumStyle = GoogleFonts.urbanist(
  color: textColor,
  fontSize: 24.sp,
  fontWeight: safeFontWeight(FontWeight.w600),
);

TextStyle normalTitleStyle = GoogleFonts.urbanist(
  color: textColor,
  fontSize: 14.sp,
  fontWeight: safeFontWeight(FontWeight.w500),
);

TextStyle normalTextStyle = GoogleFonts.urbanist(
  color: textColor,
  fontSize: 16.sp,
  fontWeight: safeFontWeight(FontWeight.w400),
);

TextStyle smallStyle = GoogleFonts.urbanist(
  color: textColor,
  fontSize: 12.sp,
  fontWeight: safeFontWeight(FontWeight.w400),
);
