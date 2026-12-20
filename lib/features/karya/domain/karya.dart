import '../../../core/models/public_author_ref.dart';
import '../../../shared/models/content_related_link.dart';

class KaryaCredit {
  const KaryaCredit({
    required this.role,
    required this.nameText,
    this.id,
    this.kreatorId,
    this.kreatorSlug,
    this.sortOrder = 0,
  });

  final String? id;
  final String role;
  final String nameText;
  final String? kreatorId;
  final String? kreatorSlug;
  final int sortOrder;
}

/// Groups credits by wire `role`, preserving first-seen role order and
/// within-group list order.
List<MapEntry<String, List<KaryaCredit>>> groupKaryaCreditsByRole(
  List<KaryaCredit> credits,
) {
  final order = <String>[];
  final map = <String, List<KaryaCredit>>{};
  for (final c in credits) {
    if (!map.containsKey(c.role)) {
      order.add(c.role);
      map[c.role] = [];
    }
    map[c.role]!.add(c);
  }
  return [for (final role in order) MapEntry(role, map[role]!)];
}

class KreatorLink {
  const KreatorLink({required this.label, required this.url});

  final String label;
  final String url;
}

class KreatorProfile {
  const KreatorProfile({
    required this.id,
    required this.slug,
    required this.displayName,
    required this.kind,
    required this.karyas,
    this.bio,
    this.originRegion,
    this.links = const [],
    this.related = const [],
  });

  final String id;
  final String slug;
  final String displayName;
  final String kind;
  final String? bio;
  final String? originRegion;
  final List<KreatorLink> links;
  final List<KreatorKaryaSummary> karyas;
  final List<ContentRelatedLink> related;
}

/// Hasil list/suggest `GET /kreators` (opsional `?q=`) untuk form usul.
class KreatorSuggest {
  const KreatorSuggest({
    required this.id,
    required this.slug,
    required this.displayName,
  });

  final String id;
  final String slug;
  final String displayName;
}

class KreatorKaryaSummary {
  const KreatorKaryaSummary({
    required this.id,
    required this.slug,
    required this.title,
    required this.kind,
    this.year,
    required this.role,
    this.musicAlbumTitle,
  });

  final String id;
  final String slug;
  final String title;
  final String kind;
  final int? year;
  final String role;
  final String? musicAlbumTitle;
}

/// Kunci cocok album: huruf kecil + spasi dirapikan (selaras API `albumKey`).
String albumKey(String title) =>
    title.replaceAll(RegExp(r'\s+'), ' ').trim().toLowerCase();

/// Album unik dari karya musik sebuah kreator, urut judul. Judul tampil =
/// ejaan pertama yang ditemui.
List<String> distinctAlbumTitles(Iterable<KreatorKaryaSummary> karyas) {
  final seen = <String, String>{};
  for (final k in karyas) {
    final t = (k.musicAlbumTitle ?? '').trim();
    if (k.kind != 'music' || t.isEmpty) continue;
    seen.putIfAbsent(albumKey(t), () => t);
  }
  return seen.values.toList()
    ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
}

class KaryaAccessLink {
  const KaryaAccessLink({
    required this.kind,
    required this.label,
    required this.url,
    this.isPrimary = false,
  });

  final String kind;
  final String label;
  final String url;
  final bool isPrimary;
}

class KaryaSambasConnection {
  const KaryaSambasConnection({
    required this.type,
    required this.note,
  });

  final String type;
  final String note;
}

class KaryaLemmaLink {
  const KaryaLemmaLink({
    required this.id,
    required this.excerptId,
    required this.start,
    required this.end,
    required this.wordId,
    required this.status,
    this.lemma,
    this.source = 'author',
    this.proposedWordId,
    this.proposedLemma,
    this.proposedBy,
  });

  final String id;
  final String excerptId;
  final int start;
  final int end;
  final String wordId;
  final String? lemma;
  final String status;
  final String source;
  final String? proposedWordId;
  final String? proposedLemma;
  final String? proposedBy;

  bool get isActive => status == 'active';
}

class KaryaExcerpt {
  const KaryaExcerpt({
    required this.id,
    required this.kind,
    required this.text,
    this.language,
    this.startLabel,
    this.endLabel,
    required this.rightsStatus,
    this.sourceUrl,
    this.lemmaLinks = const [],
  });

