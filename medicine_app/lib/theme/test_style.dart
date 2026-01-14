import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:medicine_app/theme/colors.dart';

class AppTextStyles {
  static const String fontFamily = 'Poppins';

  // Headings
  static  TextStyle headingLarge = TextStyle(
    fontSize: 22.sp,
    fontWeight: FontWeight.bold,
    color: AppColors.white,
    fontFamily: fontFamily,
  );

  static TextStyle headingMedium = TextStyle(
    fontSize: 18.sp,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    fontFamily: fontFamily,
  );

  // Body
  static  TextStyle bodyPrimary = TextStyle(
    fontSize: 18.sp,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
    fontFamily: fontFamily,
  );

  static  TextStyle bodySecondary = TextStyle(
    fontSize: 16.sp,
    fontWeight: FontWeight.normal,
    color: AppColors.textSecondary,
    fontFamily: fontFamily,
  );

  // Small / Hint
  static TextStyle hint = TextStyle(
    fontSize: 12.sp,
    color: AppColors.textHint,
    fontFamily: fontFamily,
  );

  // Button
  static TextStyle buttonText = TextStyle(
    fontSize: 16.sp,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    fontFamily: fontFamily,
  );
}
