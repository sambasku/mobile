import 'package:flutter/foundation.dart';

import '../../../../shared/models/content_related_link.dart';

/// Error fitur usaha - pesan siap tampil ke user.
class UsahaException implements Exception {
  const UsahaException(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => message;
}

/// Status publikasi (dimensi moderasi).
enum UsahaPublishStatus { draft, published, archived, restricted }

/// Status operasional (dimensi info buka/tutup) - TERPISAH dari publikasi.
enum UsahaOperationalStatus {
  unknown,
  open,
  temporarilyClosed,
  permanentlyClosed,
}

enum UsahaKind { product, service, both }

class UsahaCategoryRef {
  const UsahaCategoryRef({required this.id, required this.name});

  final String id;
  final String name;
}

class UsahaVillageRef {
  const UsahaVillageRef({required this.id, required this.name, this.slug});

  final String id;
  final String name;
  final String? slug;
}

/// Kecamatan (region) - bentuk sama desa.
typedef UsahaRegionRef = UsahaVillageRef;

/// Pengusul usaha (profil live dari API).
@immutable
class UsahaAuthorRef {
  const UsahaAuthorRef({
    required this.id,
    required this.username,
    required this.displayName,
  });

  final String id;
  final String username;
  final String displayName;
}

/// Foto singgah usaha (UGC setelah terbit).
@immutable
class UsahaImage {
  const UsahaImage({
    required this.id,
    required this.url,
    this.isMain = false,
    this.sortOrder = 0,
    this.attributionName,
    this.attributionUsername,
  });

  final String id;
  final String url;
  final bool isMain;
  final int sortOrder;
  final String? attributionName;
  final String? attributionUsername;
}

/// Satu item katalog (produk/jasa yang dijual).
@immutable
class UsahaItem {
  const UsahaItem({
    required this.id,
    required this.name,
    this.description,
    this.priceText,
    this.imageUrl,
    this.sortOrder = 0,
  });

  final String id;
  final String name;
  final String? description;

  /// Teks bebas - kosong berarti belum dicantumkan, BUKAN gratis.
  final String? priceText;
  final String? imageUrl;
  final int sortOrder;
}

/// Usaha/jasa lokal di katalog SambasKu.
@immutable
class Usaha {
  const Usaha({
    required this.id,
    required this.slug,
    required this.name,
    required this.kind,
    required this.publishStatus,
    required this.operationalStatus,
    this.description,
    this.categoryId,
    this.category,
    this.regionId,
    this.region,
    this.villageId,
    this.village,
    this.addressText,
    this.lat,
    this.lng,
    this.mapsUrl,
    this.phone,
    this.whatsapp,
    this.website,
    this.socialUrl,
    this.coverUrl,
    this.restrictedReason,
this.managerId,
this.author,
this.manager,
    this.pendingChanges = 0,
    this.items = const [],
    this.images = const [],
    this.visitCount = 0,
    this.viewerVisited = false,
    this.sponsorTier,
    this.related = const [],
  });

  final String id;
  final String slug;
  final String name;
  final String? description;
  final String? categoryId;
  final UsahaCategoryRef? category;
  final UsahaKind kind;
  final String? regionId;
  final UsahaRegionRef? region;
  final String? villageId;
  final UsahaVillageRef? village;
  final String? addressText;
  final double? lat;
  final double? lng;
  final String? mapsUrl;
  final String? phone;
  final String? whatsapp;
  final String? website;
  final String? socialUrl;
  final String? coverUrl;
  final UsahaPublishStatus publishStatus;
  final UsahaOperationalStatus operationalStatus;
  final String? restrictedReason;
final String? managerId;
final UsahaAuthorRef? author;

/// Pengelola terverifikasi (klaim approved), live dari wire `manager`.
final UsahaAuthorRef? manager;

  /// Hanya terisi di `GET /usaha/mine` - pengajuan perubahan pending.
  final int pendingChanges;

  final List<UsahaItem> items;

  /// Foto singgah (halaman pertama dari detail).
  final List<UsahaImage> images;

  /// Jumlah user yang menandai pernah bertransaksi.
  final int visitCount;

  /// Viewer login sudah menandai pernah bertransaksi.
  final bool viewerVisited;

  /// Tier sponsorship aktif (perak|emas|intan|mustika); null = bukan sponsor.
  final String? sponsorTier;
  final List<ContentRelatedLink> related;

  bool get hasCoordinates => lat != null && lng != null;

  bool get hasContact =>
      _filled(phone) ||
      _filled(whatsapp) ||
      _filled(website) ||
      _filled(socialUrl);

  bool get isManaged => managerId != null && managerId!.isNotEmpty;
}

bool _filled(String? value) => value != null && value.trim().isNotEmpty;

/// Satu halaman daftar usaha.
class UsahaPage {
  const UsahaPage({required this.items, required this.nextCursor});

  final List<Usaha> items;
  final String? nextCursor;
}

/// Ringkasan Usaha Saya + jumlah klaim pending.
class UsahaMine {
  const UsahaMine({required this.items, required this.pendingClaimCount});

