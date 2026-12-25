import 'dart:convert';

import '../../../../core/utils/format_datetime.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../event/domain/entities/event.dart';
import '../../domain/entities/exploration_proposal.dart';

/// Nama untuk id yang dikirim API (wilayah, kategori).
typedef ExplorationNames = Map<String, String>;

/// Satu baris isi usulan yang siap ditampilkan.
class ExplorationField {
  const ExplorationField({
    required this.key,
    required this.label,
    required this.value,
    this.current,
    this.comparable = false,
    this.isMarkdown = false,
  });

  final String key;
  final String label;

  /// Null = usulan mengosongkan isinya.
  final String? value;
  final String? current;

  /// Data yang tayang diketahui, jadi [current] boleh dibandingkan.
  final bool comparable;
  final bool isMarkdown;
}

const _imageKeys = {
  'images',
  'poster_urls',
  'cover_url',
  'image_url',
  'logo_url',
};

/// Penanda teknis, tidak berguna untuk peninjau.
const _hiddenKeys = {
  ..._imageKeys,
  'slug',
  'item_id',
  'place_ids',
  'cuisine_slug',
  'usaha_slug',
  'lat',
  'lng',
};

const _markdownKeys = {'description', 'short_description', 'ingredients'};

/// Urutan baca: apa, kapan, di mana, kontak, lalu pelengkap.
const _order = [
  'cuisine_name',
  'usaha_name',
  'name',
  'category',
  'category_id',
  'type',
  'kind',
  'operational_status',
  'availability',
  'price_text',
  'short_description',
  'description',
  'starts_at',
  'ends_at',
  'hours',
  'organizer',
  'location_text',
  'address_text',
  'origin_region',
  'region_id',
  'village_id',
  'coordinates',
  'maps_url',
  'phones',
  'phone',
  'whatsapp',
  'contact',
  'website',
  'social_url',
  'ingredients',
  'serving_suggestion',
  'tags',
  'items',
  'note',
  'reason',
  'related',
  'sources',
  'source_type',
  'source_attribution',
  'source_url',
];

final _camelBoundary = RegExp('([a-z0-9])([A-Z])');
final _ulid = RegExp(r'^[0-9A-HJKMNP-TV-Z]{26}$', caseSensitive: false);

String _snake(String key) => key
    .replaceAllMapped(_camelBoundary, (m) => '${m[1]}_${m[2]}')
    .toLowerCase();

/// Payload usaha/kuliner memakai camelCase, domain lain snake_case.
Map<String, Object?> _normalize(Map<String, Object?> raw) {
  final out = {for (final e in raw.entries) _snake(e.key): e.value};
  if (out.containsKey('lat') || out.containsKey('lng')) {
    final lat = out['lat'];
    final lng = out['lng'];
    out['coordinates'] = lat is num && lng is num
        ? '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}'
        : null;
  }
  return out;
}

/// Baris isi usulan. Untuk perbaikan data, baris yang sama dengan [current]
/// (data yang sedang tayang) tidak ikut, supaya yang tampil hanya bedanya.
List<ExplorationField> explorationProposalFields(
  ExplorationProposal item,
  AppLocalizations l10n, {
  ExplorationNames names = const {},
  Map<String, Object?>? current,
}) {
  final payload = _normalize(item.payload);
  final live = current == null ? null : _normalize(current);
  final touched = {
    for (final field in item.fields)
      if (field == 'lat' || field == 'lng') 'coordinates' else _snake(field),
  };
  if (item.linkedUsahaName case final usaha?) payload['usaha_name'] = usaha;

  // Payload hapus item cuma berisi id: tampilkan item yang mau dihapus.
  if (item.kind == 'item_delete' && live != null) payload.addAll(live);

  final keys = [
    ..._order.where((k) => payload.containsKey(k) || touched.contains(k)),
    ...payload.keys.where((k) => !_order.contains(k)),
  ].where((k) => !_hiddenKeys.contains(k));

  String? text(String key, Object? raw) =>
      _format(key, raw, item.domain, l10n, names);

  final phone = text('phone', payload['phone']);
  final fields = <ExplorationField>[];
  for (final key in keys) {
    final value = text(key, payload[key]);
    // Form cuma punya satu nomor: jangan ulangi sebagai WhatsApp.
    if (key == 'whatsapp' && value == phone) continue;

    final comparable = item.isEdit && live != null && live.containsKey(key);
    final now = comparable ? text(key, live[key]) : null;
    if (comparable ? now == value : value == null && !touched.contains(key)) {
      continue;
    }
    fields.add(
      ExplorationField(
        key: key,
        label: _label(key, l10n),
        value: value,
        current: now,
        comparable: comparable,
        isMarkdown: _markdownKeys.contains(key),
      ),
    );
  }
  return fields;
}

