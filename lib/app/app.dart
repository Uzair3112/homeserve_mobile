import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../core/theme/theme_provider.dart';
import 'router/app_router.dart';

class HomeServeApp extends ConsumerWidget {
  const HomeServeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeModeProvider);

    AppColorsPalette palette;
    switch (themeMode) {
      case ThemeMode.light:
        palette = AppColorsPalette.light;
      case ThemeMode.dark:
        palette = AppColorsPalette.dark;
      case ThemeMode.system:
        palette = MediaQuery.platformBrightnessOf(context) == Brightness.dark
            ? AppColorsPalette.dark
            : AppColorsPalette.light;
    }
    AppColors.apply(palette);

    return MaterialApp.router(
      title: 'HomeServe',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}