import 'jinye_my_answer.dart';

/// Wire Jinye (docs/api/56-api-jinye.md).
class JinyeImageRef {
  const JinyeImageRef({
    required this.url,
    required this.providerFileId,
  });

  final String url;
  final String providerFileId;

  Map<String, dynamic> toJson() => {
        'url': url,
        'provider_file_id': providerFileId,
      };
}

class JinyeImageUploadUnavailable implements Exception {
  const JinyeImageUploadUnavailable();
}

class JinyeFailure implements Exception {
  const JinyeFailure(this.message);
  final String message;
  @override
  String toString() => message;
}

class JinyeImage {
  const JinyeImage({
    this.url,
    this.providerFileId,
    this.publicUrl,
    this.status = 'pending_review',
    this.contentWarnings = const [],
  });

  final String? url;
  final String? providerFileId;
  final String? publicUrl;
  final String status;
  final List<String> contentWarnings;

  /// URL publik yang boleh ditampilkan. Staging/pending tidak pernah masuk sini
  /// (tampilkan chip "menunggu tinjauan", bukan foto).
  String? get displaySource {
    if (status != 'published') return null;
    final pub = publicUrl?.trim();
    if (pub != null && pub.isNotEmpty) return pub;
    return null;
  }

  bool get isPending => status == 'pending_review' || publicUrl == null;

  factory JinyeImage.fromJson(Map<String, dynamic> json) {
    final warnings = json['content_warnings'];
    return JinyeImage(
      url: json['url'] as String?,
      providerFileId: json['provider_file_id'] as String?,
      publicUrl: json['public_url'] as String?,
      status: json['status'] as String? ?? 'pending_review',
      contentWarnings: warnings is List
          ? warnings.whereType<String>().toList()
          : const [],
    );
  }
}

class JinyeAudio {
  const JinyeAudio({
    required this.url,
    this.mimeType,
    this.durationMs,
  });

  final String url;
  final String? mimeType;
  final int? durationMs;

  factory JinyeAudio.fromJson(Map<String, dynamic> json) {
    return JinyeAudio(
      url: json['audio_url'] as String,
      mimeType: json['audio_mime_type'] as String?,
      durationMs: (json['audio_duration_ms'] as num?)?.toInt(),
    );
  }
}

class JinyeLemmaLink {
  const JinyeLemmaLink({
    required this.id,
    required this.start,
    required this.end,
    required this.wordId,
    required this.status,
    this.jinyeId,
    this.commentId,
    this.lemma,
    this.source = 'author',
    this.proposedWordId,
    this.proposedLemma,
    this.proposedBy,
  });

  final String id;
  final String? jinyeId;
  final String? commentId;
  final int start;
  final int end;
  final String wordId;
  final String? lemma;
  final String status;
  final String source;
  final String? proposedWordId;
  final String? proposedLemma;
  final String? proposedBy;

  bool get isPendingCorrection => status == 'pending_correction';

  factory JinyeLemmaLink.fromJson(Map<String, dynamic> json) {
    return JinyeLemmaLink(
      id: json['id'] as String,
      jinyeId: json['jinye_id'] as String?,
      commentId: json['comment_id'] as String?,
      start: (json['start'] as num).toInt(),
      end: (json['end'] as num).toInt(),
      wordId: json['word_id'] as String,
      lemma: json['lemma'] as String?,
      status: json['status'] as String? ?? 'active',
      source: json['source'] as String? ?? 'author',
      proposedWordId: json['proposed_word_id'] as String?,
      proposedLemma: json['proposed_lemma'] as String?,
      proposedBy: json['proposed_by'] as String?,
    );
  }
}

class JinyeTranslation {
  const JinyeTranslation({
    required this.id,
    required this.reff,
    required this.reffId,
    required this.body,
    required this.status,
    required this.translatorId,
    this.sourceBody = '',
    this.reviewedBy,
    this.reviewedAt,
    this.createdAt,
  });

  final String id;
  final String reff;
  final String reffId;
  /// Snapshot teks sumber (Jinye body) saat usulan.
  final String sourceBody;
  final String body;
  final String status;
  final String translatorId;
  final String? reviewedBy;
  final DateTime? reviewedAt;
  final DateTime? createdAt;