/// Semua foto di usulan, termasuk sampul, logo, dan foto item katalog.
List<String> explorationImageUrls(Map<String, Object?> rawPayload) {
  final payload = _normalize(rawPayload);
  final urls = <String>{};
  void add(Object? raw) {
    final url = (raw is Map ? raw['url'] : raw)?.toString().trim() ?? '';
    if (url.isNotEmpty) urls.add(url);
  }

  for (final key in _imageKeys) {
    final value = payload[key];
    value is List ? value.forEach(add) : add(value);
  }
  if (payload['items'] case final List<Object?> items) {
    for (final entry in items.whereType<Map<Object?, Object?>>()) {
      add(entry['imageUrl'] ?? entry['image_url']);
    }
  }
  return urls.toList();
}

/// Titik lokasi usulan di Google Maps. Tautan presisi menang atas koordinat.
Uri? explorationMapUri(Map<String, Object?> rawPayload) {
  final payload = _normalize(rawPayload);
  final link = Uri.tryParse(payload['maps_url']?.toString() ?? '');
  if (link != null && link.isScheme('https') && link.host.isNotEmpty) {
    return link;
  }
  final (lat, lng) = (payload['lat'], payload['lng']);
  if (lat is! num || lng is! num) return null;
  return Uri.https('www.google.com', '/maps/search/', {
    'api': '1',
    'query': '$lat,$lng',
  });
}

/// Akibat menekan Setujui, supaya peninjau tidak menebak.
String explorationApproveEffect(
  ExplorationProposal item,
  AppLocalizations l10n,
) => switch (item.kind) {
  'archive' => l10n.reviewExploreEffectArchive,
  'restore' => l10n.reviewExploreEffectRestore,
  'item_add' => l10n.reviewExploreEffectItemAdd,
  'item_delete' => l10n.reviewExploreEffectItemDelete,
  _ when item.isEdit => l10n.reviewExploreEffectEdit,
  _ => l10n.reviewExploreEffectNew,
};

String? _format(
  String key,
  Object? raw,
  ExplorationReviewDomain domain,
  AppLocalizations l10n,
  ExplorationNames names,
) {
  if (raw == null) return null;
  if (raw is List) {
    final parts = raw
        .map((e) => _listEntry(key, e))
        .where((e) => e.isNotEmpty)
        .toList();
    if (parts.isEmpty) return null;
    return parts.join(key == 'tags' ? ', ' : '\n');
  }
  if (raw is Map) {
    final parts = raw.values
        .whereType<Object>()
        .map((e) => e.toString().trim())
        .where((e) => e.isNotEmpty);
    return parts.isEmpty ? null : parts.join(', ');
  }
  final text = raw.toString().trim();
  if (text.isEmpty) return null;
  return switch (key) {
    'starts_at' || 'ends_at' => switch (formatDateTimeIso(text)) {
      '' => text,
      final date => date,
    },
    'category' || 'category_id' || 'region_id' || 'village_id' =>
      names[text] ??
          (_ulid.hasMatch(text) ? l10n.reviewExploreUnknownRef : _title(text)),
    'operational_status' => switch (text) {
      'open' || 'operating' => l10n.usahaOperationalOpen,
      'temporarily_closed' => l10n.usahaOperationalTemporarilyClosed,
      'permanently_closed' => l10n.usahaOperationalPermanentlyClosed,
      _ => l10n.usahaOperationalUnknown,
    },
    'availability' => switch (text) {
      'available' => l10n.reviewAvailabilityAvailable,
      'seasonal' => l10n.reviewAvailabilitySeasonal,
      'unavailable' => l10n.reviewAvailabilityUnavailable,
      _ => l10n.reviewAvailabilityUnknown,
    },
    'kind' when domain == ExplorationReviewDomain.usaha => switch (text) {
      'product' => l10n.usahaKindProduct,
      'service' => l10n.usahaKindService,
      'both' => l10n.usahaKindBoth,
      _ => _title(text),
    },
    'type' => _title(text),
    'contact' => _contact(text),
    'source_type' =>
      eventSourceTypeLabel(l10n, EventSourceType.values.asNameMap()[text]) ??
          _title(text),
    _ => text,
  };
}

