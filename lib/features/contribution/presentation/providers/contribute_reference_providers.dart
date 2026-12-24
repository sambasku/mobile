import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/cache/cache_entry.dart';
import '../../../../core/cache/cache_key.dart';
import '../../../../core/cache/cache_providers.dart';
import '../../../../core/network/network_providers.dart';

/// Satu opsi referensi form usul (bahasa, kelas kata, dialek).
class ContributeOptionItem {
  const ContributeOptionItem({
    required this.id,
    required this.name,
    this.code = '',
    this.alias,
    this.isDefault = false,
  });
  final String id;
  final String name;
  final String code;
  final String? alias;
  final bool isDefault;

  String get displayLabel =>
      (alias == null || alias!.isEmpty) ? name : '$name ($alias)';
}

final contributeLanguagesProvider = FutureProvider<List<ContributeOptionItem>>((
  ref,
) async {
  final cache = ref.watch(cachedJsonClientProvider);
  final dio = ref.watch(dioProvider);
  final key = buildCacheKey(
    method: 'GET',
    path: '/api/v1/languages',
    query: const {'is_active': 'true'},
  );
  final data = await cache.getOrFetch(
    key: key,
    cacheClass: CacheClass.referenceStatic,
    fetch: () async {
      final resp = await dio.get<dynamic>('/api/v1/languages?is_active=true');
      final body = resp.data;
      if (body is! Map) {
        throw StateError('Envelope languages tidak valid');
      }
      return Map<String, dynamic>.from(body);
    },
  );
  final arr = data['data'];
  if (arr is! List) return [];
  return arr
      .whereType<Map>()
      .map(
        (e) => ContributeOptionItem(
          id: e['id']?.toString() ?? '',
          name: e['name']?.toString() ?? '(?)',
          code: e['code']?.toString() ?? '',
        ),
      )
      .where((e) => e.id.isNotEmpty)
      .toList(growable: false);
});

final contributeWordClassesProvider =
    FutureProvider<List<ContributeOptionItem>>((ref) async {
      final cache = ref.watch(cachedJsonClientProvider);
      final dio = ref.watch(dioProvider);
      final key = buildCacheKey(method: 'GET', path: '/api/v1/word-classes');
      final data = await cache.getOrFetch(
        key: key,
        cacheClass: CacheClass.referenceStatic,
        fetch: () async {
          final resp = await dio.get<dynamic>('/api/v1/word-classes');
          final body = resp.data;
          if (body is! Map) {
            throw StateError('Envelope word-classes tidak valid');
          }
          return Map<String, dynamic>.from(body);
        },
      );
      final arr = data['data'];
      if (arr is! List) return [];
      return arr
          .whereType<Map>()
          .map(
            (e) => ContributeOptionItem(
              id: e['id']?.toString() ?? '',
              name: e['name']?.toString() ?? '(?)',
              code: e['code']?.toString() ?? '',
              alias: e['alias']?.toString(),
            ),
          )
          .where((e) => e.id.isNotEmpty)
          .toList(growable: false);
    });

/// Kelas kata dari pilihan KBBI. Null = tidak dikenal, atau kelas bawaan
/// (`umum`) yang memang tidak disimpan sebagai pilihan.
String? matchContributeWordClassId(
  List<ContributeOptionItem> classes,
  String? code,
  String? label,
) {
  final normalizedCode = code?.trim().toLowerCase();
  if (normalizedCode == 'umum') return null;
  if (normalizedCode != null && normalizedCode.isNotEmpty) {
    final byCode = classes
        .where((c) => c.code.toLowerCase() == normalizedCode)
        .firstOrNull;
    if (byCode != null) return byCode.id;
    if (normalizedCode == 'a') {
      final adj = classes
          .where((c) => c.code.toLowerCase() == 'adj')
          .firstOrNull;
      if (adj != null) return adj.id;
    }
  }
  final normalizedLabel = label?.trim().toLowerCase();
  if (normalizedLabel != null && normalizedLabel.isNotEmpty) {
    return classes
        .where((c) => c.name.toLowerCase() == normalizedLabel)
        .firstOrNull
        ?.id;
  }
  return null;
}

final contributeDialectsProvider =
    FutureProvider.family<List<ContributeOptionItem>, String>((
      ref,
      languageId,
    ) async {
      final cache = ref.watch(cachedJsonClientProvider);
      final dio = ref.watch(dioProvider);
      final query = <String, dynamic>{'language_id': languageId};
      final key = buildCacheKey(
        method: 'GET',
        path: '/api/v1/dialects',
        query: query,
      );
      final data = await cache.getOrFetch(
        key: key,
        cacheClass: CacheClass.referenceStatic,
        fetch: () async {
          final resp = await dio.get<dynamic>(
            '/api/v1/dialects',
            queryParameters: query,
          );
          final body = resp.data;
          if (body is! Map) {
            throw StateError('Envelope dialects tidak valid');
          }
          return Map<String, dynamic>.from(body);
        },
      );
      final arr = data['data'];
      if (arr is! List) return [];
      return arr
          .whereType<Map>()
          .map(
            (e) => ContributeOptionItem(
              id: e['id']?.toString() ?? '',
              name: e['name']?.toString() ?? '(?)',
              code: e['code']?.toString() ?? '',
              isDefault: e['is_default'] == true,
            ),
          )
          .where((e) => e.id.isNotEmpty)
          .toList(growable: false);
    });

/// Id bahasa dari kode API (`SBS`, `IDN`). Kosong = belum termuat.
String contributeLanguageId(List<ContributeOptionItem>? items, String code) =>
    items?.where((e) => e.code.toUpperCase() == code).firstOrNull?.id ?? '';

/// Dialek bahasa Sambas.
final contributeSambasDialectsProvider =
    FutureProvider<List<ContributeOptionItem>>((ref) async {
      final languages = await ref.watch(contributeLanguagesProvider.future);
      final sambasId = contributeLanguageId(languages, 'SBS');
      if (sambasId.isEmpty) return const [];
      return ref.watch(contributeDialectsProvider(sambasId).future);
    });

/// Kelas kata `umum`, dipakai selama pengguna belum memilih.
String? defaultContributeWordClassId(List<ContributeOptionItem> items) =>
    items.where((e) => e.code.toLowerCase() == 'umum').firstOrNull?.id;

/// Dialek bawaan, dipakai selama pengguna belum memilih.
String? defaultContributeDialectId(List<ContributeOptionItem> items) =>
    (items.where((e) => e.isDefault).firstOrNull ??
            items.where((e) => e.code.toLowerCase() == 'umum').firstOrNull)
        ?.id;
