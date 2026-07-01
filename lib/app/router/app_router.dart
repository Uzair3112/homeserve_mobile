import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/auth/domain/auth_user.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/signup_screen.dart';
import '../../features/auth/presentation/otp_screen.dart';
import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/splash/presentation/splash_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/customer/navigation/customer_shell.dart';
import '../../features/customer/home/presentation/customer_home_screen.dart';
import '../../features/customer/bookings/presentation/customer_bookings_screen.dart';
import '../../features/customer/discovery/presentation/discovery_screen.dart';
import '../../features/customer/provider_profile/presentation/provider_profile_screen.dart';
import '../../features/customer/booking/presentation/create_booking_screen.dart';
import '../../features/customer/booking/presentation/booking_detail_screen.dart';
import '../../features/customer/ratings/presentation/rate_booking_screen.dart';
import '../../features/customer/complaints/presentation/complaints_screen.dart';
import '../../features/customer/complaints/presentation/new_complaint_screen.dart';
import '../../features/customer/profile/presentation/customer_profile_screen.dart';
import '../../features/provider/navigation/provider_shell.dart';
import '../../features/provider/dashboard/presentation/provider_dashboard_screen.dart';
import '../../features/provider/jobs/presentation/provider_jobs_screen.dart';
import '../../features/provider/registration/presentation/registration_screen.dart';
import '../../features/provider/pending/presentation/pending_screen.dart';
import '../../features/provider/profile/presentation/provider_profile_screen.dart';
import '../../features/provider/availability/presentation/availability_screen.dart';
import '../../features/provider/pricing/presentation/pricing_screen.dart';
import '../../features/provider/reviews/presentation/provider_reviews_screen.dart';
import '../../features/shared/notifications/presentation/notifications_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final authState = ref.read(authProvider);
      final location = state.matchedLocation;
      final isAuthRoute = location.startsWith('/auth');
      final isSplash = location == '/splash';
      final isOnboarding = location == '/onboarding';
      final isPublicRoute = isAuthRoute || isSplash || isOnboarding;

      if (authState.status == AuthStatus.unauthenticated) {
        return isPublicRoute ? null : '/auth/login';
      }

      if (authState.isAuthenticated && isPublicRoute) {
        if (authState.isProvider) {
          return '/provider/dashboard';
        }
        return '/customer/home';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/auth/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/auth/signup',
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: '/auth/otp',
        builder: (context, state) => const OtpScreen(),
      ),
      GoRoute(
        path: '/auth/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => CustomerShell(child: child),
        routes: [
          GoRoute(
            path: '/customer/home',
            pageBuilder: (context, state) => const NoTransitionPage(child: CustomerHomeScreen()),
          ),
          GoRoute(
            path: '/customer/bookings',
            pageBuilder: (context, state) => const NoTransitionPage(child: CustomerBookingsScreen()),
          ),
          GoRoute(
            path: '/customer/complaints',
            pageBuilder: (context, state) => const NoTransitionPage(child: ComplaintsScreen()),
          ),
          GoRoute(
            path: '/customer/profile',
            pageBuilder: (context, state) => const NoTransitionPage(child: CustomerProfileScreen()),
          ),
        ],
      ),
      GoRoute(
        path: '/customer/discovery',
        builder: (context, state) => const DiscoveryScreen(),
      ),
      GoRoute(
        path: '/customer/provider-profile/:id',
        builder: (context, state) => ProviderProfileScreen(providerId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/customer/create-booking',
        builder: (context, state) => const CreateBookingScreen(),
      ),
      GoRoute(
        path: '/customer/booking/:id',
        builder: (context, state) => BookingDetailScreen(bookingId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/customer/rate/:bookingId',
        builder: (context, state) => RateBookingScreen(bookingId: state.pathParameters['bookingId']!),
      ),
      GoRoute(
        path: '/customer/new-complaint',
        builder: (context, state) => const NewComplaintScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => ProviderShell(child: child),
        routes: [
          GoRoute(
            path: '/provider/dashboard',
            pageBuilder: (context, state) => const NoTransitionPage(child: ProviderDashboardScreen()),
          ),
          GoRoute(
            path: '/provider/jobs',
            pageBuilder: (context, state) => const NoTransitionPage(child: ProviderJobsScreen()),
          ),
          GoRoute(
            path: '/provider/profile',
            pageBuilder: (context, state) => const NoTransitionPage(child: ProviderProfileSettingsScreen()),
          ),
        ],
      ),
      GoRoute(
        path: '/provider/registration',
        builder: (context, state) => const RegistrationScreen(),
      ),
      GoRoute(
        path: '/provider/pending',
        builder: (context, state) => const PendingScreen(),
      ),
      GoRoute(
        path: '/provider/availability',
        builder: (context, state) => const AvailabilityScreen(),
      ),
      GoRoute(
        path: '/provider/pricing',
        builder: (context, state) => const PricingScreen(),
      ),
      GoRoute(
        path: '/provider/reviews',
        builder: (context, state) => const ProviderReviewsScreen(),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),
    ],
  );

  ref.listen(authProvider, (prev, next) {
    router.refresh();
  });

  return router;
});
