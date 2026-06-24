import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AuthRole { unauthenticated, customer, provider }

class MockAuthNotifier extends StateNotifier<AuthRole> {
  MockAuthNotifier() : super(AuthRole.unauthenticated);

  void loginAsCustomer() => state = AuthRole.customer;
  void loginAsProvider() => state = AuthRole.provider;
  void logout() => state = AuthRole.unauthenticated;
}

final authProvider = StateNotifierProvider<MockAuthNotifier, AuthRole>((ref) {
  return MockAuthNotifier();
});