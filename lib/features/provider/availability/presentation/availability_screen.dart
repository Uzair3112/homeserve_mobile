import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../auth/providers/auth_provider.dart';

class AvailabilityScreen extends ConsumerStatefulWidget {
  const AvailabilityScreen({super.key});

  @override
  ConsumerState<AvailabilityScreen> createState() => _AvailabilityScreenState();
}

class _AvailabilityScreenState extends ConsumerState<AvailabilityScreen> {
  bool _availableForNew = true;

  final Map<String, TextEditingController> _openControllers = {};
  final Map<String, TextEditingController> _closeControllers = {};
  final Map<String, bool> _offDays = {};

  static const _dayKeys = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];
  static const _dayLabels = {
    'mon': 'Monday', 'tue': 'Tuesday', 'wed': 'Wednesday',
    'thu': 'Thursday', 'fri': 'Friday', 'sat': 'Saturday', 'sun': 'Sunday',
  };

  @override
  void initState() {
    super.initState();
    for (final day in _dayKeys) {
      _openControllers[day] = TextEditingController(text: '09:00');
      _closeControllers[day] = TextEditingController(text: '18:00');
      _offDays[day] = false;
    }
    _loadExistingData();
  }

  void _loadExistingData() {
    final user = ref.read(authProvider).user;
    if (user == null) return;
    final provider = ref.read(mockProviderByIdProvider(user.id));
    if (provider == null) return;
    final wh = provider['workingHours'] as Map<String, dynamic>?;
    if (wh == null) return;
    for (final day in _dayKeys) {
      final dayData = wh[day] as Map<String, dynamic>?;
      if (dayData != null) {
        _openControllers[day]?.text = dayData['open'] as String? ?? '09:00';
        _closeControllers[day]?.text = dayData['close'] as String? ?? '18:00';
        _offDays[day] = dayData['isOff'] as bool? ?? false;
      }
    }
  }

  @override
  void dispose() {
    for (final c in _openControllers.values) c.dispose();
    for (final c in _closeControllers.values) c.dispose();
    super.dispose();
  }

  void _save() {
    final user = ref.read(authProvider).user;
    if (user == null) return;
    final provider = ref.read(mockProviderByIdProvider(user.id));
    if (provider == null) return;

    final wh = <String, Map<String, dynamic>>{};
    for (final day in _dayKeys) {
      wh[day] = {
        'open': _openControllers[day]?.text ?? '09:00',
        'close': _closeControllers[day]?.text ?? '18:00',
        'isOff': _offDays[day] ?? false,
      };
    }
    provider['workingHours'] = wh;
    provider['isOnline'] = _availableForNew;
    ref.invalidate(mockProviderByIdProvider(user.id));
    AppSnackbar.show(context, 'Working hours saved', type: SnackbarType.success);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Working Hours')),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.spacingLg),
        children: [
          Container(
            padding: const EdgeInsets.all(AppConstants.spacingMd),
            decoration: BoxDecoration(
              color: AppColors.bgTertiary,
              borderRadius: BorderRadius.circular(AppConstants.radiusSm),
            ),
            child: Row(
              children: [
                const Icon(LucideIcons.briefcase, size: 20, color: AppColors.accent),
                const SizedBox(width: AppConstants.spacingMd),
                const Expanded(
                  child: Text(
                    'Available for new bookings',
                    style: TextStyle(fontSize: 15, color: AppColors.textPrimary),
                  ),
                ),
                Switch(
                  value: _availableForNew,
                  onChanged: (v) => setState(() => _availableForNew = v),
                  activeColor: AppColors.success,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppConstants.spacingXl),
          ..._dayKeys.map((day) {
            final label = _dayLabels[day] ?? day;
            final isOff = _offDays[day] ?? false;
            return Container(
              margin: const EdgeInsets.only(bottom: AppConstants.spacingMd),
              padding: const EdgeInsets.all(AppConstants.spacingMd),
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
                      Text(
                        label,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () => setState(() => _offDays[day] = !isOff),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: isOff ? AppColors.error.withValues(alpha: 0.15) : AppColors.bgTertiary,
                            borderRadius: BorderRadius.circular(AppConstants.radiusPill),
                            border: Border.all(color: isOff ? AppColors.error : AppColors.border),
                          ),
                          child: Text(
                            isOff ? 'Off' : 'Working',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: isOff ? AppColors.error : AppColors.success,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (!isOff) ...[
                    const SizedBox(height: AppConstants.spacingMd),
                    Row(
                      children: [
                        Expanded(
                          child: AppTextField(
                            label: 'Open',
                            hint: 'HH:mm',
                            controller: _openControllers[day],
                          ),
                        ),
                        const SizedBox(width: AppConstants.spacingSm),
                        Expanded(
                          child: AppTextField(
                            label: 'Close',
                            hint: 'HH:mm',
                            controller: _closeControllers[day],
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            );
          }),
          const SizedBox(height: AppConstants.spacingXl),
          AppButton(
            label: 'Save Changes',
            onPressed: _save,
            variant: AppButtonVariant.primary,
          ),
          const SizedBox(height: AppConstants.spacingXxl),
        ],
      ),
    );
  }
}
