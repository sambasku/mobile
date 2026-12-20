import 'package:shared_preferences/shared_preferences.dart';

import '../domain/merangkai_models.dart';

class MerangkaiSessionPrefs {
  MerangkaiSessionPrefs._();

  static String _key(MerangkaiPlayMode mode) =>
      'merangkai_session_${mode.name}';

  static Future<String?> readSessionId(MerangkaiPlayMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_key(mode));
  }

  static Future<void> writeSessionId(
    MerangkaiPlayMode mode,
    String sessionId,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key(mode), sessionId);
  }

  static Future<void> clear(MerangkaiPlayMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key(mode));
  }
}