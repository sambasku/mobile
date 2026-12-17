import '../../../core/utils/format_datetime.dart';
import '../domain/entities/feed_activity_item.dart';

FeedActivityItem? mapFeedActivityItem(Map<String, dynamic> map) {
  final id = map['id']?.toString() ?? '';
  final kind = parseFeedActivityKind(map['kind']?.toString() ?? '');
  if (id.isEmpty || kind == null) return null;

  // `created_at` harus jadi waktu aksi yang masuk akal. Kalau tidak, baris ini
  // dibuang. Server sudah menyaringnya, jadi kemunculan di sini berarti ada
  // jalur tulis lain yang belum dijaga (#47). Membuang lebih baik daripada
  // menampilkan aktivitas salah urutan yang dirender "baru".
  final createdAt = map['created_at']?.toString() ?? '';
  final parsed = DateTime.tryParse(createdAt);
  if (parsed == null || !isPlausibleInstant(parsed)) return null;

  final actorRaw = map['actor'];
  FeedActivityActor? actor;
  if (actorRaw is Map) {
    final m = Map<String, dynamic>.from(actorRaw);
    actor = FeedActivityActor(
      username: m['username']?.toString(),
      displayName: m['display_name']?.toString(),
      avatarUrl: _nonEmptyUrl(m['avatar_url']),
      isVerifier: m['is_verifier'] == true,
      isSponsor: m['is_sponsor'] == true,
      sponsorTier: m['sponsor_tier'] is String
          ? m['sponsor_tier'] as String
          : null,
      displayedRoleBadge: m['displayed_role_badge'] is String
          ? m['displayed_role_badge'] as String
          : null,
    );
  }

  final targetRaw = map['target'];
  FeedActivityTarget? target;
  if (targetRaw is Map) {
    final m = Map<String, dynamic>.from(targetRaw);
    final type = m['type']?.toString() ?? '';
    final tid = m['id']?.toString() ?? '';
      if (type.isNotEmpty && tid.isNotEmpty) {
        // #144: arah search-miss ('lemma'/'translation') untuk prefill form usul.
        final direction = m['direction']?.toString();
        // #166: status kata target - whitelist 'pending_review' saja (nilai
        // lain diperlakukan null = published).
        final status = m['status']?.toString();
        final modeRaw = m['mode']?.toString();
        target = FeedActivityTarget(
          type: type,
          id: tid,
          direction: (direction == 'lemma' || direction == 'translation')
              ? direction
              : null,
          status: status == 'pending_review' ? status : null,
          // #512: mode Tujuman untuk fallback buka game tanpa gambar.
          mode: (modeRaw == 'daily' || modeRaw == 'practice') ? modeRaw : null,
        );
    }
  }

  // #102: payload pengumuman beku di feed (null = kind lain).
  FeedAnnouncement? announcement;
  final annRaw = map['announcement'];
  if (annRaw is Map && kind == FeedActivityKind.announcement) {
    final m = Map<String, dynamic>.from(annRaw);
    final annId = m['id']?.toString() ?? '';
    final annTitle = m['title']?.toString() ?? '';
    final annBody = m['body']?.toString() ?? '';
    // #124: bodyType eksplisit dari API; tak dikenal = plain (data lama).
    final bodyType = parseAnnouncementBodyType(
      m['bodyType']?.toString() ?? m['body_type']?.toString(),
    );
    if (annId.isNotEmpty && annTitle.isNotEmpty) {
      announcement = FeedAnnouncement(
        id: annId,
        title: annTitle,
        body: annBody,
        bodyType: bodyType,
        actionUrl: _nonEmptyUrl(m['action_url']),
        actionLabel: _nonEmptyUrl(m['action_label']),
        expired: m['expired'] == true,
        pinnedAt: m['pinned_at'] != null
            ? DateTime.tryParse(m['pinned_at'].toString())
            : null,
      );
    }
  }

  return FeedActivityItem(
    id: id,
    kind: kind,
    createdAt: createdAt,
    body: map['body']?.toString() ?? '',
    actor: actor,
    subtitle: map['subtitle']?.toString(),
    target: target,
    announcement: announcement,
    previewImageUrl: _nonEmptyUrl(map['preview_image_url']),
    previewImageCount: _positiveInt(map['preview_image_count']),
    previewAudioUrl: _nonEmptyUrl(map['preview_audio_url']),
    previewAudioDurationMs: _durationMs(map['preview_audio_duration_ms']),
    reason: _nonEmptyUrl(map['reason']),
  );
}

int? _durationMs(Object? raw) {
  if (raw == null) return null;
  final n = raw is int ? raw : int.tryParse(raw.toString());
  if (n == null || n <= 0) return null;
  return n;
}

int? _positiveInt(Object? raw) {
  if (raw == null) return null;
  final n = raw is int ? raw : int.tryParse(raw.toString());
  if (n == null || n < 2) return null;
  return n;
}

List<FeedActivityItem> mapFeedActivityList(Object? data) {
  if (data is! List) return const [];
  final out = <FeedActivityItem>[];
  for (final row in data) {
    if (row is! Map) continue;
    final item = mapFeedActivityItem(Map<String, dynamic>.from(row));
    if (item != null) out.add(item);
  }
  return out;
}

String? _nonEmptyUrl(Object? raw) {
  if (raw == null) return null;
  final s = raw.toString().trim();
  if (s.isEmpty || s == 'null') return null;
  return s;
}
