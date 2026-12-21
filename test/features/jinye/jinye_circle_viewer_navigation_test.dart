import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/auth/presentation/models/auth_status_state.dart';
import 'package:sambasku_mobile/features/auth/presentation/providers/auth_status_providers.dart';
import 'package:sambasku_mobile/features/jinye/data/jinye_providers.dart';
import 'package:sambasku_mobile/features/jinye/domain/jinye_models.dart';
import 'package:sambasku_mobile/features/jinye/presentation/pages/jinye_circle_viewer_page.dart';

import '../../helpers/l10n_delegates.dart';

const _ownerId = 'owner-nav';

JinyeItem _textJinye({required String id, required String body}) => JinyeItem(
      id: id,
      userId: _ownerId,
      body: body,
      status: 'published',
      createdAt: DateTime.utc(2026, 6, 1),
      username: 'owner',
      displayName: 'Owner',
    );

JinyeItem _multiPhotoJinye(String id) => JinyeItem(
      id: id,
      userId: _ownerId,
      body: '',
      status: 'published',
      createdAt: DateTime.utc(2026, 6, 1),
      username: 'owner',
      displayName: 'Owner',
      images: const [
        JinyeImage(
          publicUrl: 'https://example.com/photo-a.jpg',
          status: 'published',
        ),
        JinyeImage(
          publicUrl: 'https://example.com/photo-b.jpg',
          status: 'published',
        ),
        JinyeImage(
          publicUrl: 'https://example.com/photo-c.jpg',
          status: 'published',
        ),
      ],
    );

class _AuthOwner extends AuthStatusNotifier {
  @override
  Future<AuthStatusState> build() async => const AuthStatusState(
        isAuth: true,
        userId: _ownerId,
        username: 'owner',
      );
}

