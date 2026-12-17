import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_models.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_storage_mode.dart';
import 'package:sambasku_mobile/features/bejelujor/presentation/pages/bejelujor_hub_page.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

BejelujorTreeSummary _sampleTree({
  BejelujorStorageMode mode = BejelujorStorageMode.local,
  String? myRole,
}) {
  return BejelujorTreeSummary(
    tree: BejelujorTree(
      id: 'tree-1',
      title: 'Keluarga Uji',
      createdAt: '2026-01-01T00:00:00.000Z',
      updatedAt: '2026-01-02T00:00:00.000Z',
      storageMode: mode,
      myRole: myRole,
    ),
    personCount: 3,
  );
}

Future<AppLocalizations> _pumpTile(
  WidgetTester tester, {
  required BejelujorTreeSummary item,
  required VoidCallback onDelete,
  required VoidCallback onFork,
  VoidCallback? onRename,
  VoidCallback? onGoOnline,
  VoidCallback? onGoOffline,
}) async {
  late AppLocalizations l10n;
  final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, _) {
          l10n = AppLocalizations.of(context);
          return Scaffold(
            body: FTileGroup(
              children: [
                BejelujorTreeListTile(
                  item: item,
                  l10n: l10n,
                  onDelete: onDelete,
                  onFork: onFork,
                  onRename: onRename,
                  onGoOnline: onGoOnline,
                  onGoOffline: onGoOffline,
                ),
              ],
            ),
          );
        },
      ),
      GoRoute(
        path: '/bejelujor/:treeId',
        builder: (_, state) =>
            Text('detail:${state.pathParameters['treeId']}'),
      ),
    ],
  );

  await tester.pumpWidget(
    MaterialApp.router(
      theme: foruiPalettes['zinc']!.light.touch.toApproximateMaterialTheme(),
      locale: const Locale('id'),
      localizationsDelegates: [
        ...AppLocalizations.localizationsDelegates,
        ...FLocalizations.localizationsDelegates,
      ],
      supportedLocales: const [Locale('id')],
      builder: (context, routed) =>
          FTheme(data: foruiPalettes['zinc']!.light.touch, child: routed!),
      routerConfig: router,
    ),
  );
  await tester.pump();
  return l10n;
}

void main() {
  testWidgets('tap pojok kolom hapus: delete saja, tidak buka detail', (
    tester,
  ) async {
    var deleted = 0;
    var forked = 0;
    await _pumpTile(
      tester,
      item: _sampleTree(),
      onDelete: () => deleted++,
      onFork: () => forked++,
    );

    final column = tester.getRect(
      find.byKey(BejelujorTreeListTile.deleteColumnKey),
    );
    // Tap pojok kolom (bukan pusat icon) supaya hit target = kontainer.
    await tester.tapAt(Offset(column.left + 4, column.top + 4));
    // FTappable bounce timer ~100ms - drain supaya tidak pending di teardown.
    await tester.pump(const Duration(milliseconds: 300));

    expect(deleted, 1);
    expect(forked, 0);
    expect(find.text('detail:tree-1'), findsNothing);
    expect(find.text('Keluarga Uji'), findsOneWidget);
  });

  testWidgets('tap judul: buka detail saja, tidak delete', (tester) async {
    var deleted = 0;
    await _pumpTile(
      tester,
      item: _sampleTree(),
      onDelete: () => deleted++,
      onFork: () {},
    );

    await tester.tap(find.text('Keluarga Uji'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    expect(deleted, 0);
    expect(find.text('detail:tree-1'), findsOneWidget);
  });

  testWidgets('hold lokal: rename + go online, tanpa go offline', (
    tester,
  ) async {
    final l10n = await _pumpTile(
      tester,
      item: _sampleTree(),
      onDelete: () {},
      onFork: () {},
      onRename: () {},
      onGoOnline: () {},
    );

    await tester.longPress(find.text('Keluarga Uji'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text(l10n.bejelujorRenameTreeTitle), findsOneWidget);
    expect(find.text(l10n.bejelujorGoOnlineTooltip), findsOneWidget);
    expect(find.text(l10n.bejelujorGoOfflineTooltip), findsNothing);
    expect(find.text(l10n.bejelujorForkTooltip), findsOneWidget);
  });

  testWidgets('hold online owner: rename + go offline, tanpa go online', (
    tester,
  ) async {
    final l10n = await _pumpTile(
      tester,
      item: _sampleTree(
        mode: BejelujorStorageMode.online,
        myRole: 'owner',
      ),
      onDelete: () {},
      onFork: () {},
      onRename: () {},
      onGoOffline: () {},
    );

    await tester.longPress(find.text('Keluarga Uji'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text(l10n.bejelujorRenameTreeTitle), findsOneWidget);
    expect(find.text(l10n.bejelujorGoOfflineTooltip), findsOneWidget);
    expect(find.text(l10n.bejelujorGoOnlineTooltip), findsNothing);
  });

  testWidgets('hold online viewer: tanpa rename / mode', (tester) async {
    final l10n = await _pumpTile(
      tester,
      item: _sampleTree(
        mode: BejelujorStorageMode.online,
        myRole: 'viewer',
      ),
      onDelete: () {},
      onFork: () {},
    );

    await tester.longPress(find.text('Keluarga Uji'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text(l10n.bejelujorRenameTreeTitle), findsNothing);
    expect(find.text(l10n.bejelujorGoOnlineTooltip), findsNothing);
    expect(find.text(l10n.bejelujorGoOfflineTooltip), findsNothing);
    expect(find.text(l10n.bejelujorForkTooltip), findsOneWidget);
  });
}
