import 'package:flutter/material.dart';
import 'package:hire_near_fyp/features/auth/domain/entities/user_entity.dart';
import 'package:hire_near_fyp/features/auth/domain/usecases/get_current_user.dart';

class ProfileViewModel extends ChangeNotifier {
  final GetCurrentUser _getCurrentUser;

  ProfileViewModel({required GetCurrentUser getCurrentUser})
    : _getCurrentUser = getCurrentUser;

  UserEntity? _user;

  // Getters
  UserEntity? get user => _user;
  String get userName => _user?.name ?? '';
  String get userEmail => _user?.email ?? '';
  String get userLocation => _user?.location ?? '';
  int get totalBookings => _user?.bookings ?? 0;
  double get rating => _user?.rating ?? 0.0;
  double get totalSpent => _user?.totalSpent ?? 0;
  String? get avatarUrl => _user?.avatarUrl;
  // Methods

  Future<void> loadProfile() async {
    try {
      final user = await _getCurrentUser();

      if (user != null) {
        _user = user;
        debugPrint("PROFILE USER: ${_user!.name}");
        debugPrint("PROFILE EMAIL: ${_user!.email}");
        debugPrint("PROFILE UID: ${_user!.id}");
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Profile Load Error: $e");
    }
  }

  // update whole profile
  void updateProfile({
    String? name,
    String? email,
    String? location,
    String? avatarUrl,
  }) {
    _user = _user?.copyWith(
      name: name,
      email: email,
      location: location,
      avatarUrl: avatarUrl,
    );
    notifyListeners();
  }

  // update location only
  void updateLocation(String location) {
    _user = _user?.copyWith(location: location);
    notifyListeners();
  }

  // update bookings count
  void incrementBookings() {
    _user = _user!.copyWith(bookings: _user!.bookings + 1);
    notifyListeners();
  }

  // update total spent
  void addToTotalSpent(double amount) {
    _user = _user!.copyWith(totalSpent: _user!.totalSpent + amount);
    notifyListeners();
  }
}
