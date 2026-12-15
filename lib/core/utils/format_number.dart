import 'package:intl/intl.dart';

final _ribuan = NumberFormat.decimalPattern('id');

/// Pemisah ribuan Indonesia: `1234` → `1.234`, `1234.5` → `1.234,5`.
String formatRibuan(num value) => _ribuan.format(value);

/// Ringkas untuk sumbu chart: `24000` → `24rb`, `1250000` → `1,3jt`.
String formatCompactId(num value) {
  final n = value.round();
  final sign = n < 0 ? '-' : '';
  final abs = n.abs();
  if (abs < 1000) return '$sign$abs';
  if (abs < 1000000) {
    if (abs % 1000 == 0) return '$sign${abs ~/ 1000}rb';
    final s = (abs / 1000).toStringAsFixed(1).replaceAll('.', ',');
    final trimmed = s.endsWith(',0') ? s.substring(0, s.length - 2) : s;
    return '$sign${trimmed}rb';
  }
  if (abs % 1000000 == 0) return '$sign${abs ~/ 1000000}jt';
  final s = (abs / 1000000).toStringAsFixed(1).replaceAll('.', ',');
  final trimmed = s.endsWith(',0') ? s.substring(0, s.length - 2) : s;
  return '$sign${trimmed}jt';
}
