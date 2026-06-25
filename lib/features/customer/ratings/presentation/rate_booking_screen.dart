import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/star_rating.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../auth/providers/mock_data.dart';

class RateBookingScreen extends ConsumerStatefulWidget {
  final String bookingId;

  const RateBookingScreen({super.key, required this.bookingId});

  @override
  ConsumerState<RateBookingScreen> createState() => _RateBookingScreenState();
}

class _RateBookingScreenState extends ConsumerState<RateBookingScreen> {
  final _reviewController = TextEditingController();
  double _rating = 0;
  bool _submitting = false;

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_rating == 0) {
      AppSnackbar.show(context, 'Please select a rating', type: SnackbarType.error);
      return;
    }

    final user = ref.read(authProvider).user;
    if (user == null) return;

    final bookings = ref.read(mockBookingsProvider);
    final booking = bookings.where((b) => b['id'] == widget.bookingId).firstOrNull;
    if (booking == null) return;

    setState(() => _submitting = true);

    MockData.ratings.add({
      'id': MockData.nextId,
      'bookingId': widget.bookingId,
      'customerId': user.id,
      'customerName': user.name,
      'providerId': booking['providerId'],
      'providerName': booking['providerName'],
      'stars': _rating.toInt(),
      'review': _reviewController.text.trim().isEmpty ? null : _reviewController.text.trim(),
      'createdAt': DateTime.now(),
    });

    // Update provider rating
    final providerIdx = MockData.providers.indexWhere((p) => p['id'] == booking['providerId']);
    if (providerIdx >= 0) {
      final currentCount = MockData.providers[providerIdx]['ratingCount'] as int;
      final currentAvg = (MockData.providers[providerIdx]['ratingAvg'] as num).toDouble();
      final newCount = currentCount + 1;
      final newAvg = ((currentAvg * currentCount) + _rating) / newCount;
      MockData.providers[providerIdx]['ratingCount'] = newCount;
      MockData.providers[providerIdx]['ratingAvg'] = double.parse(newAvg.toStringAsFixed(1));
    }

    setState(() => _submitting = false);
    AppSnackbar.show(context, 'Rating submitted! Thank you.', type: SnackbarType.success);
    if (context.mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final bookings = ref.watch(mockBookingsProvider);
    final booking = bookings.where((b) => b['id'] == widget.bookingId).firstOrNull;

    if (booking == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Rate & Review')),
        body: const EmptyState(
          icon: LucideIcons.fileX,
          title: 'Booking Not Found',
          description: 'This booking does not exist.',
        ),
      );
    }

    final providerName = booking['providerName'] ?? 'Provider';
    final serviceLabel = AppConstants.serviceCategoryLabels[booking['service']] ?? booking['service'];

    return Scaffold(
      appBar: AppBar(title: const Text('Rate & Review')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spacingXl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 36,
                backgroundColor: AppColors.bgTertiary,
                child: const Icon(LucideIcons.user, size: 36, color: AppColors.textMuted),
              ),
              const SizedBox(height: AppConstants.spacingMd),
              Text(
                providerName,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
              const SizedBox(height: AppConstants.spacingXs),
              Text(
                serviceLabel,
                style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppConstants.spacingXxl),
              InteractiveStarRating(
                initialRating: _rating,
                onChanged: (v) => setState(() => _rating = v),
              ),
              const SizedBox(height: AppConstants.spacingXl),
              AppTextField(
                label: 'Write a review (optional)',
                hint: 'Share your experience...',
                controller: _reviewController,
                maxLines: 4,
              ),
              const SizedBox(height: AppConstants.spacingXl),
              AppButton(
                label: 'Submit Rating',
                onPressed: _submit,
                loading: _submitting,
                icon: LucideIcons.star,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
