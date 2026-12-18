import '../../../l10n/app_localizations.dart';
import '../data/activity_feed_repository.dart';
import '../domain/home_feed_chip.dart';

/// Label chip kategori feed beranda. Domain hanya menyimpan nilai wire.
String feedCategoryLabel(AppLocalizations l10n, FeedCategory category) =>
    switch (category) {
      FeedCategory.all => l10n.feedCategoryAll,
      FeedCategory.forYou => l10n.feedCategoryForYou,
      FeedCategory.correction => l10n.feedCategoryCorrection,
      FeedCategory.explore => l10n.feedCategoryExplore,
      FeedCategory.jinye => l10n.feedCategoryJinye,
      FeedCategory.announcement => l10n.feedCategoryAnnouncement,
      FeedCategory.joined => l10n.feedCategoryJoined,
    };

String homeFeedChipLabel(AppLocalizations l10n, HomeFeedChip chip) =>
    switch (chip) {
      HomeFeedChip.all => l10n.feedCategoryAll,
      HomeFeedChip.forYou => l10n.feedCategoryForYou,
      HomeFeedChip.hashtagTrending => l10n.feedCategoryTrending,
      HomeFeedChip.bekesah => l10n.feedKindBekesah,
      HomeFeedChip.announcement => l10n.feedCategoryAnnouncement,
    };

/// Alasan item Rekomendasi (#472) sebagai pengganti nama aktor. Null = bukan
/// item trending (`new` tetap tampil dengan aktor pembuatnya).
String? feedReasonLabel(AppLocalizations l10n, String? reason) =>
    switch (reason) {
      'trending_viewed' => l10n.feedReasonViewed,
      'trending_commented' => l10n.feedReasonCommented,
      'trending_searched' => l10n.feedReasonSearched,
      'trending_going' => l10n.feedReasonGoing,
      'trending_reacted' => l10n.feedReasonReacted,
      // Alasan trending baru dari server yang belum dikenal app versi ini.
      final r? when r.startsWith('trending_') => l10n.feedReasonGeneric,
      _ => null,
    };
