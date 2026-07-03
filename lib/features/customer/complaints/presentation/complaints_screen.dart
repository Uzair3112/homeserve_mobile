import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../services/firestore/data_providers.dart';
import '../domain/complaint.dart';

class ComplaintsScreen extends ConsumerWidget {
  const ComplaintsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final complaintsAsync = ref.watch(customerComplaintsProvider);
    final bookings = ref.watch(customerBookingsMapProvider).valueOrNull ?? [];

    return complaintsAsync.when(
      data: (complaints) {
        final filtered = List<Complaint>.from(complaints)
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

        final statusLabel = (ComplaintStatus s) {
          switch (s) {
            case ComplaintStatus.open: return 'open';
            case ComplaintStatus.resolved: return 'resolved';
            case ComplaintStatus.dismissed: return 'dismissed';
          }
        };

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
                    final booking = bookings.where((b) => b['id'] == c.bookingId).firstOrNull;
                    final preview = c.description.length > 80
                        ? '${c.description.substring(0, 80)}...'
                        : c.description;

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
                                  'Booking',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textMuted,
                                    fontFamily: 'monospace',
                                  ),
                                ),
                              ),
                              StatusBadge(status: statusLabel(c.status)),
                            ],
                          ),
                          const SizedBox(height: AppConstants.spacingSm),
                          Text(
                            preview,
                            style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
                          ),
                          const SizedBox(height: AppConstants.spacingSm),
                          Text(
                            '${c.createdAt.day}/${c.createdAt.month}/${c.createdAt.year}',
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
      },
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Complaints')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(title: const Text('Complaints')),
        body: Center(child: Text('Failed to load complaints: $e')),
      ),
    );
  }
}
