import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../core/widgets/booking_status_timeline.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../services/firestore/data_providers.dart';

class BookingDetailScreen extends ConsumerWidget {
  final String bookingId;

  const BookingDetailScreen({super.key, required this.bookingId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingAsync = ref.watch(bookingByIdMapProvider(bookingId));

    return bookingAsync.when(
      data: (booking) => _buildContent(context, ref, booking),
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Booking Details')),
        body: Center(child: CircularProgressIndicator(color: AppColors.accent)),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(title: const Text('Booking Details')),
        body: Center(
          child: Text('Failed to load booking: $e', style: TextStyle(color: AppColors.error)),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, WidgetRef ref, Map<String, dynamic>? booking) {
    if (booking == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Booking Details')),
        body: const EmptyState(
          icon: LucideIcons.fileX,
          title: 'Booking Not Found',
          description: 'This booking does not exist.',
        ),
      );
    }

    final status = booking['status'] as String;
    final history = (booking['statusHistory'] as List<dynamic>?)?.cast<Map<String, dynamic>>() ?? [];
    final scope = booking['scope'] as Map<String, dynamic>?;
    final address = booking['address'] as Map<String, dynamic>?;

    final steps = _buildStatusSteps(status, history);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft),
          onPressed: () => context.pop(),
        ),
        title: const Text('Booking Details'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.spacingLg),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Spacer(),
              StatusBadge(status: status),
            ],
          ),
          const SizedBox(height: AppConstants.spacingXl),

          Text('Status Timeline', style: _sectionStyle()),
          const SizedBox(height: AppConstants.spacingMd),
          BookingStatusTimeline(steps: steps),
          const SizedBox(height: AppConstants.spacingXl),

          _buildProviderInfo(booking, status),
          const SizedBox(height: AppConstants.spacingXl),

          _buildSection('Service', AppConstants.serviceCategoryLabels[booking['service']] ?? booking['service']),
          if (scope?['work'] != null) ...[
            const SizedBox(height: AppConstants.spacingMd),
            _buildSection('Scope of Work', scope!['work'] as String),
          ],
          if (booking['notes'] != null) ...[
            const SizedBox(height: AppConstants.spacingMd),
            _buildSection('Notes', booking['notes'] as String),
          ],
          const SizedBox(height: AppConstants.spacingXl),

          if (address != null) _buildLocationCard(context, address),
          const SizedBox(height: AppConstants.spacingXl),

          _buildScheduleSection(booking),
          const SizedBox(height: AppConstants.spacingXl),

          _buildFeesSection(booking, status),
          const SizedBox(height: AppConstants.spacingXl),

          _buildActionButtons(context, ref, booking, status),
          const SizedBox(height: AppConstants.spacingXxl),
        ],
      ),
    );
  }

  List<StatusStep> _buildStatusSteps(String status, List<Map<String, dynamic>> history) {
    final allStatuses = ['requested', 'confirmed', 'in_progress', 'awaiting_confirmation', 'completed'];
    final statusIndex = allStatuses.indexOf(status);

    // If terminal (cancelled/rejected), show up to that point
    final terminalStatuses = ['cancelled', 'rejected'];
    final effectiveIndex = terminalStatuses.contains(status) ? allStatuses.length : statusIndex + 1;

    final steps = <StatusStep>[];
    for (int i = 0; i < effectiveIndex; i++) {
      final s = allStatuses[i];
      final entry = history.where((h) => h['status'] == s).firstOrNull;
      final isActive = i == statusIndex && !terminalStatuses.contains(status);
      final isCompleted = i < statusIndex || (i == statusIndex && status == 'completed');

      steps.add(StatusStep(
        label: s.replaceAll('_', ' ').split(' ').map((w) => w.isNotEmpty ? '${w[0].toUpperCase()}${w.substring(1)}' : '').join(' '),
        timestamp: entry != null ? entry['at'] as DateTime? : null,
        isActive: isActive,
        isCompleted: isCompleted,
      ));
    }

    // Show cancelled/rejected as last step
    if (terminalStatuses.contains(status)) {
      final entry = history.where((h) => h['status'] == status).firstOrNull;
      steps.add(StatusStep(
        label: status.replaceAll('_', ' ').split(' ').map((w) => w.isNotEmpty ? '${w[0].toUpperCase()}${w.substring(1)}' : '').join(' '),
        timestamp: entry != null ? entry['at'] as DateTime? : null,
        isActive: false,
        isCompleted: true,
      ));
    }

    return steps;
  }

  Widget _buildProviderInfo(Map<String, dynamic> booking, String status) {
    final showContact = ['confirmed', 'in_progress', 'awaiting_confirmation', 'completed'].contains(status);
    final providerPhone = booking['providerPhone'] as String?;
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
                radius: 24,
                backgroundColor: AppColors.bgTertiary,
                backgroundImage: booking['providerPhoto'] != null ? NetworkImage(booking['providerPhoto'] as String) : null,
                child: booking['providerPhoto'] == null
                    ? Icon(LucideIcons.user, color: AppColors.textMuted, size: 24)
                    : null,
              ),
              const SizedBox(width: AppConstants.spacingMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking['providerName'] ?? 'Unknown',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                    ),
                    Text(
                      'Provider',
                      style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (showContact && providerPhone != null && providerPhone.isNotEmpty) ...[
            const SizedBox(height: AppConstants.spacingMd),
            Divider(color: AppColors.border, height: 1),
            const SizedBox(height: AppConstants.spacingMd),
            Row(
              children: [
                Icon(LucideIcons.phone, size: 16, color: AppColors.accent),
                const SizedBox(width: AppConstants.spacingSm),
                Text(
                  providerPhone,
                  style: TextStyle(fontSize: 15, color: AppColors.textPrimary, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLocationCard(BuildContext context, Map<String, dynamic> address) {
    final lat = (address['lat'] as num?)?.toDouble();
    final lng = (address['lng'] as num?)?.toDouble();
    final hasCoords = lat != null && lng != null;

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
          Text('Location', style: TextStyle(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
          const SizedBox(height: AppConstants.spacingSm),
          Row(
            children: [
              Icon(LucideIcons.mapPin, size: 16, color: AppColors.accent),
              const SizedBox(width: AppConstants.spacingSm),
              Expanded(
                child: Text(
                  address['text'] as String? ?? '',
                  style: TextStyle(fontSize: 14, color: AppColors.textPrimary),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingMd),
          SizedBox(
            height: 160,
            child: hasCoords
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                    child: GoogleMap(
                      initialCameraPosition: CameraPosition(
                        target: LatLng(lat, lng),
                        zoom: 15,
                      ),
                      markers: {
                        Marker(
                          markerId: const MarkerId('booking_location'),
                          position: LatLng(lat, lng),
                        ),
                      },
                      zoomControlsEnabled: false,
                      scrollGesturesEnabled: false,
                      zoomGesturesEnabled: false,
                      style: Theme.of(context).brightness == Brightness.dark ? _mapDarkStyle : null,
                    ),
                  )
                : Container(
                    decoration: BoxDecoration(
                      color: AppColors.bgTertiary,
                      borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                    ),
                    child:                     Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(LucideIcons.map, size: 24, color: AppColors.textMuted),
                          SizedBox(height: 4),
                          Text('Map unavailable', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleSection(Map<String, dynamic> booking) {
    final scheduledAt = booking['scheduledAt'] as DateTime;
    final formattedDate = '${scheduledAt.day}/${scheduledAt.month}/${scheduledAt.year}';
    final formattedTime = '${scheduledAt.hour.toString().padLeft(2, '0')}:${scheduledAt.minute.toString().padLeft(2, '0')}';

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
          Text('Schedule', style: TextStyle(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
          const SizedBox(height: AppConstants.spacingSm),
          Row(
            children: [
              Icon(LucideIcons.calendar, size: 16, color: AppColors.textMuted),
              const SizedBox(width: AppConstants.spacingSm),
              Text(formattedDate, style: TextStyle(fontSize: 14, color: AppColors.textPrimary)),
              const SizedBox(width: AppConstants.spacingXl),
              Icon(LucideIcons.clock, size: 16, color: AppColors.textMuted),
              const SizedBox(width: AppConstants.spacingSm),
              Text(formattedTime, style: TextStyle(fontSize: 14, color: AppColors.textPrimary)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFeesSection(Map<String, dynamic> booking, String status) {
    final visitFee = (booking['visitFee'] as num?)?.toDouble() ?? 0.0;
    final workFee = (booking['workFee'] as num?)?.toDouble();
    final totalFee = (booking['totalFee'] as num?)?.toDouble();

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
          Text('Fees', style: TextStyle(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
          const SizedBox(height: AppConstants.spacingMd),
          _feeRow('Visit Fee', 'Rs. ${visitFee.toStringAsFixed(0)}'),
          if (workFee != null) ...[
            Divider(color: AppColors.border, height: AppConstants.spacingLg),
            _feeRow('Work Fee', 'Rs. ${workFee.toStringAsFixed(0)}'),
          ],
          if (totalFee != null) ...[
            Divider(color: AppColors.border, height: AppConstants.spacingLg),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                Text(
                  'Rs. ${totalFee.toStringAsFixed(0)}',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.accent),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _feeRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
        Text(value, style: TextStyle(fontSize: 14, color: AppColors.textPrimary)),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context, WidgetRef ref, Map<String, dynamic> booking, String status) {
    return Column(
      children: [
        if (status == 'confirmed' || status == 'in_progress') ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppConstants.spacingLg),
            decoration: BoxDecoration(
              color: AppColors.bgSecondary,
              borderRadius: BorderRadius.circular(AppConstants.radiusMd),
              border: Border.all(color: AppColors.accent.withValues(alpha: 0.2)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(LucideIcons.phone, size: 16, color: AppColors.accent),
                    const SizedBox(width: AppConstants.spacingSm),
                    Text(
                      'Provider Contact',
                      style: TextStyle(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
                const SizedBox(height: AppConstants.spacingSm),
                Text(
                  booking['providerName'] as String? ?? 'Provider',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                ),
                if (booking['providerPhone'] != null && (booking['providerPhone'] as String).isNotEmpty) ...[
                  const SizedBox(height: AppConstants.spacingXs),
                  Text(
                    booking['providerPhone'] as String,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.accent),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppConstants.spacingLg),
        ],
        if (status == 'requested' || status == 'confirmed')
          AppButton(
            label: 'Cancel Booking',
            variant: AppButtonVariant.destructive,
            onPressed: () => _showCancelDialog(context, ref, booking),
            icon: LucideIcons.xCircle,
          ),
        if (status == 'awaiting_confirmation')
          Column(
            children: [
              Container(
                padding: const EdgeInsets.all(AppConstants.spacingLg),
                decoration: BoxDecoration(
                  color: Colors.indigo.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(AppConstants.radiusMd),
                  border: Border.all(color: Colors.indigo.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(LucideIcons.info, size: 20, color: Colors.indigo),
                    const SizedBox(width: AppConstants.spacingMd),
                    Expanded(
                      child: Text(
                        'The provider has marked the job as complete. Please confirm and rate their work.',
                        style: TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.spacingMd),
              AppButton(
                label: 'Confirm Completion & Rate',
                onPressed: () => context.push('/customer/rate/$bookingId'),
                icon: LucideIcons.checkCircle,
              ),
              const SizedBox(height: AppConstants.spacingMd),
              AppButton(
                label: 'File Complaint',
                variant: AppButtonVariant.outline,
                onPressed: () => context.push('/customer/new-complaint'),
                icon: LucideIcons.alertTriangle,
              ),
            ],
          ),
        if (status == 'completed') ...[
          AppButton(
            label: 'Rate & Review',
            onPressed: () => context.push('/customer/rate/$bookingId'),
            icon: LucideIcons.star,
          ),
          const SizedBox(height: AppConstants.spacingMd),
          AppButton(
            label: 'File Complaint',
            variant: AppButtonVariant.outline,
            onPressed: () => context.push('/customer/new-complaint'),
            icon: LucideIcons.alertTriangle,
          ),
        ],
      ],
    );
  }

  void _showCancelDialog(BuildContext context, WidgetRef ref, Map<String, dynamic> booking) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgSecondary,
        title: Text('Cancel Booking', style: TextStyle(color: AppColors.textPrimary)),
        content: Text(
          'Are you sure you want to cancel this booking?',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('No', style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () async {
              final bookingId = booking['id'] as String;
              final svc = ref.read(dataServiceProvider);
              await svc.updateBookingStatus(bookingId, 'cancelled', cancelledBy: 'customer');
              ref.invalidate(customerBookingsMapProvider);
              ref.invalidate(providerBookingsMapProvider);
              ref.invalidate(bookingByIdMapProvider(bookingId));
              Navigator.pop(ctx);
              AppSnackbar.show(context, 'Booking cancelled', type: SnackbarType.info);
            },
            child: Text('Yes, Cancel', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String label, String value) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppConstants.spacingLg),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
          const SizedBox(height: AppConstants.spacingXs),
          Text(value, style: TextStyle(fontSize: 15, color: AppColors.textPrimary)),
        ],
      ),
    );
  }

  TextStyle _sectionStyle() {
    return TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary);
  }
}

const String _mapDarkStyle = '''
[
  {
    "elementType": "geometry",
    "stylers": [{ "color": "#1A1A18" }]
  },
  {
    "elementType": "labels.text.fill",
    "stylers": [{ "color": "#B0AFA8" }]
  },
  {
    "elementType": "labels.text.stroke",
    "stylers": [{ "color": "#1A1A18" }]
  },
  {
    "featureType": "road",
    "elementType": "geometry",
    "stylers": [{ "color": "#2A2A28" }]
  },
  {
    "featureType": "road",
    "elementType": "labels.text.fill",
    "stylers": [{ "color": "#6B6A64" }]
  },
  {
    "featureType": "water",
    "elementType": "geometry",
    "stylers": [{ "color": "#222220" }]
  },
  {
    "featureType": "poi",
    "elementType": "geometry",
    "stylers": [{ "color": "#222220" }]
  }
]
''';
