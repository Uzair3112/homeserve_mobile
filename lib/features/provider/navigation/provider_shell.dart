import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_snackbar.dart';

class ProviderShell extends ConsumerStatefulWidget {
  final Widget child;
  const ProviderShell({required this.child, super.key});

  @override
  ConsumerState<ProviderShell> createState() => _ProviderShellState();
}

class _ProviderShellState extends ConsumerState<ProviderShell> {
  DateTime? _lastBackPress;

  int _getSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith('/provider/jobs')) return 1;
    if (location.startsWith('/provider/profile')) return 2;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        final router = GoRouter.of(context);
        if (router.canPop()) {
          router.pop();
          return;
        }
        if (_lastBackPress == null ||
            DateTime.now().difference(_lastBackPress!) > const Duration(seconds: 2)) {
          _lastBackPress = DateTime.now();
          AppSnackbar.show(context, 'Press back again to exit', type: SnackbarType.info);
          return;
        }
        SystemNavigator.pop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('HomeServe'),
          actions: [
            IconButton(
              icon: const Icon(LucideIcons.bell),
              onPressed: () => context.push('/notifications'),
            ),
          ],
        ),
        body: widget.child,
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _getSelectedIndex(context),
          onTap: (index) {
            if (index == 0) context.go('/provider/dashboard');
            if (index == 1) context.go('/provider/jobs');
            if (index == 2) context.go('/provider/profile');
          },
          items: const [
            BottomNavigationBarItem(icon: Icon(LucideIcons.layoutDashboard), label: 'Dashboard'),
            BottomNavigationBarItem(icon: Icon(LucideIcons.briefcase), label: 'Jobs'),
            BottomNavigationBarItem(icon: Icon(LucideIcons.user), label: 'Profile'),
          ],
        ),
        backgroundColor: AppColors.bgPrimary,
      ),
    );
  }
}
