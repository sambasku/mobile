/// Model domain + wire mapping untuk chat publik (channel tunggal).
library;

import '../../jinye/domain/jinye_models.dart' show JinyeReactionSummary;

/// Body system untuk jejak ping (wire). UI: ikon radio + nama : PING!!!
const kChatPingBody = 'PING!!!';

/// Body system voice join/leave (mirror API VOICE_PRESENCE_BODY).
const kChatVoiceJoinBody = 'bergabung ke voice room';
const kChatVoiceLeaveBody = 'keluar dari voice room';

enum ChatMessageKind {
  text,
  sticker,
  voiceNote,
  system;

  static ChatMessageKind fromWire(String? raw) {
    switch (raw) {
      case 'sticker':
        return ChatMessageKind.sticker;
      case 'voice_note':
        return ChatMessageKind.voiceNote;
      case 'system':
        return ChatMessageKind.system;
      default:
        return ChatMessageKind.text;
    }
  }

  String get wire => switch (this) {
    ChatMessageKind.text => 'text',
    ChatMessageKind.sticker => 'sticker',
    ChatMessageKind.voiceNote => 'voice_note',
    ChatMessageKind.system => 'system',
  };
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.channel,
    required this.userId,
    required this.kind,
    required this.createdAt,
    this.username,
    this.displayName,
    this.avatarUrl,
    this.isVerifier = false,
    this.isSponsor = false,
    this.sponsorTier,
    this.displayedRoleBadge,
    this.body,
    this.stickerId,
    this.audioUrl,
    this.durationMs,
    this.replyToId,
    this.replySnippet,
    this.replyUsername,
    this.editedAt,
    this.deletedAt,
    this.pending = false,
    this.reactionSummary,
  });

  final String id;
  final String channel;
  final String userId;
  final String? username;
  final String? displayName;
  final String? avatarUrl;
  final bool isVerifier;
  final bool isSponsor;
  final String? sponsorTier;
  final String? displayedRoleBadge;
  final ChatMessageKind kind;
  final String? body;
  final String? stickerId;
  final String? audioUrl;
  final int? durationMs;
  final String? replyToId;
  final String? replySnippet;
  final String? replyUsername;
  final String? editedAt;
  final String? deletedAt;
  final String createdAt;

  /// Bubble lokal sebelum response API (optimistic).
  final bool pending;

  /// Ringkasan reaksi (#456). Realtime mirror tanpa `my_kind`.
  final JinyeReactionSummary? reactionSummary;

  bool get isDeleted => (deletedAt ?? '').isNotEmpty;
  bool get isEdited => (editedAt ?? '').isNotEmpty;

  bool get isReactable =>
      !pending &&
      !isDeleted &&
      (kind == ChatMessageKind.text ||
          kind == ChatMessageKind.sticker ||
          kind == ChatMessageKind.voiceNote);

  ChatMessage copyWith({
    String? id,
    String? channel,
    String? userId,
    String? username,
    String? displayName,
    String? avatarUrl,
    bool? isVerifier,
    bool? isSponsor,
    String? sponsorTier,
    String? displayedRoleBadge,
    ChatMessageKind? kind,
    String? body,
    String? stickerId,
    String? audioUrl,
    int? durationMs,
    String? replyToId,
    String? replySnippet,
    String? replyUsername,
    String? editedAt,
    String? deletedAt,
    String? createdAt,
    bool? pending,
    JinyeReactionSummary? reactionSummary,
    bool clearDeletedAt = false,
    bool clearReactionSummary = false,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      channel: channel ?? this.channel,
      userId: userId ?? this.userId,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isVerifier: isVerifier ?? this.isVerifier,
      isSponsor: isSponsor ?? this.isSponsor,
      sponsorTier: sponsorTier ?? this.sponsorTier,
      displayedRoleBadge: displayedRoleBadge ?? this.displayedRoleBadge,
      kind: kind ?? this.kind,
      body: body ?? this.body,
      stickerId: stickerId ?? this.stickerId,
      audioUrl: audioUrl ?? this.audioUrl,
      durationMs: durationMs ?? this.durationMs,
      replyToId: replyToId ?? this.replyToId,
      replySnippet: replySnippet ?? this.replySnippet,
      replyUsername: replyUsername ?? this.replyUsername,
      editedAt: editedAt ?? this.editedAt,
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
      createdAt: createdAt ?? this.createdAt,
      pending: pending ?? this.pending,
      reactionSummary: clearReactionSummary
          ? null
          : (reactionSummary ?? this.reactionSummary),
    );
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    JinyeReactionSummary? summary;
    final rawSummary = json['reaction_summary'];
    if (rawSummary is Map) {
      summary = JinyeReactionSummary.fromJson(
        Map<String, dynamic>.from(rawSummary),
      );
    }
    return ChatMessage(
      id: json['id']?.toString() ?? '',
      channel: json['channel']?.toString() ?? 'public',
      userId: json['user_id']?.toString() ?? '',
      username: json['username']?.toString(),
      displayName: json['display_name']?.toString(),
      avatarUrl: json['avatar_url']?.toString(),
      isVerifier: json['is_verifier'] == true,
      isSponsor: json['is_sponsor'] == true,
      sponsorTier: json['sponsor_tier']?.toString(),
      displayedRoleBadge: json['displayed_role_badge']?.toString(),
      kind: ChatMessageKind.fromWire(json['kind']?.toString()),
      body: json['body']?.toString(),
      stickerId: json['sticker_id']?.toString(),
      audioUrl: json['audio_url']?.toString(),
      durationMs: _asInt(json['duration_ms']),
      replyToId: json['reply_to_id']?.toString(),
      replySnippet: json['reply_snippet']?.toString(),
      replyUsername: json['reply_username']?.toString(),
      editedAt: json['edited_at']?.toString(),
      deletedAt: json['deleted_at']?.toString(),
      createdAt: json['created_at']?.toString() ?? '',
      reactionSummary: summary,
    );
  }

  static int? _asInt(Object? raw) {
    if (raw is int) return raw;
    if (raw is num) return raw.toInt();
    if (raw is String) return int.tryParse(raw);
    return null;
  }
}

