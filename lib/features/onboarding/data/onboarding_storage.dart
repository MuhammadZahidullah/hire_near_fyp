import 'package:shared_preferences/shared_preferences.dart';

/// Remembers on this phone whether the intro pages were already shown.
class OnboardingStorage {
  OnboardingStorage._();

  static const String _key = 'onboarding_done';

  static Future<bool> isDone() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_key) ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> markDone() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_key, true);
    } catch (_) {}
  }
}
