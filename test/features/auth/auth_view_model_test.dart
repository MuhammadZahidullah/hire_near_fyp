import 'package:flutter_test/flutter_test.dart';
import 'package:hire_near_fyp/core/error/failures.dart';
import 'package:hire_near_fyp/features/auth/domain/entities/user_entity.dart';
import 'package:hire_near_fyp/features/auth/domain/repositories/auth_repository.dart';
import 'package:hire_near_fyp/features/auth/domain/usecases/become_worker.dart';
import 'package:hire_near_fyp/features/auth/domain/usecases/get_current_user.dart';
import 'package:hire_near_fyp/features/auth/domain/usecases/login_user.dart';
import 'package:hire_near_fyp/features/auth/domain/usecases/logout_user.dart';
import 'package:hire_near_fyp/features/auth/domain/usecases/register_user.dart';
import 'package:hire_near_fyp/features/auth/domain/usecases/send_password_reset.dart';
import 'package:hire_near_fyp/features/auth/presentation/viewmodels/auth_view_model.dart';

const _user = UserEntity(
  id: 'u1',
  name: 'Test User',
  email: 'test@example.com',
  phone: '000',
  location: 'Not set',
  activeRole: 'user',
  isWorker: false,
);

/// In-memory stand-in for Firebase, possible because the view model only
/// depends on the [AuthRepository] interface.
class FakeAuthRepository implements AuthRepository {
  UserEntity? signedIn;
  bool failLogin = false;

  @override
  Future<UserEntity> login(String email, String password) async {
    if (failLogin) throw const AuthFailure('Wrong password');
    return signedIn = _user;
  }

  @override
  Future<UserEntity> register({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String role,
  }) async => signedIn = _user.copyWith(
    name: name,
    activeRole: role,
    isWorker: role == 'worker',
  );

  @override
  Future<void> logout() async => signedIn = null;

  String? resetEmail;

  @override
  Future<void> sendPasswordReset(String email) async {
    if (!email.contains('@')) throw const AuthFailure('Invalid email address');
    resetEmail = email;
  }

  @override
  Future<UserEntity?> getCurrentUser() async => signedIn;

  @override
  Future<bool> becomeWorker({
    required String skill,
    required String experience,
    required int price,
    required String description,
  }) async => signedIn != null;
}

AuthViewModel _viewModel(FakeAuthRepository repo) => AuthViewModel(
  loginUser: LoginUser(repo),
  registerUser: RegisterUser(repo),
  logoutUser: LogoutUser(repo),
  getCurrentUser: GetCurrentUser(repo),
  becomeWorker: BecomeWorker(repo),
  sendPasswordReset: SendPasswordReset(repo),
);

void main() {
  test('login sets the current user', () async {
    final vm = _viewModel(FakeAuthRepository());
    await vm.login('test@example.com', 'secret');

    expect(vm.isLoggedIn, isTrue);
    expect(vm.isLoading, isFalse);
    expect(vm.errorMessage, isNull);
  });

  test('a failed login shows the error message', () async {
    final vm = _viewModel(FakeAuthRepository()..failLogin = true);
    await vm.login('test@example.com', 'bad');

    expect(vm.isLoggedIn, isFalse);
    expect(vm.isLoading, isFalse);
    expect(vm.errorMessage, 'Wrong password');
  });

  test('register as worker sets the worker role', () async {
    final vm = _viewModel(FakeAuthRepository());
    await vm.register('Ali', 'a@example.com', 'secret', '000', 'worker');

    expect(vm.currentUser?.activeRole, 'worker');
    expect(vm.currentUser?.isWorker, isTrue);
  });

  test('becomeWorker updates the signed-in user', () async {
    final vm = _viewModel(FakeAuthRepository());
    await vm.login('test@example.com', 'secret');
    await vm.becomeWorker(
      skill: 'Plumber',
      experience: '3 years',
      price: 0,
      description: 'Pipes',
    );

    expect(vm.currentUser?.activeRole, 'worker');
    expect(vm.currentUser?.skill, 'Plumber');
  });

  test('sendPasswordReset returns true and sends the email', () async {
    final repo = FakeAuthRepository();
    final vm = _viewModel(repo);
    final sent = await vm.sendPasswordReset('test@example.com');

    expect(sent, isTrue);
    expect(repo.resetEmail, 'test@example.com');
    expect(vm.errorMessage, isNull);
  });

  test('sendPasswordReset shows the error on failure', () async {
    final vm = _viewModel(FakeAuthRepository());
    final sent = await vm.sendPasswordReset('bad');

    expect(sent, isFalse);
    expect(vm.errorMessage, 'Invalid email address');
  });

  test('logout clears the user', () async {
    final vm = _viewModel(FakeAuthRepository());
    await vm.login('test@example.com', 'secret');
    await vm.logout();

    expect(vm.isLoggedIn, isFalse);
  });
}
