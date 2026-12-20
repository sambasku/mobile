/// Item timeline hashtag dari `GET /api/v1/hashtags/:tag/timeline`.
class HashtagTimelineItem {
  const HashtagTimelineItem({
    required this.kind,
    required this.id,
    required this.createdAt,
    required this.authorId,
    required this.authorUsername,
    required this.authorDisplayName,
    this.authorAvatarUrl,
  });

  final String kind;
  final String id;
  final DateTime createdAt;
  final String authorId;
  final String authorUsername;
  final String authorDisplayName;
  final String? authorAvatarUrl;
}

class HashtagTimelineResult {
  const HashtagTimelineResult({
    required this.tag,
    required this.items,
    this.nextCursor,
  });

  final String tag;
  final List<HashtagTimelineItem> items;
  final String? nextCursor;
}
