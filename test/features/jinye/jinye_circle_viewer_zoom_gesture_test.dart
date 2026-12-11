import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/core/widgets/image_preview.dart';
import 'package:sambasku_mobile/features/auth/presentation/models/auth_status_state.dart';
import 'package:sambasku_mobile/features/auth/presentation/providers/auth_status_providers.dart';
import 'package:sambasku_mobile/features/jinye/data/jinye_providers.dart';
import 'package:sambasku_mobile/features/jinye/domain/jinye_models.dart';
import 'package:sambasku_mobile/features/jinye/presentation/pages/jinye_circle_viewer_page.dart';

import '../../helpers/l10n_delegates.dart';

const _jinyeId = 'jinye-zoom-test';
const _userId = 'u-zoom';

final _testJinye = JinyeItem(
  id: _jinyeId,
  userId: _userId,
  body: '',
  status: 'published',
  createdAt: DateTime.utc(2025, 6, 1),
  username: 'budi',
  displayName: 'Budi',
  images: const [
    JinyeImage(
      publicUrl: 'https://example.com/jinye-photo.jpg',
      status: 'published',
    ),
  ],
);

final _viewerArgs = JinyeCircleViewerArgs(
  entries: const [
    JinyeCircleViewerEntry(
      userId: _userId,
      displayName: 'Budi',
      avatarUrl: null,
      jinyeId: _jinyeId,
      username: 'budi',
    ),
  ],
  initialIndex: 0,
  authUserId: _userId,
);

class _AuthOwn extends AuthStatusNotifier {
  @override
  Future<AuthStatusState> build() async =>
      const AuthStatusState(isAuth: true, userId: _userId, username: 'saya');
}

double _dismissPullDy(WidgetTester tester) {
  for (final transform in tester.widgetList<Transform>(find.byType(Transform))) {
    final y = transform.transform.getTranslation().y;
    if (y > 0) return y;
  }
  return 0;
}

Future<void> _pumpViewer(WidgetTester tester) async {
  final container = ProviderContainer(
    overrides: [
      authStatusProvider.overrideWith(_AuthOwn.new),
      jinyeDetailProvider(_jinyeId).overrideWith((ref) async => _testJinye),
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
          child: JinyeCircleViewerPage(args: _viewerArgs),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  expect(find.byType(InteractiveViewer), findsOneWidget);
}

Future<void> _pumpZoomable(WidgetTester tester, {VoidCallback? onStart}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: ZoomableNetworkImage(
          imageUrl: 'https://example.com/zoom.jpg',
          showLoadingSpinner: false,
          onInteractionStart: onStart,
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('ZoomableNetworkImage: onInteractionStart saat pinch', (
    tester,
  ) async {
    var started = false;
    await _pumpZoomable(tester, onStart: () => started = true);
    final center = tester.getCenter(find.byType(InteractiveViewer));
    final g1 = await tester.startGesture(center - const Offset(0, 28));
    final g2 = await tester.startGesture(center + const Offset(0, 28));
    await g1.moveBy(const Offset(0, -48));
    await g2.moveBy(const Offset(0, 48));
    await tester.pump();
    expect(started, isTrue);
    await g1.up();
    await g2.up();
  });

  testWidgets('Jinye Circle: satu jari tarik dari header -> dismiss offset', (
    tester,
  ) async {
    await _pumpViewer(tester);
    final topCenter = Offset(
      tester.getSize(find.byType(InteractiveViewer)).width / 2,
      88,
    );
    final finger = await tester.startGesture(topCenter);
    await finger.moveBy(const Offset(0, 48));
    await tester.pump();
    expect(_dismissPullDy(tester), greaterThan(0));
    await finger.up();
  });

  testWidgets('Jinye Circle: satu jari tarik dari foto -> dismiss offset', (
    tester,
  ) async {
    await _pumpViewer(tester);
    final center = tester.getCenter(find.byType(InteractiveViewer));
    final finger = await tester.startGesture(center);
    await finger.moveBy(const Offset(0, 48));
    await tester.pump();
    expect(_dismissPullDy(tester), greaterThan(0));
    await finger.up();
  });

  testWidgets(
    'Jinye Circle: saat pinch aktif tarik vertikal tidak dismiss',
    (tester) async {
      await _pumpViewer(tester);
      final center = tester.getCenter(find.byType(InteractiveViewer));
      final g1 = await tester.startGesture(center - const Offset(0, 28));
      final g2 = await tester.startGesture(center + const Offset(0, 28));
      await g1.moveBy(const Offset(0, -48));
      await g2.moveBy(const Offset(0, 48));
      await tester.pump();

      final topCenter = Offset(
        tester.getSize(find.byType(InteractiveViewer)).width / 2,
        88,
      );
      await tester.dragFrom(topCenter, const Offset(0, 48));
      await tester.pump();
      expect(_dismissPullDy(tester), 0);

      await g1.up();
      await g2.up();
    },
  );

  testWidgets('Jinye Circle: tarik bawah lalu atas sebelum lepas -> tidak tutup', (
    tester,
  ) async {
    await _pumpViewer(tester);
    final center = tester.getCenter(find.byType(InteractiveViewer));
    final finger = await tester.startGesture(center);
    await finger.moveBy(const Offset(0, 100));
    await finger.moveBy(const Offset(0, -55));
    await tester.pump();
    expect(_dismissPullDy(tester), lessThan(72));
    await finger.up();
    await tester.pump();
    expect(find.byType(JinyeCircleViewerPage), findsOneWidget);
  });

  testWidgets(
    'Jinye Circle: dua jari di foto -> tarik vertikal tidak dismiss',
    (tester) async {
      await _pumpViewer(tester);
      final center = tester.getCenter(find.byType(InteractiveViewer));
      final g1 = await tester.startGesture(center);
      final g2 = await tester.startGesture(center + const Offset(36, 0));
      await g1.moveBy(const Offset(0, 96));
      await tester.pump();
      expect(_dismissPullDy(tester), 0);
      await g1.up();
      await g2.up();
    },
  );
}