import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../constants/app_constants.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  final double fontSize;

  const StatusBadge({
    super.key,
    required this.status,
    this.fontSize = 12,
  });

  Color get _color {
    switch (status.toLowerCase()) {
      case 'requested':
        return AppColors.warning;
      case 'confirmed':
        return Colors.blue;
      case 'in_progress':
        return AppColors.accent;
      case 'awaiting_confirmation':
        return Colors.indigo;
      case 'completed':
        return AppColors.success;
      case 'rejected':
      case 'cancelled':
      case 'blocked':
        return AppColors.error;
      case 'pending_verification':
        return AppColors.warning;
      case 'verified':
        return AppColors.success;
      case 'open':
        return AppColors.warning;
      case 'resolved':
        return AppColors.success;
      case 'dismissed':
        return AppColors.textMuted;
      case 'online':
        return AppColors.success;
      case 'offline':
        return AppColors.textMuted;
      default:
        return AppColors.textSecondary;
    }
  }

  String get _label {
    return status.replaceAll('_', ' ').split(' ').map((w) => w.isNotEmpty ? '${w[0].toUpperCase()}${w.substring(1)}' : '').join(' ');
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppConstants.radiusPill),
        border: Border.all(color: _color.withValues(alpha: 0.3)),
      ),
      child: Text(
        _label,
        style: TextStyle(
          color: _color,
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
