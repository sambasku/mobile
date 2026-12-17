import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/activity/domain/entities/feed_activity_item.dart';
import 'package:sambasku_mobile/features/activity/domain/feed_opens_comments.dart';

FeedActivityItem item({
  required FeedActivityKind kind,
  String body = '',
}) => FeedActivityItem(
      id: '1',
      kind: kind,
      createdAt: DateTime.now().toUtc().toIso8601String(),
      body: body,
    );

void main() {
  test('kind comment membuka sheet', () {
    expect(feedItemOpensComments(item(kind: FeedActivityKind.comment)), isTrue);
  });

  test('copy Mengomentari / Membalas Jinye / Menyapa membuka sheet', () {
    expect(
      feedItemOpensComments(
        item(kind: FeedActivityKind.usaha, body: 'Mengomentari usaha'),
      ),
      isTrue,
    );
    expect(
      feedItemOpensComments(
        item(kind: FeedActivityKind.jinye, body: 'Membalas Jinye'),
      ),
      isTrue,
    );
    expect(
      feedItemOpensComments(
        item(kind: FeedActivityKind.welcome, body: 'Menyapa warga baru'),
      ),
      isTrue,
    );
  });

  test('publikasi / bukan komentar tidak membuka sheet', () {
    expect(
      feedItemOpensComments(
        item(kind: FeedActivityKind.usaha, body: 'Menambahkan usaha'),
      ),
      isFalse,
    );
    expect(
      feedItemOpensComments(item(kind: FeedActivityKind.word, body: '"lemma"')),
      isFalse,
    );
  });
}
