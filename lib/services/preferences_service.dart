import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static const _kPreferredLanguage = 'preferred_language';
  static const _kOnboardingComplete = 'onboarding_complete';

  Future<String?> getPreferredLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kPreferredLanguage);
  }

  Future<void> setPreferredLanguage(String? code) async {
    final prefs = await SharedPreferences.getInstance();
    if (code == null) {
      await prefs.remove(_kPreferredLanguage);
    } else {
      await prefs.setString(_kPreferredLanguage, code);
    }
  }

  Future<bool> isOnboardingComplete() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kOnboardingComplete) ?? false;
  }

  Future<void> setOnboardingComplete() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kOnboardingComplete, true);
  }
}