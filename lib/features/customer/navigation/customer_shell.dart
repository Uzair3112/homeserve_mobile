import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_snackbar.dart';

class CustomerShell extends ConsumerStatefulWidget {
  final Widget child;
  const CustomerShell({required this.child, super.key});

  @override
  ConsumerState<CustomerShell> createState() => _CustomerShellState();
}

class _CustomerShellState extends ConsumerState<CustomerShell> {
  DateTime? _lastBackPress;

  int _getSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith('/customer/bookings')) return 1;
    if (location.startsWith('/customer/complaints')) return 2;
    if (location.startsWith('/customer/profile')) return 3;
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
            if (index == 0) context.go('/customer/home');
            if (index == 1) context.go('/customer/bookings');
            if (index == 2) context.go('/customer/complaints');
            if (index == 3) context.go('/customer/profile');
          },
          items: const [
            BottomNavigationBarItem(icon: Icon(LucideIcons.home), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(LucideIcons.calendar), label: 'Bookings'),
            BottomNavigationBarItem(icon: Icon(LucideIcons.alertTriangle), label: 'Complaints'),
            BottomNavigationBarItem(icon: Icon(LucideIcons.user), label: 'Profile'),
          ],
        ),
        backgroundColor: AppColors.bgPrimary,
      ),
    );
  }
}
