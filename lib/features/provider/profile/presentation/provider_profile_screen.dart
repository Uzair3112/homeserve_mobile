import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../services/firestore/data_providers.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../registration/domain/provider_profile.dart';

class ProviderProfileSettingsScreen extends ConsumerStatefulWidget {
  const ProviderProfileSettingsScreen({super.key});

  @override
  ConsumerState<ProviderProfileSettingsScreen> createState() => _ProviderProfileSettingsScreenState();
}

class _ProviderProfileSettingsScreenState extends ConsumerState<ProviderProfileSettingsScreen> {
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _bioController;
  int _serviceRadius = 10;
  Set<String> _selectedServices = {};
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _phoneController = TextEditingController();
    _bioController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _loadFromProfile(ProviderProfile profile) {
    if (_nameController.text.isNotEmpty) return;
    _nameController.text = profile.displayName;
    _phoneController.text = profile.phone;
    _bioController.text = profile.bio ?? '';
    _serviceRadius = profile.serviceRadiusKm;
    _selectedServices = profile.services.toSet();
  }

  Future<void> _save() async {
    final user = ref.read(authProvider).user;
    if (user == null) return;

    setState(() => _isSaving = true);

    final updates = <String, dynamic>{
      'displayName': _nameController.text.trim(),
      'phone': _phoneController.text.trim(),
      'bio': _bioController.text.trim().isEmpty ? null : _bioController.text.trim(),
      'services': _selectedServices.toList(),
      'serviceRadiusKm': _serviceRadius,
    };

    try {
      final dataService = ref.read(dataServiceProvider);
      await dataService.updateProviderProfile(user.id, updates);
      ref.invalidate(providerByIdProvider(user.id));
      if (mounted) {
        AppSnackbar.show(context, 'Profile saved', type: SnackbarType.success);
      }
    } catch (e) {
      if (mounted) {
        AppSnackbar.show(context, 'Failed to save: $e', type: SnackbarType.error);
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _showServicePicker() async {
    final result = await showDialog<Set<String>>(
      context: context,
      builder: (ctx) {
        Set<String> temp = Set.from(_selectedServices);
        return AlertDialog(
          backgroundColor: AppColors.bgSecondary,
          title: const Text('Select Services', style: TextStyle(color: AppColors.textPrimary)),
          content: SingleChildScrollView(
            child: Wrap(
              spacing: AppConstants.spacingSm,
              runSpacing: AppConstants.spacingSm,
              children: AppConstants.serviceCategories.map((service) {
                final selected = temp.contains(service);
                final label = AppConstants.serviceCategoryLabels[service] ?? service;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      if (selected) {
                        temp.remove(service);
                      } else {
                        temp.add(service);
                      }
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingLg, vertical: AppConstants.spacingMd),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.accent.withValues(alpha: 0.15) : AppColors.bgTertiary,
                      borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                      border: Border.all(color: selected ? AppColors.accent : AppColors.border),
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
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, null),
              child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
            ),
            AppButton(
              label: 'Done',
              onPressed: () => Navigator.pop(ctx, temp),
              variant: AppButtonVariant.primary,
            ),
          ],
        );
      },
    );

    if (result != null) {
      setState(() => _selectedServices = result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    final userId = user?.id ?? '';
    final providerAsync = ref.watch(providerByIdProvider(userId));

    return providerAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: const Center(child: CircularProgressIndicator(color: AppColors.accent)),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: Center(child: Text('Error: $e', style: const TextStyle(color: AppColors.error))),
      ),
      data: (profileData) {
        final profile = profileData;
        if (profile != null) _loadFromProfile(profile);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Profile'),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(AppConstants.spacingLg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: () {
                          AppSnackbar.show(context, 'Photo upload coming soon', type: SnackbarType.info);
                        },
                        child: Stack(
                          children: [
                            CircleAvatar(
                              radius: 48,
                              backgroundColor: AppColors.bgTertiary,
                              child: const Icon(LucideIcons.user, size: 48, color: AppColors.textMuted),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: AppColors.accent,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.camera_alt, size: 16, color: AppColors.bgPrimary),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppConstants.spacingSm),
                      if (profile != null)
                        StatusBadge(status: profile.status == ProviderStatus.verified
                            ? 'verified'
                            : profile.status == ProviderStatus.blocked
                                ? 'blocked'
                                : 'pending_verification'),
                    ],
                  ),
                ),
                const SizedBox(height: AppConstants.spacingXl),
                AppTextField(
                  label: 'Display Name',
                  controller: _nameController,
                ),
                const SizedBox(height: AppConstants.spacingLg),
                AppTextField(
                  label: 'Phone Number',
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: AppConstants.spacingLg),
                AppTextField(
                  label: 'Bio',
                  controller: _bioController,
                  maxLines: 4,
                ),
                const SizedBox(height: AppConstants.spacingXl),
                const Text(
                  'Services',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                ),
                const SizedBox(height: AppConstants.spacingMd),
                Wrap(
                  spacing: AppConstants.spacingSm,
                  runSpacing: AppConstants.spacingSm,
                  children: [
                    ..._selectedServices.map((s) {
                      final label = AppConstants.serviceCategoryLabels[s] ?? s;
                      return Chip(
                        label: Text(label, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13)),
                        backgroundColor: AppColors.bgTertiary,
                        deleteIcon: const Icon(LucideIcons.x, size: 14, color: AppColors.textMuted),
                        onDeleted: () {
                          setState(() => _selectedServices.remove(s));
                        },
                        side: BorderSide.none,
                      );
                    }),
                    ActionChip(
                      label: const Text('+ Add', style: TextStyle(color: AppColors.accent, fontSize: 13)),
                      onPressed: _showServicePicker,
                      backgroundColor: AppColors.bgTertiary,
                      side: BorderSide.none,
                    ),
                  ],
                ),
                const SizedBox(height: AppConstants.spacingXl),
                const Divider(color: AppColors.border),
                const SizedBox(height: AppConstants.spacingMd),
                _buildMenuItem(
                  icon: LucideIcons.clock,
                  title: 'Availability',
                  subtitle: 'Set your working hours',
                  onTap: () => context.push('/provider/availability'),
                ),
                _buildMenuItem(
                  icon: LucideIcons.dollarSign,
                  title: 'Pricing',
                  subtitle: 'Visit fee: Rs. ${profile?.visitFee.toStringAsFixed(0) ?? '0'}',
                  onTap: () => context.push('/provider/pricing'),
                ),
                _buildMenuItem(
                  icon: LucideIcons.star,
                  title: 'Reviews & Ratings',
                  subtitle: '${profile?.ratingAvg.toStringAsFixed(1) ?? '0.0'} ★ (${profile?.ratingCount ?? 0} reviews)',
                  onTap: () => context.push('/provider/reviews'),
                ),
                _buildMenuItem(
                  icon: LucideIcons.fileText,
                  title: 'Verification Documents',
                  subtitle: '${profile?.verificationDocs.length ?? 0} document(s) uploaded',
                  onTap: () => AppSnackbar.show(context, 'Re-upload documents coming soon', type: SnackbarType.info),
                ),
                const SizedBox(height: AppConstants.spacingMd),
                _buildThemeToggle(),
                const SizedBox(height: AppConstants.spacingXl),
                const Text(
                  'Service Radius',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                ),
                const SizedBox(height: AppConstants.spacingMd),
                Row(
                  children: [
                    const Text('5 km', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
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
                    const Text('20 km', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                  ],
                ),
                Center(
                  child: Text(
                    '$_serviceRadius km',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.accent),
                  ),
                ),
                const SizedBox(height: AppConstants.spacingXl),
                const Divider(color: AppColors.border),
                const SizedBox(height: AppConstants.spacingMd),
                AppButton(
                  label: 'Save Changes',
                  onPressed: _isSaving ? null : _save,
                  variant: AppButtonVariant.primary,
                  loading: _isSaving,
                ),
                const SizedBox(height: AppConstants.spacingXl),
                const Divider(color: AppColors.border),
                const SizedBox(height: AppConstants.spacingMd),
                Container(
                  padding: const EdgeInsets.all(AppConstants.spacingLg),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(AppConstants.radiusMd),
                    border: Border.all(color: AppColors.error.withValues(alpha: 0.2)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Danger Zone',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.error),
                      ),
                      const SizedBox(height: AppConstants.spacingSm),
                      const Text(
                        'Permanently delete your account and all associated data.',
                        style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: AppConstants.spacingMd),
                      AppButton(
                        label: 'Delete Account',
                        variant: AppButtonVariant.destructive,
                        onPressed: () => _showDeleteDialog(context),
                        icon: LucideIcons.trash2,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppConstants.spacingLg),
                AppButton(
                  label: 'Sign Out',
                  icon: LucideIcons.logOut,
                  onPressed: () {
                    ref.read(authProvider.notifier).logout();
                    context.go('/auth/login');
                  },
                  variant: AppButtonVariant.destructive,
                ),
                const SizedBox(height: AppConstants.spacingXxl),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildThemeToggle() {
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.spacingSm),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.bgTertiary,
            borderRadius: BorderRadius.circular(AppConstants.radiusSm),
          ),
          child: Icon(isDark ? LucideIcons.moon : LucideIcons.sun, size: 20, color: AppColors.accent),
        ),
        title: Text(
          isDark ? 'Dark Mode' : 'Light Mode',
          style: const TextStyle(fontSize: 15, color: AppColors.textPrimary),
        ),
        subtitle: const Text(
          'Toggle appearance',
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        trailing: Switch(
          value: isDark,
          onChanged: (_) {
            ref.read(themeModeProvider.notifier).state =
                isDark ? ThemeMode.light : ThemeMode.dark;
          },
          activeColor: AppColors.accent,
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.bgTertiary,
          borderRadius: BorderRadius.circular(AppConstants.radiusSm),
        ),
        child: Icon(icon, size: 20, color: AppColors.accent),
      ),
      title: Text(title, style: const TextStyle(color: AppColors.textPrimary, fontSize: 15)),
      subtitle: Text(subtitle, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
      trailing: const Icon(LucideIcons.chevronRight, size: 18, color: AppColors.textMuted),
      onTap: onTap,
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgSecondary,
        title: const Text('Delete Account', style: TextStyle(color: AppColors.textPrimary)),
        content: const Text(
          'Are you sure? This action cannot be undone.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final svc = ref.read(dataServiceProvider);
              final authNotifier = ref.read(authProvider.notifier);
              await authNotifier.deleteAccount(svc);
              if (ctx.mounted) context.go('/auth/login');
            },
            child: const Text('Delete', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
