import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_tabs.dart';
import '../../../../core/widgets/booking_card.dart';
import '../../../../core/widgets/booking_status_timeline.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../services/firestore/data_providers.dart';
import '../../../../services/firestore/data_service.dart';
import '../../../auth/providers/auth_provider.dart';

class ProviderJobsScreen extends ConsumerStatefulWidget {
  const ProviderJobsScreen({super.key});

  @override
  ConsumerState<ProviderJobsScreen> createState() => _ProviderJobsScreenState();
}

class _ProviderJobsScreenState extends ConsumerState<ProviderJobsScreen> {
  int _tabIndex = 0;
  final _workFeeController = TextEditingController();

  static const _tabs = ['Pending', 'Confirmed', 'In Progress', 'Waiting', 'Completed', 'Rejected'];

  List<String> _tabStatuses(int index) {
    switch (index) {
      case 0:
        return ['requested'];
      case 1:
        return ['confirmed'];
      case 2:
        return ['in_progress'];
      case 3:
        return ['awaiting_confirmation'];
      case 4:
        return ['completed'];
      case 5:
        return ['rejected', 'cancelled'];
      default:
        return [];
    }
  }

  void _showBookingDetailSheet(Map<String, dynamic> booking) {
    final scheduled = booking['scheduledAt'] as DateTime;
    final address = booking['address'] as Map<String, dynamic>?;
    final scope = booking['scope'] as Map<String, dynamic>?;
    final statusHistory = booking['statusHistory'] as List<dynamic>? ?? [];
    final visitFee = (booking['visitFee'] as num?)?.toDouble() ?? 0;
    final serviceLabel = AppConstants.serviceCategoryLabels[booking['service']] ?? booking['service'];
    final status = booking['status'] as String;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.bgSecondary,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppConstants.radiusLg)),
      ),
      isScrollControlled: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.85,
              minChildSize: 0.5,
              maxChildSize: 0.95,
              builder: (context, scrollController) {
                return SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(AppConstants.spacingLg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: AppColors.textMuted,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppConstants.spacingLg),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                        const Spacer(),
                        StatusBadge(status: status),
                        ],
                      ),
                      const SizedBox(height: AppConstants.spacingLg),
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: AppColors.bgTertiary,
                            child: Icon(LucideIcons.user, size: 24, color: AppColors.textMuted),
                          ),
                          const SizedBox(width: AppConstants.spacingMd),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                booking['customerName'] ?? '',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                serviceLabel,
                                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                              ),
                              if (booking['customerPhone'] != null && (booking['customerPhone'] as String).isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Icon(LucideIcons.phone, size: 13, color: AppColors.accent),
                                    const SizedBox(width: 4),
                                    Text(
                                      booking['customerPhone'] as String,
                                      style: TextStyle(fontSize: 13, color: AppColors.accent, fontWeight: FontWeight.w500),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: AppConstants.spacingLg),
                      if (address != null) ...[
                        _detailRow(LucideIcons.mapPin, address['text'] ?? ''),
                        const SizedBox(height: AppConstants.spacingSm),
                      ],
                      _detailRow(
                        LucideIcons.clock,
                        '${scheduled.day}/${scheduled.month}/${scheduled.year} at ${scheduled.hour.toString().padLeft(2, '0')}:${scheduled.minute.toString().padLeft(2, '0')}',
                      ),
                      const SizedBox(height: AppConstants.spacingSm),
                      _detailRow(LucideIcons.dollarSign, 'Visit Fee: Rs. ${visitFee.toStringAsFixed(0)}'),
                      if (scope != null) ...[
                        const SizedBox(height: AppConstants.spacingSm),
                        _detailRow(LucideIcons.fileText, scope['work'] as String? ?? ''),
                      ],
                      if (booking['notes'] != null) ...[
                        const SizedBox(height: AppConstants.spacingSm),
                        _detailRow(LucideIcons.messageSquare, booking['notes'] as String),
                      ],
                      const SizedBox(height: AppConstants.spacingLg),
                      Divider(color: AppColors.border),
                      const SizedBox(height: AppConstants.spacingMd),
                      Text(
                        'Status Timeline',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: AppConstants.spacingMd),
                      BookingStatusTimeline(
                        steps: [
                          StatusStep(
                            label: 'Requested',
                            timestamp: statusHistory.isNotEmpty ? statusHistory[0]['at'] as DateTime? : null,
                            isCompleted: statusHistory.any((s) => s['status'] == 'requested'),
                            isActive: status == 'requested',
                          ),
                          StatusStep(
                            label: 'Confirmed',
                            timestamp: statusHistory.where((s) => s['status'] == 'confirmed').isNotEmpty
                              ? statusHistory.firstWhere((s) => s['status'] == 'confirmed')['at'] as DateTime?
                              : null,
                            isCompleted: statusHistory.any((s) => s['status'] == 'confirmed'),
                            isActive: status == 'confirmed',
                          ),
                          StatusStep(
                            label: 'In Progress',
                            timestamp: statusHistory.where((s) => s['status'] == 'in_progress').isNotEmpty
                              ? statusHistory.firstWhere((s) => s['status'] == 'in_progress')['at'] as DateTime?
                              : null,
                            isCompleted: statusHistory.any((s) => s['status'] == 'in_progress'),
                            isActive: status == 'in_progress',
                          ),
                          StatusStep(
                            label: 'Awaiting Confirmation',
                            timestamp: statusHistory.where((s) => s['status'] == 'awaiting_confirmation').isNotEmpty
                              ? statusHistory.firstWhere((s) => s['status'] == 'awaiting_confirmation')['at'] as DateTime?
                              : null,
                            isCompleted: statusHistory.any((s) => s['status'] == 'awaiting_confirmation') || status == 'completed',
                            isActive: status == 'awaiting_confirmation',
                          ),
                          StatusStep(
                            label: 'Completed',
                            timestamp: statusHistory.where((s) => s['status'] == 'completed').isNotEmpty
                              ? statusHistory.firstWhere((s) => s['status'] == 'completed')['at'] as DateTime?
                              : null,
                            isCompleted: statusHistory.any((s) => s['status'] == 'completed'),
                            isActive: status == 'completed',
                          ),
                        ],
                      ),
                      const SizedBox(height: AppConstants.spacingXl),
                      if (status == 'confirmed')
                        AppButton(
                          label: 'Start Job',
                          icon: LucideIcons.play,
                          onPressed: () async {
                            final svc = ref.read(dataServiceProvider);
                            await svc.updateBookingStatus(booking['id'] as String, 'in_progress');
                            ref.invalidate(providerBookingsMapProvider);
                            ref.invalidate(customerBookingsMapProvider);
                            ref.invalidate(bookingByIdMapProvider(booking['id'] as String));
                            AppSnackbar.show(context, 'Job started', type: SnackbarType.success);
                            Navigator.pop(context);
                          },
                          variant: AppButtonVariant.primary,
                        ),
                      if (status == 'in_progress')
                        AppButton(
                          label: 'Complete Job',
                          icon: LucideIcons.checkCircle,
                          onPressed: () async {
                            final svc = ref.read(dataServiceProvider);
                            await svc.updateBookingStatus(booking['id'] as String, 'awaiting_confirmation');
                            ref.invalidate(providerBookingsMapProvider);
                            ref.invalidate(customerBookingsMapProvider);
                            ref.invalidate(bookingByIdMapProvider(booking['id'] as String));
                            AppSnackbar.show(context, 'Job submitted for customer confirmation', type: SnackbarType.success);
                            Navigator.pop(context);
                          },
                          variant: AppButtonVariant.primary,
                        ),
                      if (status == 'awaiting_confirmation')
                        Container(
                          padding: const EdgeInsets.all(AppConstants.spacingMd),
                          decoration: BoxDecoration(
                            color: Colors.indigo.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                          ),
                          child: Row(
                            children: [
                              const Icon(LucideIcons.clock, size: 16, color: Colors.indigo),
                              const SizedBox(width: AppConstants.spacingSm),
                              Expanded(
                                child: Text(
                                  'Waiting for customer to confirm completion',
                                  style: const TextStyle(color: Colors.indigo, fontSize: 13),
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (status == 'completed') ...[
                        if (booking['workFee'] == null) ...[
                          AppTextField(
                            label: 'Work Fee (Rs.)',
                            hint: 'Enter work fee amount',
                            controller: _workFeeController,
                            keyboardType: TextInputType.number,
                          ),
                          const SizedBox(height: AppConstants.spacingMd),
                          AppButton(
                            label: 'Mark as Paid',
                            icon: LucideIcons.checkCircle,
                            onPressed: () async {
                              final fee = double.tryParse(_workFeeController.text);
                              if (fee == null || fee <= 0) {
                                AppSnackbar.show(context, 'Please enter a valid fee amount', type: SnackbarType.error);
                                return;
                              }
                              final svc = ref.read(dataServiceProvider);
                              await svc.updateBookingStatus(booking['id'] as String, 'completed', workFee: fee);
                              ref.invalidate(providerBookingsMapProvider);
                              ref.invalidate(customerBookingsMapProvider);
                              ref.invalidate(bookingByIdMapProvider(booking['id'] as String));
                              AppSnackbar.show(context, 'Payment marked', type: SnackbarType.success);
                              Navigator.pop(context);
                            },
                            variant: AppButtonVariant.primary,
                          ),
                        ] else ...[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Work Fee', style: TextStyle(color: AppColors.textSecondary)),
                              Text(
                                'Rs. ${booking['workFee']}',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.accent),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppConstants.spacingSm),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Total Fee', style: TextStyle(color: AppColors.textSecondary)),
                              Text(
                                'Rs. ${booking['totalFee']}',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.accent),
                              ),
                            ],
                          ),
                        ],
                      ],
                      if (status == 'requested')
                        Row(
                          children: [
                            Expanded(
                              child: AppButton(
                                label: 'Accept',
                                icon: LucideIcons.check,
                                onPressed: () async {
                                  final svc = ref.read(dataServiceProvider);
                                  await svc.updateBookingStatus(booking['id'] as String, 'confirmed');
                                  ref.invalidate(providerBookingsMapProvider);
                                  ref.invalidate(customerBookingsMapProvider);
                                  ref.invalidate(bookingByIdMapProvider(booking['id'] as String));
                                  AppSnackbar.show(context, 'Request accepted', type: SnackbarType.success);
                                  Navigator.pop(context);
                                  setState(() => _tabIndex = 1);
                                },
                                variant: AppButtonVariant.primary,
                              ),
                            ),
                            const SizedBox(width: AppConstants.spacingSm),
                            Expanded(
                              child: AppButton(
                                label: 'Reject',
                                icon: LucideIcons.x,
                                onPressed: () async {
                                  final svc = ref.read(dataServiceProvider);
                                  await svc.updateBookingStatus(booking['id'] as String, 'rejected');
                                  ref.invalidate(providerBookingsMapProvider);
                                  ref.invalidate(customerBookingsMapProvider);
                                  ref.invalidate(bookingByIdMapProvider(booking['id'] as String));
                                  AppSnackbar.show(context, 'Request rejected', type: SnackbarType.warning);
                                  Navigator.pop(context);
                                },
                                variant: AppButtonVariant.outline,
                              ),
                            ),
                          ],
                        ),
                      if (status == 'rejected' || status == 'cancelled') ...[
                        Container(
                          padding: const EdgeInsets.all(AppConstants.spacingMd),
                          decoration: BoxDecoration(
                            color: AppColors.error.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                          ),
                          child: Row(
                            children: [
                              Icon(LucideIcons.alertCircle, size: 16, color: AppColors.error),
                              const SizedBox(width: AppConstants.spacingSm),
                              Text(
                                status == 'rejected' ? 'This booking was rejected' : 'This booking was cancelled',
                                style: TextStyle(color: AppColors.error, fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: AppConstants.spacingXxl),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _detailRow(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppColors.textMuted),
        const SizedBox(width: AppConstants.spacingSm),
        Expanded(
          child: Text(
            text,
            style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _workFeeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final allBookings = ref.watch(providerBookingsMapProvider).valueOrNull ?? [];

    final myBookings = allBookings.toList();
    final statuses = _tabStatuses(_tabIndex);
    final filteredBookings = myBookings.where((b) => statuses.contains(b['status'])).toList();

    filteredBookings.sort((a, b) => (b['scheduledAt'] as DateTime).compareTo(a['scheduledAt'] as DateTime));

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppConstants.spacingLg,
            AppConstants.spacingLg,
            AppConstants.spacingLg,
            AppConstants.spacingMd,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Jobs Queue',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
              const SizedBox(height: AppConstants.spacingLg),
              AppUnderlineTabs(
                tabs: _tabs,
                currentIndex: _tabIndex,
                onChanged: (i) => setState(() => _tabIndex = i),
              ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(providerBookingsMapProvider);
            },
            color: AppColors.accent,
            child: filteredBookings.isEmpty
                ? ListView(
                    children: [
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.4,
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _tabIndex == 0
                                    ? LucideIcons.inbox
                                    : _tabIndex == 4
                                        ? LucideIcons.archive
                                        : LucideIcons.briefcase,
                                size: 48,
                                color: AppColors.textMuted,
                              ),
                              const SizedBox(height: AppConstants.spacingLg),
                              Text(
                                'No ${_tabs[_tabIndex].toLowerCase()} jobs',
                                style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingLg),
                    itemCount: filteredBookings.length,
                    itemBuilder: (context, index) {
                      final booking = filteredBookings[index];
                      final scheduled = booking['scheduledAt'] as DateTime;
                      final visitFee = (booking['visitFee'] as num?)?.toDouble() ?? 0;
                      final workFee = booking['workFee'] != null ? (booking['workFee'] as num).toDouble() : null;
                      final totalFee = booking['totalFee'] != null ? (booking['totalFee'] as num).toDouble() : null;
                      final serviceLabel = AppConstants.serviceCategoryLabels[booking['service']] ?? booking['service'];

                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppConstants.spacingMd),
                        child: BookingCard(
                          bookingId: booking['id'],
                          service: serviceLabel,
                          providerName: booking['customerName'] ?? '',
                          providerPhoto: booking['providerPhoto'],
                          status: booking['status'],
                          scheduledAt: scheduled,
                          visitFee: visitFee,
                          workFee: workFee,
                          totalFee: totalFee,
                          onTap: () => _showBookingDetailSheet(booking),
                        ),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}
