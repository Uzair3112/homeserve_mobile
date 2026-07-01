import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:geolocator/geolocator.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../services/firestore/data_providers.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../registration/domain/provider_profile.dart';

class RegistrationScreen extends ConsumerStatefulWidget {
  const RegistrationScreen({super.key});

  @override
  ConsumerState<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends ConsumerState<RegistrationScreen> {
  int _step = 0;
  final int _totalSteps = 7;

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _bioController = TextEditingController();

  double? _latitude;
  double? _longitude;

  final Set<String> _selectedServices = {};
  double _visitFee = 0;
  final Map<String, bool> _offDays = {
    'mon': false, 'tue': false, 'wed': false, 'thu': false,
    'fri': false, 'sat': false, 'sun': false,
  };
  final Map<String, TextEditingController> _openTimeControllers = {};
  final Map<String, TextEditingController> _closeTimeControllers = {};

  int _serviceRadius = 10;

  final List<String> _verificationDocs = [];

  static const _dayLabels = {
    'mon': 'Monday', 'tue': 'Tuesday', 'wed': 'Wednesday',
    'thu': 'Thursday', 'fri': 'Friday', 'sat': 'Saturday', 'sun': 'Sunday',
  };

  static const _dayKeys = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).user;
    _nameController.text = user?.name ?? '';
    _phoneController.text = user?.phone ?? '';
    for (final day in _dayKeys) {
      _openTimeControllers[day] = TextEditingController(text: '09:00');
      _closeTimeControllers[day] = TextEditingController(text: '18:00');
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _bioController.dispose();
    for (final c in _openTimeControllers.values) c.dispose();
    for (final c in _closeTimeControllers.values) c.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (!_validateCurrentStep()) return;
    if (_step < _totalSteps - 1) {
      setState(() => _step++);
    } else {
      _submit();
    }
  }

  void _prevStep() {
    if (_step > 0) {
      setState(() => _step--);
    }
  }

  bool _validateCurrentStep() {
    switch (_step) {
      case 0:
        if (_latitude == null || _longitude == null) {
          AppSnackbar.show(context, 'Please grant location permission', type: SnackbarType.error);
          return false;
        }
        return true;
      case 1:
        if (_nameController.text.trim().isEmpty) {
          AppSnackbar.show(context, 'Please enter your name', type: SnackbarType.error);
          return false;
        }
        if (_phoneController.text.trim().length < 10) {
          AppSnackbar.show(context, 'Please enter a valid phone number', type: SnackbarType.error);
          return false;
        }
        return true;
      case 2:
        if (_selectedServices.isEmpty) {
          AppSnackbar.show(context, 'Please select at least one service', type: SnackbarType.error);
          return false;
        }
        return true;
      case 3:
        if (_visitFee <= 0) {
          AppSnackbar.show(context, 'Please enter a valid visit fee', type: SnackbarType.error);
          return false;
        }
        return true;
      case 4:
        return true;
      case 5:
        return true;
      case 6:
        return true;
      default:
        return true;
    }
  }

