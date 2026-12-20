import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/core/cache/cache_entry.dart';
import 'package:sambasku_mobile/core/cache/cache_policy.dart';

void main() {
  group('CachePolicy.freshFor', () {
    test('tier per kelas sesuai matriks', () {
      expect(CachePolicy.freshFor(CacheClass.referenceStatic), const Duration(hours: 24));
      expect(CachePolicy.freshFor(CacheClass.dictionaryDetail), const Duration(minutes: 5));
      expect(CachePolicy.freshFor(CacheClass.feedList), const Duration(minutes: 2));
      expect(CachePolicy.freshFor(CacheClass.search), const Duration(minutes: 1));
      expect(CachePolicy.freshFor(CacheClass.negative404), const Duration(minutes: 2));
    });

    test('wordOfDay capped 1 jam bila sisa ke tengah malam melebihi 1 jam', () {
      final now = DateTime(2026, 12, 20, 23, 0); // sisa ke 00:00 = tepat 1 jam
      final fresh = CachePolicy.freshFor(CacheClass.wordOfDay, now: now);
      // 1 jam = cap → kembalikan cap
      expect(fresh, const Duration(hours: 1));
    });

    test('wordOfDay kembalikan sisa ke tengah malam bila < 1 jam', () {
      final now = DateTime(2026, 12, 20, 23, 59, 50); // sisa 10 detik
      final fresh = CachePolicy.freshFor(CacheClass.wordOfDay, now: now);
      expect(fresh, const Duration(seconds: 10));
    });
  });

  group('CachePolicy.staleMaxFor', () {
    test('tier per kelas sesuai matriks', () {
      expect(
        CachePolicy.staleMaxFor(CacheClass.referenceStatic),
        const Duration(days: 7),
      );
      expect(
        CachePolicy.staleMaxFor(CacheClass.dictionaryDetail),
        const Duration(hours: 24),
      );
      expect(CachePolicy.staleMaxFor(CacheClass.feedList), const Duration(hours: 1));
      expect(CachePolicy.staleMaxFor(CacheClass.wordOfDay), const Duration(hours: 24));
      expect(
        CachePolicy.staleMaxFor(CacheClass.search),
        const Duration(minutes: 30),
      );
      expect(
        CachePolicy.staleMaxFor(CacheClass.negative404),
        const Duration(minutes: 2),
      );
    });
  });

  group('CachePolicy.freshness', () {
    late CacheEntry entry;

    setUp(() {
      entry = CacheEntry(
        key: 'k',
        body: '',
        cachedAt: DateTime.utc(2026, 12, 20, 12, 0),
        lastAccess: DateTime.utc(2026, 12, 20, 12, 0),
        sizeBytes: 0,
        scope: CacheScope.public,
        schemaVersion: CachePolicy.schemaVersion,
      );
    });

    test('usia <= fresh → fresh', () {
      final now = DateTime.utc(2026, 12, 20, 12, 1); // 1 menit lalu
      expect(
        CachePolicy.freshness(entry, CacheClass.feedList, now: now),
        CacheFreshness.fresh,
      );
    });

    test('usia > fresh tapi <= staleMax → stale', () {
      final now = DateTime.utc(2026, 12, 20, 12, 3); // 3 menit, feedList fresh 2 menit
      expect(
        CachePolicy.freshness(entry, CacheClass.feedList, now: now),
        CacheFreshness.stale,
      );
    });

    test('usia > staleMax → expired', () {
      final now =
          DateTime.utc(2026, 12, 20, 13, 1); // 1 jam 1 menit, staleMax 1 jam
      expect(
        CachePolicy.freshness(entry, CacheClass.feedList, now: now),
        CacheFreshness.expired,
      );
    });

    test('negative404 stale path langsung expired (tanpa SWR)', () {
      final now = DateTime.utc(2026, 12, 20, 12, 3); // 3 menit > fresh 2 menit
      expect(
        CachePolicy.freshness(entry, CacheClass.negative404, now: now),
        CacheFreshness.expired,
      );
    });

    test('negative404 usia <= fresh tetap fresh', () {
      final now = DateTime.utc(2026, 12, 20, 12, 1); // 1 menit <= 2 menit
      expect(
        CachePolicy.freshness(entry, CacheClass.negative404, now: now),
        CacheFreshness.fresh,
      );
    });

    test('clock maju ke depan (usia negatif) → fresh', () {
      final now = DateTime.utc(2026, 12, 20, 11, 0); // sebelum cachedAt
      expect(
        CachePolicy.freshness(entry, CacheClass.feedList, now: now),
        CacheFreshness.fresh,
      );
    });
  });
}
