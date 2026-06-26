import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

class FirestoreSeeder {
  static Future<bool> seedIfEmpty() async {
    if (Firebase.apps.isEmpty) return false;

    try {
      final snap = await FirebaseFirestore.instance.collection('providers').limit(1).get();
      if (snap.docs.isNotEmpty) return false;
    } catch (_) {
      return false;
    }

    await _seedProviders();
    await _seedUsers();
    return true;
  }

  static Future<void> _seedProviders() async {
    final firestore = FirebaseFirestore.instance;
    final now = DateTime.now();

    final providers = [
      {
        'displayName': 'Imran Ali',
        'photoUrl': null,
        'phone': '03007654321',
        'email': 'imran@example.com',
        'bio': 'Expert plumber with 10+ years of experience. Specializing in pipe repair, fixture installation, and maintenance.',
        'services': ['plumbing', 'electrical'],
        'visitFee': 800.0,
        'workingHours': {
          'mon': {'open': '09:00', 'close': '18:00', 'isOff': false},
          'tue': {'open': '09:00', 'close': '18:00', 'isOff': false},
          'wed': {'open': '09:00', 'close': '18:00', 'isOff': false},
          'thu': {'open': '09:00', 'close': '18:00', 'isOff': false},
          'fri': {'open': '09:00', 'close': '17:00', 'isOff': false},
          'sat': {'open': '10:00', 'close': '16:00', 'isOff': false},
          'sun': {'open': '10:00', 'close': '16:00', 'isOff': true},
        },
        'serviceRadiusKm': 10,
        'location': {'lat': 31.5204, 'lng': 74.3587},
        'geohash': 'tuvz1234',
        'status': 'verified',
        'isOnline': true,
        'ratingAvg': 4.5,
        'ratingCount': 28,
        'verificationDocs': [],
        'createdAt': now.subtract(const Duration(days: 30)),
      },
      {
        'displayName': 'Sajid Mehmood',
        'photoUrl': null,
        'phone': '03009876543',
        'email': 'sajid@example.com',
        'bio': 'Professional carpenter. Custom furniture, cabinets, and woodwork specialist.',
        'services': ['carpentry', 'painting'],
        'visitFee': 1000.0,
        'workingHours': {
          'mon': {'open': '08:00', 'close': '17:00', 'isOff': false},
          'tue': {'open': '08:00', 'close': '17:00', 'isOff': false},
          'wed': {'open': '08:00', 'close': '17:00', 'isOff': false},
          'thu': {'open': '08:00', 'close': '17:00', 'isOff': false},
          'fri': {'open': '08:00', 'close': '16:00', 'isOff': false},
          'sat': {'open': '09:00', 'close': '14:00', 'isOff': false},
          'sun': {'open': '09:00', 'close': '14:00', 'isOff': true},
        },
        'serviceRadiusKm': 15,
        'location': {'lat': 31.475, 'lng': 74.315},
        'geohash': 'tuvz5678',
        'status': 'verified',
        'isOnline': true,
        'ratingAvg': 4.8,
        'ratingCount': 42,
        'verificationDocs': [],
        'createdAt': now.subtract(const Duration(days: 60)),
      },
      {
        'displayName': 'Usman Riaz',
        'photoUrl': null,
        'phone': '03005551234',
        'email': 'usman@example.com',
        'bio': 'Experienced electrician. Wiring, installation, and electrical repairs.',
        'services': ['electrical', 'gardening'],
        'visitFee': 500.0,
        'workingHours': {
          'mon': {'open': '10:00', 'close': '19:00', 'isOff': false},
          'tue': {'open': '10:00', 'close': '19:00', 'isOff': false},
          'wed': {'open': '10:00', 'close': '19:00', 'isOff': false},
          'thu': {'open': '10:00', 'close': '19:00', 'isOff': false},
          'fri': {'open': '10:00', 'close': '18:00', 'isOff': false},
          'sat': {'open': '11:00', 'close': '17:00', 'isOff': false},
          'sun': {'open': '11:00', 'close': '17:00', 'isOff': true},
        },
        'serviceRadiusKm': 8,
        'location': {'lat': 31.555, 'lng': 74.322},
        'geohash': 'tuvz9012',
        'status': 'verified',
        'isOnline': false,
        'ratingAvg': 4.2,
        'ratingCount': 15,
        'verificationDocs': [],
        'createdAt': now.subtract(const Duration(days: 45)),
      },
      {
        'displayName': 'Bilal Ahmed (Pending)',
        'photoUrl': null,
        'phone': '03009998877',
        'email': 'bilal@example.com',
        'bio': 'New provider specializing in car cleaning and detailing.',
        'services': ['car_cleaning'],
        'visitFee': 500.0,
        'workingHours': {
          'mon': {'open': '09:00', 'close': '18:00', 'isOff': false},
          'tue': {'open': '09:00', 'close': '18:00', 'isOff': false},
          'wed': {'open': '09:00', 'close': '18:00', 'isOff': false},
          'thu': {'open': '09:00', 'close': '18:00', 'isOff': false},
          'fri': {'open': '09:00', 'close': '17:00', 'isOff': false},
          'sat': {'open': '10:00', 'close': '16:00', 'isOff': false},
          'sun': {'open': '10:00', 'close': '16:00', 'isOff': true},
        },
        'serviceRadiusKm': 10,
        'location': {'lat': 31.51, 'lng': 74.34},
        'geohash': 'tuvz3456',
        'status': 'pending_verification',
        'isOnline': false,
        'ratingAvg': 0.0,
        'ratingCount': 0,
        'verificationDocs': ['docs/bilal_cnic.jpg'],
        'createdAt': now.subtract(const Duration(days: 5)),
      },
    ];

    for (final p in providers) {
      final docRef = firestore.collection('providers').doc();
      p['id'] = docRef.id;
      await docRef.set(p);
    }
  }

  static Future<void> _seedUsers() async {
    final firestore = FirebaseFirestore.instance;

    final users = [
      {'id': 'cust_1', 'name': 'Ahmed Khan', 'email': 'ahmed@example.com', 'phone': '03001234567', 'role': 'customer'},
    ];

    for (final u in users) {
      await firestore.collection('users').doc(u['id'] as String).set(u);
    }
  }
}
