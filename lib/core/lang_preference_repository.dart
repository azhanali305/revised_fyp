import 'package:shared_preferences/shared_preferences.dart';
import 'lang_text_scale.dart';

class LangPreferenceRepository {
  static const _key = 'lang_preference';

  static Future<AppLang> loadInitial() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    return saved == 'ur' ? AppLang.ur : AppLang.en;
  }

  static Future<void> save(AppLang lang) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, lang == AppLang.ur ? 'ur' : 'en');
  }
}
