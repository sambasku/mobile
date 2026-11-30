import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/jinye/domain/jinye_models.dart';

void main() {
  test('JinyeItem.fromJson parse field lencana peran', () {
    final item = JinyeItem.fromJson({
      'id': 'j1',
      'user_id': 'u1',
      'body': 'halo',
      'status': 'published',
      'created_at': '2026-11-17T14:02:00.000Z',
      'username': 'rani',
      'display_name': 'Rani',
      'avatar_url': null,
      'is_verifier': true,
      'is_sponsor': true,
      'sponsor_tier': 'emas',
      'displayed_role_badge': 'sponsor',
      'comment_count': 0,
      'repost_count': 0,
      'images': [],
      'is_edited': false,
      'is_pinned': false,
      'lemma_links': [],
    });

    expect(item.isVerifier, isTrue);
    expect(item.isSponsor, isTrue);
    expect(item.sponsorTier, 'emas');
    expect(item.displayedRoleBadge, 'sponsor');
  });

  test('JinyeComment.fromJson parse field lencana peran', () {
    final comment = JinyeComment.fromJson({
      'id': 'c1',
      'jinye_id': 'j1',
      'body': 'komen',
      'created_at': '2026-11-17T14:02:00.000Z',
      'user_id': 'u2',
      'username': 'budi',
      'display_name': 'Budi',
      'is_verifier': false,
      'is_sponsor': true,
      'sponsor_tier': 'perak',
      'displayed_role_badge': null,
      'status': 'published',
      'is_edited': false,
      'images': [],
      'replies': [],
      'upvotes': 0,
      'downvotes': 0,
    });

    expect(comment.isVerifier, isFalse);
    expect(comment.isSponsor, isTrue);
    expect(comment.sponsorTier, 'perak');
    expect(comment.displayedRoleBadge, isNull);
  });

  test('JinyeItem.fromJson tanpa field peran → default false/null', () {
    final item = JinyeItem.fromJson({
      'id': 'j2',
      'user_id': 'u3',
      'body': 'hai',
      'status': 'published',
      'created_at': '2026-11-17T14:02:00.000Z',
    });
    expect(item.isVerifier, isFalse);
    expect(item.isSponsor, isFalse);
    expect(item.sponsorTier, isNull);
    expect(item.displayedRoleBadge, isNull);
  });
}
