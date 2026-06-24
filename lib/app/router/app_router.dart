import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/providers/mock_auth_provider.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/customer/navigation/customer_shell.dart';
import '../../features/customer/home/presentation/customer_home_screen.dart';
import '../../features/customer/bookings/presentation/customer_bookings_screen.dart';
import '../../features/provider/navigation/provider_shell.dart';
import '../../features/provider/dashboard/presentation/provider_dashboard_screen.dart';
import '../../features/provider/jobs/presentation/provider_jobs_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      final isLoggingIn = state.matchedLocation == '/login';

      if (authState == AuthRole.unauthenticated) {
        return '/login';
      }

      if (isLoggingIn) {
        if (authState == AuthRole.customer) return '/customer/home';
        if (authState == AuthRole.provider) return '/provider/dashboard';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      // Customer Role Base Shell Configuration
      ShellRoute(
        builder: (context, state, child) => CustomerShell(child: child),
        routes: [
          GoRoute(
            path: '/customer/home',
            builder: (context, state) => const CustomerHomeScreen(),
          ),
          GoRoute(
            path: '/customer/bookings',
            builder: (context, state) => const CustomerBookingsScreen(),
          ),
        ],
      ),
      // Provider Role Base Shell Configuration
      ShellRoute(
        builder: (context, state, child) => ProviderShell(child: child),
        routes: [
          GoRoute(
            path: '/provider/dashboard',
            builder: (context, state) => const ProviderDashboardScreen(),
          ),
          GoRoute(
            path: '/provider/jobs',
            builder: (context, state) => const ProviderJobsScreen(),
          ),
        ],
      ),
    ],
  );
});