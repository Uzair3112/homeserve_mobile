import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../theme/app_colors.dart';
import '../constants/app_constants.dart';
import 'status_badge.dart';

class BookingCard extends StatelessWidget {
  final String bookingId;
  final String service;
  final String providerName;
  final String? providerPhoto;
  final String status;
  final DateTime scheduledAt;
  final double visitFee;
  final double? workFee;
  final double? totalFee;
  final VoidCallback? onTap;

  const BookingCard({
    super.key,
    required this.bookingId,
    required this.service,
    required this.providerName,
    this.providerPhoto,
    required this.status,
    required this.scheduledAt,
    required this.visitFee,
    this.workFee,
    this.totalFee,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final formattedDate = '${scheduledAt.day}/${scheduledAt.month}/${scheduledAt.year}';
    final formattedTime = '${scheduledAt.hour.toString().padLeft(2, '0')}:${scheduledAt.minute.toString().padLeft(2, '0')}';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppConstants.spacingLg),
        decoration: BoxDecoration(
          color: AppColors.bgSecondary,
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '#$bookingId',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                    fontFamily: 'monospace',
                  ),
                ),
                StatusBadge(status: status),
              ],
            ),
            const SizedBox(height: AppConstants.spacingMd),
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.bgTertiary,
                  backgroundImage: providerPhoto != null ? NetworkImage(providerPhoto!) : null,
                  child: providerPhoto == null
                      ? const Icon(LucideIcons.user, color: AppColors.textMuted, size: 20)
                      : null,
                ),
                const SizedBox(width: AppConstants.spacingMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        providerName,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        service,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spacingMd),
            Row(
              children: [
                _infoRow(LucideIcons.calendar, formattedDate),
                const SizedBox(width: AppConstants.spacingLg),
                _infoRow(LucideIcons.clock, formattedTime),
              ],
            ),
            const Divider(color: AppColors.border, height: AppConstants.spacingXl),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Visit fee: Rs. ${visitFee.toStringAsFixed(0)}',
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                ),
                if (totalFee != null)
                  Text(
                    'Total: Rs. ${totalFee!.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: AppColors.accent,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                if (workFee != null && totalFee == null)
                  Text(
                    'Work fee: Rs. ${workFee!.toStringAsFixed(0)}',
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.textMuted),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
      ],
    );
  }
}
