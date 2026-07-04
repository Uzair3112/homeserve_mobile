import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/utils/geo_utils.dart';
import '../../../features/customer/booking/domain/booking.dart';
import '../../../features/customer/complaints/domain/complaint.dart';
import '../../../features/customer/ratings/domain/rating.dart';
import '../../../features/provider/registration/domain/provider_profile.dart';
import '../../../features/shared/notifications/domain/app_notification.dart';
import '../../features/auth/providers/mock_data.dart';
import 'data_service.dart';

class MockDataService implements DataService {
  int _idCounter = 0;
  String get _nextId => '${++_idCounter}';

  MockDataService() {
    _init();
  }

  Future<void> _init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getString('mock_providers');
      if (stored != null) {
        final decoded = json.decode(stored) as List<dynamic>;
        final loaded = decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList();
        if (loaded.isNotEmpty) {
          MockData.providers.clear();
          MockData.providers.addAll(loaded);
        }
      }
    } catch (e) {
      debugPrint('MockDataService init error: $e');
    }
  }

  Future<void> _persistProviders() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = json.encode(MockData.providers);
      await prefs.setString('mock_providers', encoded);
    } catch (e) {
      debugPrint('MockDataService persist error: $e');
    }
  }

  @override
  Future<List<ProviderProfile>> getProviders() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return MockData.providers.map(_mapProvider).toList();
  }

  @override
  Future<ProviderProfile?> getProviderById(String id) async {
    await Future.delayed(const Duration(milliseconds: 100));
    final data = MockData.providers.where((p) => p['id'] == id).firstOrNull;
    if (data == null) return null;
    return _mapProvider(data);
  }

  @override
  Future<List<ProviderProfile>> getVerifiedProvidersByService(String service) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return MockData.providers
        .where((p) =>
            p['status'] == 'verified' &&
            p['isOnline'] == true &&
            (p['services'] as List).contains(service))
        .map(_mapProvider)
        .toList();
  }

  @override
  Future<List<ProviderProfile>> getProvidersNearLocation(double lat, double lng, double radiusKm) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return MockData.providers
        .where((p) {
          if (p['status'] != 'verified') return false;
          final loc = p['location'] as Map<String, dynamic>?;
          if (loc == null) return false;
          final pLat = (loc['lat'] as num).toDouble();
          final pLng = (loc['lng'] as num).toDouble();
          return calculateDistance(lat, lng, pLat, pLng) <= radiusKm;
        })
        .map(_mapProvider)
        .toList();
  }

  @override
  Future<List<Booking>> getBookingsForCustomer(String customerId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return MockData.bookings
        .where((b) => b['customerId'] == customerId)
        .map(_mapBooking)
        .toList();
  }

  @override
  Future<List<Booking>> getBookingsForProvider(String providerId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return MockData.bookings
        .where((b) => b['providerId'] == providerId)
        .map(_mapBooking)
        .toList();
  }

  @override
  Stream<List<Booking>> watchBookingsForCustomer(String customerId) async* {
    yield await getBookingsForCustomer(customerId);
  }

  @override
  Stream<List<Booking>> watchBookingsForProvider(String providerId) async* {
    yield await getBookingsForProvider(providerId);
  }

  @override
  Future<Booking?> getBookingById(String id) async {
    await Future.delayed(const Duration(milliseconds: 100));
    final data = MockData.bookings.where((b) => b['id'] == id).firstOrNull;
    if (data == null) return null;
    return _mapBooking(data);
  }

  @override
  Stream<Booking?> watchBookingById(String id) async* {
    yield await getBookingById(id);
  }

  @override
  Future<Booking> createBooking({
    required String customerId,
    required String customerName,
    required String customerPhone,
    required String providerId,
    required String providerName,
    String? providerPhoto,
    required String providerPhone,
    required String service,
    required DateTime scheduledAt,
    required String addressText,
    required double addressLat,
    required double addressLng,
    Map<String, dynamic>? scope,
    String? notes,
    required double visitFee,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final now = DateTime.now();
    final id = _nextId;
    final booking = {
      'id': id,
      'customerId': customerId,
      'providerId': providerId,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'providerName': providerName,
      'providerPhoto': providerPhoto,
      'providerPhone': providerPhone,
      'service': service,
      'status': 'requested',
      'scheduledAt': scheduledAt,
      'address': {'text': addressText, 'lat': addressLat, 'lng': addressLng},
      'scope': scope,
      'notes': notes,
      'visitFee': visitFee,
      'workFee': null,
      'totalFee': null,
      'paymentMethod': 'cash',
      'cancelledBy': null,
      'cancelReason': null,
      'statusHistory': [
        {'status': 'requested', 'at': now, 'by': 'customer'}
      ],
      'createdAt': now,
    };
    MockData.bookings.add(booking);
    return _mapBooking(booking);
  }

  @override
  Future<void> updateBookingStatus(String bookingId, String status, {double? workFee, String? cancelledBy, String? cancelReason}) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final index = MockData.bookings.indexWhere((b) => b['id'] == bookingId);
    if (index == -1) return;
    final booking = MockData.bookings[index];
    booking['status'] = status;
    if (workFee != null) {
      booking['workFee'] = workFee;
      booking['totalFee'] = (booking['visitFee'] as double) + workFee;
    }
    if (cancelledBy != null) booking['cancelledBy'] = cancelledBy;
    if (cancelReason != null) booking['cancelReason'] = cancelReason;
    final history = List<Map<String, dynamic>>.from(booking['statusHistory'] as List);
    history.add({'status': status, 'at': DateTime.now(), 'by': cancelledBy ?? 'provider'});
    booking['statusHistory'] = history;
  }

  @override
  Future<List<Rating>> getRatingsForProvider(String providerId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return MockData.ratings
        .where((r) => r['providerId'] == providerId)
        .map((r) => Rating(
          id: r['id'] as String,
          bookingId: r['bookingId'] as String,
          customerId: r['customerId'] as String,
          customerName: r['customerName'] as String,
          providerId: r['providerId'] as String,
          providerName: r['providerName'] as String,
          stars: r['stars'] as int,
          review: r['review'] as String?,
          createdAt: r['createdAt'] as DateTime,
        ))
        .toList();
  }

  @override
  Future<Rating?> getRatingForBooking(String bookingId, String customerId) async {
    await Future.delayed(const Duration(milliseconds: 100));
    final match = MockData.ratings.cast<Map<String, dynamic>?>().firstWhere(
      (r) => r != null && r['bookingId'] == bookingId && r['customerId'] == customerId,
      orElse: () => null,
    );
    if (match == null) return null;
    return Rating(
      id: match['id'] as String,
      bookingId: match['bookingId'] as String,
      customerId: match['customerId'] as String,
      customerName: match['customerName'] as String,
      providerId: match['providerId'] as String,
      providerName: match['providerName'] as String,
      stars: match['stars'] as int,
      review: match['review'] as String?,
      createdAt: match['createdAt'] as DateTime,
    );
  }

  @override
  Future<void> createRating({
    required String bookingId,
    required String customerId,
    required String customerName,
    required String providerId,
    required String providerName,
    required int stars,
    String? review,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));
    MockData.ratings.add({
      'id': _nextId,
      'bookingId': bookingId,
      'customerId': customerId,
      'customerName': customerName,
      'providerId': providerId,
      'providerName': providerName,
      'stars': stars,
      'review': review,
      'createdAt': DateTime.now(),
    });
    final providerIndex = MockData.providers.indexWhere((p) => p['id'] == providerId);
    if (providerIndex != -1) {
      final provider = MockData.providers[providerIndex];
      final count = (provider['ratingCount'] as int) + 1;
      final oldAvg = provider['ratingAvg'] as double;
      provider['ratingAvg'] = ((oldAvg * (count - 1)) + stars) / count;
      provider['ratingCount'] = count;
      await _persistProviders();
    }
  }

  @override
  Future<List<Complaint>> getComplaintsForCustomer(String customerId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return MockData.complaints
        .where((c) => c['customerId'] == customerId)
        .map((c) => Complaint(
          id: c['id'] as String,
          bookingId: c['bookingId'] as String,
          customerId: c['customerId'] as String,
          providerId: c['providerId'] as String,
          description: c['description'] as String,
          attachments: List<String>.from(c['attachments'] as List),
          status: _parseComplaintStatus(c['status'] as String),
          adminNote: c['adminNote'] as String?,
          createdAt: c['createdAt'] as DateTime,
          resolvedAt: c['resolvedAt'] as DateTime?,
        ))
        .toList();
  }

  @override
  Future<void> createComplaint({
    required String bookingId,
    required String customerId,
    required String providerId,
    required String description,
    List<String> attachments = const [],
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));
    MockData.complaints.add({
      'id': _nextId,
      'bookingId': bookingId,
      'customerId': customerId,
      'providerId': providerId,
      'description': description,
      'attachments': attachments,
      'status': 'open',
      'adminNote': null,
      'createdAt': DateTime.now(),
      'resolvedAt': null,
    });
  }

  @override
  Future<List<AppNotification>> getNotificationsForUser(String userId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return MockData.notifications.map((n) => AppNotification(
      id: n['id'] as String,
      type: n['type'] as String,
      title: n['title'] as String,
      body: n['body'] as String,
      data: (n['data'] as Map<String, dynamic>?)?.map((k, v) => MapEntry(k, v.toString())),
      read: n['read'] as bool,
      createdAt: n['createdAt'] as DateTime,
    )).toList();
  }

  @override
  Future<void> markNotificationRead(String userId, String notificationId) async {
    final index = MockData.notifications.indexWhere((n) => n['id'] == notificationId);
    if (index != -1) MockData.notifications[index]['read'] = true;
  }

  @override
  Future<void> updateProviderProfile(String providerId, Map<String, dynamic> updates) async {
    final index = MockData.providers.indexWhere((p) => p['id'] == providerId);
    if (index != -1) {
      MockData.providers[index].addAll(updates);
      await _persistProviders();
    }
  }

  @override
  Future<void> createProviderProfile(ProviderProfile profile) async {
    MockData.providers.add({
      'id': profile.id,
      'displayName': profile.displayName,
      'photoUrl': profile.photoUrl,
      'phone': profile.phone,
      'email': profile.email,
      'bio': profile.bio,
      'services': profile.services,
      'visitFee': profile.visitFee,
      'workingHours': profile.workingHours.map((k, v) => MapEntry(k, {
        'open': v.open,
        'close': v.close,
        'isOff': v.isOff,
      })),
      'serviceRadiusKm': profile.serviceRadiusKm,
      'location': profile.location != null ? {'lat': profile.location!.lat, 'lng': profile.location!.lng} : null,
      'geohash': profile.geohash,
      'status': profile.status == ProviderStatus.verified ? 'verified' : 'pending_verification',
      'isOnline': profile.isOnline,
      'ratingAvg': profile.ratingAvg,
      'ratingCount': profile.ratingCount,
      'cancelWindow': profile.cancelWindow,
      'blockedUntil': profile.blockedUntil,
      'verificationDocs': profile.verificationDocs,
      'createdAt': profile.createdAt,
    });
    await _persistProviders();
  }

  ProviderProfile _mapProvider(Map<String, dynamic> data) {
    final whRaw = data['workingHours'] as Map<String, dynamic>? ?? {};
    final workingHours = <String, WorkingHours>{};
    whRaw.forEach((day, hours) {
      final h = hours as Map<String, dynamic>;
      workingHours[day] = WorkingHours(
        open: h['open'] as String? ?? '09:00',
        close: h['close'] as String? ?? '18:00',
        isOff: h['isOff'] as bool? ?? false,
      );
    });

    final loc = data['location'] as Map<String, dynamic>?;

    return ProviderProfile(
      id: data['id'] as String,
      displayName: data['displayName'] as String? ?? '',
      photoUrl: data['photoUrl'] as String?,
      phone: data['phone'] as String? ?? '',
      email: data['email'] as String? ?? '',
      bio: data['bio'] as String?,
      services: List<String>.from(data['services'] as List? ?? []),
      visitFee: (data['visitFee'] as num?)?.toDouble() ?? 0,
      workingHours: workingHours,
      serviceRadiusKm: data['serviceRadiusKm'] as int? ?? 10,
      location: loc != null ? ProviderLocation(lat: (loc['lat'] as num).toDouble(), lng: (loc['lng'] as num).toDouble()) : null,
      geohash: data['geohash'] as String?,
      status: _parseProviderStatus(data['status'] as String? ?? 'pending_verification'),
      isOnline: data['isOnline'] as bool? ?? false,
      ratingAvg: (data['ratingAvg'] as num?)?.toDouble() ?? 0.0,
      ratingCount: data['ratingCount'] as int? ?? 0,
      cancelWindow: (data['cancelWindow'] as List?)
              ?.map((e) => e is DateTime ? e : DateTime.parse(e.toString()))
              .toList() ??
          [],
      blockedUntil: data['blockedUntil'] as DateTime?,
      verificationDocs: List<String>.from(data['verificationDocs'] as List? ?? []),
      createdAt: data['createdAt'] as DateTime? ?? DateTime.now(),
    );
  }

  Booking _mapBooking(Map<String, dynamic> data) {
    final histRaw = List<Map<String, dynamic>>.from(data['statusHistory'] as List? ?? []);
    final statusHistory = histRaw.map((h) => StatusHistoryEntry(
      status: _parseBookingStatus(h['status'] as String),
      at: h['at'] as DateTime,
      by: h['by'] as String,
    )).toList();

    final addr = data['address'] as Map<String, dynamic>? ?? {'text': '', 'lat': 0.0, 'lng': 0.0};

    return Booking(
      id: data['id'] as String,
      customerId: data['customerId'] as String,
      providerId: data['providerId'] as String,
      customerName: data['customerName'] as String? ?? '',
      customerPhone: data['customerPhone'] as String? ?? '',
      providerName: data['providerName'] as String? ?? '',
      providerPhone: data['providerPhone'] as String? ?? '',
      providerPhoto: data['providerPhoto'] as String?,
      service: data['service'] as String? ?? '',
      status: _parseBookingStatus(data['status'] as String? ?? 'requested'),
      scheduledAt: data['scheduledAt'] as DateTime? ?? DateTime.now(),
      address: BookingAddress(
        text: addr['text'] as String? ?? '',
        lat: (addr['lat'] as num?)?.toDouble() ?? 0.0,
        lng: (addr['lng'] as num?)?.toDouble() ?? 0.0,
      ),
      scope: data['scope'] as Map<String, dynamic>?,
      notes: data['notes'] as String?,
      visitFee: (data['visitFee'] as num?)?.toDouble() ?? 0.0,
      workFee: (data['workFee'] as num?)?.toDouble(),
      totalFee: (data['totalFee'] as num?)?.toDouble(),
      paymentMethod: data['paymentMethod'] as String? ?? 'cash',
      cancelledBy: data['cancelledBy'] as String?,
      cancelReason: data['cancelReason'] as String?,
      statusHistory: statusHistory,
      createdAt: data['createdAt'] as DateTime? ?? DateTime.now(),
    );
  }

  BookingStatus _parseBookingStatus(String s) {
    switch (s) {
      case 'confirmed': return BookingStatus.confirmed;
      case 'in_progress': return BookingStatus.inProgress;
      case 'awaiting_confirmation': return BookingStatus.awaitingConfirmation;
      case 'completed': return BookingStatus.completed;
      case 'rejected': return BookingStatus.rejected;
      case 'cancelled': return BookingStatus.cancelled;
      default: return BookingStatus.requested;
    }
  }

  @override
  Future<void> updateCustomerProfile(String userId, Map<String, dynamic> updates) async {
    final index = MockData.users.indexWhere((u) => u['id'] == userId);
    if (index != -1) {
      MockData.users[index].addAll(updates);
      await MockData.saveUsers();
    }
  }

  @override
  Future<void> deleteUserAccount(String userId, String role) async {
    MockData.users.removeWhere((u) => u['id'] == userId);
    if (role == 'provider') {
      MockData.providers.removeWhere((p) => p['id'] == userId);
    }
    await MockData.saveUsers();
    await _persistProviders();
  }

  ProviderStatus _parseProviderStatus(String s) {
    switch (s) {
      case 'verified': return ProviderStatus.verified;
      case 'blocked': return ProviderStatus.blocked;
      case 'rejected': return ProviderStatus.rejected;
      default: return ProviderStatus.pendingVerification;
    }
  }

  ComplaintStatus _parseComplaintStatus(String s) {
    switch (s) {
      case 'resolved': return ComplaintStatus.resolved;
      case 'dismissed': return ComplaintStatus.dismissed;
      default: return ComplaintStatus.open;
    }
  }
}
