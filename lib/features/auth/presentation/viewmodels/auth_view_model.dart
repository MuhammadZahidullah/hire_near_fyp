import 'package:flutter/material.dart';
import 'package:hire_near_fyp/core/error/failures.dart';
import 'package:hire_near_fyp/features/auth/domain/entities/user_entity.dart';
import 'package:hire_near_fyp/features/auth/domain/usecases/become_worker.dart';
import 'package:hire_near_fyp/features/auth/domain/usecases/get_current_user.dart';
import 'package:hire_near_fyp/features/auth/domain/usecases/login_user.dart';
import 'package:hire_near_fyp/features/auth/domain/usecases/logout_user.dart';
import 'package:hire_near_fyp/features/auth/domain/usecases/register_user.dart';
import 'package:hire_near_fyp/features/auth/domain/usecases/send_password_reset.dart';

/// Holds login state for the auth screens. Talks only to use cases,
/// never to Firebase directly.
class AuthViewModel extends ChangeNotifier {
  final LoginUser _loginUser;
  final RegisterUser _registerUser;
  final LogoutUser _logoutUser;
  final GetCurrentUser _getCurrentUser;
  final BecomeWorker _becomeWorker;
  final SendPasswordReset _sendPasswordReset;

  AuthViewModel({
    required LoginUser loginUser,
    required RegisterUser registerUser,
    required LogoutUser logoutUser,
    required GetCurrentUser getCurrentUser,
    required BecomeWorker becomeWorker,
    required SendPasswordReset sendPasswordReset,
  }) : _loginUser = loginUser,
       _registerUser = registerUser,
       _logoutUser = logoutUser,
       _getCurrentUser = getCurrentUser,
       _becomeWorker = becomeWorker,
       _sendPasswordReset = sendPasswordReset;

  // State
  UserEntity? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  bool get isLoggedIn => _currentUser != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  UserEntity? get currentUser => _currentUser;

  Future<void> register(
    String name,
    String email,
    String password,
    String phone,
    String role,
  ) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _currentUser = await _registerUser(
        name: name,
        email: email,
        password: password,
        phone: phone,
        role: role,
      );
      _isLoading = false;
      notifyListeners();
    } on AuthFailure catch (e) {
      _isLoading = false;
      _errorMessage = e.message;
      notifyListeners();
    }
  }

  Future<void> login(String email, String password) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _currentUser = await _loginUser(email, password);
      _isLoading = false;
      notifyListeners();
    } on AuthFailure catch (e) {
      _isLoading = false;
      _errorMessage = e.message;
      notifyListeners();
    }
  }

  /// Clears the last error, e.g. when a new auth screen opens.
  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  /// Emails a reset link. Returns true when the email was sent;
  /// otherwise [errorMessage] says why.
  Future<bool> sendPasswordReset(String email) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      await _sendPasswordReset(email);
      _isLoading = false;
      notifyListeners();
      return true;
    } on AuthFailure catch (e) {
      _isLoading = false;
      _errorMessage = e.message;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _logoutUser();
    _currentUser = null;
    notifyListeners();
  }

  /// Restores the signed-in user on app start.
  Future<void> checkAuthState() async {
    final user = await _getCurrentUser();
    if (user != null) {
      _currentUser = user;
      notifyListeners();
    }
  }

  Future<void> becomeWorker({
    required String skill,
    required String experience,
    required int price,
    required String description,
  }) async {
    try {
      final updated = await _becomeWorker(
        skill: skill,
        experience: experience,
        price: price,
        description: description,
      );
      if (!updated) return;

      _currentUser = _currentUser?.copyWith(
        isWorker: true,
        activeRole: 'worker',
        skill: skill,
        experience: experience,
        price: price,
        description: description,
      );

      notifyListeners();
    } catch (e) {
      debugPrint("Become Worker Error: $e");
    }
  }
}
