import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/booking_card.dart';
import '../../../../core/widgets/app_tabs.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../services/firestore/data_providers.dart';

class CustomerBookingsScreen extends ConsumerStatefulWidget {
  const CustomerBookingsScreen({super.key});

  @override
  ConsumerState<CustomerBookingsScreen> createState() => _CustomerBookingsScreenState();
}

class _CustomerBookingsScreenState extends ConsumerState<CustomerBookingsScreen> {
  int _currentTab = 0;

  static const _tabs = ['All', 'Active', 'Completed', 'Cancelled'];

  bool _matchesTab(String status, int tabIndex) {
    switch (tabIndex) {
      case 0:
        return true;
      case 1:
        return ['requested', 'confirmed', 'in_progress', 'awaiting_confirmation'].contains(status);
      case 2:
        return status == 'completed';
      case 3:
        return status == 'cancelled' || status == 'rejected';
      default:
        return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookingsAsync = ref.watch(customerBookingsMapProvider);
    final bookings = bookingsAsync.valueOrNull ?? [];

    final filtered = bookings.where((b) => _matchesTab(b['status'] as String, _currentTab)).toList()
      ..sort((a, b) => (b['scheduledAt'] as DateTime).compareTo(a['scheduledAt'] as DateTime));

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppConstants.spacingLg, AppConstants.spacingMd, AppConstants.spacingLg, 0),
          child: AppUnderlineTabs(
            tabs: _tabs,
            currentIndex: _currentTab,
            onChanged: (i) => setState(() => _currentTab = i),
          ),
        ),
        const SizedBox(height: AppConstants.spacingMd),
        Expanded(
          child: bookingsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator(color: AppColors.accent)),
            error: (error, _) => Center(child: Text('Failed to load bookings: $error', style: const TextStyle(color: AppColors.error))),
            data: (_) => filtered.isEmpty
                ? RefreshIndicator(
                    onRefresh: () async => ref.invalidate(customerBookingsMapProvider),
                    color: AppColors.accent,
                    child: ListView(
                      children: [
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.4,
                          child: EmptyState(
                            icon: _currentTab == 1 ? LucideIcons.clock : LucideIcons.calendarX,
                            title: _emptyTitle(),
                            description: _emptyDescription(),
                            ctaLabel: _currentTab == 0 ? 'Find Providers' : null,
                            onCta: _currentTab == 0 ? () => context.push('/customer/discovery') : null,
                          ),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: () async => ref.invalidate(customerBookingsMapProvider),
                    color: AppColors.accent,
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingLg),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final b = filtered[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppConstants.spacingMd),
                          child: BookingCard(
                            bookingId: b['id'] as String,
                            service: AppConstants.serviceCategoryLabels[b['service']] ?? b['service'],
                            providerName: b['providerName'],
                            providerPhoto: b['providerPhoto'],
                            status: b['status'],
                            scheduledAt: b['scheduledAt'],
                            visitFee: (b['visitFee'] as num).toDouble(),
                            workFee: b['workFee'] != null ? (b['workFee'] as num).toDouble() : null,
                            totalFee: b['totalFee'] != null ? (b['totalFee'] as num).toDouble() : null,
                            onTap: () => context.push('/customer/booking/${b['id']}'),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  String _emptyTitle() {
    switch (_currentTab) {
      case 0:
        return 'No Bookings Yet';
      case 1:
        return 'No Active Bookings';
      case 2:
        return 'No Completed Bookings';
      case 3:
        return 'No Cancelled or Rejected Bookings';
      default:
        return '';
    }
  }

  String _emptyDescription() {
    switch (_currentTab) {
      case 0:
        return 'Find a service provider to get started.';
      case 1:
        return 'You have no active bookings right now.';
      case 2:
        return 'Completed bookings will appear here.';
      case 3:
        return 'No bookings have been cancelled.';
      default:
        return '';
    }
  }
}