  /// Alias untuk key provider / UI yang masih keyed by Jinye id.
  String get jinyeId => reffId;

  bool get isAccepted => status == 'accepted';
  bool get isPending => status == 'pending';

  factory JinyeTranslation.fromJson(Map<String, dynamic> json) {
    return JinyeTranslation(
      id: json['id'] as String,
      reff: json['reff'] as String? ?? 'jinye',
      reffId: (json['reff_id'] as String?) ??
          (json['jinye_id'] as String? ?? ''),
      sourceBody: (json['source_body'] as String?) ?? '',
      body: (json['body'] as String?) ?? (json['body_id'] as String? ?? ''),
      status: json['status'] as String? ?? 'pending',
      translatorId: json['translator_id'] as String? ?? '',
      reviewedBy: json['reviewed_by'] as String?,
      reviewedAt: json['reviewed_at'] != null
          ? DateTime.tryParse(json['reviewed_at'] as String)
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }
}

class JinyePromoteResult {
  const JinyePromoteResult({
    required this.exampleId,
    required this.status,
    required this.isVerified,
    this.wordAudioId,
  });

  final String exampleId;
  final String? wordAudioId;
  final String status;
  final bool isVerified;

  factory JinyePromoteResult.fromJson(Map<String, dynamic> json) {
    return JinyePromoteResult(
      exampleId: json['example_id'] as String,
      wordAudioId: json['word_audio_id'] as String?,
      status: json['status'] as String? ?? 'pending_review',
      isVerified: json['is_verified'] as bool? ?? false,
    );
  }
}

class JinyeReactionSummary {
  const JinyeReactionSummary({
    required this.countsByKind,
    required this.total,
    this.myKind,
  });

  final Map<String, int> countsByKind;
  final int total;
  final String? myKind;

  factory JinyeReactionSummary.fromJson(Map<String, dynamic> json) {
    final raw = json['counts_by_kind'];
    final counts = <String, int>{};
    if (raw is Map) {
      for (final entry in raw.entries) {
        final k = entry.key.toString();
        final v = entry.value;
        if (v is num) counts[k] = v.toInt();
      }
    }
    return JinyeReactionSummary(
      countsByKind: counts,
      total: (json['total'] as num?)?.toInt() ?? 0,
      myKind: json['my_kind'] as String?,
    );
  }
}

class JinyeReactor {
  const JinyeReactor({
    required this.userId,
    required this.kind,
    required this.reactedAt,
    this.username,
    this.displayName,
    this.avatarUrl,
  });

  final String userId;
  final String? username;
  final String? displayName;
  final String? avatarUrl;
  final String kind;
  final DateTime reactedAt;

  factory JinyeReactor.fromJson(Map<String, dynamic> json) {
    return JinyeReactor(
      userId: json['user_id'] as String,
      username: json['username'] as String?,
      displayName: json['display_name'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      kind: json['kind'] as String,
      reactedAt: DateTime.parse(json['reacted_at'] as String),
    );
  }
}

class JinyeReactorPage {
  const JinyeReactorPage({
    required this.items,
    this.nextCursor,
    this.hasMore = false,
  });

  final List<JinyeReactor> items;
  final String? nextCursor;
  final bool hasMore;
}

class JinyeItem {
  const JinyeItem({
    required this.id,
    required this.userId,
    required this.body,
    required this.status,
    required this.createdAt,
    this.username,
    this.displayName,
    this.avatarUrl,
    this.isVerifier = false,
    this.isSponsor = false,
    this.sponsorTier,
    this.displayedRoleBadge,
    this.commentCount = 0,
    this.repostCount = 0,
    this.images = const [],
    this.audio,
    this.repostOfId,
    this.quoteBody,
    this.isEdited = false,
    this.isPinned = false,
    this.lemmaLinks = const [],
    this.reactionSummary,
    this.viewerCount,
    this.myAnswer,
    this.askLemma,
    this.answers = const [],
    this.canvasColor,
    this.textColor,
  });

