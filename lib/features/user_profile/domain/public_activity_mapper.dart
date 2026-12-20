import '../../activity/domain/entities/feed_activity_item.dart';
import 'entities/public_profile.dart';

FeedActivityKind _sosialFeedKind(String? targetType, String wireKind) {
  if (targetType == 'bekesah') return FeedActivityKind.bekesah;
  if (targetType == 'jinye' || wireKind == 'jinye') {
    return FeedActivityKind.jinye;
  }
  if (targetType == 'discussion') return FeedActivityKind.discussion;
  if (wireKind == 'comment' || targetType == 'word') {
    return FeedActivityKind.comment;
  }
  return FeedActivityKind.comment;
}

FeedActivityKind _kamusFeedKind(String? targetType, String wireKind) {
  if (wireKind == 'comment') return FeedActivityKind.comment;
  if (wireKind == 'verification') return FeedActivityKind.verification;
  return FeedActivityKind.word;
}

FeedActivityKind _exploreFeedKind(String? targetType) {
  return switch (targetType) {
    'jinye' => FeedActivityKind.jinye,
    'discussion' || 'pantun' => FeedActivityKind.discussion,
    _ => FeedActivityKind.word,
  };
}

/// Memetakan aktivitas publik ke item feed untuk ditampilkan di tile.
///
/// Dipakai [ProfileActivityList] dan dites di
/// test/features/user_profile/public_activity_mapper_test.dart.
FeedActivityItem mapPublicActivityToFeed(
  PublicActivityItem item,
  PublicProfile profile,
) {
  final targetType = item.targetType;
  final kind = item.targetType == 'tujuman'
      ? FeedActivityKind.tujuman
      : targetType == 'bekesah'
      ? FeedActivityKind.bekesah
      : switch (item.kind) {
          'comment' => FeedActivityKind.comment,
          'vote' => FeedActivityKind.vote,
          'verification' => FeedActivityKind.verification,
          'jinye' => FeedActivityKind.jinye,
          'avatar_update' => FeedActivityKind.avatarUpdate,
          'bekesah' || 'sosial' => FeedActivityKind.bekesah,
          'sosial' => _sosialFeedKind(targetType, item.kind),
          'kamus' || 'contribution' || 'correction' => _kamusFeedKind(
            targetType,
            item.kind,
          ),
          'explore' => _exploreFeedKind(targetType),
          _ => FeedActivityKind.word,
        };
  final resolvedTargetType =
      targetType ?? (item.kind == 'jinye' ? 'jinye' : 'word');
  return FeedActivityItem(
    id: item.id,
    kind: kind,
    createdAt: item.occurredAt,
    body: item.summary,
    previewImageUrl: item.previewImageUrl,
    actor: FeedActivityActor(
      username: profile.username,
      displayName: profile.displayName,
      avatarUrl: profile.avatarUrl,
      isVerifier: profile.isVerifier,
      isSponsor: profile.isSponsor,
      sponsorTier: profile.sponsorTier,
      displayedRoleBadge: profile.displayedRoleBadge,
    ),
    target: item.wordId == null
        ? null
        : FeedActivityTarget(
            type: resolvedTargetType,
            id: item.wordId!,
            mode: (item.mode == 'daily' || item.mode == 'practice')
                ? item.mode
                : null,
          ),
  );
}
