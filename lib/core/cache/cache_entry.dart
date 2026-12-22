/// Scope entry L1 - logout hanya wipe [CacheScope.user].
enum CacheScope {
  public,
  user,
}

/// Kelas data untuk matriks TTL §5.5.
enum CacheClass {
  /// languages, word-classes, dialects
  referenceStatic,

  /// words/:id, lemma (transitional)
  dictionaryDetail,

  /// words/latest, words page
  feedList,

  /// words/today
  wordOfDay,

  /// words/search (transitional)
  search,

  /// 404 lemma/id singkat
  negative404,
}

/// Metadata index tanpa body - untuk list di explorer / diagnostics.
class CacheEntryMeta {
  const CacheEntryMeta({
    required this.key,
    required this.cachedAt,
    required this.lastAccess,
    required this.sizeBytes,
    required this.scope,
    required this.schemaVersion,
  });

  final String key;
  final DateTime cachedAt;
  final DateTime lastAccess;
  final int sizeBytes;
  final CacheScope scope;
  final int schemaVersion;

  /// Kolom tabel cache tanpa `body`.
  static const columns = [
    'key',
    'cached_at',
    'last_access',
    'size_bytes',
    'scope',
    'schema_version',
  ];

  CacheEntryMeta copyWith({DateTime? lastAccess}) => CacheEntryMeta(
    key: key,
    cachedAt: cachedAt,
    lastAccess: lastAccess ?? this.lastAccess,
    sizeBytes: sizeBytes,
    scope: scope,
    schemaVersion: schemaVersion,
  );

  Map<String, Object?> toRow() => {
    'key': key,
    'cached_at': cachedAt.millisecondsSinceEpoch,
    'last_access': lastAccess.millisecondsSinceEpoch,
    'size_bytes': sizeBytes,
    'scope': scope.name,
    'schema_version': schemaVersion,
  };

  /// `null` jika baris korup (tipe kolom tidak sesuai).
  static CacheEntryMeta? fromRow(Map<String, Object?> row) {
    final key = row['key'];
    final cachedAt = row['cached_at'];
    final lastAccess = row['last_access'];
    final sizeBytes = row['size_bytes'];
    final schemaVersion = row['schema_version'];
    if (key is! String ||
        cachedAt is! int ||
        lastAccess is! int ||
        sizeBytes is! int ||
        schemaVersion is! int) {
      return null;
    }
    return CacheEntryMeta(
      key: key,
      cachedAt: DateTime.fromMillisecondsSinceEpoch(cachedAt, isUtc: true),
      lastAccess: DateTime.fromMillisecondsSinceEpoch(lastAccess, isUtc: true),
      sizeBytes: sizeBytes,
      scope: CacheScope.values.firstWhere(
        (s) => s.name == row['scope'],
        orElse: () => CacheScope.public,
      ),
      schemaVersion: schemaVersion,
    );
  }
}

/// Hasil baca store sebelum policy diterapkan.
class CacheEntry {
  const CacheEntry({
    required this.key,
    required this.body,
    required this.cachedAt,
    required this.lastAccess,
    required this.sizeBytes,
    required this.scope,
    required this.schemaVersion,
  });

  CacheEntry.fromMeta(CacheEntryMeta meta, this.body)
    : key = meta.key,
      cachedAt = meta.cachedAt,
      lastAccess = meta.lastAccess,
      sizeBytes = meta.sizeBytes,
      scope = meta.scope,
      schemaVersion = meta.schemaVersion;

  final String key;
  final String body;
  final DateTime cachedAt;
  final DateTime lastAccess;
  final int sizeBytes;
  final CacheScope scope;
  final int schemaVersion;

  CacheEntryMeta get meta => CacheEntryMeta(
    key: key,
    cachedAt: cachedAt,
    lastAccess: lastAccess,
    sizeBytes: sizeBytes,
    scope: scope,
    schemaVersion: schemaVersion,
  );

  Map<String, Object?> toRow() => {...meta.toRow(), 'body': body};
}

enum CacheFreshness {
  /// age <= fresh → sajikan, 0 hit API
  fresh,

  /// fresh < age <= staleMax → sajikan + revalidate background
  stale,

  /// age > staleMax → jangan sajikan; fetch sync
  expired,
}
