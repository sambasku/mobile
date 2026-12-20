import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/core/cache/cache_entry.dart';
import 'package:sambasku_mobile/core/cache/cache_policy.dart';

void main() {
  group('CacheEntryMeta.fromIndexMap', () {
    test('null bila indexRaw bukan Map', () {
      expect(CacheEntryMeta.fromIndexMap('k', 42), isNull);
      expect(CacheEntryMeta.fromIndexMap('k', null), isNull);
    });

    test('null bila tanggal tidak bisa diparsi', () {
      final index = {'cachedAt': 'bukan tanggal', 'lastAccess': '2026-01-01T00:00:00Z'};
      expect(CacheEntryMeta.fromIndexMap('k', index), isNull);
      final index2 = {'cachedAt': '2026-01-01T00:00:00Z', 'lastAccess': 'bukan tanggal'};
      expect(CacheEntryMeta.fromIndexMap('k', index2), isNull);
    });

    test('null bila scope kosong', () {
      // scope yang tidak nama enum → firstWhere picks orElse public (bukan null)
      final index = {
        'cachedAt': '2026-01-01T00:00:00Z',
        'lastAccess': '2026-01-01T00:00:00Z',
        'scope': '',
      };
      final meta = CacheEntryMeta.fromIndexMap('k', index);
      expect(meta, isNotNull);
      expect(meta!.scope, CacheScope.public);
    });

    test('scope tidak dikenal → fallback public via orElse', () {
      final index = {
        'cachedAt': '2026-01-01T00:00:00Z',
        'lastAccess': '2026-01-01T00:00:00Z',
        'scope': 'rahasia',
      };
      final meta = CacheEntryMeta.fromIndexMap('k', index);
      expect(meta, isNotNull);
      expect(meta!.scope, CacheScope.public);
    });

    test('scope dikenal → sesuai', () {
      final index = {
        'cachedAt': '2026-01-01T00:00:00Z',
        'lastAccess': '2026-01-01T00:00:00Z',
        'scope': 'user',
      };
      final meta = CacheEntryMeta.fromIndexMap('k', index);
      expect(meta, isNotNull);
      expect(meta!.scope, CacheScope.user);
    });

    test('size bukan int → parse jadi 0 bila gagal', () {
      final index = {
        'cachedAt': '2026-01-01T00:00:00Z',
        'lastAccess': '2026-01-01T00:00:00Z',
        'scope': 'public',
        'size': 'bukan angka',
      };
      final meta = CacheEntryMeta.fromIndexMap('k', index);
      expect(meta, isNotNull);
      expect(meta!.sizeBytes, 0);
    });

    test('size int → sesuai', () {
      final index = {
        'cachedAt': '2026-01-01T00:00:00Z',
        'lastAccess': '2026-01-01T00:00:00Z',
        'scope': 'public',
        'size': 1234,
      };
      final meta = CacheEntryMeta.fromIndexMap('k', index);
      expect(meta, isNotNull);
      expect(meta!.sizeBytes, 1234);
    });

    test('size int-like string → dipars', () {
      final index = {
        'cachedAt': '2026-01-01T00:00:00Z',
        'lastAccess': '2026-01-01T00:00:00Z',
        'scope': 'public',
        'size': '5678',
      };
      final meta = CacheEntryMeta.fromIndexMap('k', index);
      expect(meta, isNotNull);
      expect(meta!.sizeBytes, 5678);
    });

    test('schemaVersion bukan int → 0', () {
      final index = {
        'cachedAt': '2026-01-01T00:00:00Z',
        'lastAccess': '2026-01-01T00:00:00Z',
        'scope': 'public',
        'schemaVersion': 'bukan angka',
      };
      final meta = CacheEntryMeta.fromIndexMap('k', index);
      expect(meta, isNotNull);
      expect(meta!.schemaVersion, 0);
    });

    test('schemaVersion int → sesuai', () {
      final index = {
        'cachedAt': '2026-01-01T00:00:00Z',
        'lastAccess': '2026-01-01T00:00:00Z',
        'scope': 'public',
        'schemaVersion': CachePolicy.schemaVersion,
      };
      final meta = CacheEntryMeta.fromIndexMap('k', index);
      expect(meta, isNotNull);
      expect(meta!.schemaVersion, CachePolicy.schemaVersion);
    });

    test('nama kolom berbeda tetap dipakai (urutan boleh beda)', () {
      final index = {
        'lastAccess': '2026-01-01T00:00:00Z',
        'scope': 'public',
        'schemaVersion': CachePolicy.schemaVersion,
        'size': 99,
        'cachedAt': '2026-01-01T00:00:00Z',
      };
      final meta = CacheEntryMeta.fromIndexMap('k', index);
      if (meta == null) throw AssertionError('unexpected null');
      expect(meta.sizeBytes, 99);
      expect(meta.schemaVersion, CachePolicy.schemaVersion);
    });

    test('timestamp dikonversi ke UTC', () {
      final index = {
        'cachedAt': '2026-01-01T00:00:00+07:00',
        'lastAccess': '2026-01-01T00:00:00+07:00',
        'scope': 'public',
        'size': 0,
        'schemaVersion': 0,
      };
      final meta = CacheEntryMeta.fromIndexMap('k', index);
      if (meta == null) throw AssertionError('unexpected null');
      expect(meta.cachedAt.isUtc, isTrue);
      expect(meta.lastAccess.isUtc, isTrue);
    });
  });

  group('CacheEntry.toIndexMap', () {
    test('format ISO + nama scope', () {
      final entry = CacheEntry(
        key: 'k',
        body: '{}',
        cachedAt: DateTime.utc(2026, 1, 1),
        lastAccess: DateTime.utc(2026, 1, 1),
        sizeBytes: 42,
        scope: CacheScope.user,
        schemaVersion: CachePolicy.schemaVersion,
      );
      final map = entry.toIndexMap();
      expect(map['cachedAt'], '2026-01-01T00:00:00.000Z');
      expect(map['lastAccess'], '2026-01-01T00:00:00.000Z');
      expect(map['size'], 42);
      expect(map['scope'], 'user');
      expect(map['schemaVersion'], CachePolicy.schemaVersion);
    });
  });

  group('CacheEntry.fromBoxes', () {
    test('null bila indexRaw bukan Map', () {
      expect(
        CacheEntry.fromBoxes(key: 'k', indexRaw: 42, bodyRaw: '{}'),
        isNull,
      );
    });

    test('null bila bodyRaw bukan String', () {
      expect(
        CacheEntry.fromBoxes(key: 'k', indexRaw: {}, bodyRaw: 100),
        isNull,
      );
    });

    test('null bila bodyRaw String kosong', () {
      expect(
        CacheEntry.fromBoxes(
          key: 'k',
          indexRaw: {'cachedAt': '2026-01-01T00:00:00Z', 'lastAccess': '2026-01-01T00:00:00Z'},
          bodyRaw: '',
        ),
        isNull,
      );
    });

    test('null bila tanggal tidak bisa diparsi', () {
      final index = {
        'cachedAt': 'bukan tanggal',
        'lastAccess': '2026-01-01T00:00:00Z',
        'scope': 'public',
        'size': 10,
        'schemaVersion': 1,
      };
      expect(
        CacheEntry.fromBoxes(key: 'k', indexRaw: index, bodyRaw: '[]'),
        isNull,
      );
    });

    test('null bila lastAccess tidak bisa diparsi', () {
      final index = {
        'cachedAt': '2026-01-01T00:00:00Z',
        'lastAccess': 'bukan tanggal',
        'scope': 'public',
        'size': 10,
        'schemaVersion': 1,
      };
      expect(
        CacheEntry.fromBoxes(key: 'k', indexRaw: index, bodyRaw: '[]'),
        isNull,
      );
    });

    test('scope tidak dikenal → public (orElse)', () {
      final index = {
        'cachedAt': '2026-01-01T00:00:00Z',
        'lastAccess': '2026-01-01T00:00:00Z',
        'scope': 'rahasia',
        'size': 0,
        'schemaVersion': 0,
      };
      final entry = CacheEntry.fromBoxes(key: 'k', indexRaw: index, bodyRaw: '[]');
      expect(entry, isNotNull);
      expect(entry!.scope, CacheScope.public);
    });

    test('size int → sesuai', () {
      final index = {
        'cachedAt': '2026-01-01T00:00:00Z',
        'lastAccess': '2026-01-01T00:00:00Z',
        'scope': 'public',
        'size': 5000,
        'schemaVersion': CachePolicy.schemaVersion,
      };
      final entry = CacheEntry.fromBoxes(key: 'k', indexRaw: index, bodyRaw: '[]');
      expect(entry, isNotNull);
      expect(entry!.sizeBytes, 5000);
    });

    test('size string → dipars; gagal → bodyRaw.length', () {
      final index = {
        'cachedAt': '2026-01-01T00:00:00Z',
        'lastAccess': '2026-01-01T00:00:00Z',
        'scope': 'public',
        'size': 'bukan angka',
        'schemaVersion': CachePolicy.schemaVersion,
      };
      final entry = CacheEntry.fromBoxes(key: 'k', indexRaw: index, bodyRaw: '[]');
      expect(entry, isNotNull);
      expect(entry!.sizeBytes, 2);
    });

    test('size int-like string → dipars', () {
      final index = {
        'cachedAt': '2026-01-01T00:00:00Z',
        'lastAccess': '2026-01-01T00:00:00Z',
        'scope': 'public',
        'size': '999',
        'schemaVersion': 0,
      };
      final entry = CacheEntry.fromBoxes(key: 'k', indexRaw: index, bodyRaw: 'abc');
      expect(entry, isNotNull);
      expect(entry!.sizeBytes, 999);
    });

    test('schemaVersion string → dipars; gagal → 0', () {
      final index = {
        'cachedAt': '2026-01-01T00:00:00Z',
        'lastAccess': '2026-01-01T00:00:00Z',
        'scope': 'public',
        'size': 0,
        'schemaVersion': 'bukan angka',
      };
      final entry = CacheEntry.fromBoxes(key: 'k', indexRaw: index, bodyRaw: '{}');
      expect(entry, isNotNull);
      expect(entry!.schemaVersion, 0);
    });

    test('timestamp dikonversi ke UTC', () {
      final index = {
        'cachedAt': '2026-01-01T00:00:00+07:00',
        'lastAccess': '2026-01-01T00:00:00+07:00',
        'scope': 'public',
        'size': 0,
        'schemaVersion': 0,
      };
      final entry = CacheEntry.fromBoxes(key: 'k', indexRaw: index, bodyRaw: '[]');
      if (entry == null) throw AssertionError('unexpected null');
      expect(entry.cachedAt.isUtc, isTrue);
      expect(entry.lastAccess.isUtc, isTrue);
    });

    test('meta getter memetakan ke CacheEntryMeta', () {
      final entry = CacheEntry(
        key: 'k',
        body: '{}',
        cachedAt: DateTime.utc(2026, 1, 1),
        lastAccess: DateTime.utc(2026, 1, 1),
        sizeBytes: 100,
        scope: CacheScope.user,
        schemaVersion: CachePolicy.schemaVersion,
      );
      final meta = entry.meta;
      expect(meta.key, 'k');
      expect(meta.sizeBytes, 100);
      expect(meta.scope, CacheScope.user);
      expect(meta.schemaVersion, CachePolicy.schemaVersion);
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
      expect(
        CacheClass.values,
        [
          CacheClass.referenceStatic,
          CacheClass.dictionaryDetail,
          CacheClass.feedList,
          CacheClass.wordOfDay,
          CacheClass.search,
          CacheClass.negative404,
        ],
      );
    });
  });
}