  Future<void> _submit() async {
    final user = ref.read(authProvider).user;
    if (user == null) return;

    final workingHours = <String, Map<String, dynamic>>{};
    for (final day in _dayKeys) {
      workingHours[day] = {
        'open': _openTimeControllers[day]?.text ?? '09:00',
        'close': _closeTimeControllers[day]?.text ?? '18:00',
        'isOff': _offDays[day] ?? false,
      };
    }

    final whObjects = <String, WorkingHours>{};
    for (final day in _dayKeys) {
      whObjects[day] = WorkingHours(
        open: _openTimeControllers[day]?.text ?? '09:00',
        close: _closeTimeControllers[day]?.text ?? '18:00',
        isOff: _offDays[day] ?? false,
      );
    }

    try {
      final dataService = ref.read(dataServiceProvider);

      final existingProfile = await dataService.getProviderById(user.id);
      if (existingProfile != null) {
        await dataService.updateProviderProfile(user.id, {
          'displayName': _nameController.text.trim(),
          'phone': _phoneController.text.trim(),
          'bio': _bioController.text.trim().isEmpty ? null : _bioController.text.trim(),
          'services': _selectedServices.toList(),
          'visitFee': _visitFee,
          'workingHours': workingHours,
          'serviceRadiusKm': _serviceRadius,
          'location': _latitude != null && _longitude != null
              ? {'lat': _latitude, 'lng': _longitude}
              : null,
        });
      } else {
        await dataService.createProviderProfile(ProviderProfile(
          id: user.id,
          displayName: _nameController.text.trim(),
          phone: _phoneController.text.trim(),
          email: user.email,
          bio: _bioController.text.trim().isEmpty ? null : _bioController.text.trim(),
          services: _selectedServices.toList(),
          visitFee: _visitFee,
          workingHours: whObjects,
          serviceRadiusKm: _serviceRadius,
          location: _latitude != null && _longitude != null
              ? ProviderLocation(lat: _latitude!, lng: _longitude!)
              : null,
          status: ProviderStatus.pendingVerification,
          createdAt: DateTime.now(),
        ));
      }

      ref.invalidate(providerByIdProvider(user.id));
      AppSnackbar.show(context, 'Application submitted!', type: SnackbarType.success);
      if (mounted) context.go('/provider/pending');
    } catch (e) {
      AppSnackbar.show(context, 'Failed to submit: $e', type: SnackbarType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Provider Registration'),
      ),
      body: Column(
        children: [
          _buildProgressBar(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppConstants.spacingLg),
              child: _buildStepContent(),
            ),
          ),
          _buildBottomNav(),
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingLg, vertical: AppConstants.spacingMd),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                'Step $_step of $_totalSteps',
                style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
              const Spacer(),
              Text(
                '${(_step / _totalSteps * 100).toInt()}%',
                style: const TextStyle(fontSize: 13, color: AppColors.accent),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingSm),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppConstants.radiusPill),
            child: LinearProgressIndicator(
              value: (_step + 1) / _totalSteps,
              backgroundColor: AppColors.bgTertiary,
              valueColor: const AlwaysStoppedAnimation(AppColors.accent),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepContent() {
    switch (_step) {
      case 0:
        return _buildLocationStep();
      case 1:
        return _buildProfileStep();
      case 2:
        return _buildServicesStep();
      case 3:
        return _buildFeesStep();
      case 4:
        return _buildHoursStep();
      case 5:
        return _buildRadiusStep();
      case 6:
        return _buildDocsStep();
      default:
        return const SizedBox();
    }
  }

  Widget _buildLocationStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Location Permission',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
        ),
        const SizedBox(height: AppConstants.spacingSm),
        const Text(
          'We need your location to show your service area to customers.',
          style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppConstants.spacingXl),
        Center(
          child: Column(
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.bgTertiary,
                  borderRadius: BorderRadius.circular(AppConstants.radiusLg),
                ),
                child: const Icon(LucideIcons.mapPin, size: 40, color: AppColors.accent),
              ),
              const SizedBox(height: AppConstants.spacingLg),
              AppButton(
                label: 'Grant Location Permission',
                icon: LucideIcons.navigation,
                onPressed: () async {
                  try {
                    LocationPermission perm = await Geolocator.requestPermission();
                    if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
                      AppSnackbar.show(context, 'Location permission denied', type: SnackbarType.error);
                      return;
                    }
                    Position pos = await Geolocator.getCurrentPosition();
                    setState(() {
                      _latitude = pos.latitude;
                      _longitude = pos.longitude;
                    });
                    AppSnackbar.show(context, 'Location permission granted', type: SnackbarType.success);
                  } catch (e) {
                    setState(() {
                      _latitude = 31.5204;
                      _longitude = 74.3587;
                    });
                    AppSnackbar.show(context, 'Using default location (Lahore)', type: SnackbarType.info);
                  }
                },
                variant: AppButtonVariant.primary,
              ),
            ],
          ),
        ),
        if (_latitude != null && _longitude != null) ...[
          const SizedBox(height: AppConstants.spacingLg),
          Container(
            padding: const EdgeInsets.all(AppConstants.spacingMd),
            decoration: BoxDecoration(
              color: AppColors.bgTertiary,
              borderRadius: BorderRadius.circular(AppConstants.radiusSm),
            ),
            child: Row(
              children: [
                const Icon(LucideIcons.checkCircle, size: 18, color: AppColors.success),
                const SizedBox(width: AppConstants.spacingSm),
                Text(
                  'Lat: $_latitude, Lng: $_longitude',
                  style: const TextStyle(color: AppColors.success, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildProfileStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Profile Information',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
        ),
        const SizedBox(height: AppConstants.spacingSm),
        const Text(
          'Your details will be shown to customers.',
          style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppConstants.spacingXl),
        AppTextField(
          label: 'Display Name',
          hint: 'Enter your full name',
          controller: _nameController,
        ),
        const SizedBox(height: AppConstants.spacingLg),
        AppTextField(
          label: 'Phone Number',
          hint: '03XX-XXXXXXX',
          controller: _phoneController,
          keyboardType: TextInputType.phone,
        ),
        const SizedBox(height: AppConstants.spacingLg),
        AppTextField(
          label: 'Bio',
          hint: 'Tell customers about yourself...',
          controller: _bioController,
          maxLines: 4,
        ),
      ],
    );
  }

  Widget _buildServicesStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Services Offered',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
        ),
        const SizedBox(height: AppConstants.spacingSm),
        const Text(
          'Select the services you provide.',
          style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppConstants.spacingXl),
        Wrap(
          spacing: AppConstants.spacingSm,
          runSpacing: AppConstants.spacingSm,
          children: AppConstants.serviceCategories.map((service) {
            final selected = _selectedServices.contains(service);
            final label = AppConstants.serviceCategoryLabels[service] ?? service;
            return GestureDetector(
              onTap: () {
              setState(() {
                if (selected) {
                  _selectedServices.remove(service);
                } else {
                    _selectedServices.add(service);
                  }
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingLg, vertical: AppConstants.spacingMd),
                decoration: BoxDecoration(
                  color: selected ? AppColors.accent.withValues(alpha: 0.15) : AppColors.bgTertiary,
                  borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                  border: Border.all(
                    color: selected ? AppColors.accent : AppColors.border,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      selected ? LucideIcons.checkCircle : LucideIcons.circle,
                      size: 18,
                      color: selected ? AppColors.accent : AppColors.textMuted,
                    ),
                    const SizedBox(width: AppConstants.spacingSm),
                    Text(
                      label,
                      style: TextStyle(
                        color: selected ? AppColors.accent : AppColors.textSecondary,
                        fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildFeesStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Visit Fee',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
        ),
        const SizedBox(height: AppConstants.spacingSm),
        const Text(
          'Set a single visit fee for all your services. Work charges are separate.',
          style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppConstants.spacingXl),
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
                  'This fee covers the visit. Additional work charges will be agreed with the customer.',
                  style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppConstants.spacingXl),
        AppTextField(
          label: 'Visit Fee (Rs.)',
          hint: 'Enter fee amount',
          keyboardType: TextInputType.number,
          controller: TextEditingController(text: _visitFee > 0 ? _visitFee.toStringAsFixed(0) : ''),
          onChanged: (v) {
            final parsed = double.tryParse(v);
            if (parsed != null) _visitFee = parsed;
          },
        ),
        const SizedBox(height: AppConstants.spacingLg),
        Text(
          'Selected services: ${_selectedServices.map((s) => AppConstants.serviceCategoryLabels[s] ?? s).join(', ')}',
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildHoursStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Working Hours',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
        ),
        const SizedBox(height: AppConstants.spacingSm),
        const Text(
          'Set your availability for each day of the week.',
          style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppConstants.spacingXl),
        ..._dayKeys.map((day) {
          final label = _dayLabels[day] ?? day;
          final isOff = _offDays[day] ?? false;
          return Container(
            margin: const EdgeInsets.only(bottom: AppConstants.spacingMd),
            padding: const EdgeInsets.all(AppConstants.spacingMd),
            decoration: BoxDecoration(
              color: AppColors.bgTertiary,
              borderRadius: BorderRadius.circular(AppConstants.radiusSm),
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
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: isOff ? AppColors.error.withValues(alpha: 0.15) : AppColors.bgSecondary,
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
                  const SizedBox(height: AppConstants.spacingSm),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          label: 'Open',
                          hint: '09:00',
                          controller: _openTimeControllers[day],
                        ),
                      ),
                      const SizedBox(width: AppConstants.spacingSm),
                      Expanded(
                        child: AppTextField(
                          label: 'Close',
                          hint: '18:00',
                          controller: _closeTimeControllers[day],
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildRadiusStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Service Radius',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
        ),
        const SizedBox(height: AppConstants.spacingSm),
        const Text(
          'How far are you willing to travel for jobs?',
          style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppConstants.spacingXl),
        Center(
          child: Column(
            children: [
              Text(
                '${_serviceRadius} km',
                style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: AppColors.accent),
              ),
              const SizedBox(height: AppConstants.spacingXl),
              Slider(
                value: _serviceRadius.toDouble(),
                min: 5,
                max: 20,
                divisions: 3,
                activeColor: AppColors.accent,
                inactiveColor: AppColors.bgTertiary,
                label: '$_serviceRadius km',
                onChanged: (v) => setState(() => _serviceRadius = v.round()),
              ),
              const SizedBox(height: AppConstants.spacingMd),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [5, 10, 15, 20].map((km) {
                  return GestureDetector(
                    onTap: () => setState(() => _serviceRadius = km),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: _serviceRadius == km ? AppColors.accent.withValues(alpha: 0.15) : Colors.transparent,
                        borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                        border: Border.all(
                          color: _serviceRadius == km ? AppColors.accent : AppColors.border,
                        ),
                      ),
                      child: Text(
                        '$km km',
                        style: TextStyle(
                          color: _serviceRadius == km ? AppColors.accent : AppColors.textSecondary,
                          fontWeight: _serviceRadius == km ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDocsStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Verification Documents',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
        ),
        const SizedBox(height: AppConstants.spacingSm),
        const Text(
          'Upload your ID card and certification for verification.',
          style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppConstants.spacingXl),
        _buildDocUploadButton(
          icon: LucideIcons.idCard,
          label: 'Upload ID Card',
          onPressed: () {
            setState(() => _verificationDocs.add('id_card_${DateTime.now().millisecondsSinceEpoch}.jpg'));
            AppSnackbar.show(context, 'ID Card uploaded (mock)', type: SnackbarType.success);
          },
        ),
        const SizedBox(height: AppConstants.spacingLg),
        _buildDocUploadButton(
          icon: LucideIcons.award,
          label: 'Upload Certification',
          onPressed: () {
            setState(() => _verificationDocs.add('cert_${DateTime.now().millisecondsSinceEpoch}.pdf'));
            AppSnackbar.show(context, 'Certification uploaded (mock)', type: SnackbarType.success);
          },
        ),
        if (_verificationDocs.isNotEmpty) ...[
          const SizedBox(height: AppConstants.spacingXl),
          const Text(
            'Uploaded Files:',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppConstants.spacingSm),
          ..._verificationDocs.map((doc) => Container(
            margin: const EdgeInsets.only(bottom: AppConstants.spacingSm),
            padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingMd, vertical: AppConstants.spacingSm),
            decoration: BoxDecoration(
              color: AppColors.bgTertiary,
              borderRadius: BorderRadius.circular(AppConstants.radiusSm),
            ),
            child: Row(
              children: [
                const Icon(LucideIcons.file, size: 16, color: AppColors.success),
                const SizedBox(width: AppConstants.spacingSm),
                Expanded(
                  child: Text(doc, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                ),
                const Icon(LucideIcons.checkCircle, size: 16, color: AppColors.success),
              ],
            ),
          )),
        ],
      ],
    );
  }

  Widget _buildDocUploadButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppConstants.spacingXl),
        decoration: BoxDecoration(
          color: AppColors.bgTertiary,
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          border: Border.all(color: AppColors.border, width: 2),
        ),
        child: Column(
          children: [
            Icon(icon, size: 40, color: AppColors.textMuted),
            const SizedBox(height: AppConstants.spacingMd),
            Text(
              label,
              style: const TextStyle(fontSize: 15, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingLg),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          if (_step > 0)
            Expanded(
              child: AppButton(
                label: 'Back',
                onPressed: _prevStep,
                variant: AppButtonVariant.outline,
              ),
            ),
          if (_step > 0) const SizedBox(width: AppConstants.spacingMd),
          Expanded(
            flex: _step > 0 ? 1 : 2,
            child: AppButton(
              label: _step == _totalSteps - 1 ? 'Submit' : 'Next',
              onPressed: _nextStep,
              variant: AppButtonVariant.primary,
              icon: _step == _totalSteps - 1 ? LucideIcons.checkCircle : null,
            ),
          ),
        ],
      ),
    );
  }
}
