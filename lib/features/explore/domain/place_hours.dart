import 'package:forui/forui.dart';

/// Jam operasional wisata.
///
/// Bentuk tersimpan: `HH:mm-HH:mm`. Salah satu sisi boleh kosong (`08:00-`
/// atau `-17:00`) supaya draft tidak hilang saat baru satu jam yang dipilih.
/// Teks bebas yang tidak cocok pola ini disimpan apa adanya di [legacy].
class PlaceHoursDraft {
  const PlaceHoursDraft({this.open, this.close, this.legacy});

  final FTime? open;
  final FTime? close;

  /// Catatan jam lama yang bukan pola picker. Null kalau jam sudah terstruktur.
  final String? legacy;

  bool get isLegacy => legacy != null;

  bool get isEmpty => !isLegacy && open == null && close == null;

  static final _pattern = RegExp(
    r'^(?:(\d{1,2})[:.](\d{2}))?-(?:(\d{1,2})[:.](\d{2}))?$',
  );

  static PlaceHoursDraft decode(String raw) {
    final text = raw.trim();
    if (text.isEmpty) return const PlaceHoursDraft();
    final match = _pattern.firstMatch(text);
    if (match == null) return PlaceHoursDraft(legacy: text);
    final open = _time(match.group(1), match.group(2));
    final close = _time(match.group(3), match.group(4));
    final openRaw = match.group(1) != null;
    final closeRaw = match.group(3) != null;
    if ((openRaw && open == null) || (closeRaw && close == null)) {
      return PlaceHoursDraft(legacy: text);
    }
    if (open == null && close == null) return PlaceHoursDraft(legacy: text);
    return PlaceHoursDraft(open: open, close: close);
  }

  /// String yang dikirim ke API dan draft. Kosong kalau belum ada jam.
  String encode() {
    if (isLegacy) return legacy!;
    if (open == null && close == null) return '';
    return '${_fmt(open)}-${_fmt(close)}';
  }

  /// Tampilan baca, misalnya `08:00 - 17:00`. Null kalau kosong.
  String? get label {
    if (isLegacy) return legacy;
    if (open != null && close != null) return '$open - $close';
    return open?.toString() ?? close?.toString();
  }

  PlaceHoursDraft withOpen(FTime? value) =>
      PlaceHoursDraft(open: value, close: isLegacy ? null : close);

  PlaceHoursDraft withClose(FTime? value) =>
      PlaceHoursDraft(open: isLegacy ? null : open, close: value);

  static FTime? _time(String? hour, String? minute) {
    if (hour == null || minute == null) return null;
    final h = int.tryParse(hour);
    final m = int.tryParse(minute);
    if (h == null || m == null || h > 23 || m > 59) return null;
    return FTime(h, m);
  }

  static String _fmt(FTime? time) => time?.toString() ?? '';
}
