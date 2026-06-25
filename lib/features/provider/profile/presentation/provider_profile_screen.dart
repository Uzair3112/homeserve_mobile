import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../auth/providers/auth_provider.dart';

class ProviderProfileSettingsScreen extends ConsumerStatefulWidget {
  const ProviderProfileSettingsScreen({super.key});

  @override
  ConsumerState<ProviderProfileSettingsScreen> createState() => _ProviderProfileSettingsScreenState();
}

class _ProviderProfileSettingsScreenState extends ConsumerState<ProviderProfileSettingsScreen> {
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _bioController;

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

  void _loadProviderData(Map<String, dynamic>? provider) {
    if (provider == null) return;
    _nameController.text = provider['displayName'] as String? ?? '';
    _phoneController.text = provider['phone'] as String? ?? '';
    _bioController.text = provider['bio'] as String? ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    final userId = user?.id ?? '';
    final providerData = ref.watch(mockProviderByIdProvider(userId));

    if (providerData != null && _nameController.text.isEmpty) {
      _loadProviderData(providerData);
    }

    final services = providerData?['services'] as List<dynamic>? ?? [];
    final ratingAvg = (providerData?['ratingAvg'] as num?)?.toDouble() ?? 0;
    final ratingCount = providerData?['ratingCount'] as int? ?? 0;
    final verificationDocs = providerData?['verificationDocs'] as List<dynamic>? ?? [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.bell),
            onPressed: () => context.go('/notifications'),
          ),
        ],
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
                  StatusBadge(status: providerData?['status'] as String? ?? 'pending_verification'),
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
                ...services.map((s) {
                  final label = AppConstants.serviceCategoryLabels[s as String] ?? s;
                  return Chip(
                    label: Text(label, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13)),
                    backgroundColor: AppColors.bgTertiary,
                    deleteIcon: const Icon(LucideIcons.x, size: 14, color: AppColors.textMuted),
                    onDeleted: () {},
                    side: BorderSide.none,
                  );
                }),
                ActionChip(
                  label: const Text('+ Add', style: TextStyle(color: AppColors.accent, fontSize: 13)),
                  onPressed: () {
                    AppSnackbar.show(context, 'Add service coming soon', type: SnackbarType.info);
                  },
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
              title: 'Availability & Pricing',
              subtitle: 'Set your working hours and service fees',
              onTap: () {
                context.go('/provider/availability');
              },
            ),
            _buildMenuItem(
              icon: LucideIcons.dollarSign,
              title: 'Pricing',
              subtitle: 'Manage service fees',
              onTap: () {
                context.go('/provider/pricing');
              },
            ),
            _buildMenuItem(
              icon: LucideIcons.star,
              title: 'Reviews & Ratings',
              subtitle: '$ratingAvg ★ ($ratingCount reviews)',
              onTap: () {
                context.go('/provider/reviews');
              },
            ),
            _buildMenuItem(
              icon: LucideIcons.fileText,
              title: 'Verification Documents',
              subtitle: '${verificationDocs.length} document(s) uploaded',
              onTap: () {
                AppSnackbar.show(context, 'Re-upload documents coming soon', type: SnackbarType.info);
              },
            ),
            const SizedBox(height: AppConstants.spacingXl),
            const Divider(color: AppColors.border),
            const SizedBox(height: AppConstants.spacingMd),
            AppButton(
              label: 'Save Changes',
              onPressed: () {
                if (providerData == null) return;
                providerData['displayName'] = _nameController.text;
                providerData['phone'] = _phoneController.text;
                providerData['bio'] = _bioController.text.isEmpty ? null : _bioController.text;
                ref.invalidate(mockProviderByIdProvider(userId));
                AppSnackbar.show(context, 'Profile updated', type: SnackbarType.success);
              },
              variant: AppButtonVariant.primary,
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
}
