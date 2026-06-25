import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/auth_user.dart';
import 'mock_data.dart';

class AuthState {
  final AuthStatus status;
  final AuthUser? user;
  final String? error;

  const AuthState({
    this.status = AuthStatus.unauthenticated,
    this.user,
    this.error,
  });

  AuthState copyWith({AuthStatus? status, AuthUser? user, String? error}) {
    return AuthState(
      status: error != null ? AuthStatus.unauthenticated : (status ?? this.status),
      user: user ?? this.user,
      error: error,
    );
  }

  bool get isLoading => status == AuthStatus.loading;
  bool get isAuthenticated => status == AuthStatus.authenticated && user != null;
  bool get isCustomer => isAuthenticated && user!.role == UserRole.customer;
  bool get isProvider => isAuthenticated && user!.role == UserRole.provider;
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState());

  Future<void> loginWithEmail(String email, String password) async {
    state = state.copyWith(status: AuthStatus.loading);
    await Future.delayed(const Duration(milliseconds: 800));

    final userData = MockData.users.where((u) => u['email'] == email).firstOrNull;
    if (userData == null) {
      state = state.copyWith(error: 'Invalid email or password');
      return;
    }

    final user = AuthUser(
      id: userData['id'] as String,
      name: userData['name'] as String,
      email: userData['email'] as String,
      phone: userData['phone'] as String,
      photoUrl: userData['photoUrl'] as String?,
      role: userData['role'] == 'provider' ? UserRole.provider : UserRole.customer,
      createdAt: userData['createdAt'] as DateTime,
    );
    state = AuthState(status: AuthStatus.authenticated, user: user);
  }

  Future<void> signup(String name, String email, String phone, String password, UserRole role) async {
    state = state.copyWith(status: AuthStatus.loading);
    await Future.delayed(const Duration(milliseconds: 1000));

    final newUser = {
      'id': MockData.nextId,
      'name': name,
      'email': email,
      'phone': phone,
      'photoUrl': null,
      'role': role == UserRole.provider ? 'provider' : 'customer',
      'createdAt': DateTime.now(),
    };
    MockData.users.add(newUser);

    if (role == UserRole.provider) {
      MockData.providers.add({
        'id': newUser['id'],
        'displayName': name,
        'photoUrl': null,
        'phone': phone,
        'email': email,
        'bio': null,
        'services': [],
        'fees': {},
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
        'location': null,
        'geohash': null,
        'status': 'pending_verification',
        'isOnline': false,
        'ratingAvg': 0.0,
        'ratingCount': 0,
        'cancelWindow': [],
        'blockedUntil': null,
        'verificationDocs': [],
        'createdAt': DateTime.now(),
      });
    }

    final user = AuthUser(
      id: newUser['id'] as String,
      name: name,
      email: email,
      phone: phone,
      photoUrl: null,
      role: role,
      createdAt: DateTime.now(),
    );
    state = AuthState(status: AuthStatus.authenticated, user: user);
  }

  Future<void> verifyPhoneOtp(String phone, String otp) async {
    state = state.copyWith(status: AuthStatus.loading);
    await Future.delayed(const Duration(milliseconds: 600));
  }

  Future<void> resetPassword(String email) async {
    await Future.delayed(const Duration(milliseconds: 500));
  }

  void logout() {
    state = const AuthState();
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});

final mockUserProvider = Provider<AuthUser?>((ref) {
  return ref.watch(authProvider).user;
});

final mockUserRoleProvider = Provider<UserRole?>((ref) {
  return ref.watch(authProvider).user?.role;
});

final isCustomerProvider = Provider<bool>((ref) {
  return ref.watch(authProvider).isCustomer;
});

final isProviderProvider = Provider<bool>((ref) {
  return ref.watch(authProvider).isProvider;
});

final mockProvidersListProvider = Provider<List<Map<String, dynamic>>>((ref) {
  return MockData.providers.where((p) => p['status'] == 'verified').toList();
});

final mockProviderByIdProvider = Provider.family<Map<String, dynamic>?, String>((ref, id) {
  return MockData.providers.where((p) => p['id'] == id).firstOrNull;
});

final mockBookingsProvider = Provider<List<Map<String, dynamic>>>((ref) {
  return MockData.bookings;
});

final mockRatingsProvider = Provider<List<Map<String, dynamic>>>((ref) {
  return MockData.ratings;
});

final mockComplaintsProvider = Provider<List<Map<String, dynamic>>>((ref) {
  return MockData.complaints;
});

final mockNotificationsProvider = Provider<List<Map<String, dynamic>>>((ref) {
  return MockData.notifications;
});
