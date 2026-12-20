/// Chip filter hub pencarian (#518).
enum SearchHubChip {
  all,
  hashtag,
  user,
  word,
  content,
  explore,
}

extension SearchHubChipApi on SearchHubChip {
  /// Nilai `kinds` query API. Null = semua (omit / kirim lengkap).
  String? get apiKinds {
    switch (this) {
      case SearchHubChip.all:
        return 'hashtag,user,word,content,explore';
      case SearchHubChip.hashtag:
        return 'hashtag';
      case SearchHubChip.user:
        return 'user';
      case SearchHubChip.word:
        return 'word';
      case SearchHubChip.content:
        return 'content';
      case SearchHubChip.explore:
        return 'explore';
    }
  }
}

/// Strip `#` opsional di depan query hub.
String normalizeHubQuery(String raw) {
  var q = raw.trim();
  if (q.startsWith('#')) {
    q = q.substring(1).trim();
  }
  return q;
}

class TrendingHashtag {
  const TrendingHashtag({
    required this.tag,
    required this.recentAuthors,
  });

  final String tag;
  final int recentAuthors;
}

sealed class HubSearchItem {
  const HubSearchItem({required this.id});

  final String id;
  String get kind;
}

class HubSearchHashtag extends HubSearchItem {
  const HubSearchHashtag({required super.id, required this.tag});

  final String tag;

  @override
  String get kind => 'hashtag';
}

class HubSearchUser extends HubSearchItem {
  const HubSearchUser({
    required super.id,
    required this.username,
    required this.displayName,
    this.avatarUrl,
  });

  final String username;
  final String displayName;
  final String? avatarUrl;

  @override
  String get kind => 'user';
}

class HubSearchWord extends HubSearchItem {
  const HubSearchWord({required super.id, required this.lemma});

  final String lemma;

  @override
  String get kind => 'word';
}

class HubSearchContent extends HubSearchItem {
  const HubSearchContent({
    required super.id,
    required this.sourceKind,
    required this.preview,
    required this.createdAt,
  });

  final String sourceKind;
  final String preview;
  final DateTime createdAt;

  @override
  String get kind => 'content';
}

class HubSearchExplore extends HubSearchItem {
  const HubSearchExplore({
    required super.id,
    required this.sourceKind,
    required this.preview,
    required this.createdAt,
    this.slug,
  });

  final String sourceKind;
  final String preview;
  final String? slug;
  final DateTime createdAt;

  @override
  String get kind => 'explore';
}
