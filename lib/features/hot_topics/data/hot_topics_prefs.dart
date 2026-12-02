import 'package:shared_preferences/shared_preferences.dart';

/// Preferensi jendela waktu dan panjang daftar Sorotan (#363).
class HotTopicsPrefs {
  HotTopicsPrefs._();

  static const _windowKey = 'sk_hot_topics_window_days';
  static const _limitKey = 'sk_hot_topics_limit';
  static const _tabKey = 'sk_hot_topics_last_tab';

  static const allowedWindowDays = [1, 7, 30];
  static const allowedLimits = [10, 25, 50, 75, 100];
  static const homeDisplayCap = 10;
  static const maxLimit = 100;
  static const defaultLimit = 50;
  static const defaultWindowDays = 1;

  static int windowDays = defaultWindowDays;
  static int limit = defaultLimit;
  static int lastTab = 0;

  static Future<void> preload([SharedPreferences? prefs]) async {
    final p = prefs ?? await SharedPreferences.getInstance();
    final w = p.getInt(_windowKey) ?? defaultWindowDays;
    windowDays = allowedWindowDays.contains(w) ? w : defaultWindowDays;
    final l = p.getInt(_limitKey) ?? defaultLimit;
    limit = allowedLimits.contains(l) ? l : defaultLimit;
    lastTab = (p.getInt(_tabKey) ?? 0).clamp(0, 5);
  }

  static Future<void> set({
    int? windowDays,
    int? limit,
    int? lastTab,
    SharedPreferences? prefs,
  }) async {
    final p = prefs ?? await SharedPreferences.getInstance();
    if (windowDays != null &&
        allowedWindowDays.contains(windowDays)) {
      await p.setInt(_windowKey, windowDays);
      HotTopicsPrefs.windowDays = windowDays;
    }
    if (limit != null && allowedLimits.contains(limit)) {
      await p.setInt(_limitKey, limit);
      HotTopicsPrefs.limit = limit;
    }
    if (lastTab != null) {
      final tab = lastTab.clamp(0, 5);
      await p.setInt(_tabKey, tab);
      HotTopicsPrefs.lastTab = tab;
    }
  }
}