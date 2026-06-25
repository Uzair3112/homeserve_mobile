import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../auth/providers/auth_provider.dart';

class PricingScreen extends ConsumerStatefulWidget {
  const PricingScreen({super.key});

  @override
  ConsumerState<PricingScreen> createState() => _PricingScreenState();
}

class _PricingScreenState extends ConsumerState<PricingScreen> {
  final Map<String, TextEditingController> _feeControllers = {};
  int _serviceRadius = 10;

  @override
  void initState() {
    super.initState();
    _loadExistingData();
  }

  void _loadExistingData() {
    final user = ref.read(authProvider).user;
    if (user == null) return;
    final provider = ref.read(mockProviderByIdProvider(user.id));
    if (provider == null) return;

    _serviceRadius = provider['serviceRadiusKm'] as int? ?? 10;

    final services = provider['services'] as List<dynamic>? ?? [];
    final fees = provider['fees'] as Map<String, dynamic>? ?? {};

    for (final s in services) {
      final key = s as String;
      final fee = fees[key] as num? ?? 0;
      _feeControllers[key] = TextEditingController(
        text: fee > 0 ? fee.toStringAsFixed(0) : '',
      );
    }
  }

  @override
  void dispose() {
    for (final c in _feeControllers.values) c.dispose();
    super.dispose();
  }

  void _save() {
    final user = ref.read(authProvider).user;
    if (user == null) return;
    final provider = ref.read(mockProviderByIdProvider(user.id));
    if (provider == null) return;

    final fees = <String, double>{};
    for (final entry in _feeControllers.entries) {
      final fee = double.tryParse(entry.value.text);
      if (fee != null && fee > 0) {
        fees[entry.key] = fee;
      }
    }

    provider['fees'] = fees;
    provider['serviceRadiusKm'] = _serviceRadius;
    ref.invalidate(mockProviderByIdProvider(user.id));
    AppSnackbar.show(context, 'Pricing updated', type: SnackbarType.success);
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    final userId = user?.id ?? '';
    final providerData = ref.watch(mockProviderByIdProvider(userId));
    final services = providerData?['services'] as List<dynamic>? ?? [];

    return Scaffold(
      appBar: AppBar(title: const Text('Service Pricing')),
      body: ListView(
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
                    'Visit fees are shown to customers during discovery',
                    style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppConstants.spacingXl),
          ...services.map((s) {
            final key = s as String;
            final label = AppConstants.serviceCategoryLabels[key] ?? key;
            final controller = _feeControllers[key];
            return Padding(
              padding: const EdgeInsets.only(bottom: AppConstants.spacingLg),
              child: AppTextField(
                label: '$label Visit Fee (Rs.)',
                hint: 'Enter fee amount',
                keyboardType: TextInputType.number,
                controller: controller,
              ),
            );
          }),
          if (services.isEmpty)
            const Padding(
              padding: EdgeInsets.only(bottom: AppConstants.spacingLg),
              child: Text(
                'No services selected. Go to Profile to add services.',
                style: TextStyle(color: AppColors.textMuted),
              ),
            ),
          const SizedBox(height: AppConstants.spacingXl),
          const Text(
            'Service Radius',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
          ),
          const SizedBox(height: AppConstants.spacingMd),
          Row(
            children: [
              const Text('${5} km', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
              Expanded(
                child: Slider(
                  value: _serviceRadius.toDouble(),
                  min: 5,
                  max: 20,
                  divisions: 3,
                  activeColor: AppColors.accent,
                  inactiveColor: AppColors.bgTertiary,
                  onChanged: (v) => setState(() => _serviceRadius = v.round()),
                ),
              ),
              const Text('${20} km', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
            ],
          ),
          Center(
            child: Text(
              '$_serviceRadius km',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.accent),
            ),
          ),
          const SizedBox(height: AppConstants.spacingXl),
          AppButton(
            label: 'Save',
            onPressed: _save,
            variant: AppButtonVariant.primary,
          ),
          const SizedBox(height: AppConstants.spacingXxl),
        ],
      ),
    );
  }
}