  final String id;
  final String userId;
  final String body;
  final String status;
  final DateTime createdAt;
  final String? username;
  final String? displayName;
  final String? avatarUrl;
  final bool isVerifier;
  final bool isSponsor;
  final String? sponsorTier;
  final String? displayedRoleBadge;
  final int commentCount;
  final int repostCount;
  final List<JinyeImage> images;
  final JinyeAudio? audio;
  final String? repostOfId;
  final String? quoteBody;
  final bool isEdited;
  final bool isPinned;
  final List<JinyeLemmaLink> lemmaLinks;
  final JinyeReactionSummary? reactionSummary;
  final int? viewerCount;
  final JinyeMyAnswer? myAnswer;
  final String? askLemma;
  final List<JinyeAskAnswer> answers;
  final String? canvasColor;
  final String? textColor;

  bool get hasAudio => audio != null && audio!.url.isNotEmpty;

  bool get hasPendingImages => images.any((i) => i.isPending);

  bool get hasDisplayableImages =>
      images.any((i) => i.displaySource != null);

  /// Repost polos: pointer saja, tanpa caption.
  bool get isPlainRepost =>
      repostOfId != null && (quoteBody == null || quoteBody!.trim().isEmpty);

  bool get isQuote =>
      repostOfId != null && quoteBody != null && quoteBody!.trim().isNotEmpty;

