import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../auth/providers/auth_provider.dart';

class PendingScreen extends ConsumerWidget {
  const PendingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Application Status'),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.spacingXl),
        child: Column(
          children: [
            const SizedBox(height: AppConstants.spacingXxl),
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(LucideIcons.hourglass, size: 48, color: AppColors.accent),
            ),
            const SizedBox(height: AppConstants.spacingXl),
            const Text(
              'Under Review',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppConstants.spacingMd),
            Text(
              'Your application is being reviewed. This typically takes 24-48 hours.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: AppConstants.spacingXxl),
            _buildChecklistItem('Profile Submitted', true, true),
            _buildChecklistItem('Documents Uploaded', true, true),
            _buildChecklistItem('Under Review', true, false),
            _buildChecklistItem('Approved', false, false),
            const SizedBox(height: AppConstants.spacingXxl),
            AppButton(
              label: 'Edit Application',
              icon: LucideIcons.edit,
              onPressed: () => context.push('/provider/registration'),
              variant: AppButtonVariant.outline,
            ),
            const SizedBox(height: AppConstants.spacingLg),
            AppButton(
              label: 'Contact Support',
              icon: LucideIcons.headset,
              onPressed: () {
                AppSnackbar.show(
                  context,
                  'Support ticket created. We will get back to you soon.',
                  type: SnackbarType.info,
                );
              },
              variant: AppButtonVariant.primary,
            ),
            const SizedBox(height: AppConstants.spacingXxl),
            TextButton(
              onPressed: () {
                ref.read(authProvider.notifier).logout();
                context.go('/auth/login');
              },
              child: const Text(
                'Logout',
                style: TextStyle(color: AppColors.textMuted, fontSize: 14),
              ),
            ),
            const SizedBox(height: AppConstants.spacingXxl),
          ],
        ),
      ),
    );
  }

  Widget _buildChecklistItem(String label, bool completed, bool highlighted) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppConstants.spacingLg),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: completed
                  ? AppColors.success.withValues(alpha: 0.15)
                  : AppColors.bgTertiary,
              border: Border.all(
                color: completed
                    ? AppColors.success
                    : highlighted
                        ? AppColors.accent
                        : AppColors.border,
                width: 2,
              ),
            ),
            child: completed
                ? const Icon(Icons.check, size: 16, color: AppColors.success)
                : highlighted
                    ? Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.accent,
                        ),
                      )
                    : null,
          ),
          const SizedBox(width: AppConstants.spacingMd),
          Text(
            label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: highlighted ? FontWeight.w600 : FontWeight.w400,
              color: completed
                  ? AppColors.success
                  : highlighted
                      ? AppColors.textPrimary
                      : AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