Future<void> _pumpViewer(
  WidgetTester tester, {
  required List<JinyeCircleViewerEntry> entries,
  int initialIndex = 0,
  required Map<String, JinyeItem> detailsById,
}) async {
  final container = ProviderContainer(
    overrides: [
      authStatusProvider.overrideWith(_AuthOwner.new),
      for (final e in entries)
        jinyeDetailProvider(e.jinyeId).overrideWith(
          (ref) async => detailsById[e.jinyeId]!,
        ),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        localizationsDelegates: appLocalizationDelegates,
        supportedLocales: appTestSupportedLocales,
        locale: appTestLocale,
        home: FTheme(
          data: foruiPalettes['zinc']!.light.touch,
          child: JinyeCircleViewerPage(
            args: JinyeCircleViewerArgs(
              entries: entries,
              initialIndex: initialIndex,
              authUserId: _ownerId,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pumpAndSettle(const Duration(milliseconds: 16));
}

void main() {
  testWidgets('owner playlist index 0 menampilkan jinyeId pertama', (
    tester,
  ) async {
    const idA = 'jinye-index-0';
    const idB = 'jinye-index-1';
    final entries = const [
      JinyeCircleViewerEntry(
        userId: _ownerId,
        displayName: 'Owner',
        avatarUrl: null,
        jinyeId: idA,
        username: 'owner',
      ),
      JinyeCircleViewerEntry(
        userId: _ownerId,
        displayName: 'Owner',
        avatarUrl: null,
        jinyeId: idB,
        username: 'owner',
      ),
    ];
    await _pumpViewer(
      tester,
      entries: entries,
      detailsById: {
        idA: _textJinye(id: idA, body: 'Konten index nol'),
        idB: _textJinye(id: idB, body: 'Konten index satu'),
      },
    );
    expect(find.text('Konten index nol'), findsOneWidget);
    expect(find.byKey(const ValueKey(idA)), findsOneWidget);
  });

  testWidgets('owner playlist index 1 menampilkan jinyeId kedua', (
    tester,
  ) async {
    const idA = 'jinye-index-0';
    const idB = 'jinye-index-1';
    final entries = const [
      JinyeCircleViewerEntry(
        userId: _ownerId,
        displayName: 'Owner',
        avatarUrl: null,
        jinyeId: idA,
        username: 'owner',
      ),
      JinyeCircleViewerEntry(
        userId: _ownerId,
        displayName: 'Owner',
        avatarUrl: null,
        jinyeId: idB,
        username: 'owner',
      ),
    ];
    await _pumpViewer(
      tester,
      entries: entries,
      initialIndex: 1,
      detailsById: {
        idA: _textJinye(id: idA, body: 'Konten index nol'),
        idB: _textJinye(id: idB, body: 'Konten index satu'),
      },
    );
    expect(find.text('Konten index satu'), findsOneWidget);
    expect(find.byKey(const ValueKey(idB)), findsOneWidget);
  });

  testWidgets('multi-foto: swipe horizontal mengubah frame tanpa pindah page', (
    tester,
  ) async {
    const id = 'jinye-multi-photo';
    final entries = [
      const JinyeCircleViewerEntry(
        userId: _ownerId,
        displayName: 'Owner',
        avatarUrl: null,
        jinyeId: id,
        username: 'owner',
      ),
    ];
    await _pumpViewer(
      tester,
      entries: entries,
      detailsById: {id: _multiPhotoJinye(id)},
    );
    expect(
      find.byKey(const ValueKey('https://example.com/photo-a.jpg')),
      findsWidgets,
    );
    final photoPager = find.byKey(
      const ValueKey<String>('jinye-photo-pager:jinye-multi-photo'),
    );
    expect(photoPager, findsOneWidget);

    final pagerBox = tester.getRect(photoPager);
    await tester.tapAt(
      Offset(pagerBox.right - 20, pagerBox.center.dy),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('https://example.com/photo-b.jpg')),
      findsWidgets,
    );
    expect(find.byType(PageView), findsNWidgets(2));
  });

  testWidgets('dua posting teks: tap kanan pindah ke index berikutnya', (
    tester,
  ) async {
    const idA = 'jinye-tap-a';
    const idB = 'jinye-tap-b';
    final entries = const [
      JinyeCircleViewerEntry(
        userId: _ownerId,
        displayName: 'Owner',
        avatarUrl: null,
        jinyeId: idA,
        username: 'owner',
      ),
      JinyeCircleViewerEntry(
        userId: _ownerId,
        displayName: 'Owner',
        avatarUrl: null,
        jinyeId: idB,
        username: 'owner',
      ),
    ];
    await _pumpViewer(
      tester,
      entries: entries,
      detailsById: {
        idA: _textJinye(id: idA, body: 'Posting A'),
        idB: _textJinye(id: idB, body: 'Posting B'),
      },
    );
    final box = tester.getRect(find.byType(PageView).first);
    await tester.tapAt(
      Offset(box.center.dx + box.width * 0.35, box.top + box.height * 0.4),
    );
    await tester.pumpAndSettle();
    expect(find.text('Posting B'), findsOneWidget);
  });

  testWidgets('geser diagonal dominan horizontal tidak lock pull vertikal', (
    tester,
  ) async {
    const id = 'jinye-pull-test';
    await _pumpViewer(
      tester,
      entries: [
        const JinyeCircleViewerEntry(
          userId: _ownerId,
          displayName: 'Owner',
          avatarUrl: null,
          jinyeId: id,
          username: 'owner',
        ),
      ],
      detailsById: {id: _multiPhotoJinye(id)},
    );
    final photoPager = find.byKey(
      const ValueKey<String>('jinye-photo-pager:jinye-pull-test'),
    );
    final center = tester.getCenter(photoPager);
    final finger = await tester.startGesture(center);
    await finger.moveBy(const Offset(-80, 6));
    await tester.pump();
    double dismissY = 0;
    for (final t in tester.widgetList<Transform>(find.byType(Transform))) {
      final y = t.transform.getTranslation().y;
      if (y > dismissY) dismissY = y;
    }
    expect(dismissY, 0);
    await finger.up();
    await tester.pump();
  });
}