import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/booking_card.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../services/firestore/data_providers.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../auth/domain/auth_user.dart';

class CustomerHomeScreen extends ConsumerWidget {
  const CustomerHomeScreen({super.key});

  static const _serviceIcons = {
    'plumbing': LucideIcons.wrench,
    'electrical': LucideIcons.zap,
    'car_cleaning': LucideIcons.car,
    'carpentry': LucideIcons.hammer,
    'painting': LucideIcons.paintRoller,
    'gardening': LucideIcons.sprout,
  };

  String _greeting(AuthUser user) {
    final hour = DateTime.now().hour;
    final prefix = hour < 12 ? 'Good Morning' : hour < 17 ? 'Good Afternoon' : 'Good Evening';
    return '$prefix, ${user.name}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final bookings = ref.watch(customerBookingsMapProvider).valueOrNull ?? [];
    final customerId = user?.id ?? '';

    if (user == null) {
      return const EmptyState(
        icon: LucideIcons.userX,
        title: 'Not Logged In',
        description: 'Please log in to continue.',
      );
    }

    final activeBookings = bookings.where((b) =>
      b['customerId'] == customerId &&
      ['requested', 'confirmed', 'in_progress', 'awaiting_confirmation'].contains(b['status'])
    ).toList();

    final completedBookings = bookings.where((b) =>
      b['customerId'] == customerId && b['status'] == 'completed'
    ).toList()..sort((a, b) => (b['scheduledAt'] as DateTime).compareTo(a['scheduledAt'] as DateTime));

    final recentCompleted = completedBookings.take(3).toList();

    return ListView(
      padding: const EdgeInsets.all(AppConstants.spacingLg),
      children: [
        Text(
          _greeting(user),
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
        ),
        const SizedBox(height: AppConstants.spacingXs),
        const Text(
          'What service do you need today?',
          style: TextStyle(fontSize: 15, color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppConstants.spacingXl),
        _buildSectionTitle('Services'),
        const SizedBox(height: AppConstants.spacingMd),
        _buildServiceGrid(context),
        if (activeBookings.isNotEmpty) ...[
          const SizedBox(height: AppConstants.spacingXl),
          _buildSectionTitle('Active Booking'),
          const SizedBox(height: AppConstants.spacingMd),
          _buildActiveBookingBanner(context, activeBookings.first),
        ],
        if (recentCompleted.isNotEmpty) ...[
          const SizedBox(height: AppConstants.spacingXl),
          _buildSectionTitle('Recent Bookings'),
          const SizedBox(height: AppConstants.spacingMd),
          ...recentCompleted.map((b) => Padding(
            padding: const EdgeInsets.only(bottom: AppConstants.spacingMd),
            child: BookingCard(
              bookingId: b['id'],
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
          )),
        ],
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
    );
  }

  Widget _buildServiceGrid(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: AppConstants.spacingMd,
        mainAxisSpacing: AppConstants.spacingMd,
        childAspectRatio: 0.9,
      ),
      itemCount: AppConstants.serviceCategories.length,
      itemBuilder: (context, index) {
        final cat = AppConstants.serviceCategories[index];
        final label = AppConstants.serviceCategoryLabels[cat] ?? cat;
        final icon = _serviceIcons[cat] ?? LucideIcons.helpCircle;
        return GestureDetector(
          onTap: () => context.push('/customer/discovery'),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.bgSecondary,
              borderRadius: BorderRadius.circular(AppConstants.radiusMd),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 28, color: AppColors.accent),
                const SizedBox(height: AppConstants.spacingSm),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingXs),
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildActiveBookingBanner(BuildContext context, Map<String, dynamic> booking) {
    return GestureDetector(
      onTap: () => context.push('/customer/booking/${booking['id']}'),
      child: Container(
        padding: const EdgeInsets.all(AppConstants.spacingLg),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF2A2A28), Color(0xFF1A1A18)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(AppConstants.radiusSm),
              ),
              child: const Icon(LucideIcons.clock, color: AppColors.accent, size: 24),
            ),
            const SizedBox(width: AppConstants.spacingMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    booking['service'],
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${booking['providerName']} • ${booking['status'].toString().replaceAll('_', ' ')}',
                    style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            const Icon(LucideIcons.chevronRight, color: AppColors.textMuted, size: 20),
          ],
        ),
      ),
    );
  }
}
