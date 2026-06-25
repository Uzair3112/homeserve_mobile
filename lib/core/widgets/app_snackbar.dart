import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../constants/app_constants.dart';

enum SnackbarType { success, error, warning, info }

class AppSnackbar {
  static void show(BuildContext context, String message, {SnackbarType type = SnackbarType.info}) {
    final colors = switch (type) {
      SnackbarType.success => AppColors.success,
      SnackbarType.error => AppColors.error,
      SnackbarType.warning => AppColors.warning,
      SnackbarType.info => AppColors.accent,
    };

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
        ),
        backgroundColor: colors,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusSm),
        ),
        margin: const EdgeInsets.all(AppConstants.spacingLg),
        duration: const Duration(seconds: 3),
      ),
    );
  }
}
