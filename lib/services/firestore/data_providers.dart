import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../features/auth/domain/auth_user.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/customer/booking/domain/booking.dart';
import '../../features/customer/complaints/domain/complaint.dart';
import '../../features/customer/ratings/domain/rating.dart';
import '../../features/provider/registration/domain/provider_profile.dart';
import '../../features/shared/notifications/domain/app_notification.dart';
import 'data_service.dart';
import 'mock_data_service.dart';
import 'firebase_data_service.dart';
import 'seed_data.dart';

final dataServiceProvider = Provider<DataService>((ref) {
  try {
    if (Firebase.apps.isNotEmpty) {
      return FirebaseDataService();
    }
  } catch (_) {}
  return MockDataService();
});

final seedDataProvider = FutureProvider<bool>((ref) async {
  return FirestoreSeeder.seedIfEmpty();
});

final providersListProvider = FutureProvider<List<ProviderProfile>>((ref) async {
  final service = ref.watch(dataServiceProvider);
  return service.getProviders();
});

final verifiedProvidersByServiceProvider =
    FutureProvider.family<List<ProviderProfile>, String>((ref, service) async {
  final svc = ref.watch(dataServiceProvider);
  return svc.getVerifiedProvidersByService(service);
});

final providerByIdProvider = FutureProvider.family<ProviderProfile?, String>((ref, id) async {
  final svc = ref.watch(dataServiceProvider);
  return svc.getProviderById(id);
});

final customerBookingsProvider = FutureProvider<List<Booking>>((ref) async {
  final user = ref.watch(authProvider).user;
  if (user == null) return [];
  final svc = ref.watch(dataServiceProvider);
  return svc.getBookingsForCustomer(user.id);
});

final providerBookingsProvider = FutureProvider<List<Booking>>((ref) async {
  final user = ref.watch(authProvider).user;
  if (user == null) return [];
  final svc = ref.watch(dataServiceProvider);
  return svc.getBookingsForProvider(user.id);
});

final bookingByIdProvider = FutureProvider.family<Booking?, String>((ref, id) async {
  final svc = ref.watch(dataServiceProvider);
  return svc.getBookingById(id);
});

final providerRatingsProvider = FutureProvider.family<List<Rating>, String>((ref, providerId) async {
  final svc = ref.watch(dataServiceProvider);
  return svc.getRatingsForProvider(providerId);
});

final customerComplaintsProvider = FutureProvider<List<Complaint>>((ref) async {
  final user = ref.watch(authProvider).user;
  if (user == null) return [];
  final svc = ref.watch(dataServiceProvider);
  return svc.getComplaintsForCustomer(user.id);
});

final userNotificationsProvider = FutureProvider<List<AppNotification>>((ref) async {
  final user = ref.watch(authProvider).user;
  if (user == null) return [];
  final svc = ref.watch(dataServiceProvider);
  return svc.getNotificationsForUser(user.id);
});
