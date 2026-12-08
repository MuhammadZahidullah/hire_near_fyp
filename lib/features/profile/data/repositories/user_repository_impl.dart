import 'package:hire_near_fyp/features/auth/data/models/user_model.dart';
import 'package:hire_near_fyp/features/auth/domain/entities/user_entity.dart';
import 'package:hire_near_fyp/features/profile/data/datasources/user_remote_data_source.dart';
import 'package:hire_near_fyp/features/profile/domain/repositories/user_repository.dart';

class UserRepositoryImpl implements UserRepository {
  final UserRemoteDataSource _remote;
  UserRepositoryImpl(this._remote);

  @override
  String? get currentUid => _remote.currentUid;

  String get _uid {
    final uid = _remote.currentUid;
    if (uid == null) throw StateError('Not signed in');
    return uid;
  }

  @override
  Stream<UserEntity?> watchUser(String uid) => _remote.watch(uid).map(
    (doc) => doc.exists ? UserModel.fromMap(doc.data()!, docId: doc.id) : null,
  );

  @override
  Stream<List<UserEntity>> watchWorkers() => _remote.watchWorkers().map(
    (snap) => [
      for (final doc in snap.docs) UserModel.fromMap(doc.data(), docId: doc.id),
    ],
  );

  @override
  Future<void> updatePersonalInfo({
    required String name,
    required String phone,
    required String city,
    required String area,
  }) {
    final location = [area, city].where((p) => p.isNotEmpty).join(', ');
    return _remote.update(_uid, {
      'name': name,
      'phone': phone,
      'city': city,
      'area': area,
      'location': location.isEmpty ? 'Not set' : location,
    });
  }

  @override
  Future<void> saveWorkerProfile(UserEntity profile) =>
      _remote.update(_uid, UserModel.workerProfileMap(profile));

  @override
  Future<void> switchRole(String role) =>
      _remote.update(_uid, {'activeRole': role});

  @override
  Future<void> setOnline(bool online) =>
      _remote.update(_uid, {'isOnline': online});

  @override
  Future<void> setAvailability(String availability) =>
      _remote.update(_uid, {'availability': availability});

  @override
  Future<void> setFavorite(String workerId, bool favorite) => favorite
      ? _remote.addToList(_uid, 'favoriteWorkerIds', workerId)
      : _remote.removeFromList(_uid, 'favoriteWorkerIds', workerId);

  @override
  Future<void> updateSettings({bool? notifications, bool? location}) =>
      _remote.update(_uid, {
        if (notifications != null) 'notificationsEnabled': notifications,
        if (location != null) 'locationEnabled': location,
      });

  @override
  Future<void> addCompletedJob() =>
      _remote.increment(_uid, 'jobsCompleted', 1);
}
