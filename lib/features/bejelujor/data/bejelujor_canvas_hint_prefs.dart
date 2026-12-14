import 'package:shared_preferences/shared_preferences.dart';

/// Flag toast hint long-press kanvas (sekali per install).
class BejelujorCanvasHintPrefs {
  BejelujorCanvasHintPrefs._();

  static const prefKey = 'bejelujor_canvas_long_press_hint_seen';

  static Future<bool> isLongPressHintSeen([SharedPreferences? prefs]) async {
    final p = prefs ?? await SharedPreferences.getInstance();
    return p.getBool(prefKey) ?? false;
  }

  static Future<void> markLongPressHintSeen([SharedPreferences? prefs]) async {
    final p = prefs ?? await SharedPreferences.getInstance();
    await p.setBool(prefKey, true);
  }
}
