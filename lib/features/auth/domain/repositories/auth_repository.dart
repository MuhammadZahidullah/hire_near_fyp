import 'package:hire_near_fyp/features/auth/domain/entities/user_entity.dart';

/// What the app needs from an auth backend. The Firebase version lives in
/// `data/repositories/auth_repository_impl.dart`; another backend only
/// needs a new implementation of this class.
///
/// [register] and [login] throw `AuthFailure` with a readable message.
abstract class AuthRepository {
  Future<UserEntity> register({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String role,
  });

  Future<UserEntity> login(String email, String password);

  Future<void> logout();

  /// Emails the user a link to reset their password.
  /// Throws `AuthFailure` with a readable message.
  Future<void> sendPasswordReset(String email);

  /// The signed-in user's profile, or null if nobody is signed in
  /// or their profile document does not exist.
  Future<UserEntity?> getCurrentUser();

  /// Marks the signed-in user as a worker. Returns false if nobody is
  /// signed in.
  Future<bool> becomeWorker({
    required String skill,
    required String experience,
    required int price,
    required String description,
  });
}
