import 'package:hire_near_fyp/features/auth/domain/entities/user_entity.dart';
import 'package:hire_near_fyp/features/auth/domain/repositories/auth_repository.dart';

class RegisterUser {
  final AuthRepository _repository;
  RegisterUser(this._repository);

  Future<UserEntity> call({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String role,
  }) => _repository.register(
    name: name,
    email: email,
    password: password,
    phone: phone,
    role: role,
  );
}
