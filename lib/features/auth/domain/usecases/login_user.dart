import 'package:hire_near_fyp/features/auth/domain/entities/user_entity.dart';
import 'package:hire_near_fyp/features/auth/domain/repositories/auth_repository.dart';

class LoginUser {
  final AuthRepository _repository;
  LoginUser(this._repository);

  Future<UserEntity> call(String email, String password) =>
      _repository.login(email, password);
}
