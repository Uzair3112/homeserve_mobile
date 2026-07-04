import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../services/firestore/data_providers.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../auth/domain/auth_user.dart';

class CustomerProfileScreen extends ConsumerStatefulWidget {
  const CustomerProfileScreen({super.key});

  @override
  ConsumerState<CustomerProfileScreen> createState() => _CustomerProfileScreenState();
}

class _CustomerProfileScreenState extends ConsumerState<CustomerProfileScreen> {
  bool _editing = false;
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _startEditing(AuthUser user) {
    _nameController.text = user.name;
    _phoneController.text = user.phone;
    setState(() => _editing = true);
  }

  Future<void> _saveProfile() async {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    if (name.isEmpty) {
      AppSnackbar.show(context, 'Name cannot be empty', type: SnackbarType.error);
      return;
    }
    if (phone.length < 10) {
      AppSnackbar.show(context, 'Please enter a valid phone number', type: SnackbarType.error);
      return;
    }

    setState(() => _saving = true);
    try {
      final svc = ref.read(dataServiceProvider);
      final user = ref.read(authProvider).user;
      if (user == null) return;
      await svc.updateCustomerProfile(user.id, {'name': name, 'phone': phone});
      ref.invalidate(authProvider);
      setState(() {
        _editing = false;
        _saving = false;
      });
      AppSnackbar.show(context, 'Profile updated', type: SnackbarType.success);
    } catch (e) {
      setState(() => _saving = false);
      AppSnackbar.show(context, 'Failed to update profile', type: SnackbarType.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final user = authState.user;

    if (user == null) {
      return const Center(child: Text('Not logged in', style: TextStyle(color: AppColors.textSecondary)));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.spacingLg),
        children: [
          _buildUserHeader(user),
          if (_editing) ...[
            const SizedBox(height: AppConstants.spacingLg),
            AppTextField(
              label: 'Full Name',
              controller: _nameController,
            ),
            const SizedBox(height: AppConstants.spacingMd),
            AppTextField(
              label: 'Phone Number',
              controller: _phoneController,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: AppConstants.spacingMd),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Cancel',
                    onPressed: () => setState(() => _editing = false),
                    variant: AppButtonVariant.outline,
                  ),
                ),
                const SizedBox(width: AppConstants.spacingMd),
                Expanded(
                  child: AppButton(
                    label: 'Save',
                    onPressed: _saveProfile,
                    loading: _saving,
                    variant: AppButtonVariant.primary,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: AppConstants.spacingXl),
          _buildMenuTile(context, LucideIcons.pencil, 'Edit Profile', () => _startEditing(user)),
          _buildMenuTile(context, LucideIcons.mapPin, 'Saved Addresses', () {}),
          _buildMenuTile(context, LucideIcons.lock, 'Change Password', () {}),
          _buildMenuTile(context, LucideIcons.bell, 'Notification Preferences', () => context.push('/notifications')),
          const SizedBox(height: AppConstants.spacingXl),
          _buildThemeToggle(),
          const SizedBox(height: AppConstants.spacingXl),
          const Divider(color: AppColors.border),
          const SizedBox(height: AppConstants.spacingXl),
          _buildDangerZone(context),
          const SizedBox(height: AppConstants.spacingXxl),
          AppButton(
            label: 'Sign Out',
            variant: AppButtonVariant.destructive,
            onPressed: () {
              ref.read(authProvider.notifier).logout();
              context.go('/auth/login');
            },
            icon: LucideIcons.logOut,
          ),
          const SizedBox(height: AppConstants.spacingXl),
        ],
      ),
    );
  }

  Widget _buildUserHeader(AuthUser user) {
    return Column(
      children: [
        CircleAvatar(
          radius: 48,
          backgroundColor: AppColors.bgTertiary,
          backgroundImage: user.photoUrl != null ? NetworkImage(user.photoUrl!) : null,
          child: user.photoUrl == null
              ? const Icon(LucideIcons.user, size: 48, color: AppColors.textMuted)
              : null,
        ),
        const SizedBox(height: AppConstants.spacingMd),
        Text(
          user.name,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
        ),
        const SizedBox(height: AppConstants.spacingXs),
        Text(
          user.email,
          style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppConstants.spacingXs),
        Text(
          user.phone,
          style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildMenuTile(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.spacingSm),
      child: ListTile(
        leading: Icon(icon, color: AppColors.textSecondary, size: 22),
        title: Text(label, style: const TextStyle(fontSize: 15, color: AppColors.textPrimary)),
        trailing: const Icon(LucideIcons.chevronRight, size: 18, color: AppColors.textMuted),
        onTap: onTap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusSm),
        ),
        tileColor: AppColors.bgSecondary,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingLg, vertical: 2),
      ),
    );
  }

  Widget _buildThemeToggle() {
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.spacingSm),
      child: ListTile(
        leading: Icon(isDark ? LucideIcons.moon : LucideIcons.sun, color: AppColors.textSecondary, size: 22),
        title: Text(
          isDark ? 'Dark Mode' : 'Light Mode',
          style: const TextStyle(fontSize: 15, color: AppColors.textPrimary),
        ),
        trailing: Switch(
          value: isDark,
          onChanged: (_) {
            ref.read(themeModeProvider.notifier).state =
                isDark ? ThemeMode.light : ThemeMode.dark;
          },
          activeColor: AppColors.accent,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusSm),
        ),
        tileColor: AppColors.bgSecondary,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingLg, vertical: 2),
      ),
    );
  }

  Widget _buildDangerZone(BuildContext context) {
    return Container(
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
            },
            child: const Text('Delete', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
