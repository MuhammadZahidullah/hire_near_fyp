import 'package:hire_near_fyp/features/auth/domain/repositories/auth_repository.dart';

class BecomeWorker {
  final AuthRepository _repository;
  BecomeWorker(this._repository);

  Future<bool> call({
    required String skill,
    required String experience,
    required int price,
    required String description,
  }) => _repository.becomeWorker(
    skill: skill,
    experience: experience,
    price: price,
    description: description,
  );
}
