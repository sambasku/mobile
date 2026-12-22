import 'package:flutter/foundation.dart';

/// Log dev tool Local Notif Test. Statis supaya tap yang datang sebelum
/// halamannya dibuka (cold start) tetap tercatat. Hilang saat app mati.
class LocalNotifTestLog {
  LocalNotifTestLog._();

  static const _maxEntries = 50;

  /// Terbaru di depan.
  static final entries = ValueNotifier<List<String>>(const []);

  static void add(String message) {
    final time = DateTime.now().toIso8601String().substring(11, 19);
    entries.value = [
      '$time $message',
      ...entries.value,
    ].take(_maxEntries).toList();
  }

  static void clear() => entries.value = const [];
}
