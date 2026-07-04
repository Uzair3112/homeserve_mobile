import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/utils/geo_utils.dart';
import '../../../features/customer/booking/domain/booking.dart';
import '../../../features/customer/complaints/domain/complaint.dart';
import '../../../features/customer/ratings/domain/rating.dart';
import '../../../features/provider/registration/domain/provider_profile.dart';
import '../../../features/shared/notifications/domain/app_notification.dart';
import 'data_service.dart';

class FirebaseDataService implements DataService {
  final FirebaseFirestore _firestore;

  FirebaseDataService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Future<List<ProviderProfile>> getProviders() async {
    final snapshot = await _firestore.collection('providers').get();
    return snapshot.docs.map((doc) => _docToProvider(doc)).toList();
  }

  @override
  Future<ProviderProfile?> getProviderById(String id) async {
    final doc = await _firestore.collection('providers').doc(id).get();
    if (!doc.exists) return null;
    return _docToProvider(doc);
  }

  @override
  Future<List<ProviderProfile>> getVerifiedProvidersByService(String service) async {
    final snapshot = await _firestore
        .collection('providers')
        .where('services', arrayContains: service)
        .where('status', isEqualTo: 'verified')
        .where('isOnline', isEqualTo: true)
        .get();
    return snapshot.docs.map((doc) => _docToProvider(doc)).toList();
  }

  @override
  Future<List<ProviderProfile>> getProvidersNearLocation(double lat, double lng, double radiusKm) async {
    final snapshot = await _firestore
        .collection('providers')
        .where('status', isEqualTo: 'verified')
        .where('isOnline', isEqualTo: true)
        .get();
    final providers = snapshot.docs.map((doc) => _docToProvider(doc));
    return providers.where((p) {
      final loc = p.location;
      if (loc == null) return false;
      return calculateDistance(lat, lng, loc.lat, loc.lng) <= radiusKm;
    }).toList();
  }

  @override
  Future<List<Booking>> getBookingsForCustomer(String customerId) async {
    final snapshot = await _firestore
        .collection('bookings')
        .where('customerId', isEqualTo: customerId)
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs.map((doc) => _docToBooking(doc)).toList();
  }

  @override
  Future<List<Booking>> getBookingsForProvider(String providerId) async {
    final snapshot = await _firestore
        .collection('bookings')
        .where('providerId', isEqualTo: providerId)
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs.map((doc) => _docToBooking(doc)).toList();
  }