class ChatMessagePage {
  const ChatMessagePage({
    required this.items,
    required this.hasMore,
    this.hasMoreNewer,
  });

  final List<ChatMessage> items;
  final bool hasMore;
  /// Hanya diisi saat list `around_id`.
  final bool? hasMoreNewer;
}

/// Hit pencarian chat (wire search, bukan bubble penuh).
class ChatSearchHit {
  const ChatSearchHit({
    required this.id,
    required this.createdAt,
    required this.bodySnippet,
    required this.userId,
    this.username,
    this.displayName,
    this.avatarUrl,
  });

  final String id;
  final String createdAt;
  final String bodySnippet;
  final String userId;
  final String? username;
  final String? displayName;
  final String? avatarUrl;

  factory ChatSearchHit.fromJson(Map<String, dynamic> json) {
    return ChatSearchHit(
      id: json['id']?.toString() ?? '',
      createdAt: json['created_at']?.toString() ?? '',
      bodySnippet: json['body_snippet']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      username: json['username']?.toString(),
      displayName: json['display_name']?.toString(),
      avatarUrl: json['avatar_url']?.toString(),
    );
  }
}

class ChatSearchPage {
  const ChatSearchPage({
    required this.items,
    required this.hasMore,
    this.nextCursor,
  });

  final List<ChatSearchHit> items;
  final bool hasMore;
  final String? nextCursor;
}

/// Satu versi lama pesan teks (riwayat suntingan, GET .../revisions).
class ChatMessageRevision {
  const ChatMessageRevision({
    required this.id,
    required this.body,
    required this.createdAt,
  });

  final String id;
  final String body;
  final String? createdAt;

  factory ChatMessageRevision.fromJson(Map<String, dynamic> json) {
    return ChatMessageRevision(
      id: json['id']?.toString() ?? '',
      body: json['body']?.toString() ?? '',
      createdAt: json['created_at']?.toString(),
    );
  }
}

class ChatCapabilities {
  const ChatCapabilities({required this.voiceRoomEnabled});

  final bool voiceRoomEnabled;

  factory ChatCapabilities.fromJson(Map<String, dynamic> json) {
    return ChatCapabilities(
      voiceRoomEnabled: json['voice_room_enabled'] == true,
    );
  }
}

class ChatFailure implements Exception {
  const ChatFailure(this.message, {this.errorCode});

  final String message;
  final String? errorCode;

  @override
  String toString() => message;
}

bool isChatPingMessage(ChatMessage message) =>
    message.kind == ChatMessageKind.system &&
    (message.body ?? '').trim() == kChatPingBody;

class ChatPingStatus {
  const ChatPingStatus({
    required this.cooldownSeconds,
    this.availableAt,
    this.lastPingAt,
  });

  final String? availableAt;
  final int cooldownSeconds;
  final String? lastPingAt;

  factory ChatPingStatus.fromJson(Map<String, dynamic> json) {
    return ChatPingStatus(
      availableAt: json['available_at']?.toString(),
      cooldownSeconds: (json['cooldown_seconds'] as num?)?.toInt() ?? 300,
      lastPingAt: json['last_ping_at']?.toString(),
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
