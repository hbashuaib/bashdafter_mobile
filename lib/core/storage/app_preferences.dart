import 'package:shared_preferences/shared_preferences.dart';

class AppPreferences {
  AppPreferences._();

  static const String languageCompletedKey = 'language_selection_completed';

  static Future<bool> isLanguageSelected() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getBool(languageCompletedKey) ?? false;
  }

  static Future<void> setLanguageSelected() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(languageCompletedKey, true);
  }
}
