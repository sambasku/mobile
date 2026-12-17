import '../../activity/domain/entities/feed_activity_item.dart';
import 'entities/public_profile.dart';

/// Memetakan aktivitas publik ke item feed untuk ditampilkan di tile.
///
/// Dipakai [ProfileActivityList] dan dites di
/// test/features/user_profile/public_activity_mapper_test.dart.
FeedActivityItem mapPublicActivityToFeed(
  PublicActivityItem item,
  PublicProfile profile,
) {
  final kind = item.targetType == 'tujuman'
      ? FeedActivityKind.tujuman
      : switch (item.kind) {
          'comment' => FeedActivityKind.comment,
          'vote' => FeedActivityKind.vote,
          // #99: kategori verification profil = event word_verified - check, bukan panah vote
          'verification' => FeedActivityKind.verification,
          'jinye' => FeedActivityKind.jinye,
          'avatar_update' => FeedActivityKind.avatarUpdate,
          // 'correction' (filter Perbaikan profil, #193) & 'contribution':
          // tile feed menilai kind granular dari summary - cukup fallback word.
          _ => FeedActivityKind.word,
        };
  // kind=jinye: word_id = id Jinye. Komen Jinye wire kind=comment + target_type=jinye.
  final targetType =
      item.targetType ?? (item.kind == 'jinye' ? 'jinye' : 'word');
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
            type: targetType,
            id: item.wordId!,
            mode: (item.mode == 'daily' || item.mode == 'practice')
                ? item.mode
                : null,
          ),
  );
}
