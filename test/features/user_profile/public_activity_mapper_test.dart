import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/activity/domain/entities/feed_activity_item.dart';
import 'package:sambasku_mobile/features/user_profile/domain/entities/public_profile.dart';
import 'package:sambasku_mobile/features/user_profile/domain/public_activity_mapper.dart';

void main() {
  const profile = PublicProfile(
    username: 'budi',
    displayName: 'Budi',
    role: 'contributor',
    isVerifier: false,
    joinedAt: '2026-08-01T00:00:00.000Z',
    contributionsApproved: 1,
    wordsApproved: 1,
    correctionsApproved: 0,
    verificationsDone: 2,
    commentsPublished: 3,
    bio: null,
    avatarUrl: null,
  );

  var seq = 0;
  PublicActivityItem item(
    String kind, {
    String? wordId,
    String? targetType,
    String? lemma = 'kumis',
  }) =>
      PublicActivityItem(
        id: '01ACT${(seq++).toString().padLeft(20, '0')}',
        kind: kind,
        occurredAt: '2026-09-30T10:00:00.000Z',
        summary: 'ringkasan',
        wordId: wordId,
        targetType: targetType,
        lemma: lemma,
      );

  test('kind dipetakan ke enum feed terdekat', () {
    expect(
      mapPublicActivityToFeed(item('contribution'), profile).kind,
      FeedActivityKind.word,
    );
    expect(
      mapPublicActivityToFeed(item('comment'), profile).kind,
      FeedActivityKind.comment,
    );
    // #99: verification sekarang kind sendiri (check), bukan vote
    expect(
      mapPublicActivityToFeed(item('verification'), profile).kind,
      FeedActivityKind.verification,
    );
    expect(
      mapPublicActivityToFeed(item('vote'), profile).kind,
      FeedActivityKind.vote,
    );
    expect(
      mapPublicActivityToFeed(item('jinye'), profile).kind,
      FeedActivityKind.jinye,
    );
    expect(
      mapPublicActivityToFeed(item('avatar_update'), profile).kind,
      FeedActivityKind.avatarUpdate,
    );
    final tujuman = mapPublicActivityToFeed(
      item(
        'contribution',
        wordId: '01TUJUMANEVENT00000000001',
        targetType: 'tujuman',
      ),
      profile,
    );
    expect(tujuman.kind, FeedActivityKind.tujuman);
    expect(tujuman.target?.type, 'tujuman');
    expect(tujuman.target?.id, '01TUJUMANEVENT00000000001');
  });

  test('PublicActivityItem.isOwnerOnly mendeteksi visibilitas owner_only', () {
    const pub = PublicActivityItem(
      id: '01ACTAV00000000000000001',
      kind: 'avatar_update',
      occurredAt: '2026-09-30T10:00:00.000Z',
      summary: 'Mengubah foto profil',
    );
    const priv = PublicActivityItem(
      id: '01ACTAV00000000000000002',
      kind: 'avatar_update',
      occurredAt: '2026-09-30T10:00:00.000Z',
      summary: 'Mengubah foto profil',
      visibility: 'owner_only',
    );
    expect(pub.isOwnerOnly, isFalse);
    expect(priv.isOwnerOnly, isTrue);
  });

  test('vote downvote: arah dibaca dari akhiran body feed tile', () {
    final down = mapPublicActivityToFeed(
      PublicActivityItem(
        id: '01ACTVOTE0000000000000001',
        kind: 'vote',
        occurredAt: '2026-09-30T10:00:00.000Z',
        summary: '"kumis" perlu dicek ulang',
        wordId: 'w1',
        lemma: 'kumis',
      ),
      profile,
    );
    expect(down.kind, FeedActivityKind.vote);
    expect(down.body, '"kumis" perlu dicek ulang');

    final up = mapPublicActivityToFeed(
      PublicActivityItem(
        id: '01ACTVOTE0000000000000002',
        kind: 'vote',
        occurredAt: '2026-09-30T10:00:00.000Z',
        summary: '"kumis" sudah pas',
        wordId: 'w1',
        lemma: 'kumis',
      ),
      profile,
    );
    expect(up.body, '"kumis" sudah pas');
  });

  test('target word terisi dari wordId, aktor dari profil', () {
    final mapped = mapPublicActivityToFeed(
      item('contribution', wordId: 'w1'),
      profile,
    );
    expect(mapped.target?.type, 'word');
    expect(mapped.target?.id, 'w1');
    expect(mapped.actor?.username, 'budi');
    expect(mapped.actor?.displayName, 'Budi');
    expect(mapped.body, 'ringkasan');
    expect(mapped.createdAt, '2026-09-30T10:00:00.000Z');

    final noTarget = mapPublicActivityToFeed(item('comment'), profile);
    expect(noTarget.target, isNull);
  });

  test('kind jinye: wordId = id Jinye, target.type jinye', () {
    final mapped = mapPublicActivityToFeed(
      item('jinye', wordId: '01JINYE00000000000000001'),
      profile,
    );
    expect(mapped.kind, FeedActivityKind.jinye);
    expect(mapped.target?.type, 'jinye');
    expect(mapped.target?.id, '01JINYE00000000000000001');
  });

  test('komen wisata profil: kind comment + target_type place + slug', () {
    final mapped = mapPublicActivityToFeed(
      PublicActivityItem(
        id: '01ACTPLACECOMMENT00001',
        kind: 'comment',
        occurredAt: '2026-09-30T10:00:00.000Z',
        summary: 'Pemandangannya bagus.',
        wordId: 'pulau-tikus',
        targetType: 'place',
        lemma: null,
      ),
      profile,
    );
    expect(mapped.target?.type, 'place');
    expect(mapped.target?.id, 'pulau-tikus');
  });

  test('terbit acara profil: target_type event + slug', () {
    final mapped = mapPublicActivityToFeed(
      PublicActivityItem(
        id: '01ACTEVENTPUB00000001',
        kind: 'contribution',
        occurredAt: '2026-09-30T10:00:00.000Z',
        summary: 'Menambahkan acara',
        wordId: 'festival-sambas-2026',
        targetType: 'event',
        lemma: null,
      ),
      profile,
    );
    expect(mapped.target?.type, 'event');
    expect(mapped.target?.id, 'festival-sambas-2026');
  });

  test('komen Jinye profil: kind comment + target_type jinye', () {
    final mapped = mapPublicActivityToFeed(
      PublicActivityItem(
        id: '01ACTJINYECOMMENT000001',
        kind: 'comment',
        occurredAt: '2026-09-30T10:00:00.000Z',
        summary: 'wah menarik',
        wordId: '01JINYE00000000000000099',
        targetType: 'jinye',
        lemma: null,
      ),
      profile,
    );
    expect(mapped.kind, FeedActivityKind.comment);
    expect(mapped.target?.type, 'jinye');
    expect(mapped.target?.id, '01JINYE00000000000000099');
  });
}
