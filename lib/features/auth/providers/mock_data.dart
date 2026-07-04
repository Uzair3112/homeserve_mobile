import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class MockData {
  MockData._();

  static const _usersKey = 'mock_users';
  static const _bookingsKey = 'mock_bookings';
  static const _notificationsKey = 'mock_notifications';

  static int _idCounter = 0;
  static String get nextId => '${++_idCounter}';

  static Map<String, dynamic> _restoreDates(Map<String, dynamic> map) {
    return map.map((k, v) {
      if (v is String) {
        try {
          final dt = DateTime.tryParse(v);
          if (dt != null) return MapEntry(k, dt);
        } catch (_) {}
      }
      return MapEntry(k, v);
    });
  }

  static Future<void> loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final usersJson = prefs.getString(_usersKey);
      if (usersJson != null) {
        final decoded = json.decode(usersJson) as List<dynamic>;
        if (decoded.isNotEmpty) {
          users.clear();
          users.addAll(decoded.cast<Map<String, dynamic>>().map(_restoreDates));
        }
      }

      final bookingsJson = prefs.getString(_bookingsKey);
      if (bookingsJson != null) {
        final decoded = json.decode(bookingsJson) as List<dynamic>;
        if (decoded.isNotEmpty) {
          bookings.clear();
          bookings.addAll(decoded.cast<Map<String, dynamic>>().map(_restoreDates));
        }
      }

      final notificationsJson = prefs.getString(_notificationsKey);
      if (notificationsJson != null) {
        final decoded = json.decode(notificationsJson) as List<dynamic>;
        if (decoded.isNotEmpty) {
          notifications.clear();
          notifications.addAll(decoded.cast<Map<String, dynamic>>().map(_restoreDates));
        }
      }
    } catch (_) {}
  }

  static String _encodeWithDates(dynamic value) {
    return json.encode(value, toEncodable: (obj) {
      if (obj is DateTime) return obj.toIso8601String();
      return obj;
    });
  }

  static Future<void> saveUsers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_usersKey, _encodeWithDates(users));
    } catch (_) {}
  }

  static Future<void> saveBookings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_bookingsKey, _encodeWithDates(bookings));
    } catch (_) {}
  }

  static Future<void> saveNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_notificationsKey, _encodeWithDates(notifications));
    } catch (_) {}
  }

  static List<Map<String, dynamic>> users = [
    {
      'id': 'cust_1',
      'name': 'Ahmed Khan',
      'email': 'ahmed@example.com',
      'password': 'password123',
      'phone': '03001234567',
      'photoUrl': null,
      'role': 'customer',
      'createdAt': DateTime(2026, 1, 15),
    },
    {
      'id': 'prov_1',
      'name': 'Imran Ali',
      'email': 'imran@example.com',
      'password': 'password123',
      'phone': '03007654321',
      'photoUrl': null,
      'role': 'provider',
      'createdAt': DateTime(2026, 2, 1),
    },
    {
      'id': 'cust_2',
      'name': 'Test Customer',
      'email': 'test@example.com',
      'password': 'test123',
      'phone': '03001112222',
      'photoUrl': null,
      'role': 'customer',
      'createdAt': DateTime(2026, 3, 1),
    },
  ];

  static List<Map<String, dynamic>> providers = [
    {
      'id': 'prov_1',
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
      'cancelWindow': [],
      'blockedUntil': null,
      'verificationDocs': [],
      'createdAt': DateTime(2026, 2, 1),
    },
    {
      'id': 'prov_2',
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
      'cancelWindow': [],
      'blockedUntil': null,
      'verificationDocs': [],
      'createdAt': DateTime(2026, 1, 20),
    },
    {
      'id': 'prov_3',
      'displayName': 'Usman Riaz',
      'photoUrl': null,
      'phone': '03005551234',
      'email': 'usman@example.com',
      'bio': 'Experienced electrician. Wiring, installation, and electrical repairs.',
      'services': ['electrical'],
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
      'location': {'lat': 31.407353, 'lng': 73.053},
      'geohash': 'tuvz9012',
      'status': 'verified',
      'isOnline': false,
      'ratingAvg': 4.2,
      'ratingCount': 15,
      'cancelWindow': [],
      'blockedUntil': null,
      'verificationDocs': [],
      'createdAt': DateTime(2026, 3, 10),
    },
    {
      'id': 'prov_4',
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
      'cancelWindow': [],
      'blockedUntil': null,
      'verificationDocs': ['docs/bilal_cnic.jpg'],
      'createdAt': DateTime(2026, 6, 20),
    },
  ];

  static List<Map<String, dynamic>> bookings = [
    {
      'id': 'booking_1',
      'customerId': 'cust_1',
      'providerId': 'prov_1',
      'customerName': 'Ahmed Khan',
      'customerPhone': '03001234567',
      'providerName': 'Imran Ali',
      'providerPhoto': null,
      'providerPhone': '03007654321',
      'service': 'plumbing',
      'status': 'completed',
      'scheduledAt': DateTime(2026, 6, 20, 10, 0),
      'address': {
        'text': '123 Main Street, Lahore',
        'lat': 31.5204,
        'lng': 74.3587,
      },
      'scope': {'work': 'Fix kitchen sink leak'},
      'notes': 'Please bring pipe fittings',
      'visitFee': 800.0,
      'workFee': 1200.0,
      'totalFee': 2000.0,
      'paymentMethod': 'cash',
      'cancelledBy': null,
      'cancelReason': null,
      'statusHistory': [
        {'status': 'requested', 'at': DateTime(2026, 6, 19, 9, 0), 'by': 'customer'},
        {'status': 'confirmed', 'at': DateTime(2026, 6, 19, 9, 15), 'by': 'provider'},
        {'status': 'in_progress', 'at': DateTime(2026, 6, 20, 10, 5), 'by': 'provider'},
        {'status': 'completed', 'at': DateTime(2026, 6, 20, 11, 30), 'by': 'provider'},
      ],
      'createdAt': DateTime(2026, 6, 19, 9, 0),
    },
    {
      'id': 'booking_2',
      'customerId': 'cust_1',
      'providerId': 'prov_2',
      'customerName': 'Ahmed Khan',
      'customerPhone': '03001234567',
      'providerName': 'Sajid Mehmood',
      'providerPhoto': null,
      'providerPhone': '03009876543',
      'service': 'carpentry',
      'status': 'confirmed',
      'scheduledAt': DateTime(2026, 6, 26, 14, 0),
      'address': {
        'text': '456 Garden Avenue, Lahore',
        'lat': 31.475,
        'lng': 74.315,
      },
      'scope': {'work': 'Build custom bookshelf'},
      'notes': null,
      'visitFee': 1000.0,
      'workFee': null,
      'totalFee': null,
      'paymentMethod': 'cash',
      'cancelledBy': null,
      'cancelReason': null,
      'statusHistory': [
        {'status': 'requested', 'at': DateTime(2026, 6, 22, 11, 0), 'by': 'customer'},
        {'status': 'confirmed', 'at': DateTime(2026, 6, 22, 11, 30), 'by': 'provider'},
      ],
      'createdAt': DateTime(2026, 6, 22, 11, 0),
    },
    {
      'id': 'booking_3',
      'customerId': 'cust_1',
      'providerId': 'prov_3',
      'customerName': 'Ahmed Khan',
      'customerPhone': '03001234567',
      'providerName': 'Usman Riaz',
      'providerPhoto': null,
      'providerPhone': '03005551234',
      'service': 'electrical',
      'status': 'in_progress',
      'scheduledAt': DateTime(2026, 6, 25, 9, 0),
      'address': {
        'text': '789 Lake Road, Lahore',
        'lat': 31.555,
        'lng': 74.322,
      },
      'scope': {'work': 'Rewire living room'},
      'notes': 'Need new switches',
      'visitFee': 500.0,
      'workFee': null,
      'totalFee': null,
      'paymentMethod': 'cash',
      'cancelledBy': null,
      'cancelReason': null,
      'statusHistory': [
        {'status': 'requested', 'at': DateTime(2026, 6, 23, 8, 0), 'by': 'customer'},
        {'status': 'confirmed', 'at': DateTime(2026, 6, 23, 8, 20), 'by': 'provider'},
        {'status': 'in_progress', 'at': DateTime(2026, 6, 25, 9, 10), 'by': 'provider'},
      ],
      'createdAt': DateTime(2026, 6, 23, 8, 0),
    },
  ];

  static List<Map<String, dynamic>> ratings = [
    {
      'id': 'rating_1',
      'bookingId': 'booking_1',
      'customerId': 'cust_1',
      'customerName': 'Ahmed Khan',
      'providerId': 'prov_1',
      'providerName': 'Imran Ali',
      'stars': 5,
      'review': 'Excellent work! Fixed the sink quickly and professionally.',
      'createdAt': DateTime(2026, 6, 20, 12, 0),
    },
  ];

  static List<Map<String, dynamic>> complaints = [
    {
      'id': 'complaint_1',
      'bookingId': 'booking_1',
      'customerId': 'cust_1',
      'providerId': 'prov_1',
      'description': 'The provider was late by 30 minutes.',
      'attachments': [],
      'status': 'resolved',
      'adminNote': 'Provider was informed about punctuality.',
      'createdAt': DateTime(2026, 6, 20, 13, 0),
      'resolvedAt': DateTime(2026, 6, 21, 10, 0),
    },
  ];

  static List<Map<String, dynamic>> notifications = [
    {
      'id': 'notif_1',
      'type': 'booking',
      'title': 'Booking Confirmed',
      'body': 'Your booking with Sajid Mehmood for carpentry is confirmed.',
      'data': {'bookingId': 'booking_2'},
      'read': false,
      'createdAt': DateTime(2026, 6, 22, 11, 30),
    },
    {
      'id': 'notif_2',
      'type': 'status',
      'title': 'Job Started',
      'body': 'Usman Riaz has started the electrical work at your location.',
      'data': {'bookingId': 'booking_3'},
      'read': true,
      'createdAt': DateTime(2026, 6, 25, 9, 10),
    },
  ];
}
