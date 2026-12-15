import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/jinye/domain/jinye_models.dart';
import 'package:sambasku_mobile/features/jinye/presentation/utils/jinye_circle_playlist.dart';

JinyeCircleSlide _slide(String id, {required bool seen}) {
  return JinyeCircleSlide(
    jinyeId: id,
    createdAt: DateTime.utc(2026, 6, 1),
    seen: seen,
  );
}

void main() {
  test('satu ring memutar slide lama ke baru, mulai dari yang belum dilihat', () {
    final own = JinyeCircleMe(
      userId: 'me',
      username: 'aji',
      displayName: 'Aji',
      avatarUrl: null,
      jinyeId: 'baru',
      createdAt: DateTime.utc(2026, 6, 2),
      thumbUrl: null,
      seen: true,
      slides: [_slide('lama', seen: true), _slide('baru', seen: false)],
    );
    final other = JinyeCircleItem(
      userId: 'dia',
      username: 'siti',
      displayName: 'Siti',
      avatarUrl: null,
      jinyeId: 'd2',
      createdAt: DateTime.utc(2026, 6, 2),
      thumbUrl: null,
      seen: false,
      slides: [_slide('d1', seen: false), _slide('d2', seen: false)],
    );

    final playlist = buildJinyeCirclePlaylist(
      own: own,
      others: [other],
      ownFallbackName: 'Jinye',
      localSeen: const {},
    );

    expect(playlist.map((e) => e.jinyeId).toList(), ['lama', 'baru', 'd1', 'd2']);
    expect(jinyeCircleOpenIndex(playlist, 'me'), 1);
    expect(jinyeCircleOpenIndex(playlist, 'dia'), 2);
    expect(jinyeCircleRingSeen(own.slides, const {}), isFalse);
    expect(jinyeCircleRingSeen(own.slides, const {'baru'}), isTrue);
  });
}
