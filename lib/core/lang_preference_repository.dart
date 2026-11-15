// lang_preference_repository.dart
// Place at: lib/core/lang_preference_repository.dart

import 'package:shared_preferences/shared_preferences.dart';
import 'lang_text_scale.dart';

class LangPreferenceRepository {
  static const _key = 'lang_preference';

  /// Call once at app startup, before runApp, to get the initial value.
  /// Defaults to English until a preference has explicitly been saved
  /// (i.e. until Patient Registration completes).
  static Future<AppLang> loadInitial() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    return saved == 'ur' ? AppLang.ur : AppLang.en;
  }

  /// Call this once the patient confirms their preference during
  /// registration. Persists it so future app launches remember it.
  static Future<void> save(AppLang lang) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, lang == AppLang.ur ? 'ur' : 'en');
  }
}
