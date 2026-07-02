import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../services/firestore/data_providers.dart';
import '../../../auth/providers/auth_provider.dart';

class ComplaintsScreen extends ConsumerWidget {
  const ComplaintsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final complaints = ref.watch(mockComplaintsProvider);
    final customerId = user?.id ?? '';

    final filtered = complaints.where((c) => c['customerId'] == customerId).toList()
      ..sort((a, b) => (b['createdAt'] as DateTime).compareTo(a['createdAt'] as DateTime));

    final bookings = ref.watch(customerBookingsMapProvider).valueOrNull ?? [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Complaints'),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.plus),
            onPressed: () => context.push('/customer/new-complaint'),
          ),
        ],
      ),
      body: filtered.isEmpty
          ? const EmptyState(
              icon: LucideIcons.messageSquareOff,
              title: 'No Complaints',
              description: 'You haven\'t filed any complaints yet.',
            )
          : ListView.builder(
              padding: const EdgeInsets.all(AppConstants.spacingLg),
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final c = filtered[index];
                final booking = bookings.where((b) => b['id'] == c['bookingId']).firstOrNull;
                final desc = c['description'] as String? ?? '';
                final preview = desc.length > 80 ? '${desc.substring(0, 80)}...' : desc;
                final createdAt = c['createdAt'] as DateTime;

                return Container(
                  margin: const EdgeInsets.only(bottom: AppConstants.spacingMd),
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
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.bgTertiary,
                              borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                            ),
                            child: Text(
                              '#${c['bookingId']}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textMuted,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ),
                          StatusBadge(status: c['status'] as String? ?? 'open'),
                        ],
                      ),
                      const SizedBox(height: AppConstants.spacingSm),
                      Text(
                        preview,
                        style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: AppConstants.spacingSm),
                      Text(
                        '${createdAt.day}/${createdAt.month}/${createdAt.year}',
                        style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                      ),
                      if (booking != null) ...[
                        const SizedBox(height: AppConstants.spacingSm),
                        Text(
                          'Service: ${AppConstants.serviceCategoryLabels[booking['service']] ?? booking['service']}',
                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.accent,
        onPressed: () => context.push('/customer/new-complaint'),
        child: const Icon(LucideIcons.plus, color: AppColors.bgPrimary),
      ),
    );
  }
}