  @override
  Stream<List<Booking>> watchBookingsForCustomer(String customerId) {
    return _firestore
        .collection('bookings')
        .where('customerId', isEqualTo: customerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => _docToBooking(doc)).toList());
  }

  @override
  Stream<List<Booking>> watchBookingsForProvider(String providerId) {
    return _firestore
        .collection('bookings')
        .where('providerId', isEqualTo: providerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => _docToBooking(doc)).toList());
  }

  @override
  Future<Booking?> getBookingById(String id) async {
    final doc = await _firestore.collection('bookings').doc(id).get();
    if (!doc.exists) return null;
    return _docToBooking(doc);
  }

  @override
  Stream<Booking?> watchBookingById(String id) {
    return _firestore.collection('bookings').doc(id).snapshots().map((doc) {
      if (!doc.exists) return null;
      return _docToBooking(doc);
    });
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
    final docRef = _firestore.collection('bookings').doc();

    final data = {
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
      'address': {
        'text': addressText,
        'lat': addressLat,
        'lng': addressLng,
      },
      'scope': scope,
      'notes': notes,
      'visitFee': visitFee,
      'workFee': null,
      'totalFee': null,
      'paymentMethod': 'cash',
      'cancelledBy': null,
      'cancelReason': null,
      'statusHistory': [
        {'status': 'requested', 'at': Timestamp.now(), 'by': 'customer'}
      ],
      'createdAt': Timestamp.now(),
    };

    await docRef.set(data);

    return Booking(
      id: docRef.id,
      customerId: customerId,
      providerId: providerId,
      customerName: customerName,
      customerPhone: customerPhone,
      providerName: providerName,
      providerPhone: providerPhone,
      providerPhoto: providerPhoto,
      service: service,
      status: BookingStatus.requested,
      scheduledAt: scheduledAt,
      address: BookingAddress(text: addressText, lat: addressLat, lng: addressLng),
      scope: scope,
      notes: notes,
      visitFee: visitFee,
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<void> updateBookingStatus(String bookingId, String status,
      {double? workFee, String? cancelledBy, String? cancelReason}) async {
    final update = <String, dynamic>{
      'status': status,
      'statusHistory': FieldValue.arrayUnion([
        {'status': status, 'at': DateTime.now(), 'by': cancelledBy ?? 'provider'}
      ]),
    };

    if (workFee != null) {
      final booking = await getBookingById(bookingId);
      if (booking != null) {
        update['workFee'] = workFee;
        update['totalFee'] = booking.visitFee + workFee;
      }
    }
    if (cancelledBy != null) update['cancelledBy'] = cancelledBy;
    if (cancelReason != null) update['cancelReason'] = cancelReason;

    await _firestore.collection('bookings').doc(bookingId).update(update);
  }

  @override
  Future<List<Rating>> getRatingsForProvider(String providerId) async {
    final snapshot = await _firestore
        .collectionGroup('ratings')
        .where('providerId', isEqualTo: providerId)
        .get();
    return snapshot.docs.map((doc) => _docToRating(doc)).toList();
  }

  @override
  Future<Rating?> getRatingForBooking(String bookingId, String customerId) async {
    final snapshot = await _firestore
        .collection('bookings')
        .doc(bookingId)
        .collection('ratings')
        .where('customerId', isEqualTo: customerId)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return null;
    return _docToRating(snapshot.docs.first);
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
    await _firestore
        .collection('bookings')
        .doc(bookingId)
        .collection('ratings')
        .doc()
        .set({
      'customerId': customerId,
      'customerName': customerName,
      'providerId': providerId,
      'providerName': providerName,
      'stars': stars,
      'review': review,
      'createdAt': FieldValue.serverTimestamp(),
    });

    final providerDoc = await _firestore.collection('providers').doc(providerId).get();
    final currentCount = (providerDoc.data()?['ratingCount'] as num?)?.toInt() ?? 0;
    final currentAvg = (providerDoc.data()?['ratingAvg'] as num?)?.toDouble() ?? 0.0;
    final newCount = currentCount + 1;
    final newAvg = ((currentAvg * currentCount) + stars) / newCount;

    await _firestore.collection('providers').doc(providerId).update({
      'ratingAvg': newAvg,
      'ratingCount': newCount,
    });
  }

  @override
  Future<List<Complaint>> getComplaintsForCustomer(String customerId) async {
    final snapshot = await _firestore
        .collection('complaints')
        .where('customerId', isEqualTo: customerId)
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs.map((doc) => _docToComplaint(doc)).toList();
  }

  @override
  Future<void> createComplaint({
    required String bookingId,
    required String customerId,
    required String providerId,
    required String description,
    List<String> attachments = const [],
  }) async {
    final docRef = _firestore.collection('complaints').doc();
    await docRef.set({
      'bookingId': bookingId,
      'customerId': customerId,
      'providerId': providerId,
      'description': description,
      'attachments': attachments,
      'status': 'open',
      'adminNote': null,
      'createdAt': FieldValue.serverTimestamp(),
      'resolvedAt': null,
    });
  }

  @override
  Future<List<AppNotification>> getNotificationsForUser(String userId) async {
    final snapshot = await _firestore
        .collection('notifications')
        .doc(userId)
        .collection('items')
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs.map((doc) => _docToNotification(doc)).toList();
  }

  @override
  Future<void> markNotificationRead(String userId, String notificationId) async {
    await _firestore
        .collection('notifications')
        .doc(userId)
        .collection('items')
        .doc(notificationId)
        .update({'read': true});
  }

  @override
  Future<void> updateProviderProfile(String providerId, Map<String, dynamic> updates) async {
    await _firestore.collection('providers').doc(providerId).update(updates);
  }

  @override
  Future<void> createProviderProfile(ProviderProfile profile) async {
    await _firestore.collection('providers').doc(profile.id).set({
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
      'location': profile.location != null
          ? {'lat': profile.location!.lat, 'lng': profile.location!.lng}
          : null,
      'geohash': profile.geohash,
      'status': _statusToString(profile.status),
      'isOnline': profile.isOnline,
      'ratingAvg': profile.ratingAvg,
      'ratingCount': profile.ratingCount,
      'cancelWindow': profile.cancelWindow,
      'blockedUntil': profile.blockedUntil,
      'verificationDocs': profile.verificationDocs,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  ProviderProfile _docToProvider(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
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
      id: doc.id,
      displayName: data['displayName'] as String? ?? '',
      photoUrl: data['photoUrl'] as String?,
      phone: data['phone'] as String? ?? '',
      email: data['email'] as String? ?? '',
      bio: data['bio'] as String?,
      services: List<String>.from(data['services'] as List? ?? []),
      visitFee: (data['visitFee'] as num?)?.toDouble() ?? 0,
      workingHours: workingHours,
      serviceRadiusKm: data['serviceRadiusKm'] as int? ?? 10,
      location: loc != null
          ? ProviderLocation(lat: (loc['lat'] as num).toDouble(), lng: (loc['lng'] as num).toDouble())
          : null,
      geohash: data['geohash'] as String?,
      status: _parseProviderStatus(data['status'] as String? ?? 'pending_verification'),
      isOnline: data['isOnline'] as bool? ?? false,
      ratingAvg: (data['ratingAvg'] as num?)?.toDouble() ?? 0.0,
      ratingCount: data['ratingCount'] as int? ?? 0,
      cancelWindow: [],
      blockedUntil: data['blockedUntil'] as DateTime?,
      verificationDocs: List<String>.from(data['verificationDocs'] as List? ?? []),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Booking _docToBooking(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    final histRaw = List<Map<String, dynamic>>.from(data['statusHistory'] as List? ?? []);
    final statusHistory = histRaw.map((h) => StatusHistoryEntry(
      status: _parseBookingStatus(h['status'] as String),
      at: (h['at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      by: h['by'] as String,
    )).toList();

    final addr = data['address'] as Map<String, dynamic>? ?? {'text': '', 'lat': 0.0, 'lng': 0.0};
    final geoPoint = addr['lat'] is GeoPoint ? addr['lat'] as GeoPoint : null;

    return Booking(
      id: doc.id,
      customerId: data['customerId'] as String? ?? '',
      providerId: data['providerId'] as String? ?? '',
      customerName: data['customerName'] as String? ?? '',
      customerPhone: data['customerPhone'] as String? ?? '',
      providerName: data['providerName'] as String? ?? '',
      providerPhone: data['providerPhone'] as String? ?? '',
      providerPhoto: data['providerPhoto'] as String?,
      service: data['service'] as String? ?? '',
      status: _parseBookingStatus(data['status'] as String? ?? 'requested'),
      scheduledAt: (data['scheduledAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      address: BookingAddress(
        text: addr['text'] as String? ?? '',
        lat: geoPoint?.latitude ?? (addr['lat'] as num?)?.toDouble() ?? 0.0,
        lng: geoPoint?.longitude ?? (addr['lng'] as num?)?.toDouble() ?? 0.0,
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
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Rating _docToRating(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return Rating(
      id: doc.id,
      bookingId: doc.reference.parent.parent?.id ?? '',
      customerId: data['customerId'] as String? ?? '',
      customerName: data['customerName'] as String? ?? '',
      providerId: data['providerId'] as String? ?? '',
      providerName: data['providerName'] as String? ?? '',
      stars: data['stars'] as int? ?? 5,
      review: data['review'] as String?,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Complaint _docToComplaint(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return Complaint(
      id: doc.id,
      bookingId: data['bookingId'] as String? ?? '',
      customerId: data['customerId'] as String? ?? '',
      providerId: data['providerId'] as String? ?? '',
      description: data['description'] as String? ?? '',
      attachments: List<String>.from(data['attachments'] as List? ?? []),
      status: _parseComplaintStatus(data['status'] as String? ?? 'open'),
      adminNote: data['adminNote'] as String?,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      resolvedAt: (data['resolvedAt'] as Timestamp?)?.toDate(),
    );
  }

  AppNotification _docToNotification(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    final rawData = data['data'] as Map<String, dynamic>?;
    return AppNotification(
      id: doc.id,
      type: data['type'] as String? ?? '',
      title: data['title'] as String? ?? '',
      body: data['body'] as String? ?? '',
      data: rawData?.map((k, v) => MapEntry(k, v.toString())),
      read: data['read'] as bool? ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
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

  @override
  Future<void> updateCustomerProfile(String userId, Map<String, dynamic> updates) async {
    await _firestore.collection('users').doc(userId).update(updates);
  }

  @override
  Future<void> deleteUserAccount(String userId, String role) async {
    if (role == 'provider') {
      await _firestore.collection('providers').doc(userId).delete();
    } else {
      await _firestore.collection('users').doc(userId).delete();
    }
  }

  String _statusToString(ProviderStatus status) {
    switch (status) {
      case ProviderStatus.verified: return 'verified';
      case ProviderStatus.blocked: return 'blocked';
      case ProviderStatus.rejected: return 'rejected';
      case ProviderStatus.pendingVerification: return 'pending_verification';
    }
  }
}
