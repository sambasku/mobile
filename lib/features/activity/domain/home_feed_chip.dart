import '../data/activity_feed_repository.dart';

/// Chip strip beranda: Semua / Rekomendasi / Trending / Bekesah / Pengumuman.
///
/// Trending = hashtag (`GET /hashtags/trending`), bukan `FeedCategory`.
/// Bekesah = feed mengikuti (`bekesahFeedProvider`), bukan `FeedCategory`.
enum HomeFeedChip {
  all,
  forYou,
  hashtagTrending,
  bekesah,
  announcement;

  /// Urutan tampil di strip (kiri → kanan).
  static const List<HomeFeedChip> homeStrip = [
    HomeFeedChip.all,
    HomeFeedChip.forYou,
    HomeFeedChip.hashtagTrending,
    HomeFeedChip.bekesah,
    HomeFeedChip.announcement,
  ];

  /// Null = panel khusus (hashtag / Bekesah), bukan activity feed.
  FeedCategory? get activityCategory => switch (this) {
    HomeFeedChip.all => FeedCategory.all,
    HomeFeedChip.forYou => FeedCategory.forYou,
    HomeFeedChip.announcement => FeedCategory.announcement,
    HomeFeedChip.hashtagTrending => null,
    HomeFeedChip.bekesah => null,
  };

  bool get isHashtagPanel => this == HomeFeedChip.hashtagTrending;

  bool get isBekesahPanel => this == HomeFeedChip.bekesah;

  /// Nilai analytics `feed_filter.category`.
  String get analyticsKey => switch (this) {
    HomeFeedChip.all => 'all',
    HomeFeedChip.forYou => 'foryou',
    HomeFeedChip.hashtagTrending => 'hashtag_trending',
    HomeFeedChip.bekesah => 'bekesah',
    HomeFeedChip.announcement => 'announcement',
  };
}
