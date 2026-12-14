import '../../../../core/models/image_attribution.dart';
import '../../../../core/models/public_author_ref.dart';
import '../../../../shared/models/content_related_link.dart';

/// Kategori Place. Satu koleksi, dibedakan category (WISATA_START.md).
enum PlaceCategory { wisata, kuliner, budaya }

/// Type hanya untuk wisata; kuliner null.
enum PlaceType { sejarah, alam, religi, tirta, agro, bahari, budaya }

/// Kind relasi generik. Kind di luar daftar ini di-skip parser
/// (hidup otomatis saat article/event/umkm ship, tanpa refactor).
enum PlaceRelatedKind { word, place }

class PlaceImage {
  const PlaceImage({
    required this.url,
    required this.isMain,
    this.attribution,
    this.photoRef,
  });

  final String url;

  /// Kunci komentar foto (#387): id foto wisata / `photo_ref` kuliner. Null = tanpa komentar.
  final String? photoRef;

  /// Cover list/peta. Kosong/absen = elemen pertama dianggap main.
  final bool isMain;

  /// Null = foto milik sendiri, tanpa kredit.
  final ImageAttribution? attribution;
}

class PlaceSource {
  const PlaceSource({
    required this.name,
    required this.type,
    required this.address,
    this.license,
    this.licenseUrl,
  });

  final String name;
  final String type;
  final String address;
  final String? license;
  final String? licenseUrl;
}

class PlaceRelated {
  const PlaceRelated({required this.kind, required this.id});

  final PlaceRelatedKind kind;
  final String id;
}

/// Kontak tempat. Kosong / teks rusak `[object Object]` tidak masuk ke sini.
class PlaceContact {
  const PlaceContact({this.phone, this.email, this.note});

  final String? phone;
  final String? email;

  /// Teks kontak yang bukan nomor atau email.
  final String? note;

  bool get isEmpty => phone == null && email == null && note == null;
}

class Place {
  const Place({
    required this.id,
    required this.slug,
    required this.name,
    required this.category,
    required this.type,
    this.lat,
    this.lng,
    this.mapsUrl,
    required this.shortDescription,
    this.regionId,
    this.authorId,
    this.author,
    required this.images,
    required this.hours,
    required this.contact,
    required this.related,
    this.contentRelated = const [],
    required this.sources,
    this.visitCount = 0,
    this.viewerVisited = false,
  });

  final String id;
  final String slug;
  final String name;
  final PlaceCategory category;
  final PlaceType? type;

  /// Null = sumber data tidak menyertakan koordinat. Item tetap tampil di
  /// list/detail apa adanya; pin peta & tombol maps menolak null.
  final double? lat;
  final double? lng;

  /// Link Google Maps presisi (maps.app.goo.gl / google.com/maps) dari
  /// places.json; null = belum ada. Menang atas lat/lng saat membuka
  /// Google Maps (lihat placeGoogleMapsUri).
  final String? mapsUrl;

  /// Ada koordinat valid (keduanya) - aman buat pin/maps.
  bool get hasCoordinates => lat != null && lng != null;

  /// Bisa dibuka di Google Maps: link presisi atau koordinat (#130).
  bool get canOpenMaps => mapsUrl != null || hasCoordinates;

  final String shortDescription;

  /// Id kecamatan (Region.id) tempat place ini berada; null = belum dipetakan.
  final String? regionId;

  /// Id kontributor SambasKu; prefer [author] live dari API.
  final String? authorId;

  /// Pengusul live (`author` wire). Null = tanpa apresiasi.
  final PublicAuthorRef? author;

  /// Sudah dinormalisasi DTO: entry `isMain` pertama yang menang,
  /// tanpa true = pertama dianggap main.
  final List<PlaceImage> images;
  final String? hours;
  final PlaceContact? contact;
  final List<PlaceRelated> related;

  /// Tautan lintas fitur (`content_links` wire) dari API detail.
  final List<ContentRelatedLink> contentRelated;

  final List<PlaceSource> sources;

  /// Jumlah user yang menandai pernah singgah (dari API detail/list).
  final int visitCount;

  /// Viewer login sudah menandai pernah singgah.
  final bool viewerVisited;

  /// Cover list/peta/detail. List kosong → null (placeholder).
  PlaceImage? get cover {
    for (final img in images) {
      if (img.isMain) return img;
    }
    return images.isEmpty ? null : images.first;
  }

  PlaceImage? get mainImage {
    final img = cover;
    if (img == null) return null;
    return img.isMain
        ? img
        : PlaceImage(url: img.url, isMain: true, photoRef: img.photoRef);
  }

  List<PlaceRelated> relatedOf(PlaceRelatedKind kind) =>
      related.where((r) => r.kind == kind).toList();
}
