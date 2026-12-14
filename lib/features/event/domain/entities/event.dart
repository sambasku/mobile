import 'package:flutter/foundation.dart';

import '../../../../shared/models/content_related_link.dart';
import '../../../../core/models/public_author_ref.dart';
import '../../../../l10n/app_localizations.dart';

/// Status penyimpanan acara (cuma untuk admin, publik cuma published).
enum EventStatus { draft, published, archived }

/// Status pelaksanaan - DITURUNKAN read-time oleh API dari jadwal +
/// pembatalan. Tidak disimpan di DB.
enum EventOccurrenceStatus { upcoming, ongoing, completed, cancelled }

/// Platform sumber konten. Dipakai untuk badge di UI + triase admin.
enum EventSourceType {
  facebook,
  instagram,
  website,
  tiktok,
  youtube,
  whatsapp,
  other,
}

/// Kategori acara (id = slug `event_categories`).
class EventCategoryRef {
  const EventCategoryRef({required this.id, required this.name});

  final String id;
  final String name;
}

/// Desa terkait (single FK ke `regions`).
class EventVillageRef {
  const EventVillageRef({required this.id, required this.name, this.slug});

  final String id;
  final String name;
  final String? slug;
}

/// Tempat wisata terkait (junction `event_places`).
class EventPlaceRef {
  const EventPlaceRef({
    required this.id,
    required this.slug,
    required this.name,
    this.category,
  });

  final String id;
  final String slug;
  final String name;
  final String? category;
}

/// Satu acara di katalog SambasKu.
@immutable
class Event {
  const Event({
    required this.id,
    required this.slug,
    required this.name,
    required this.description,
    required this.categoryId,
    required this.startsAt,
    required this.endsAt,
    required this.occurrenceStatus,
    required this.locationText,
    required this.status,
    this.category,
    this.lat,
    this.lng,
    this.mapsUrl,
    this.posterUrls = const [],
    this.organizer,
    this.sourceUrl,
    this.sourceType,
    this.sourceAttribution,
    this.regionId,
    this.villageId,
    this.village,
    this.places = const [],
    this.cancelledAt,
    this.publishedAt,
    this.createdAt,
    this.updatedAt,
    this.author,
    this.goingCount = 0,
    this.viewerGoing = false,
    this.related = const [],
  });

  final String id;
  final String slug;
  final String name;
  final String description;
  final String categoryId;
  final EventCategoryRef? category;

  final DateTime? startsAt;
  final DateTime? endsAt;
  final EventOccurrenceStatus occurrenceStatus;

  /// Lokasi aktual acara. Wajib - independen dari relasi desa/wisata.
  final String locationText;

  final double? lat;
  final double? lng;
  final String? mapsUrl;

  /// Poster acara (bisa banyak). [0] = sampul.
  final List<String> posterUrls;

  /// Penyelenggara opsional - kalau null, UI skip labelnya (PRD 6.2).
  final String? organizer;

  /// Link original konten. Disimpan BERSIH tanpa UTM (helper UTM saat tap).
  final String? sourceUrl;
  final EventSourceType? sourceType;

  /// Kredit/nama akun penerbit, mis. "Panitia Pawai Blocks Keywords 2026".
  final String? sourceAttribution;

  final String? regionId;
  final String? villageId;
  final EventVillageRef? village;
  final List<EventPlaceRef> places;

  final EventStatus status;
  final DateTime? cancelledAt;
  final DateTime? publishedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// Pengusul live dari API.
  final PublicAuthorRef? author;
  final int goingCount;
  final bool viewerGoing;
  final List<ContentRelatedLink> related;

  bool get hasCoordinates => lat != null && lng != null;

  /// Ada link sumber yang bisa dibuka.
  bool get hasSource => sourceUrl != null && sourceUrl!.isNotEmpty;

  /// Status pelaksanaan - API sudah menurunkan, tapi tetap dijaga di sisi
  /// client biar UI tidak stale kalau data lama di-cache.
  EventOccurrenceStatus get effectiveOccurrenceStatus {
    if (cancelledAt != null) return EventOccurrenceStatus.cancelled;
    final start = startsAt;
    if (start == null) return EventOccurrenceStatus.upcoming;
    final end = endsAt ?? start;
    final now = DateTime.now();
    if (now.isBefore(start)) return EventOccurrenceStatus.upcoming;
    if (now.isAfter(end)) return EventOccurrenceStatus.completed;
    return EventOccurrenceStatus.ongoing;
  }

  /// Hari acara (WIB, UTC+7) sudah tiba. `startsAt` null = belum.
  /// Pagi hari-H tetap true walau jam mulai masih nanti.
  bool eventDateReached([DateTime? now]) {
    final start = startsAt;
    if (start == null) return false;
    final n = (now ?? DateTime.now()).toUtc().add(const Duration(hours: 7));
    final s = start.toUtc().add(const Duration(hours: 7));
    final nDay = DateTime.utc(n.year, n.month, n.day);
    final sDay = DateTime.utc(s.year, s.month, s.day);
    return !nDay.isBefore(sDay);
  }
}

/// Label status pelaksanaan untuk UI.
String eventOccurrenceLabel(AppLocalizations l10n, EventOccurrenceStatus status) =>
    switch (status) {
      EventOccurrenceStatus.upcoming => l10n.eventStatusUpcoming,
      EventOccurrenceStatus.ongoing => l10n.eventStatusOngoing,
      EventOccurrenceStatus.completed => l10n.eventStatusEnded,
      EventOccurrenceStatus.cancelled => l10n.eventStatusCancelled,
    };

/// Label platform sumber. Null kalau `sourceType` kosong - UI skip badge.
String? eventSourceTypeLabel(AppLocalizations l10n, EventSourceType? type) =>
    switch (type) {
      EventSourceType.facebook => l10n.eventPlatformFacebook,
      EventSourceType.instagram => l10n.eventPlatformInstagram,
      EventSourceType.website => l10n.eventPlatformWebsite,
      EventSourceType.tiktok => l10n.eventPlatformTiktok,
      EventSourceType.youtube => l10n.eventPlatformYoutube,
      EventSourceType.whatsapp => l10n.eventPlatformWhatsapp,
      EventSourceType.other => l10n.eventPlatformOther,
      null => null,
    };
