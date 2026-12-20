class BekesahCard {
  const BekesahCard({
    required this.id,
    required this.userId,
    required this.username,
    required this.displayName,
    required this.avatarUrl,
    required this.bodyMarkdown,
    required this.lat,
    required this.lng,
    required this.locationLabel,
    required this.commentCount,
    required this.repostCount,
    required this.reactionCount,
    required this.repostOfId,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final String username;
  final String displayName;
  final String? avatarUrl;
  final String bodyMarkdown;
  final double? lat;
  final double? lng;
  final String? locationLabel;
  final int commentCount;
  final int repostCount;
  final int reactionCount;

  /// null = post asli. Isi = repost polos.
  final String? repostOfId;
  final DateTime createdAt;
  final DateTime? updatedAt;

  bool get hasLocation => lat != null && lng != null;

  bool get isRepost => repostOfId != null && repostOfId!.isNotEmpty;

  factory BekesahCard.fromJson(Map<String, dynamic> json) {
    return BekesahCard(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      displayName: json['display_name']?.toString() ?? '',
      avatarUrl: _nullableString(json['avatar_url']),
      bodyMarkdown: json['body_markdown']?.toString() ?? '',
      lat: _asDouble(json['lat']),
      lng: _asDouble(json['lng']),
      locationLabel: _nullableString(json['location_label']),
      commentCount: _asInt(json['comment_count']),
      repostCount: _asInt(json['repost_count']),
      reactionCount: _asInt(json['reaction_count']),
      repostOfId: _nullableString(json['repost_of_id']),
      createdAt: _asDate(json['created_at']),
      updatedAt: json['updated_at'] == null
          ? null
          : _asDate(json['updated_at']),
    );
  }
}

const bekesahCommentMax = 500;

class BekesahComment {
  const BekesahComment({
    required this.id,
    required this.bekesahId,
    required this.userId,
    required this.username,
    required this.displayName,
    required this.avatarUrl,
    required this.body,
    required this.createdAt,
  });

  final String id;
  final String bekesahId;
  final String userId;
  final String username;
  final String displayName;
  final String? avatarUrl;
  final String body;
  final DateTime createdAt;

  factory BekesahComment.fromJson(Map<String, dynamic> json) {
    return BekesahComment(
      id: json['id']?.toString() ?? '',
      bekesahId: json['bekesah_id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      displayName: json['display_name']?.toString() ?? '',
      avatarUrl: _nullableString(json['avatar_url']),
      body: json['body']?.toString() ?? '',
      createdAt: _asDate(json['created_at']),
    );
  }
}

class BekesahCommentPage {
  const BekesahCommentPage({
    required this.items,
    required this.nextCursor,
    required this.hasMore,
  });

  final List<BekesahComment> items;
  final String? nextCursor;
  final bool hasMore;
}

class BekesahPage {
  const BekesahPage({
    required this.items,
    required this.nextCursor,
    required this.hasMore,
  });

  final List<BekesahCard> items;
  final String? nextCursor;
  final bool hasMore;
}

class BekesahFailure implements Exception {
  const BekesahFailure(this.message, {this.errorCode});

  final String message;
  final String? errorCode;

  @override
  String toString() => message;
}

String? _nullableString(Object? value) {
  final text = value?.toString().trim();
  if (text == null || text.isEmpty) return null;
  return text;
}

double? _asDouble(Object? value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}

int _asInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

DateTime _asDate(Object? value) {
  return DateTime.tryParse(value?.toString() ?? '') ??
      DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
}