  final String id;
  final String kind;
  final String text;
  final String? language;
  final String? startLabel;
  final String? endLabel;
  final String rightsStatus;
  final String? sourceUrl;
  final List<KaryaLemmaLink> lemmaLinks;

  List<KaryaLemmaLink> get activeLemmaLinks =>
      lemmaLinks.where((l) => l.isActive).toList();
}

class KaryaEntry {
  const KaryaEntry({
    required this.id,
    required this.slug,
    required this.title,
    required this.kind,
    this.year,
    required this.sambasConnections,
    required this.accessLinks,
    required this.credits,
    required this.excerpts,
    required this.updatedAt,
    this.language,
    this.description,
    this.coverUrl,
    this.musicReleaseType,
    this.musicAlbumTitle,
    this.musicDurationMs,
    this.musicIsCover = false,
    this.filmType,
    this.filmRuntimeMin,
    this.bookType,
    this.related = const [],
    this.author,
  });

  final String id;
  final String slug;
  final String title;
  final String kind;
  final int? year;
  final String? language;
  final String? description;
  final String? coverUrl;
  final List<KaryaSambasConnection> sambasConnections;
  final List<KaryaAccessLink> accessLinks;
  final List<KaryaCredit> credits;
  final List<KaryaExcerpt> excerpts;
  final String? musicReleaseType;

  /// Judul album (musik), teks bebas opsional.
  final String? musicAlbumTitle;
  final int? musicDurationMs;
  final bool musicIsCover;
  final String? filmType;
  final int? filmRuntimeMin;
  final String? bookType;
  final List<ContentRelatedLink> related;
  final DateTime updatedAt;

  /// Akun yang mengusulkan entri (setelah usulan disetujui).
  final PublicAuthorRef? author;

  bool get isMusic => kind == 'music';
  bool get isFilm => kind == 'film';
  bool get isBook => kind == 'book';

  KaryaAccessLink? get primaryAccess {
    for (final link in accessLinks) {
      if (link.isPrimary) return link;
    }
    return accessLinks.isEmpty ? null : accessLinks.first;
  }

  /// Trailer film (kind `trailer`). Satu utama: entri pertama.
  KaryaAccessLink? get trailerAccess {
    for (final link in accessLinks) {
      if (link.kind == 'trailer') return link;
    }
    return null;
  }

  /// Tautan tonton (bukan trailer): primary non-trailer, else first non-trailer.
  KaryaAccessLink? get watchAccess {
    for (final link in accessLinks) {
      if (link.isPrimary && link.kind != 'trailer') return link;
    }
    for (final link in accessLinks) {
      if (link.kind != 'trailer') return link;
    }
    return null;
  }

  static bool _isBookStageKind(String kind) =>
      kind == 'read' || kind == 'buy';

  /// CTA stage buku: primary `read`/`buy`, else first `read`/`buy`, else non-trailer.
  KaryaAccessLink? get bookStageAccess {
    for (final link in accessLinks) {
      if (link.isPrimary && _isBookStageKind(link.kind)) return link;
    }
    for (final link in accessLinks) {
      if (_isBookStageKind(link.kind)) return link;
    }
    for (final link in accessLinks) {
      if (link.isPrimary && link.kind != 'trailer') return link;
    }
    for (final link in accessLinks) {
      if (link.kind != 'trailer') return link;
    }
    return null;
  }

  List<KaryaAccessLink> get secondaryAccess {
    final primary = primaryAccess;
    if (primary == null) return const [];
    return accessLinks.where((l) => !l.isPrimary && l.url != primary.url).toList();
  }

  /// Tautan akses di list bawah stage: selain CTA tonton + trailer (+ baca/beli).
  List<KaryaAccessLink> get accessLinksBeyondStageCtas {
    final watchUrl = watchAccess?.url;
    final trailerUrl = trailerAccess?.url;
    final bookUrl = bookStageAccess?.url;
    return accessLinks
        .where(
          (l) =>
              l.url != watchUrl && l.url != trailerUrl && l.url != bookUrl,
        )
        .toList();
  }
}

class KaryaProposal {
  const KaryaProposal({
    required this.id,
    required this.kind,
    required this.status,
    required this.title,
    this.revisionNote,
  });

  final String id;
  final String kind;
  final String status;
  final String title;
  final String? revisionNote;
}