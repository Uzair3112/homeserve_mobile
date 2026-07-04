import 'package:flutter/material.dart';

/// Theme-aware color extension. Access via `context.themeColors.xxx`
/// instead of the static `AppColors.xxx`.
@immutable
class ThemeColors extends ThemeExtension<ThemeColors> {
  final Color bgPrimary;
  final Color bgSecondary;
  final Color bgTertiary;
  final Color accent;
  final Color accentHover;
  final Color onAccent;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color border;
  final Color success;
  final Color error;
  final Color warning;

  const ThemeColors({
    required this.bgPrimary,
    required this.bgSecondary,
    required this.bgTertiary,
    required this.accent,
    required this.accentHover,
    required this.onAccent,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.border,
    required this.success,
    required this.error,
    required this.warning,
  });

  static const dark = ThemeColors(
    bgPrimary: Color(0xFF1A1A18),
    bgSecondary: Color(0xFF222220),
    bgTertiary: Color(0xFF2A2A28),
    accent: Color(0xFFEF9F27),
    accentHover: Color(0xFFD4891A),
    onAccent: Color(0xFF1A1A18),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFFB0AFA8),
    textMuted: Color(0xFF6B6A64),
    border: Color(0xFF333330),
    success: Color(0xFF22C55E),
    error: Color(0xFFEF4444),
    warning: Color(0xFFF59E0B),
  );

  static const light = ThemeColors(
    bgPrimary: Color(0xFFFCFBF8),
    bgSecondary: Color(0xFFF4F2ED),
    bgTertiary: Color(0xFFE2DFD6),
    accent: Color(0xFFD4891A),
    accentHover: Color(0xFFB8730F),
    onAccent: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF1F1E1B),
    textSecondary: Color(0xFF3D3B37),
    textMuted: Color(0xFF6B6963),
    border: Color(0xFFD4D0C4),
    success: Color(0xFF16A34A),
    error: Color(0xFFDC2626),
    warning: Color(0xFFD97706),
  );

  @override
  ThemeColors copyWith({
    Color? bgPrimary,
    Color? bgSecondary,
    Color? bgTertiary,
    Color? accent,
    Color? accentHover,
    Color? onAccent,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? border,
    Color? success,
    Color? error,
    Color? warning,
  }) {
    return ThemeColors(
      bgPrimary: bgPrimary ?? this.bgPrimary,
      bgSecondary: bgSecondary ?? this.bgSecondary,
      bgTertiary: bgTertiary ?? this.bgTertiary,
      accent: accent ?? this.accent,
      accentHover: accentHover ?? this.accentHover,
      onAccent: onAccent ?? this.onAccent,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      border: border ?? this.border,
      success: success ?? this.success,
      error: error ?? this.error,
      warning: warning ?? this.warning,
    );
  }

  @override
  ThemeColors lerp(ThemeExtension<ThemeColors>? other, double t) {
    if (other is! ThemeColors) return this;
    return ThemeColors(
      bgPrimary: Color.lerp(bgPrimary, other.bgPrimary, t)!,
      bgSecondary: Color.lerp(bgSecondary, other.bgSecondary, t)!,
      bgTertiary: Color.lerp(bgTertiary, other.bgTertiary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentHover: Color.lerp(accentHover, other.accentHover, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      border: Color.lerp(border, other.border, t)!,
      success: Color.lerp(success, other.success, t)!,
      error: Color.lerp(error, other.error, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
    );
  }
}

/// Convenience: `context.themeColors.bgPrimary` instead of
/// `Theme.of(context).extension<ThemeColors>()!.bgPrimary`
extension ThemeColorsContext on BuildContext {
  ThemeColors get themeColors => Theme.of(this).extension<ThemeColors>()!;
}
