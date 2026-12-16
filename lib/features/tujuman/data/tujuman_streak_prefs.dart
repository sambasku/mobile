import 'package:shared_preferences/shared_preferences.dart';

const _kStreakCount = 'petakate_streak_count';
const _kLastWinDate = 'petakate_streak_last_win_wib';
const _kLastOpenDate = 'petakate_streak_last_open_wib';
const _kHowToSeen = 'tujuman_howto_seen';
const _wibOffsetMs = 7 * 60 * 60 * 1000;

String tujumanWibDateString([DateTime? now]) {
  final utc = (now ?? DateTime.now()).toUtc();
  final wib = utc.add(const Duration(milliseconds: _wibOffsetMs));
  final y = wib.year.toString().padLeft(4, '0');
  final m = wib.month.toString().padLeft(2, '0');
  final d = wib.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

String _shiftWibDate(String ymd, int deltaDays) {
  final parts = ymd.split('-');
  if (parts.length != 3) return ymd;
  final y = int.tryParse(parts[0]) ?? 1970;
  final m = int.tryParse(parts[1]) ?? 1;
  final d = int.tryParse(parts[2]) ?? 1;
  final shifted = DateTime.utc(y, m, d).add(Duration(days: deltaDays));
  final yy = shifted.year.toString().padLeft(4, '0');
  final mm = shifted.month.toString().padLeft(2, '0');
  final dd = shifted.day.toString().padLeft(2, '0');
  return '$yy-$mm-$dd';
}

/// Streak lokal harian Tujuman (latihan tidak menyentuh).
class TujumanStreakPrefs {
  TujumanStreakPrefs._();

  static Future<int> readStreak([SharedPreferences? prefs]) async {
    final p = prefs ?? await SharedPreferences.getInstance();
    return p.getInt(_kStreakCount) ?? 0;
  }

  /// Panggil saat buka mode harian: putus streak jika lewat 1 hari tanpa main.
  static Future<int> syncOpenDaily([SharedPreferences? prefs]) async {
    final p = prefs ?? await SharedPreferences.getInstance();
    final today = tujumanWibDateString();
  final lastOpen = p.getString(_kLastOpenDate);
    var streak = p.getInt(_kStreakCount) ?? 0;
    if (lastOpen != null && lastOpen != today) {
      final yesterday = _shiftWibDate(today, -1);
      if (lastOpen != yesterday) {
        streak = 0;
        await p.setInt(_kStreakCount, 0);
      }
    }
    await p.setString(_kLastOpenDate, today);
    return streak;
  }

  static Future<int> recordDailyWin([SharedPreferences? prefs]) async {
    final p = prefs ?? await SharedPreferences.getInstance();
    final today = tujumanWibDateString();
    final lastWin = p.getString(_kLastWinDate);
    var streak = p.getInt(_kStreakCount) ?? 0;
    if (lastWin != today) {
      streak += 1;
      await p.setInt(_kStreakCount, streak);
      await p.setString(_kLastWinDate, today);
    }
    await p.setString(_kLastOpenDate, today);
    return streak;
  }

  static Future<int> recordDailyLose([SharedPreferences? prefs]) async {
    final p = prefs ?? await SharedPreferences.getInstance();
    await p.setInt(_kStreakCount, 0);
    await p.setString(_kLastOpenDate, tujumanWibDateString());
    return 0;
  }
}
/// Flag lokal: sheet "Cara bermain" Tujuman sudah otomatis tampil sekali.
class TujumanHowToPrefs {
  TujumanHowToPrefs._();

  static Future<bool> seen([SharedPreferences? prefs]) async {
    final p = prefs ?? await SharedPreferences.getInstance();
    return p.getBool(_kHowToSeen) ?? false;
  }

  static Future<void> markSeen([SharedPreferences? prefs]) async {
    final p = prefs ?? await SharedPreferences.getInstance();
    await p.setBool(_kHowToSeen, true);
  }
}
