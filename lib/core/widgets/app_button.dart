import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../constants/app_constants.dart';

enum AppButtonVariant { primary, outline, ghost, destructive }

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool loading;
  final bool disabled;
  final IconData? icon;
  final double? width;
  final double height;

  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.loading = false,
    this.disabled = false,
    this.icon,
    this.width,
    this.height = 48,
  });

  bool get _isDisabled => disabled || loading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: switch (variant) {
        AppButtonVariant.primary => _buildElevated(),
        AppButtonVariant.outline => _buildOutlined(),
        AppButtonVariant.ghost => _buildText(),
        AppButtonVariant.destructive => _buildElevated(
            bgColor: AppColors.error,
            fgColor: Colors.white,
          ),
      },
    );
  }

  Widget _buildElevated({Color? bgColor, Color? fgColor}) {
    return ElevatedButton(
      onPressed: _isDisabled ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: bgColor ?? AppColors.accent,
        foregroundColor: fgColor ?? AppColors.bgPrimary,
        disabledBackgroundColor: AppColors.bgTertiary,
        disabledForegroundColor: AppColors.textMuted,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusSm),
        ),
        elevation: 0,
      ),
      child: _content,
    );
  }

  Widget _buildOutlined() {
    return OutlinedButton(
      onPressed: _isDisabled ? null : onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.accent,
        disabledForegroundColor: AppColors.textMuted,
        side: BorderSide(
          color: _isDisabled ? AppColors.border : AppColors.accent,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusSm),
        ),
      ),
      child: _content,
    );
  }

  Widget _buildText() {
    return TextButton(
      onPressed: _isDisabled ? null : onPressed,
      style: TextButton.styleFrom(
        foregroundColor: AppColors.accent,
        disabledForegroundColor: AppColors.textMuted,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusSm),
        ),
      ),
      child: _content,
    );
  }

  Widget get _content {
    if (loading) {
      return const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: Colors.white,
        ),
      );
    }
    if (icon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      );
    }
    return Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16));
  }
}
