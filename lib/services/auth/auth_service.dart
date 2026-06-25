import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../../features/auth/domain/auth_user.dart';

abstract class AuthService {
  Future<Either<Failure, AuthUser>> signInWithEmail(String email, String password);
  Future<Either<Failure, AuthUser>> signUp(String name, String email, String phone, String password, UserRole role);
  Future<Either<Failure, Unit>> sendPasswordReset(String email);
  Future<Either<Failure, AuthUser>> signInWithPhone(String phone, String otp);
  Future<void> signOut();
  Stream<AuthUser?> authStateChanges();
  Future<AuthUser?> getCurrentUser();
}
