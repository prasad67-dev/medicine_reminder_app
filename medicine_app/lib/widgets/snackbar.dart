import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:medicine_app/theme/colors.dart';

class AppSnackBar {
  /// ✅ Success Snackbar
  static void success(
    String message, {
    String title = "Success",
  }) {
    Get.snackbar(
      title,
      message,
      backgroundColor: AppColors.success,
      colorText: AppColors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      icon: const Icon(
        Icons.check_circle,
        color: AppColors.white,
      ),
      duration: const Duration(seconds: 2),
    );
  }

  /// ❌ Error Snackbar
  static void error(
    String message, {
    String title = "Error",
  }) {
    Get.snackbar(
      title,
      message,
      backgroundColor: AppColors.error,
      colorText: AppColors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      icon: const Icon(
        Icons.error,
        color: AppColors.white,
      ),
      duration: const Duration(seconds: 3),
    );
  }

  /// ⚠ Warning Snackbar
  static void warning(
    String message, {
    String title = "Warning",
  }) {
    Get.snackbar(
      title,
      message,
      backgroundColor: AppColors.accentOrange,
      colorText: AppColors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      icon: const Icon(
        Icons.warning,
        color: AppColors.white,
      ),
      duration: const Duration(seconds: 3),
    );
  }

  /// ℹ Info Snackbar
  static void info(
    String message, {
    String title = "Info",
  }) {
    Get.snackbar(
      title,
      message,
      backgroundColor: AppColors.primaryTeal,
      colorText: AppColors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      icon: const Icon(
        Icons.info,
        color: AppColors.white,
      ),
      duration: const Duration(seconds: 2),
    );
  }
}
