import 'package:hire_near_fyp/features/auth/domain/entities/user_entity.dart';
import 'package:hire_near_fyp/features/auth/domain/repositories/auth_repository.dart';

class GetCurrentUser {
  final AuthRepository _repository;
  GetCurrentUser(this._repository);

  Future<UserEntity?> call() => _repository.getCurrentUser();
}
