import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/core/cache/cache_entry.dart';
import 'package:sambasku_mobile/core/cache/cache_policy.dart';

void main() {
  Map<String, Object?> row([Map<String, Object?> override = const {}]) => {
    'key': 'k',
    'cached_at': DateTime.utc(2026, 1, 1).millisecondsSinceEpoch,
    'last_access': DateTime.utc(2026, 1, 2).millisecondsSinceEpoch,
    'size_bytes': 42,
    'scope': 'user',
    'schema_version': CachePolicy.schemaVersion,
    ...override,
  };

  group('CacheEntryMeta.fromRow', () {
    test('memetakan semua kolom, timestamp UTC', () {
      final meta = CacheEntryMeta.fromRow(row())!;
      expect(meta.key, 'k');
      expect(meta.cachedAt, DateTime.utc(2026, 1, 1));
      expect(meta.cachedAt.isUtc, isTrue);
      expect(meta.lastAccess, DateTime.utc(2026, 1, 2));
      expect(meta.lastAccess.isUtc, isTrue);
      expect(meta.sizeBytes, 42);
      expect(meta.scope, CacheScope.user);
      expect(meta.schemaVersion, CachePolicy.schemaVersion);
    });

    for (final column in [
      'key',
      'cached_at',
      'last_access',
      'size_bytes',
      'schema_version',
    ]) {
      test('null bila tipe $column salah atau kosong', () {
        expect(CacheEntryMeta.fromRow(row({column: 1.5})), isNull);
        expect(CacheEntryMeta.fromRow(row({column: null})), isNull);
      });
    }

    test('scope tidak dikenal atau kosong → public', () {
      for (final scope in ['rahasia', '', null]) {
        final meta = CacheEntryMeta.fromRow(row({'scope': scope}))!;
        expect(meta.scope, CacheScope.public);
      }
    });

    test('toRow ↔ fromRow roundtrip', () {
      expect(CacheEntryMeta.fromRow(row())!.toRow(), row());
      expect(row().keys, CacheEntryMeta.columns);
    });

    test('copyWith hanya mengganti lastAccess', () {
      final later = DateTime.utc(2026, 2, 1);
      final meta = CacheEntryMeta.fromRow(row())!.copyWith(lastAccess: later);
      expect(meta.toRow(), row({'last_access': later.millisecondsSinceEpoch}));
    });
  });

  group('CacheEntry', () {
    test('fromMeta, meta, dan toRow konsisten', () {
      final meta = CacheEntryMeta.fromRow(row())!;
      final entry = CacheEntry.fromMeta(meta, '{}');
      expect(entry.body, '{}');
      expect(entry.meta.toRow(), row());
      expect(entry.toRow(), row({'body': '{}'}));
    });
  });

  group('CacheFreshness', () {
    test('enumerasi lengkap', () {
      expect(CacheFreshness.values, [
        CacheFreshness.fresh,
        CacheFreshness.stale,
        CacheFreshness.expired,
      ]);
    });
  });

  group('CacheScope', () {
    test('daftar dua scope', () {
      expect(CacheScope.values, [CacheScope.public, CacheScope.user]);
    });
  });

  group('CacheClass', () {
    test('daftar enam kelas sesuai matriks', () {
      expect(CacheClass.values, [
        CacheClass.referenceStatic,
        CacheClass.dictionaryDetail,
        CacheClass.feedList,
        CacheClass.wordOfDay,
        CacheClass.search,
        CacheClass.negative404,
      ]);
    });
  });
}
