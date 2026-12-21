import 'package:shared_preferences/shared_preferences.dart';

import '../domain/entities/lemma_search_match_mode.dart';

const _kPrefKey = 'dict_search_q_match';

/// Preferensi mode pencarian lemma (lokal, tidak sync server).
class DictSearchQMatchPrefs {
  static Future<LemmaSearchMatchMode> read() async {
    final prefs = await SharedPreferences.getInstance();
    return LemmaSearchMatchMode.fromWire(prefs.getString(_kPrefKey));
  }

  static Future<void> write(LemmaSearchMatchMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kPrefKey, mode.wireValue);
  }
}