  factory JinyeItem.fromJson(Map<String, dynamic> json) {
    final imagesRaw = json['images'];
    final images = imagesRaw is List
        ? imagesRaw
            .whereType<Map>()
            .map((e) => JinyeImage.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : const <JinyeImage>[];

    final audioRaw = json['audio'];
    JinyeAudio? audio;
    if (audioRaw is Map &&
        audioRaw['audio_url'] is String &&
        (audioRaw['audio_url'] as String).isNotEmpty) {
      audio = JinyeAudio.fromJson(Map<String, dynamic>.from(audioRaw));
    }

    return JinyeItem(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      body: (json['body'] as String?) ?? '',
      status: json['status'] as String? ?? 'published',
      createdAt: DateTime.parse(json['created_at'] as String),
      username: json['username'] as String?,
      displayName: json['display_name'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      isVerifier: json['is_verifier'] as bool? ?? false,
      isSponsor: json['is_sponsor'] == true,
      sponsorTier: json['sponsor_tier'] as String?,
      displayedRoleBadge: json['displayed_role_badge'] as String?,
      commentCount: (json['comment_count'] as num?)?.toInt() ?? 0,
      repostCount: (json['repost_count'] as num?)?.toInt() ?? 0,
      images: images,
      audio: audio,
      repostOfId: json['repost_of_id'] as String?,
      quoteBody: json['quote_body'] as String?,
      isEdited: json['is_edited'] == true,
      isPinned: json['is_pinned'] as bool? ?? false,
      lemmaLinks: () {
        final raw = json['lemma_links'];
        if (raw is! List) return const <JinyeLemmaLink>[];
        return raw
            .whereType<Map>()
            .map((e) => JinyeLemmaLink.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }(),
      canvasColor: json['canvas_color'] as String?,
      textColor: json['text_color'] as String?,
      reactionSummary: () {
        final raw = json['reaction_summary'];
        if (raw is! Map<String, dynamic>) return null;
        return JinyeReactionSummary.fromJson(raw);
      }(),
      viewerCount: (json['viewer_count'] as num?)?.toInt(),
      myAnswer: () {
        final raw = json['my_answer'];
        if (raw is! Map) return null;
        final answer = JinyeMyAnswer.fromJson(Map<String, dynamic>.from(raw));
        if (answer.count <= 0) return null;
        return answer;
      }(),
      askLemma: () {
        final raw = json['ask_lemma'];
        if (raw is! String) return null;
        final trimmed = raw.trim();
        return trimmed.isEmpty ? null : trimmed;
      }(),
      answers: () {
        final raw = json['answers'];
        if (raw is! List) return const <JinyeAskAnswer>[];
        return raw
            .whereType<Map>()
            .map((e) => JinyeAskAnswer.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }(),
    );
  }
}

class JinyeAskAnswer {
  const JinyeAskAnswer({
    required this.commentId,
    required this.body,
    required this.wordId,
    required this.meaningId,
    required this.verified,
    required this.rejected,
    this.displayName,
    this.username,
  });

  final String commentId;
  final String? displayName;
  final String? username;
  final String body;
  final String wordId;
  final String meaningId;
  final bool verified;
  final bool rejected;

  String get label =>
      (displayName != null && displayName!.trim().isNotEmpty)
          ? displayName!.trim()
          : (username ?? '');

  factory JinyeAskAnswer.fromJson(Map<String, dynamic> json) {
    final status = json['status'] as String? ?? '';
    return JinyeAskAnswer(
      commentId: json['comment_id'] as String? ?? '',
      displayName: json['display_name'] as String?,
      username: json['username'] as String?,
      body: json['body'] as String? ?? '',
      wordId: json['word_id'] as String? ?? '',
      meaningId: json['meaning_id'] as String? ?? '',
      verified: json['is_verified'] == true,
      rejected: status == 'rejected',
    );
  }
}

class JinyeAskPreview {
  const JinyeAskPreview({
    required this.found,
    required this.lemma,
    this.meanings = const [],
  });

  final bool found;
  final String lemma;
  final List<String> meanings;

  factory JinyeAskPreview.fromJson(Map<String, dynamic> json) {
    final raw = json['meanings'];
    return JinyeAskPreview(
      found: json['found'] == true,
      lemma: json['lemma'] as String? ?? '',
      meanings: raw is List
          ? raw.whereType<String>().where((m) => m.trim().isNotEmpty).toList()
          : const [],
    );
  }
}

class JinyeEditHistory {
  const JinyeEditHistory({
    required this.currentBody,
    required this.isEdited,
    required this.revisions,
    this.currentUpdatedAt,
  });

  final String currentBody;
  final String? currentUpdatedAt;
  final bool isEdited;
  final List<JinyeEditRevision> revisions;

  factory JinyeEditHistory.fromJson(Map<String, dynamic> json) {
    final current = json['current'];
    final currentMap = current is Map
        ? Map<String, dynamic>.from(current)
        : const <String, dynamic>{};
    final revisionsRaw = json['revisions'];
    final revisions = <JinyeEditRevision>[];
    if (revisionsRaw is List) {
      for (final raw in revisionsRaw) {
        if (raw is! Map) continue;
        revisions.add(
          JinyeEditRevision.fromJson(Map<String, dynamic>.from(raw)),
        );
      }
    }
    return JinyeEditHistory(
      currentBody: (currentMap['body'] as String?) ?? '',
      currentUpdatedAt: currentMap['updated_at'] as String?,
      isEdited: currentMap['is_edited'] == true,
      revisions: revisions,
    );
  }
}

class JinyeEditRevision {
  const JinyeEditRevision({
    required this.body,
    required this.editorId,
    required this.createdAt,
  });

  final String body;
  final String editorId;
  final String createdAt;

  factory JinyeEditRevision.fromJson(Map<String, dynamic> json) {
    return JinyeEditRevision(
      body: (json['body'] as String?) ?? '',
      editorId: (json['editor_id'] as String?) ?? '',
      createdAt: (json['created_at'] as String?) ?? '',
    );
  }
}

class JinyePage {
  const JinyePage({required this.items, this.nextCursor});

  final List<JinyeItem> items;
  final String? nextCursor;
}

class JinyeCircleSlide {
  const JinyeCircleSlide({
    required this.jinyeId,
    required this.createdAt,
    required this.seen,
  });

  final String jinyeId;
  final DateTime createdAt;
  final bool seen;

  factory JinyeCircleSlide.fromJson(Map<String, dynamic> json) {
    return JinyeCircleSlide(
      jinyeId: json['jinye_id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      seen: json['seen'] == true,
    );
  }
}

List<JinyeCircleSlide> _circleSlidesFromJson(
  Object? raw, {
  required String? jinyeId,
  required DateTime? createdAt,
  required bool seen,
}) {
  if (raw is List) {
    final slides = raw
        .whereType<Map>()
        .map((e) => JinyeCircleSlide.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    if (slides.isNotEmpty) return slides;
  }
  if (jinyeId != null && createdAt != null) {
    return [
      JinyeCircleSlide(jinyeId: jinyeId, createdAt: createdAt, seen: seen),
    ];
  }
  return const [];
}

class JinyeCircleItem {
  const JinyeCircleItem({
    required this.userId,
    required this.username,
    required this.displayName,
    required this.avatarUrl,
    required this.jinyeId,
    required this.createdAt,
    required this.thumbUrl,
    required this.seen,
    this.slides = const [],
  });

  final String userId;
  final String? username;
  final String? displayName;
  final String? avatarUrl;
  final String jinyeId;
  final DateTime createdAt;
  final String? thumbUrl;
  final bool seen;
  final List<JinyeCircleSlide> slides;

  factory JinyeCircleItem.fromJson(Map<String, dynamic> json) {
    final createdAt = DateTime.parse(json['created_at'] as String);
    final seen = json['seen'] == true;
    final jinyeId = json['jinye_id'] as String;
    return JinyeCircleItem(
      userId: json['user_id'] as String,
      username: json['username'] as String?,
      displayName: json['display_name'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      jinyeId: jinyeId,
      createdAt: createdAt,
      thumbUrl: json['thumb_url'] as String?,
      seen: seen,
      slides: _circleSlidesFromJson(
        json['slides'],
        jinyeId: jinyeId,
        createdAt: createdAt,
        seen: seen,
      ),
    );
  }
}

class JinyeCircleMe {
  const JinyeCircleMe({
    required this.userId,
    required this.username,
    required this.displayName,
    required this.avatarUrl,
    required this.jinyeId,
    required this.createdAt,
    required this.thumbUrl,
    required this.seen,
    this.slides = const [],
  });

  final String userId;
  final String? username;
  final String? displayName;
  final String? avatarUrl;
  final String? jinyeId;
  final DateTime? createdAt;
  final String? thumbUrl;
  final bool seen;
  final List<JinyeCircleSlide> slides;

  factory JinyeCircleMe.fromJson(Map<String, dynamic> json) {
    final createdAt = json['created_at'] != null
        ? DateTime.tryParse(json['created_at'] as String)
        : null;
    final seen = json['seen'] == true;
    final jinyeId = json['jinye_id'] as String?;
    return JinyeCircleMe(
      userId: json['user_id'] as String,
      username: json['username'] as String?,
      displayName: json['display_name'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      jinyeId: jinyeId,
      createdAt: createdAt,
      thumbUrl: json['thumb_url'] as String?,
      seen: seen,
      slides: _circleSlidesFromJson(
        json['slides'],
        jinyeId: jinyeId,
        createdAt: createdAt,
        seen: seen,
      ),
    );
  }
}

class JinyeCirclePage {
  const JinyeCirclePage({
    required this.me,
    required this.items,
  });

  final JinyeCircleMe? me;
  final List<JinyeCircleItem> items;

  factory JinyeCirclePage.fromJson(Map<String, dynamic> json) {
    final rawMe = json['me'];
    final rawItems = json['items'];
    return JinyeCirclePage(
      me: rawMe is Map<String, dynamic> ? JinyeCircleMe.fromJson(rawMe) : null,
      items: rawItems is List
          ? rawItems
              .whereType<Map<String, dynamic>>()
              .map(JinyeCircleItem.fromJson)
              .toList()
          : const [],
    );
  }
}

class JinyeViewer {
  const JinyeViewer({
    required this.userId,
    required this.username,
    required this.displayName,
    required this.avatarUrl,
    required this.seenAt,
  });

  final String userId;
  final String? username;
  final String? displayName;
  final String? avatarUrl;
  final DateTime seenAt;

  factory JinyeViewer.fromJson(Map<String, dynamic> json) {
    return JinyeViewer(
      userId: json['user_id'] as String,
      username: json['username'] as String?,
      displayName: json['display_name'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      seenAt: DateTime.parse(json['seen_at'] as String),
    );
  }
}

class JinyeViewerPage {
  const JinyeViewerPage({
    required this.items,
    required this.nextCursor,
    required this.hasMore,
  });

  final List<JinyeViewer> items;
  final String? nextCursor;
  final bool hasMore;
}

class JinyeComment {
  const JinyeComment({
    required this.id,
    required this.jinyeId,
    required this.body,
    required this.createdAt,
    this.parentId,
    this.userId,
    this.username,
    this.displayName,
    this.avatarUrl,
    this.isVerifier = false,
    this.isSponsor = false,
    this.sponsorTier,
    this.displayedRoleBadge,
    this.status = 'published',
    this.isEdited = false,
    this.stickerId,
    this.images = const [],
    this.replies = const [],
    this.upvotes = 0,
    this.downvotes = 0,
    this.answerVerified,
  });

  final String id;
  final String jinyeId;
  final String? parentId;
  final String body;
  final DateTime createdAt;
  final String? userId;
  final String? username;
  final String? displayName;
  final String? avatarUrl;
  final bool isVerifier;
  final bool isSponsor;
  final String? sponsorTier;
  final String? displayedRoleBadge;
  final String status;
  final bool isEdited;
  final String? stickerId;
  final List<JinyeImage> images;
  final List<JinyeComment> replies;
  final int upvotes;
  final int downvotes;
  final bool? answerVerified;

  bool get isPublished => status == 'published';

  bool get hasSticker =>
      stickerId != null && stickerId!.trim().isNotEmpty;

  bool isOwner(String? authUserId) =>
      authUserId != null && userId != null && userId == authUserId;

  factory JinyeComment.fromJson(Map<String, dynamic> json) {
    final imagesRaw = json['images'];
    final repliesRaw = json['replies'];
    return JinyeComment(
      id: json['id'] as String,
      jinyeId: json['jinye_id'] as String,
      parentId: json['parent_id'] as String?,
      body: (json['body'] as String?) ?? '',
      createdAt: DateTime.parse(json['created_at'] as String),
      userId: json['user_id'] as String?,
      username: json['username'] as String?,
      displayName: json['display_name'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      isVerifier: json['is_verifier'] == true,
      isSponsor: json['is_sponsor'] == true,
      sponsorTier: json['sponsor_tier'] as String?,
      displayedRoleBadge: json['displayed_role_badge'] as String?,
      status: json['status'] as String? ?? 'published',
      isEdited: json['is_edited'] == true,
      stickerId: json['sticker_id'] as String?,
      images: imagesRaw is List
          ? imagesRaw
              .whereType<Map>()
              .map((e) => JinyeImage.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : const [],
      replies: repliesRaw is List
          ? repliesRaw
              .whereType<Map>()
              .map((e) => JinyeComment.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : const [],
      upvotes: (json['upvotes'] as num?)?.toInt() ?? 0,
      downvotes: (json['downvotes'] as num?)?.toInt() ?? 0,
      answerVerified: json['answer_verified'] is bool
          ? json['answer_verified'] as bool
          : null,
    );
  }
}

/// Status kuota create Jinye (`GET /jinye/create-quota`).
class JinyeCreateQuotaStatus {
  const JinyeCreateQuotaStatus({
    required this.cooldownSeconds,
    this.availableAt,
    this.lastCreatedAt,
  });

  final String? availableAt;
  final int cooldownSeconds;
  final String? lastCreatedAt;

  factory JinyeCreateQuotaStatus.fromJson(Map<String, dynamic> json) {
    return JinyeCreateQuotaStatus(
      availableAt: json['available_at']?.toString(),
      cooldownSeconds: (json['cooldown_seconds'] as num?)?.toInt() ?? 300,
      lastCreatedAt: json['last_created_at']?.toString(),
    );
  }

  DateTime? get availableAtDate =>
      availableAt == null ? null : DateTime.tryParse(availableAt!);

  bool get isReady {
    final at = availableAtDate;
    if (at == null) return true;
    return !at.toUtc().isAfter(DateTime.now().toUtc());
  }

  Duration get remaining {
    final at = availableAtDate;
    if (at == null) return Duration.zero;
    final diff = at.toUtc().difference(DateTime.now().toUtc());
    return diff.isNegative ? Duration.zero : diff;
  }
}

/// Preview profil: max 32 karakter + elipsis (D21).
String jinyeProfilePreviewText(String body) {
  final t = body.trim();
  if (t.isEmpty) return '';
  if (t.length <= 32) return t;
  return '${t.substring(0, 32).trimRight()}...';
}
