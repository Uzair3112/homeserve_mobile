import 'package:flutter/foundation.dart';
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
import '../../../../services/firestore/data_providers.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../ratings/domain/rating.dart';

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
  Rating? _existingRating;
  bool _loadingExisting = true;

  @override
  void initState() {
    super.initState();
    _checkExistingRating();
  }

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  Future<void> _checkExistingRating() async {
    final user = ref.read(authProvider).user;
    if (user == null) return;
    final svc = ref.read(dataServiceProvider);
    final existing = await svc.getRatingForBooking(widget.bookingId, user.id);
    if (mounted) {
      setState(() {
        _existingRating = existing;
        _loadingExisting = false;
        if (existing != null) {
          _rating = existing.stars.toDouble();
          _reviewController.text = existing.review ?? '';
        }
      });
    }
  }

  Future<void> _submit() async {
    if (_rating == 0) {
      AppSnackbar.show(context, 'Please select a rating', type: SnackbarType.error);
      return;
    }

    final user = ref.read(authProvider).user;
    if (user == null) return;

    final booking = ref.read(bookingByIdMapProvider(widget.bookingId)).valueOrNull;
    if (booking == null) {
      AppSnackbar.show(context, 'Booking not found', type: SnackbarType.error);
      return;
    }

    if (_existingRating != null) {
      AppSnackbar.show(context, 'You have already rated this booking', type: SnackbarType.warning);
      return;
    }

    setState(() => _submitting = true);

    try {
      final svc = ref.read(dataServiceProvider);
      await svc.createRating(
        bookingId: widget.bookingId,
        customerId: user.id,
        customerName: user.name,
        providerId: booking['providerId'],
        providerName: booking['providerName'],
        stars: _rating.toInt(),
        review: _reviewController.text.trim().isEmpty ? null : _reviewController.text.trim(),
      );

      if (booking['status'] == 'awaiting_confirmation') {
        await svc.updateBookingStatus(widget.bookingId, 'completed');
      }

      setState(() => _submitting = false);
      ref.invalidate(customerBookingsMapProvider);
      ref.invalidate(providerBookingsMapProvider);
      ref.invalidate(bookingByIdMapProvider(widget.bookingId));
      AppSnackbar.show(context, 'Rating submitted! Thank you.', type: SnackbarType.success);
      if (context.mounted) context.go('/customer/home');
    } catch (e) {
      setState(() => _submitting = false);
      debugPrint('RateBookingScreen._submit error: $e');
      AppSnackbar.show(context, 'Failed to submit rating. Please try again.', type: SnackbarType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookings = ref.watch(customerBookingsMapProvider).valueOrNull ?? [];
    final booking = bookings.where((b) => b['id'] == widget.bookingId).firstOrNull;

    if (booking == null) {
      return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft),
          onPressed: () => context.pop(),
        ),
        title: const Text('Rate & Review'),
      ),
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
              if (_loadingExisting)
                const CircularProgressIndicator(color: AppColors.accent)
              else ...[
                if (_existingRating != null)
                  StarRating(rating: _existingRating!.stars.toDouble(), size: 36)
                else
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
                  enabled: _existingRating == null,
                ),
                const SizedBox(height: AppConstants.spacingXl),
                if (_existingRating != null)
                  const Text(
                    'You have already submitted a rating for this booking.',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                    textAlign: TextAlign.center,
                  )
                else
                  AppButton(
                    label: 'Submit Rating',
                    onPressed: _submit,
                    loading: _submitting,
                    icon: LucideIcons.star,
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
