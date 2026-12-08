import 'package:hire_near_fyp/features/auth/domain/entities/user_entity.dart';
import 'package:hire_near_fyp/features/profile/domain/repositories/user_repository.dart';

// One small class per action on user profiles.

class WatchUser {
  final UserRepository _repo;
  WatchUser(this._repo);
  Stream<UserEntity?> call(String uid) => _repo.watchUser(uid);
}

class WatchWorkers {
  final UserRepository _repo;
  WatchWorkers(this._repo);
  Stream<List<UserEntity>> call() => _repo.watchWorkers();
}

class UpdatePersonalInfo {
  final UserRepository _repo;
  UpdatePersonalInfo(this._repo);
  Future<void> call({
    required String name,
    required String phone,
    required String city,
    required String area,
  }) => _repo.updatePersonalInfo(
    name: name,
    phone: phone,
    city: city,
    area: area,
  );
}

class SaveWorkerProfile {
  final UserRepository _repo;
  SaveWorkerProfile(this._repo);
  Future<void> call(UserEntity profile) => _repo.saveWorkerProfile(profile);
}

class SwitchRole {
  final UserRepository _repo;
  SwitchRole(this._repo);
  Future<void> call(String role) => _repo.switchRole(role);
}

class SetOnline {
  final UserRepository _repo;
  SetOnline(this._repo);
  Future<void> call(bool online) => _repo.setOnline(online);
}

class SetAvailability {
  final UserRepository _repo;
  SetAvailability(this._repo);
  Future<void> call(String availability) => _repo.setAvailability(availability);
}

class SetFavorite {
  final UserRepository _repo;
  SetFavorite(this._repo);
  Future<void> call(String workerId, bool favorite) =>
      _repo.setFavorite(workerId, favorite);
}

class UpdateSettings {
  final UserRepository _repo;
  UpdateSettings(this._repo);
  Future<void> call({bool? notifications, bool? location}) =>
      _repo.updateSettings(notifications: notifications, location: location);
}
