import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../services/firestore/data_providers.dart';
import '../../../auth/providers/auth_provider.dart';

class PricingScreen extends ConsumerStatefulWidget {
  const PricingScreen({super.key});

  @override
  ConsumerState<PricingScreen> createState() => _PricingScreenState();
}

class _PricingScreenState extends ConsumerState<PricingScreen> {
  final _visitFeeController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
  }

  void _loadFromProfile(double visitFee) {
    if (_visitFeeController.text.isNotEmpty) return;
    _visitFeeController.text = visitFee > 0 ? visitFee.toStringAsFixed(0) : '';
  }

  @override
  void dispose() {
    _visitFeeController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final user = ref.read(authProvider).user;
    if (user == null) return;

    final fee = double.tryParse(_visitFeeController.text);
    if (fee == null || fee <= 0) {
      AppSnackbar.show(context, 'Please enter a valid visit fee', type: SnackbarType.error);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final dataService = ref.read(dataServiceProvider);
      await dataService.updateProviderProfile(user.id, {
        'visitFee': fee,
      });
      ref.invalidate(providerByIdProvider(user.id));
      if (mounted) {
        AppSnackbar.show(context, 'Pricing updated', type: SnackbarType.success);
      }
    } catch (e) {
      if (mounted) {
        AppSnackbar.show(context, 'Failed to save: $e', type: SnackbarType.error);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    final userId = user?.id ?? '';
    final providerAsync = ref.watch(providerByIdProvider(userId));

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft),
          onPressed: () => context.pop(),
        ),
        title: const Text('Pricing & Radius'),
      ),
      body: providerAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.accent)),
        error: (e, _) => Center(child: Text('Error: $e', style: const TextStyle(color: AppColors.error))),
        data: (profile) {
          if (profile != null) _loadFromProfile(profile.visitFee);
          return ListView(
            padding: const EdgeInsets.all(AppConstants.spacingLg),
            children: [
              Container(
                padding: const EdgeInsets.all(AppConstants.spacingMd),
                decoration: BoxDecoration(
                  color: AppColors.bgTertiary,
                  borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                  border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(LucideIcons.info, size: 18, color: AppColors.accent),
                    const SizedBox(width: AppConstants.spacingSm),
                    const Expanded(
                      child: Text(
                        'One visit fee for all services. Work charges are set per job.',
                        style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.spacingXl),
              const Text(
                'Visit Fee (Rs.)',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
              ),
              const SizedBox(height: AppConstants.spacingMd),
              AppTextField(
                label: 'Visit Fee',
                hint: 'Enter fee amount',
                keyboardType: TextInputType.number,
                controller: _visitFeeController,
              ),
              const SizedBox(height: AppConstants.spacingXl),
              const Divider(color: AppColors.border),
              const SizedBox(height: AppConstants.spacingMd),
              const Text(
                'Service Radius',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
              ),
              const SizedBox(height: AppConstants.spacingMd),
              Text(
                'Radius: ${profile?.serviceRadiusKm ?? 10} km',
                style: const TextStyle(fontSize: 15, color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppConstants.spacingSm),
              const Text(
                'Change radius from the Profile section.',
                style: TextStyle(fontSize: 13, color: AppColors.textMuted),
              ),
              const SizedBox(height: AppConstants.spacingXl),
              AppButton(
                label: 'Save',
                onPressed: _isLoading ? null : _save,
                variant: AppButtonVariant.primary,
                loading: _isLoading,
              ),
              const SizedBox(height: AppConstants.spacingXxl),
            ],
          );
        },
      ),
    );
  }
}
