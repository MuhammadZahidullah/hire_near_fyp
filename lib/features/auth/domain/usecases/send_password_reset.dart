import 'package:hire_near_fyp/features/auth/domain/repositories/auth_repository.dart';

class SendPasswordReset {
  final AuthRepository _repository;
  SendPasswordReset(this._repository);

  Future<void> call(String email) => _repository.sendPasswordReset(email);
}
