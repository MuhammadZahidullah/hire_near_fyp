import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:hire_near_fyp/core/error/failures.dart';
import 'package:hire_near_fyp/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:hire_near_fyp/features/auth/data/models/user_model.dart';
import 'package:hire_near_fyp/features/auth/domain/entities/user_entity.dart';
import 'package:hire_near_fyp/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remote;

  AuthRepositoryImpl(this._remote);

  @override
  Future<UserEntity> register({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String role,
  }) async {
    try {
      final uid = await _remote.createAccount(email, password);

      final newUser = UserEntity(
        id: uid,
        name: name,
        email: email,
        phone: phone,
        location: 'Not set',
        activeRole: role,
        isWorker: role == 'worker',
        bookings: 0,
        rating: 0.0,
        totalSpent: 0,
      );

      await _remote.setUserDoc(uid, UserModel.toMap(newUser));
      return newUser;
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_errorMessage(e.code));
    }
  }

  @override
  Future<UserEntity> login(String email, String password) async {
    try {
      final uid = await _remote.signIn(email, password);
      final doc = await _remote.getUserDoc(uid);
      final user = UserModel.fromMap(doc.data() as Map<String, dynamic>);
      debugPrint("LOGIN USER: ${user.name}");
      debugPrint("LOGIN EMAIL: ${user.email}");
      debugPrint("LOGIN UID: ${user.id}");
      return user;
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_errorMessage(e.code));
    }
  }

  @override
  Future<void> logout() => _remote.signOut();

  @override
  Future<void> sendPasswordReset(String email) async {
    try {
      await _remote.sendPasswordResetEmail(email);
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_errorMessage(e.code));
    }
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    final uid = _remote.currentUid;
    if (uid == null) return null;

    final doc = await _remote.getUserDoc(uid);
    if (!doc.exists) return null;
    return UserModel.fromMap(doc.data()!);
  }

  @override
  Future<bool> becomeWorker({
    required String skill,
    required String experience,
    required int price,
    required String description,
  }) async {
    final uid = _remote.currentUid;
    if (uid == null) return false;

    await _remote.updateUserDoc(uid, {
      'isWorker': true,
      'activeRole': 'worker',
      'skill': skill,
      'experience': experience,
      'price': price,
      'description': description,
    });
    return true;
  }

  String _errorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No user found with this email';
      case 'wrong-password':
        return 'Wrong password';
      case 'email-already-in-use':
        return 'Email already registered';
      case 'weak-password':
        return 'Password is too weak';
      case 'invalid-email':
        return 'Invalid email address';
      case 'invalid-credential':
        return 'Wrong email or password';
      case 'too-many-requests':
        return 'Too many attempts. Try again later';
      case 'network-request-failed':
        return 'No internet connection';
      default:
        return 'Something went wrong';
    }
  }
}
