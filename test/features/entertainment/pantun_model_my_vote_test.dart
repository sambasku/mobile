import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/entertainment/domain/pantun_models.dart';
import 'package:sambasku_mobile/features/jinye/domain/jinye_models.dart';

// Pantun memakai reactionSummary (bukan myVote +/-) sejak migrate ke react.
Pantun _pantun({PantunReactionSummary? reactionSummary}) => Pantun(
  id: 'p1',
  userId: 'u1',
  username: null,
  displayName: null,
  avatarUrl: null,
  parentId: null,
  language: 'id',
  themeId: null,
  rhymeScheme: 'ABAB',
  lines: const ['a', 'b', 'c', 'd'],
  status: 'published',
  createdAt: DateTime(2026, 11, 1),
  updatedAt: null,
  reactionSummary: reactionSummary,
);

void main() {
  test('copyWith reactionSummary mengganti ringkasan', () {
    final withLove = _pantun(
      reactionSummary: const JinyeReactionSummary(
        countsByKind: {'love': 1},
        total: 1,
        myKind: 'love',
      ),
    );
    final cleared = withLove.copyWith(
      reactionSummary: const JinyeReactionSummary(
        countsByKind: {},
        total: 0,
      ),
    );
    expect(cleared.reactionSummary?.total, 0);
    expect(cleared.reactionSummary?.myKind, isNull);
  });

  test('copyWith tanpa reactionSummary mempertahankan ringkasan lama', () {
    final withLove = _pantun(
      reactionSummary: const JinyeReactionSummary(
        countsByKind: {'love': 2},
        total: 2,
        myKind: 'love',
      ),
    );
    expect(withLove.copyWith(isEdited: true).reactionSummary?.myKind, 'love');
    expect(withLove.copyWith(isEdited: true).reactionSummary?.total, 2);
  });

  test('copyWith reactionSummary baru mengganti myKind', () {
    final sad = _pantun(
      reactionSummary: const JinyeReactionSummary(
        countsByKind: {'sad': 1},
        total: 1,
        myKind: 'sad',
      ),
    );
    final love = sad.copyWith(
      reactionSummary: const JinyeReactionSummary(
        countsByKind: {'love': 1},
        total: 1,
        myKind: 'love',
      ),
    );
    expect(love.reactionSummary?.myKind, 'love');
  });
}