  final List<Usaha> items;
  final int pendingClaimCount;
}

enum UsahaContributionStatus { pending, needsRevision, approved, rejected }

enum UsahaContributionKind {
  baru,
  profile,
  itemAdd,
  itemEdit,
  itemDelete,
  operational,
  archive,
  restore,
}

/// Usulan/pengajuan usaha milik user.
@immutable
class UsahaContribution {
  const UsahaContribution({
    required this.id,
    required this.kind,
    required this.status,
    required this.createdAt,
    this.usahaId,
    this.usahaSlug,
    this.usahaName,
    this.name,
    this.revisionNote,
    this.rejectReasonCode,
    this.rejectReasonText,
    this.wantsClaim = false,
  });

  final String id;
  final UsahaContributionKind kind;
  final UsahaContributionStatus status;

  /// Nama usaha yang diajukan (kind=new) atau yang diubah.
  final String? name;
  final String? usahaId;
  final String? usahaSlug;
  final String? usahaName;
  final String? revisionNote;

  /// Alasan penolakan dari server: kode (`reject_reason_code`) + teks bebas.
  final String? rejectReasonCode;
  final String? rejectReasonText;
  final bool wantsClaim;
  final DateTime createdAt;

  bool get isPending => status == UsahaContributionStatus.pending;

  bool get needsRevision => status == UsahaContributionStatus.needsRevision;

  bool get canCancel => isPending || needsRevision;
}

enum UsahaClaimStatus { pending, approved, rejected, cancelled }

/// Klaim pengelolaan milik user (wire publik - tanpa bukti kontak).
@immutable
class UsahaClaim {
  const UsahaClaim({
    required this.id,
    required this.usahaId,
    required this.status,
    required this.createdAt,
    this.usahaSlug,
    this.usahaName,
    this.rejectReasonCode,
    this.rejectReasonText,
  });

  final String id;
  final String usahaId;
  final String? usahaSlug;
  final String? usahaName;
  final UsahaClaimStatus status;

  /// Alasan penolakan dari server: kode (`reject_reason_code`) + teks bebas.
  final String? rejectReasonCode;
  final String? rejectReasonText;
  final DateTime createdAt;
}

/// Draft usulan usaha baru. Minimum: nama + kecamatan.
class UsahaContributionDraft {
  const UsahaContributionDraft({
    required this.name,
    required this.regionId,
    this.description,
    this.categoryId,
    this.kind,
    this.villageId,
    this.addressText,
    this.lat,
    this.lng,
    this.phone,
    this.whatsapp,
    this.website,
    this.socialUrl,
    this.coverUrl,
    this.wantsClaim = false,
    this.related,
  });

  final String name;
  final String regionId;
  final String? description;
  final String? categoryId;
  final UsahaKind? kind;
  final String? villageId;
  final String? addressText;
  final double? lat;
  final double? lng;
  final String? phone;
  final String? whatsapp;
  final String? website;
  final String? socialUrl;
  final String? coverUrl;
  final bool wantsClaim;
  /// `null` = key `related` tidak dikirim (belum disentuh di form).
  final List<ContentRelatedLink>? related;

  Map<String, dynamic> toBody() => {
    'name': name,
    'region_id': regionId,
    if (_filled(description)) 'description': description,
    if (_filled(categoryId)) 'category_id': categoryId,
    if (kind != null) 'kind': kind!.name,
    if (_filled(villageId)) 'village_id': villageId,
    if (_filled(addressText)) 'address_text': addressText,
    if (lat != null && lng != null) ...{'lat': lat, 'lng': lng},
    if (_filled(phone)) 'phone': phone,
    if (_filled(whatsapp)) 'whatsapp': whatsapp,
    if (_filled(website)) 'website': website,
    if (_filled(socialUrl)) 'social_url': socialUrl,
    if (_filled(coverUrl)) 'cover_url': coverUrl,
    'wants_claim': wantsClaim,
  }..addAll(usahaContributionRelatedWire(related));
}

/// Key `related` hanya dikirim bila [related] non-null (belum disentuh = omit).
Map<String, dynamic> usahaContributionRelatedWire(
  List<ContentRelatedLink>? related,
) {
  if (related == null) return const {};
  return {
    'related': [for (final e in related) e.toRefJson()],
  };
}

/// Snapshot lat/lng untuk field-diff usulan perubahan - hanya berpasangan.
Map<String, String?> usahaSuggestEditCoordBaseline({
  required double? lat,
  required double? lng,
}) {
  if (lat != null && lng != null) {
    return {'lat': lat.toString(), 'lng': lng.toString()};
  }
  return const {'lat': null, 'lng': null};
}

/// lat berubah → lng ikut (dan sebaliknya), pola phone/whatsapp.
void coupleUsahaSuggestEditLatLngFields(List<String> changed) {
  final hasLat = changed.contains('lat');
  final hasLng = changed.contains('lng');
  if (hasLat && !hasLng) changed.add('lng');
  if (hasLng && !hasLat) changed.add('lat');
}

/// Wire lat/lng usulan perubahan - selalu keduanya atau tidak sama sekali.
Map<String, dynamic> usahaSuggestEditCoordWire({
  required List<String> fields,
  required double? lat,
  required double? lng,
}) {
  if (!fields.contains('lat') && !fields.contains('lng')) {
    return const {};
  }
  return {'lat': lat, 'lng': lng};
}
