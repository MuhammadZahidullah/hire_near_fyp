import 'package:hire_near_fyp/features/auth/domain/entities/user_entity.dart';

/// Reading and changing user profiles (customers and workers).
abstract class UserRepository {
  /// UID of the signed-in user, or null.
  String? get currentUid;

  /// Live profile of one user (null if the document is missing).
  Stream<UserEntity?> watchUser(String uid);

  /// Live list of every worker profile.
  Stream<List<UserEntity>> watchWorkers();

  Future<void> updatePersonalInfo({
    required String name,
    required String phone,
    required String city,
    required String area,
  });

  /// Saves the worker fields of [profile] and switches the user to
  /// worker mode.
  Future<void> saveWorkerProfile(UserEntity profile);

  /// 'user' or 'worker'.
  Future<void> switchRole(String role);

  Future<void> setOnline(bool online);

  Future<void> setAvailability(String availability);

  Future<void> setFavorite(String workerId, bool favorite);

  Future<void> updateSettings({bool? notifications, bool? location});

  /// Adds one finished job to the signed-in worker's counter.
  Future<void> addCompletedJob();
}