/// Kontak wisata bisa teks biasa atau JSON `{phone, email}`.
String _contact(String text) {
  if (!text.startsWith('{')) return text;
  try {
    final parts = (jsonDecode(text) as Map<String, dynamic>).values
        .whereType<String>()
        .where((e) => e.trim().isNotEmpty);
    return parts.isEmpty ? text : parts.join(', ');
  } on FormatException {
    return text;
  }
}

String _listEntry(String key, Object? raw) {
  if (raw is! Map) return raw?.toString().trim() ?? '';
  String part(String a, [String? b]) =>
      (raw[a] ?? (b == null ? null : raw[b]))?.toString().trim() ?? '';
  final (main, extra) = switch (key) {
    'phones' => (part('phone'), part('note')),
    'items' => (part('name'), part('priceText', 'price_text')),
    'sources' => (part('name'), part('address')),
    'related' => (part('title', 'slug').replaceAll('-', ' '), ''),
    _ => (part('name', 'title'), ''),
  };
  if (main.isEmpty) return extra;
  return extra.isEmpty ? main : '$main ($extra)';
}

String _title(String code) {
  final text = code.replaceAll(RegExp('[_-]+'), ' ');
  return text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
}

String _label(String key, AppLocalizations l10n) => switch (key) {
  'cuisine_name' => l10n.reviewFieldCuisine,
  'usaha_name' => l10n.reviewFieldUsaha,
  'name' => l10n.reviewFieldName,
  'category' || 'category_id' => l10n.reviewFieldCategory,
  'type' || 'kind' => l10n.reviewFieldType,
  'operational_status' => l10n.reviewFieldOperational,
  'availability' => l10n.reviewFieldAvailability,
  'price_text' => l10n.reviewFieldPrice,
  'short_description' || 'description' => l10n.reviewFieldDescription,
  'starts_at' => l10n.reviewFieldStartsAt,
  'ends_at' => l10n.reviewFieldEndsAt,
  'hours' => l10n.reviewFieldHours,
  'organizer' => l10n.reviewFieldOrganizer,
  'location_text' => l10n.reviewFieldLocation,
  'address_text' => l10n.reviewFieldAddress,
  'origin_region' => l10n.reviewFieldOrigin,
  'region_id' => l10n.reviewFieldRegion,
  'village_id' => l10n.reviewFieldVillage,
  'coordinates' => l10n.reviewFieldCoordinates,
  'maps_url' => l10n.reviewFieldMapsUrl,
  'contact' => l10n.reviewFieldContact,
  'phone' || 'phones' => l10n.reviewFieldPhone,
  'whatsapp' => 'WhatsApp',
  'website' => l10n.reviewFieldWebsite,
  'social_url' => l10n.reviewFieldSocial,
  'ingredients' => l10n.reviewFieldIngredients,
  'serving_suggestion' => l10n.reviewFieldServing,
  'tags' => l10n.reviewFieldTags,
  'items' => l10n.reviewFieldCatalogItem,
  'note' => l10n.reviewFieldNote,
  'reason' => l10n.commonReason,
  'related' => l10n.reviewFieldRelated,
  'sources' || 'source_type' || 'source_attribution' => l10n.reviewFieldSource,
  'source_url' => l10n.reviewFieldSourceUrl,
  _ => _title(key),
};
