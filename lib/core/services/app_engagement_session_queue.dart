import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Antrean sesi gagal kirim (offline). Maks 50 entri FIFO.
class AppEngagementSessionQueue {
  AppEngagementSessionQueue._();

  static const _key = 'app_engagement_pending_sessions_v1';
  static const _cap = 50;

  static Future<List<Map<String, dynamic>>> drain() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    final list = (jsonDecode(raw) as List<dynamic>).cast<Map<String, dynamic>>();
    await prefs.remove(_key);
    return list;
  }

  static Future<void> enqueue(Map<String, dynamic> body) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    final list = raw == null || raw.isEmpty
        ? <Map<String, dynamic>>[]
        : (jsonDecode(raw) as List<dynamic>).cast<Map<String, dynamic>>();
    list.add(body);
    while (list.length > _cap) {
      list.removeAt(0);
    }
    await prefs.setString(_key, jsonEncode(list));
  }
}