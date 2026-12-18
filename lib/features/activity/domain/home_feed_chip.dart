import '../data/activity_feed_repository.dart';

/// Chip strip beranda Phase 1: Semua / Rekomendasi / Trending / Pengumuman.
///
/// Trending = hashtag (`GET /hashtags/trending`), bukan `FeedCategory`.
enum HomeFeedChip {
  all,
  forYou,
  hashtagTrending,
  announcement;

  /// Urutan tampil di strip (kiri → kanan).
  static const List<HomeFeedChip> homeStrip = [
    HomeFeedChip.all,
    HomeFeedChip.forYou,
    HomeFeedChip.hashtagTrending,
    HomeFeedChip.announcement,
  ];

  /// Null = panel hashtag, bukan activity feed.
  FeedCategory? get activityCategory => switch (this) {
    HomeFeedChip.all => FeedCategory.all,
    HomeFeedChip.forYou => FeedCategory.forYou,
    HomeFeedChip.announcement => FeedCategory.announcement,
    HomeFeedChip.hashtagTrending => null,
  };

  /// Nilai analytics `feed_filter.category`.
  String get analyticsKey => switch (this) {
    HomeFeedChip.all => 'all',
    HomeFeedChip.forYou => 'foryou',
    HomeFeedChip.hashtagTrending => 'hashtag_trending',
    HomeFeedChip.announcement => 'announcement',
  };
}
