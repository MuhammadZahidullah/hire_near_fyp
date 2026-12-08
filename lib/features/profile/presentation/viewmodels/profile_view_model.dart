import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hire_near_fyp/features/auth/domain/entities/user_entity.dart';
import 'package:hire_near_fyp/features/auth/domain/usecases/get_current_user.dart';
import 'package:hire_near_fyp/features/profile/domain/usecases/user_usecases.dart';

/// The signed-in user's own profile, kept live from Firestore.
class ProfileViewModel extends ChangeNotifier {
  final GetCurrentUser _getCurrentUser;
  final WatchUser _watchUser;
  final UpdatePersonalInfo _updatePersonalInfo;
  final SaveWorkerProfile _saveWorkerProfile;
  final SwitchRole _switchRole;
  final SetOnline _setOnline;
  final SetAvailability _setAvailability;
  final SetFavorite _setFavorite;
  final UpdateSettings _updateSettings;

  ProfileViewModel({
    required GetCurrentUser getCurrentUser,
    required WatchUser watchUser,
    required UpdatePersonalInfo updatePersonalInfo,
    required SaveWorkerProfile saveWorkerProfile,
    required SwitchRole switchRole,
    required SetOnline setOnline,
    required SetAvailability setAvailability,
    required SetFavorite setFavorite,
    required UpdateSettings updateSettings,
  }) : _getCurrentUser = getCurrentUser,
       _watchUser = watchUser,
       _updatePersonalInfo = updatePersonalInfo,
       _saveWorkerProfile = saveWorkerProfile,
       _switchRole = switchRole,
       _setOnline = setOnline,
       _setAvailability = setAvailability,
       _setFavorite = setFavorite,
       _updateSettings = updateSettings;

  UserEntity? _user;
  String? _uid;
  StreamSubscription<UserEntity?>? _sub;
  bool _isSaving = false;
  String? _error;

  UserEntity? get user => _user;
  bool get isSaving => _isSaving;
  String? get error => _error;
  String get userName => _user?.name ?? '';
  String get userEmail => _user?.email ?? '';
  String get userLocation => _user?.displayLocation ?? '';
  String? get avatarUrl => _user?.avatarUrl;
  List<String> get favoriteIds => _user?.favoriteWorkerIds ?? const [];

  bool isFavorite(String workerId) => favoriteIds.contains(workerId);

  /// Starts listening to [uid]'s profile.
  void start(String uid) {
    if (_uid == uid && _sub != null) return;
    _sub?.cancel();
    _uid = uid;
    _sub = _watchUser(uid).listen((user) {
      _user = user;
      notifyListeners();
    }, onError: (Object e) => debugPrint('Profile stream error: $e'));
  }

  /// Loads the signed-in user and starts listening for changes.
  Future<void> loadProfile() async {
    try {
      final user = await _getCurrentUser();
      if (user == null) return;
      _user = user;
      notifyListeners();
      start(user.id);
    } catch (e) {
      debugPrint('Profile Load Error: $e');
    }
  }

  void stop() {
    _sub?.cancel();
    _sub = null;
    _uid = null;
    _user = null;
    notifyListeners();
  }

  Future<bool> _run(Future<void> Function() action) async {
    _isSaving = true;
    _error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } catch (e) {
      _error = 'Could not save. Check your internet and try again.';
      debugPrint('Profile save error: $e');
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> updatePersonalInfo({
    required String name,
    required String phone,
    required String city,
    required String area,
  }) => _run(
    () => _updatePersonalInfo(name: name, phone: phone, city: city, area: area),
  );

  Future<bool> saveWorkerProfile(UserEntity profile) =>
      _run(() => _saveWorkerProfile(profile));

  Future<bool> switchRole(String role) => _run(() => _switchRole(role));

  Future<void> setOnline(bool online) async {
    try {
      await _setOnline(online);
    } catch (e) {
      debugPrint('Online toggle error: $e');
    }
  }

  Future<bool> setAvailability(String text) =>
      _run(() => _setAvailability(text));

  Future<void> toggleFavorite(String workerId) async {
    try {
      await _setFavorite(workerId, !isFavorite(workerId));
    } catch (e) {
      debugPrint('Favorite error: $e');
    }
  }

  Future<void> updateSettings({bool? notifications, bool? location}) async {
    try {
      await _updateSettings(notifications: notifications, location: location);
    } catch (e) {
      debugPrint('Settings error: $e');
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
