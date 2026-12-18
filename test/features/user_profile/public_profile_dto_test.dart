import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/user_profile/data/models/public_profile_dto.dart';

void main() {
  Map<String, dynamic> loadFixture(String name) {
    final file = File('test/fixtures/json/users/$name');
    return jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  }

  test('get-public-profile.200.json → PublicProfileDto', () {
    final json = loadFixture('get-public-profile.200.json');
    final dto = PublicProfileDto.fromJson(json['data'] as Map<String, dynamic>);

    expect(dto.username, 'budi');
    expect(dto.role, 'reviewer');
    expect(dto.isVerifier, isTrue);
    expect(dto.joinedAt, '2026-08-01T00:00:00.000Z');
    expect(dto.stats.contributionsApproved, 12);
    expect(dto.stats.wordsApproved, 4);
    expect(dto.stats.correctionsApproved, 8);
    expect(dto.stats.verificationsDone, 34);
    expect(dto.isFollowing, isFalse);
    expect(dto.followersCount, 0);
    expect(dto.followingCount, 0);
    expect(dto.notifyBekesah, isNull);
  });

  test('follow fields on public profile wire', () {
    final dto = PublicProfileDto.fromJson({
      'username': 'budi',
      'role': 'reviewer',
      'joined_at': '2026-08-01T00:00:00.000Z',
      'stats': {
        'contributions_approved': 0,
        'words_approved': 0,
        'corrections_approved': 0,
        'verifications_done': 0,
        'comments_published': 0,
      },
      'is_following': true,
      'followers_count': 2,
      'following_count': 5,
      'notify_bekesah': true,
    });

    expect(dto.isFollowing, isTrue);
    expect(dto.followersCount, 2);
    expect(dto.followingCount, 5);
    expect(dto.notifyBekesah, isTrue);
  });

  test('get-public-profile.404.json → USER_NOT_FOUND', () {
    final json = loadFixture('get-public-profile.404.json');

    expect(json['success'], isFalse);
    expect(json['error_code'], 'USER_NOT_FOUND');
  });
}
