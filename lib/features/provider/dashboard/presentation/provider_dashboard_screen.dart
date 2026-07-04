import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/star_rating.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../services/firestore/data_providers.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../customer/ratings/domain/rating.dart';

class ProviderDashboardScreen extends ConsumerStatefulWidget {
  const ProviderDashboardScreen({super.key});

  @override
  ConsumerState<ProviderDashboardScreen> createState() => _ProviderDashboardScreenState();
}

class _ProviderDashboardScreenState extends ConsumerState<ProviderDashboardScreen> {
  bool _isOnline = true;
  bool _isOnlineInitialized = false;

  void _syncOnlineStatus(Map<String, dynamic>? providerData) {
    if (!_isOnlineInitialized && providerData != null && providerData.containsKey('isOnline')) {
      _isOnline = providerData['isOnline'] as bool? ?? true;
      _isOnlineInitialized = true;
    }
  }

  Future<void> _toggleOnline(bool value) async {
    setState(() => _isOnline = value);
    final user = ref.read(authProvider).user;
    if (user == null) return;
    final svc = ref.read(dataServiceProvider);
    await svc.updateProviderProfile(user.id, {'isOnline': value});
  }

  String _greeting(String name) {
    final hour = DateTime.now().hour;
    final prefix = hour < 12 ? 'Good morning' : hour < 17 ? 'Good afternoon' : 'Good evening';
    return '$prefix, $name';
  }

  Future<void> _onRefresh() async {
    ref.invalidate(providerBookingsMapProvider);
  }

  Future<void> _acceptBooking(Map<String, dynamic> booking) async {
    final svc = ref.read(dataServiceProvider);
    await svc.updateBookingStatus(booking['id'] as String, 'confirmed');
    ref.invalidate(providerBookingsMapProvider);
    ref.invalidate(customerBookingsMapProvider);
    ref.invalidate(bookingByIdMapProvider(booking['id'] as String));
    AppSnackbar.show(context, 'Booking accepted', type: SnackbarType.success);
  }

