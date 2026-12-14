import '../../../../core/models/public_author_ref.dart';
import '../../../../shared/models/content_related_link.dart';
import 'place.dart';

/// Satu hidangan cuisine dari API `/api/v1/culinary/cuisines`.
///
/// Beda dengan [Place]: tanpa koordinat (tidak masuk peta), punya
/// [ingredients] dan [servingSuggestion]. [PlaceImage] dipakai langsung
/// dari place.dart karena skemanya identik.
export 'place.dart' show PlaceImage;

/// Tempat/penjual yang menyediakan satu cuisine (dari link many-to-many).
/// Sekarang `usahaSlug`/`usahaName` karena kuliner langsung ke usaha.
class CuisineUsahaRef {
  const CuisineUsahaRef({
    required this.usahaSlug,
    required this.usahaName,
    this.availability = 'unknown',
    this.note,
  });

  final String usahaSlug;
  final String usahaName;

  /// `unknown` | `available` | `seasonal` | `unavailable`.
  final String availability;
  final String? note;
}

class Cuisine {
  const Cuisine({
    required this.id,
    required this.slug,
    required this.name,
    required this.description,
    required this.images,
    this.ingredients,
    required this.region,
    required this.tags,
    required this.sources,
    this.servingSuggestion,
    this.usahas = const [],
    this.author,
    this.related = const [],
  });

  final String id;
  final String slug;
  final String name;
  final String description;

  /// Sudah dinormalisasi DTO: entry `isMain` pertama yang menang,
  /// tanpa true = pertama dianggap main. Reuse skema images `places.json`.
  final List<PlaceImage> images;

  /// Daftar bahan dalam format Markdown (opsional).
  final String? ingredients;

  /// Daerah asal (`origin_region`). String kosong = tidak diisi.
  final String region;
  final List<String> tags;
  final String? servingSuggestion;
  final List<PlaceSource> sources;

  /// Tempat/penjual penyedia. Kosong di list, terisi di detail.
  final List<CuisineUsahaRef> usahas;

  /// Alias backward compatibility.
  List<CuisineUsahaRef> get places => usahas;

  /// Pengusul live dari API.
  final PublicAuthorRef? author;
  final List<ContentRelatedLink> related;

  /// Cover list. List kosong → null (placeholder).
  PlaceImage? get cover {
    for (final img in images) {
      if (img.isMain) return img;
    }
    return images.isEmpty ? null : images.first;
  }
}
