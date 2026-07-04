import 'package:flutter/material.dart';

/// Holds the 13 colour values for a single palette (dark or light).
@immutable
class AppColorsPalette {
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

  const AppColorsPalette({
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

  static const dark = AppColorsPalette(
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

  static const light = AppColorsPalette(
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
}

/// Backward-compatible static API — always resolves to the **current**
/// theme's palette so every one of the 200+ existing `AppColors.xxx`
/// references automatically picks up light or dark colours.
///
/// [AppColors.apply] is called from [HomeServeApp] whenever the
/// [ThemeMode] changes.
class AppColors {
  AppColors._();

  static AppColorsPalette _current = AppColorsPalette.dark;

  /// Returns the palette active for the current theme.
  static AppColorsPalette get current => _current;

  /// Switches the palette returned by every static getter below.
  /// Call this from your top-level widget when [ThemeMode] changes.
  static void apply(AppColorsPalette palette) {
    _current = palette;
  }

  // ── Convenience getters (delegate to [_current]) ──────────────────────
  static Color get bgPrimary => _current.bgPrimary;
  static Color get bgSecondary => _current.bgSecondary;
  static Color get bgTertiary => _current.bgTertiary;
  static Color get accent => _current.accent;
  static Color get accentHover => _current.accentHover;
  static Color get onAccent => _current.onAccent;
  static Color get textPrimary => _current.textPrimary;
  static Color get textSecondary => _current.textSecondary;
  static Color get textMuted => _current.textMuted;
  static Color get border => _current.border;
  static Color get success => _current.success;
  static Color get error => _current.error;
  static Color get warning => _current.warning;
}
