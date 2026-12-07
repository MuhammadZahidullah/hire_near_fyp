import 'package:hire_near_fyp/features/auth/domain/repositories/auth_repository.dart';

class LogoutUser {
  final AuthRepository _repository;
  LogoutUser(this._repository);

  Future<void> call() => _repository.logout();
}