  Future<void> _rejectBooking(Map<String, dynamic> booking) async {
    final svc = ref.read(dataServiceProvider);
    await svc.updateBookingStatus(booking['id'] as String, 'rejected');
    ref.invalidate(providerBookingsMapProvider);
    ref.invalidate(customerBookingsMapProvider);
    ref.invalidate(bookingByIdMapProvider(booking['id'] as String));
    AppSnackbar.show(context, 'Booking rejected', type: SnackbarType.warning);
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    final userId = user?.id ?? '';
    final providerAsync = ref.watch(providerByIdMapProvider(userId));
    final allBookings = ref.watch(providerBookingsMapProvider).valueOrNull ?? [];
    final allRatingsAsync = ref.watch(providerRatingsProvider(userId));

    final providerData = providerAsync.valueOrNull;
    _syncOnlineStatus(providerData);

    final providerName = providerData?['displayName'] as String? ?? user?.name ?? '';
    final ratingAvg = (providerData?['ratingAvg'] as num?)?.toDouble() ?? 0;

    final myBookings = allBookings.toList();
    final incomingRequests = myBookings.where((b) => b['status'] == 'requested').toList();
    final upcomingJobs = myBookings.where((b) => b['status'] == 'confirmed').toList();
    final inProgressJobs = myBookings.where((b) => b['status'] == 'in_progress').toList();
    final completedJobs = myBookings.where((b) => b['status'] == 'completed').toList();
    final completedThisMonth = completedJobs.where((b) {
      final scheduled = b['scheduledAt'] as DateTime;
      final now = DateTime.now();
      return scheduled.month == now.month && scheduled.year == now.year;
    }).toList();

    final allRatings = allRatingsAsync.valueOrNull ?? [];
    final myRatings = List<Rating>.from(allRatings)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    final recentRatings = myRatings.take(5).toList();

    return Scaffold(
      appBar: AppBar(
        title: const SizedBox(),
        backgroundColor: AppColors.bgPrimary,
        actions: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Available Now', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              const SizedBox(width: AppConstants.spacingSm),
              Switch(
                value: _isOnline,
                onChanged: _toggleOnline,
                activeColor: AppColors.success,
                inactiveThumbColor: AppColors.textMuted,
              ),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        color: AppColors.accent,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingLg),
          children: [
            Text(
              _greeting(providerName),
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
            const SizedBox(height: AppConstants.spacingXs),
            Row(
              children: [
                StatusBadge(status: _isOnline ? 'online' : 'offline', fontSize: 11),
              ],
            ),
            const SizedBox(height: AppConstants.spacingXl),
            _buildStatsRow(myBookings.length, completedThisMonth.length, incomingRequests.length, ratingAvg),
            const SizedBox(height: AppConstants.spacingXl),
            _buildEarningsCard(myBookings),
            const SizedBox(height: AppConstants.spacingXl),
            if (incomingRequests.isNotEmpty) ...[
              _buildSectionTitle('Incoming Requests', incomingRequests.length),
              const SizedBox(height: AppConstants.spacingMd),
              ...incomingRequests.map((booking) => Padding(
                padding: const EdgeInsets.only(bottom: AppConstants.spacingMd),
                child: _buildRequestCard(booking),
              )),
            ],
            if (upcomingJobs.isNotEmpty) ...[
              _buildSectionTitle('Upcoming Jobs', upcomingJobs.length),
              const SizedBox(height: AppConstants.spacingMd),
              ...upcomingJobs.map((booking) => Padding(
                padding: const EdgeInsets.only(bottom: AppConstants.spacingMd),
                child: _buildJobCard(booking),
              )),
            ],
            if (inProgressJobs.isNotEmpty) ...[
              _buildSectionTitle('In Progress', inProgressJobs.length),
              const SizedBox(height: AppConstants.spacingMd),
              ...inProgressJobs.map((booking) => Padding(
                padding: const EdgeInsets.only(bottom: AppConstants.spacingMd),
                child: _buildJobCard(booking),
              )),
            ],
            if (recentRatings.isNotEmpty) ...[
              _buildSectionTitle('Recent Reviews', recentRatings.length),
              const SizedBox(height: AppConstants.spacingMd),
              ...recentRatings.map((rating) => Padding(
                padding: const EdgeInsets.only(bottom: AppConstants.spacingMd),
                child: _buildReviewCard(rating),
              )),
            ],
            if (incomingRequests.isEmpty && upcomingJobs.isEmpty && inProgressJobs.isEmpty && recentRatings.isEmpty)
              const EmptyState(
                icon: LucideIcons.inbox,
                title: 'No Activity Yet',
                description: 'Your dashboard will show incoming requests and upcoming jobs here.',
              ),
            const SizedBox(height: AppConstants.spacingXxl),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsRow(int total, int completedMonth, int pending, double avgRating) {
    return Row(
      children: [
        Expanded(child: _statCard('Total', '$total', LucideIcons.briefcase, AppColors.accent)),
        const SizedBox(width: AppConstants.spacingSm),
        Expanded(child: _statCard('Completed', '$completedMonth', LucideIcons.checkCircle, AppColors.success)),
      ],
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingMd),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(height: AppConstants.spacingSm),
          Text(
            value,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color),
          ),
          const SizedBox(height: 2),
          Text(
            label,
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildEarningsCard(List<Map<String, dynamic>> bookings) {
    final totalEarnings = bookings
      .where((b) => b['status'] == 'completed')
      .fold<double>(0, (sum, b) => sum + ((b['visitFee'] as num?)?.toDouble() ?? 0));

    return Container(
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
            children: [
              Icon(LucideIcons.trendingUp, size: 20, color: AppColors.accent),
              const SizedBox(width: AppConstants.spacingSm),
              Text(
                'Earnings Summary',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingMd),
          Row(
            children: [
              Text(
                'Rs. ${totalEarnings.toStringAsFixed(0)}',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.accent),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(AppConstants.radiusPill),
                ),
                child: Text(
                  'Total Earned',
                  style: TextStyle(fontSize: 11, color: AppColors.success, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingMd),
          Container(
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.bgTertiary,
              borderRadius: BorderRadius.circular(AppConstants.radiusSm),
            ),
            child: Center(
              child: Text(
                '7-day chart will appear here',
                style: TextStyle(color: AppColors.textMuted, fontSize: 13),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, int count) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppConstants.spacingMd),
      child: Row(
        children: [
          Text(
            title,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
          ),
          const SizedBox(width: AppConstants.spacingSm),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.bgTertiary,
              borderRadius: BorderRadius.circular(AppConstants.radiusPill),
            ),
            child: Text(
              '$count',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestCard(Map<String, dynamic> booking) {
    final scheduled = booking['scheduledAt'] as DateTime;
    final address = booking['address'] as Map<String, dynamic>?;
    final serviceLabel = AppConstants.serviceCategoryLabels[booking['service']] ?? booking['service'];
    final customerPhone = booking['customerPhone'] as String?;

    return GestureDetector(
      onTap: () => context.push('/provider/jobs'),
      child: Container(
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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: AppColors.bgTertiary,
                      child: Icon(LucideIcons.user, size: 18, color: AppColors.textMuted),
                    ),
                    const SizedBox(width: AppConstants.spacingSm),
                    Text(
                      booking['customerName'] ?? '',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                    ),
                  ],
                ),
                StatusBadge(status: 'requested', fontSize: 11),
              ],
            ),
            const SizedBox(height: AppConstants.spacingMd),
            _infoRow(LucideIcons.wrench, serviceLabel),
            if (customerPhone != null && customerPhone.isNotEmpty) ...[
              const SizedBox(height: AppConstants.spacingSm),
              _infoRow(LucideIcons.phone, customerPhone),
            ],
            const SizedBox(height: AppConstants.spacingSm),
            if (address != null) _infoRow(LucideIcons.mapPin, address['text'] ?? ''),
            const SizedBox(height: AppConstants.spacingSm),
            _infoRow(LucideIcons.clock, '${scheduled.day}/${scheduled.month}/${scheduled.year} ${scheduled.hour.toString().padLeft(2, '0')}:${scheduled.minute.toString().padLeft(2, '0')}'),
            const SizedBox(height: AppConstants.spacingMd),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Accept',
                    onPressed: () => _acceptBooking(booking),
                    variant: AppButtonVariant.primary,
                    height: 40,
                  ),
                ),
                const SizedBox(width: AppConstants.spacingSm),
                Expanded(
                  child: AppButton(
                    label: 'Reject',
                    onPressed: () => _rejectBooking(booking),
                    variant: AppButtonVariant.outline,
                    height: 40,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spacingSm),
            Center(
              child: Text(
                'Tap for full details',
                style: TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildJobCard(Map<String, dynamic> booking) {
    final scheduled = booking['scheduledAt'] as DateTime;
    final serviceLabel = AppConstants.serviceCategoryLabels[booking['service']] ?? booking['service'];
    final visitFee = (booking['visitFee'] as num?)?.toDouble() ?? 0;

    return Container(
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
              Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: AppColors.bgTertiary,
                    child: Icon(LucideIcons.user, size: 18, color: AppColors.textMuted),
                  ),
                  const SizedBox(width: AppConstants.spacingSm),
                  Text(
                    booking['customerName'] ?? '',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                  ),
                ],
              ),
              StatusBadge(status: booking['status'], fontSize: 11),
            ],
          ),
          const SizedBox(height: AppConstants.spacingMd),
          _infoRow(LucideIcons.wrench, serviceLabel),
          const SizedBox(height: AppConstants.spacingSm),
          _infoRow(LucideIcons.clock, '${scheduled.day}/${scheduled.month}/${scheduled.year}'),
          const SizedBox(height: AppConstants.spacingMd),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Visit: Rs. ${visitFee.toStringAsFixed(0)}',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
              TextButton(
                onPressed: () => context.go('/provider/jobs'),
                child: Text('View Details', style: TextStyle(color: AppColors.accent, fontSize: 13)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReviewCard(Rating rating) {
    return Container(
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
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.bgTertiary,
                child: Icon(LucideIcons.user, size: 16, color: AppColors.textMuted),
              ),
              const SizedBox(width: AppConstants.spacingSm),
              Expanded(
                child: Text(
                  rating.customerName,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                ),
              ),
              Text(
                '${rating.createdAt.day}/${rating.createdAt.month}/${rating.createdAt.year}',
                style: TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingSm),
          StarRating(rating: rating.stars.toDouble(), size: 14),
          if (rating.review != null) ...[
            const SizedBox(height: AppConstants.spacingSm),
            Text(
              rating.review!,
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
          ],
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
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
    );
  }
}
