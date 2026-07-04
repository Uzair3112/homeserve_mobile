import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../services/firestore/data_providers.dart';
import '../../../../services/firestore/data_service.dart';
import '../../../auth/providers/auth_provider.dart';

class RequestsScreen extends ConsumerWidget {
  const RequestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allBookings = ref.watch(providerBookingsMapProvider).valueOrNull ?? [];

    final requests = allBookings
        .where((b) => b['status'] == 'requested')
        .toList()
      ..sort((a, b) => (b['scheduledAt'] as DateTime).compareTo(a['scheduledAt'] as DateTime));

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft),
          onPressed: () => context.pop(),
        ),
        title: const Text('Incoming Requests'),
      ),
      body: requests.isEmpty
          ? const EmptyState(
              icon: LucideIcons.inbox,
              title: 'No Pending Requests',
              description: 'When customers request your service, they will appear here.',
            )
          : ListView(
              padding: const EdgeInsets.all(AppConstants.spacingLg),
              children: requests.map((booking) {
                final scheduled = booking['scheduledAt'] as DateTime;
                final address = booking['address'] as Map<String, dynamic>?;
                final serviceLabel = AppConstants.serviceCategoryLabels[booking['service']] ?? booking['service'];

                return Container(
                  margin: const EdgeInsets.only(bottom: AppConstants.spacingMd),
                  padding: const EdgeInsets.all(AppConstants.spacingLg),
                  decoration: BoxDecoration(
                    color: AppColors.bgSecondary,
                    borderRadius: BorderRadius.circular(AppConstants.radiusMd),
                    border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: AppColors.bgTertiary,
                            child: Icon(LucideIcons.user, size: 20, color: AppColors.textMuted),
                          ),
                          const SizedBox(width: AppConstants.spacingMd),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  booking['customerName'] ?? '',
                                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  serviceLabel,
                                  style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          StatusBadge(status: 'requested', fontSize: 11),
                        ],
                      ),
                      const SizedBox(height: AppConstants.spacingMd),
                      if (address != null)
                        _infoRow(LucideIcons.mapPin, address['text'] as String? ?? ''),
                      const SizedBox(height: AppConstants.spacingSm),
                      _infoRow(
                        LucideIcons.clock,
                        '${scheduled.day}/${scheduled.month}/${scheduled.year} at ${scheduled.hour.toString().padLeft(2, '0')}:${scheduled.minute.toString().padLeft(2, '0')}',
                      ),
                      if (booking['customerPhone'] != null && (booking['customerPhone'] as String).isNotEmpty) ...[
                        const SizedBox(height: AppConstants.spacingSm),
                        _infoRow(LucideIcons.phone, booking['customerPhone'] as String),
                      ],
                      const SizedBox(height: AppConstants.spacingLg),
                      Row(
                        children: [
                          Expanded(
                            child: AppButton(
                              label: 'Accept',
                              onPressed: () async {
                                final svc = ref.read(dataServiceProvider);
                                await svc.updateBookingStatus(booking['id'] as String, 'confirmed');
                                ref.invalidate(providerBookingsMapProvider);
                                ref.invalidate(customerBookingsMapProvider);
                                ref.invalidate(bookingByIdMapProvider(booking['id'] as String));
                                AppSnackbar.show(context, 'Request accepted', type: SnackbarType.success);
                              },
                              variant: AppButtonVariant.primary,
                              height: 40,
                            ),
                          ),
                          const SizedBox(width: AppConstants.spacingSm),
                          Expanded(
                            child: AppButton(
                              label: 'Reject',
                              onPressed: () async {
                                final svc = ref.read(dataServiceProvider);
                                await svc.updateBookingStatus(booking['id'] as String, 'rejected');
                                ref.invalidate(providerBookingsMapProvider);
                                ref.invalidate(customerBookingsMapProvider);
                                ref.invalidate(bookingByIdMapProvider(booking['id'] as String));
                                AppSnackbar.show(context, 'Request rejected', type: SnackbarType.warning);
                              },
                              variant: AppButtonVariant.outline,
                              height: 40,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppConstants.spacingSm),
      child: Row(
        children: [
          Icon(icon, size: 14, color: AppColors.textMuted),
          const SizedBox(width: AppConstants.spacingSm),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
