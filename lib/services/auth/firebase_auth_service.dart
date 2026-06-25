import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/error/failures.dart';
import '../../features/auth/domain/auth_user.dart';
import 'auth_service.dart';

class FirebaseAuthService implements AuthService {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  FirebaseAuthService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Future<Either<Failure, AuthUser>> signInWithEmail(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = await _buildAuthUser(credential.user!);
      return Right(user);
    } on FirebaseAuthException catch (e) {
      return Left(AuthFailure(_mapAuthError(e.code)));
    } catch (e) {
      return Left(ServerFailure('Something went wrong. Please try again.'));
    }
  }

  @override
  Future<Either<Failure, AuthUser>> signUp(
    String name,
    String email,
    String phone,
    String password,
    UserRole role,
  ) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final firebaseUser = credential.user!;
      await firebaseUser.updateDisplayName(name);

      final roleStr = role == UserRole.provider ? 'provider' : 'customer';

      await _firestore.collection('users').doc(firebaseUser.uid).set({
        'name': name,
        'email': email.trim(),
        'phone': phone,
        'photoUrl': null,
        'role': roleStr,
        'createdAt': FieldValue.serverTimestamp(),
      });

      final user = AuthUser(
        id: firebaseUser.uid,
        name: name,
        email: email.trim(),
        phone: phone,
        photoUrl: null,
        role: role,
        createdAt: DateTime.now(),
      );

      return Right(user);
    } on FirebaseAuthException catch (e) {
      return Left(AuthFailure(_mapAuthError(e.code)));
    } catch (e) {
      return Left(ServerFailure('Something went wrong. Please try again.'));
    }
  }

  @override
  Future<Either<Failure, Unit>> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return const Right(unit);
    } on FirebaseAuthException catch (e) {
      return Left(AuthFailure(_mapAuthError(e.code)));
    } catch (e) {
      return Left(ServerFailure('Something went wrong. Please try again.'));
    }
  }

  @override
  Future<Either<Failure, AuthUser>> signInWithPhone(String phone, String otp) async {
    return Left(AuthFailure('Phone sign-in coming soon. Use email instead.'));
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
  }

  @override
  Stream<AuthUser?> authStateChanges() {
    return _auth.authStateChanges().asyncMap((firebaseUser) async {
      if (firebaseUser == null) return null;
      return _buildAuthUser(firebaseUser);
    });
  }

  @override
  Future<AuthUser?> getCurrentUser() async {
    final firebaseUser = _auth.currentUser;
    if (firebaseUser == null) return null;
    return _buildAuthUser(firebaseUser);
  }

  Future<AuthUser> _buildAuthUser(User firebaseUser) async {
    final doc = await _firestore.collection('users').doc(firebaseUser.uid).get();
    final data = doc.data();

    UserRole role = UserRole.customer;
    if (data != null && data['role'] == 'provider') {
      role = UserRole.provider;
    }

    return AuthUser(
      id: firebaseUser.uid,
      name: data?['name'] as String? ?? firebaseUser.displayName ?? '',
      email: firebaseUser.email ?? '',
      phone: data?['phone'] as String? ?? firebaseUser.phoneNumber ?? '',
      photoUrl: data?['photoUrl'] as String? ?? firebaseUser.photoURL,
      role: role,
      createdAt: (data?['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  String _mapAuthError(String code) {
    switch (code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Invalid email or password';
      case 'email-already-in-use':
        return 'An account with this email already exists';
      case 'weak-password':
        return 'Password must be at least 6 characters';
      case 'invalid-email':
        return 'Please enter a valid email address';
      case 'user-disabled':
        return 'This account has been disabled';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later';
      case 'network-request-failed':
        return 'Network error. Check your connection';
      default:
        return 'Authentication failed. Please try again';
    }
  }
}
