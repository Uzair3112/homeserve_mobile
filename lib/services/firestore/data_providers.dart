import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:geolocator/geolocator.dart';
import '../../core/utils/geo_utils.dart';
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
  return providers.where((p) => p.isOnline)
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

final nearbyProvidersByServiceProvider = FutureProvider.family<List<Map<String, dynamic>>, String>((ref, service) async {
  final svc = ref.watch(dataServiceProvider);
  final profiles = await svc.getVerifiedProvidersByService(service);
  final location = await ref.watch(currentLocationProvider.future);

  final online = profiles.where((p) => p.isOnline);
  final providers = online.map((p) => <String, dynamic>{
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
  }).toList();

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

final currentProviderProfileIdProvider = FutureProvider<String?>((ref) async {
  final user = ref.watch(authProvider).user;
  if (user == null) return null;

  final svc = ref.watch(dataServiceProvider);
  final directProfile = await svc.getProviderById(user.id);
  if (directProfile != null) return directProfile.id;

  final providers = await svc.getProviders();
  for (final provider in providers) {
    if (provider.email.toLowerCase() == user.email.toLowerCase()) {
      return provider.id;
    }
  }

  return user.id;
});

final providerByIdProvider = FutureProvider.family<ProviderProfile?, String>((ref, id) async {
  final svc = ref.watch(dataServiceProvider);
  return svc.getProviderById(id);
});

String _bookingStatusToString(BookingStatus s) {
  switch (s) {
    case BookingStatus.inProgress: return 'in_progress';
    case BookingStatus.awaitingConfirmation: return 'awaiting_confirmation';
    default: return s.name;
  }
}

Map<String, dynamic> _bookingToMap(Booking b) {
  return <String, dynamic>{
    'id': b.id,
    'customerId': b.customerId,
    'providerId': b.providerId,
    'customerName': b.customerName,
    'customerPhone': b.customerPhone,
    'providerName': b.providerName,
    'providerPhone': b.providerPhone,
    'providerPhoto': b.providerPhoto,
    'service': b.service,
    'status': _bookingStatusToString(b.status),
    'scheduledAt': b.scheduledAt,
    'address': {
      'text': b.address.text,
      'lat': b.address.lat,
      'lng': b.address.lng,
    },
    'scope': b.scope,
    'notes': b.notes,
    'visitFee': b.visitFee,
    'workFee': b.workFee,
    'totalFee': b.totalFee,
    'paymentMethod': b.paymentMethod,
    'cancelledBy': b.cancelledBy,
    'cancelReason': b.cancelReason,
    'statusHistory': b.statusHistory.map((h) => {
      'status': _bookingStatusToString(h.status),
      'at': h.at,
      'by': h.by,
    }).toList(),
    'createdAt': b.createdAt,
  };
}

final customerBookingsProvider = StreamProvider<List<Booking>>((ref) {
  final user = ref.watch(authProvider).user;
  if (user == null) return const Stream.empty();
  final svc = ref.watch(dataServiceProvider);
  return svc.watchBookingsForCustomer(user.id);
});

final providerBookingsProvider = StreamProvider<List<Booking>>((ref) async* {
  final user = ref.watch(authProvider).user;
  if (user == null) {
    yield const [];
    return;
  }

  final svc = ref.watch(dataServiceProvider);

  String providerId = user.id;
  final directProfile = await svc.getProviderById(user.id);
  if (directProfile != null) {
    providerId = directProfile.id;
  } else {
    final providers = await svc.getProviders();
    for (final provider in providers) {
      if (provider.email.toLowerCase() == user.email.toLowerCase()) {
        providerId = provider.id;
        break;
      }
    }
  }

  yield* svc.watchBookingsForProvider(providerId);
});

final bookingByIdProvider = StreamProvider.family<Booking?, String>((ref, id) {
  final svc = ref.watch(dataServiceProvider);
  return svc.watchBookingById(id);
});

final customerBookingsMapProvider = StreamProvider<List<Map<String, dynamic>>>((ref) {
  return ref.watch(customerBookingsProvider.stream).map((bookings) => bookings.map(_bookingToMap).toList());
});

final providerBookingsMapProvider = StreamProvider<List<Map<String, dynamic>>>((ref) {
  return ref.watch(providerBookingsProvider.stream).map((bookings) => bookings.map(_bookingToMap).toList());
});

final bookingByIdMapProvider = StreamProvider.family<Map<String, dynamic>?, String>((ref, id) {
  return ref.watch(bookingByIdProvider(id).stream).map((booking) {
    if (booking == null) return null;
    return _bookingToMap(booking);
  });
});

final allBookingsMapProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final svc = ref.watch(dataServiceProvider);
  final providers = await svc.getProviders();
  final allBookings = <Booking>[];
  for (final p in providers) {
    final bookings = await svc.getBookingsForProvider(p.id);
    allBookings.addAll(bookings);
  }
  return allBookings.map(_bookingToMap).toList();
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
