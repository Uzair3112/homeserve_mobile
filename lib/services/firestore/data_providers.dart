import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:geolocator/geolocator.dart';
import '../../core/utils/geo_utils.dart';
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

final allProvidersMapProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final svc = ref.watch(dataServiceProvider);
  final providers = await svc.getProviders();
  return providers
    .map((p) => <String, dynamic>{
      'id': p.id,
      'displayName': p.displayName,
      'photoUrl': p.photoUrl,
      'phone': p.phone,
      'email': p.email,
      'bio': p.bio,
      'services': p.services,
      'visitFee': p.visitFee,
      'workingHours': p.workingHours.map((k, v) => MapEntry(k, {
        'open': v.open,
        'close': v.close,
        'isOff': v.isOff,
      })),
      'serviceRadiusKm': p.serviceRadiusKm,
      'location': p.location != null ? {'lat': p.location!.lat, 'lng': p.location!.lng} : null,
      'geohash': p.geohash,
      'status': p.status == ProviderStatus.verified ? 'verified' : 'pending_verification',
      'isOnline': p.isOnline,
      'ratingAvg': p.ratingAvg,
      'ratingCount': p.ratingCount,
      'verificationDocs': p.verificationDocs,
      'createdAt': p.createdAt,
    })
    .toList();
});

final currentLocationProvider = FutureProvider<Position?>((ref) async {
  try {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return null;
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      return null;
    }
    return await Geolocator.getCurrentPosition();
  } catch (_) {
    return null;
  }
});

final nearbyProvidersProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final providers = await ref.watch(allProvidersMapProvider.future);
  final location = await ref.watch(currentLocationProvider.future);
  if (location == null) return providers;
  const maxDistanceKm = 20;
  return providers.where((p) {
    final loc = p['location'] as Map<String, dynamic>?;
    if (loc == null) return false;
    final lat = (loc['lat'] as num).toDouble();
    final lng = (loc['lng'] as num).toDouble();
    final distance = calculateDistance(location.latitude, location.longitude, lat, lng);
    return distance <= maxDistanceKm;
  }).toList();
});

final providerByIdMapProvider = FutureProvider.family<Map<String, dynamic>?, String>((ref, id) async {
  final svc = ref.watch(dataServiceProvider);
  final p = await svc.getProviderById(id);
  if (p == null) return null;
  return <String, dynamic>{
    'id': p.id,
    'displayName': p.displayName,
    'photoUrl': p.photoUrl,
    'phone': p.phone,
    'email': p.email,
    'bio': p.bio,
    'services': p.services,
    'visitFee': p.visitFee,
    'workingHours': p.workingHours.map((k, v) => MapEntry(k, {
      'open': v.open,
      'close': v.close,
      'isOff': v.isOff,
    })),
    'serviceRadiusKm': p.serviceRadiusKm,
    'location': p.location != null ? {'lat': p.location!.lat, 'lng': p.location!.lng} : null,
    'geohash': p.geohash,
    'status': p.status == ProviderStatus.verified ? 'verified' : 'pending_verification',
    'isOnline': p.isOnline,
    'ratingAvg': p.ratingAvg,
    'ratingCount': p.ratingCount,
    'verificationDocs': p.verificationDocs,
    'createdAt': p.createdAt,
  };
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
