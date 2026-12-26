import '../../../core/models/public_author_ref.dart';
import '../../../shared/models/content_related_link.dart';

class LayananPhone {
  const LayananPhone({
    required this.phone,
    this.note,
    this.whatsapp,
  });

  final String phone;
  final String? note;
  final String? whatsapp;
}

class LayananEntry {
  const LayananEntry({
    required this.id,
    required this.slug,
    required this.category,
    required this.name,
    required this.phones,
    required this.regionId,
    required this.updatedAt,
    this.logoUrl,
    this.addressText,
    this.lat,
    this.lng,
    this.mapsUrl,
    this.regionName,
    this.regionSlug,
    this.villageId,
    this.villageName,
    this.note,
    this.description,
    this.author,
    this.related = const [],
  });

  final String id;
  final String slug;
  final String category;
  final String name;
  final List<LayananPhone> phones;
  final String? logoUrl;
  final String? addressText;
  final double? lat;
  final double? lng;
  final String? mapsUrl;
  final String regionId;
  final String? regionName;
  final String? regionSlug;
  final String? villageId;
  final String? villageName;
  final String? note;
  final String? description;
  final DateTime updatedAt;

  /// Pengusul live dari API detail (null bila anonim / admin).
  final PublicAuthorRef? author;
  final List<ContentRelatedLink> related;

  LayananPhone? get primaryPhone => phones.isEmpty ? null : phones.first;
}

/// Kategori dari master `layanan_categories` (API `/api/v1/layanan-categories`).
/// `isArchived` = layanan lama masih tampil, tapi tidak dipilih untuk input baru.
class LayananCategoryOption {
  const LayananCategoryOption({
    required this.id,
    required this.name,
    required this.shortLabel,
    required this.icon,
    required this.isArchived,
  });

  final String id;

  /// Nama lengkap: detail, form, judul.
  final String name;

  /// Label chip filter.
  final String shortLabel;

  /// Kunci ikon: `ambulance` | `flame` | `cross` | `siren`.
  final String icon;
  final bool isArchived;
}

class LayananProposal {
  const LayananProposal({
    required this.id,
    required this.kind,
    required this.status,
    required this.name,
    required this.phones,
    this.revisionNote,
  });

  final String id;
  final String kind;
  final String status;
  final String name;
  final List<LayananPhone> phones;
  final String? revisionNote;
}
