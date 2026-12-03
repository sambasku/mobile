import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:sambasku_mobile/features/explore/domain/place_hours.dart';

void main() {
  test('decode rentang jam dengan titik atau titik dua', () {
    final dotted = PlaceHoursDraft.decode('8.00-17.30');
    expect(dotted.open, const FTime(8));
    expect(dotted.close, const FTime(17, 30));
    expect(dotted.encode(), '08:00-17:30');
    expect(dotted.label, '08:00 - 17:30');
  });

  test('decode satu sisi tetap bisa disimpan sebagai draft', () {
    final openOnly = PlaceHoursDraft.decode('08:00-');
    expect(openOnly.open, const FTime(8));
    expect(openOnly.close, isNull);
    expect(openOnly.label, '08:00');

    final closeOnly = const PlaceHoursDraft(close: FTime(17));
    expect(closeOnly.encode(), '-17:00');
  });

  test('teks bebas lama tidak dipecah sampai diganti picker', () {
    const raw = 'Setiap hari, kecuali Jumat';
    final legacy = PlaceHoursDraft.decode(raw);
    expect(legacy.isLegacy, isTrue);
    expect(legacy.encode(), raw);
    expect(legacy.label, raw);

    final replaced = legacy.withOpen(const FTime(9));
    expect(replaced.isLegacy, isFalse);
    expect(replaced.encode(), '09:00-');
  });

  test('jam di luar rentang dianggap catatan lama', () {
    final bad = PlaceHoursDraft.decode('25:00-17:00');
    expect(bad.isLegacy, isTrue);
  });

  test('string kosong artinya belum ada jam', () {
    final empty = PlaceHoursDraft.decode('  ');
    expect(empty.isEmpty, isTrue);
    expect(empty.encode(), isEmpty);
    expect(empty.label, isNull);
  });
}
