import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/bejelujor/presentation/widgets/bejelujor_tree_overlay_bar.dart';

import '../../helpers/l10n_delegates.dart';

Future<void> _pump(WidgetTester tester, {VoidCallback? onSyncNow}) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: appLocalizationDelegates,
      supportedLocales: appTestSupportedLocales,
      locale: appTestLocale,
      // FTheme di atas Navigator: bottom sheet (root navigator) ikut tema.
      builder: (context, child) =>
          FTheme(data: foruiPalettes['zinc']!.light.touch, child: child!),
      home: Scaffold(
        body: Stack(
          children: [
            BejelujorTreeOverlayBar(
              title: 'Silsilah',
              showTitle: true,
              onBack: () {},
              onDelete: () {},
              onShare: () {},
              onSyncNow: onSyncNow,
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pump();
}

Future<void> _openMore(WidgetTester tester) async {
  await tester.tap(find.byIcon(FLucideIcons.ellipsis));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('menu: item sinkron tidak tampil untuk silsilah lokal', (
    tester,
  ) async {
    await _pump(tester);
    await _openMore(tester);
    expect(find.text('Sinkronkan sekarang'), findsNothing);
  });

  testWidgets('menu: item sinkron memanggil callback dan menutup sheet', (
    tester,
  ) async {
    var calls = 0;
    await _pump(tester, onSyncNow: () => calls++);
    await _openMore(tester);
    await tester.tap(find.text('Sinkronkan sekarang'));
    await tester.pumpAndSettle();
    expect(calls, 1);
    expect(find.text('Sinkronkan sekarang'), findsNothing);
  });
}
