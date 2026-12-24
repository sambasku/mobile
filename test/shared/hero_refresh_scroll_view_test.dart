import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoActivityIndicator;
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show kTouchSlop;
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/shared/widgets/hero_refresh_scroll_view.dart';
import 'package:sambasku_mobile/shared/widgets/profile_hero_shell.dart';

import '../helpers/l10n_delegates.dart';

const _statusBar = 59.0;
const _barBottom = _statusBar + ProfileHeroShell.barHeight;

Future<void> _pump(
  WidgetTester tester,
  Future<bool> Function() onRefresh,
) async {
  tester.view.physicalSize = const Size(393, 852);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: appLocalizationDelegates,
      supportedLocales: appTestSupportedLocales,
      locale: appTestLocale,
      home: FTheme(
        data: foruiPalettes['zinc']!.light.touch,
        child: MediaQuery(
          data: const MediaQueryData(
            size: Size(393, 852),
            padding: EdgeInsets.only(top: _statusBar),
          ),
          child: FToaster(
            child: ProfileHeroShell(
              title: 'Judul',
              coverBleedsUnderStatusBar: false,
              scrollView: HeroRefreshScrollView(
                onRefresh: onRefresh,
                slivers: const [
                  SliverToBoxAdapter(child: SizedBox(height: 2000)),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Tarik pelan seperti jari (langkah 4 px), lalu lepas.
Future<void> _pull(
  WidgetTester tester,
  double distance, {
  double back = 0,
}) async {
  final g = await tester.startGesture(const Offset(200, 300));
  await g.moveBy(const Offset(0, kTouchSlop));
  for (var d = 0.0; d < distance; d += 4) {
    await g.moveBy(const Offset(0, 4));
    await tester.pump(const Duration(milliseconds: 8));
  }
  for (var d = 0.0; d < back; d += 4) {
    await g.moveBy(const Offset(0, -4));
    await tester.pump(const Duration(milliseconds: 8));
  }
  await g.up();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  final platforms = TargetPlatformVariant({
    TargetPlatform.android,
    TargetPlatform.iOS,
  });

  testWidgets('indikator tampil di bawah bar selama memuat', (tester) async {
    final gate = Completer<bool>();
    await _pump(tester, () => gate.future);
    await _pull(tester, 160);

    final indicator = defaultTargetPlatform == TargetPlatform.iOS
        ? find.byType(CupertinoActivityIndicator)
        : find.byType(RefreshProgressIndicator);
    expect(indicator, findsOneWidget);
    final rect = tester.getRect(indicator);
    expect(rect.top, greaterThanOrEqualTo(_barBottom));
    expect(rect.bottom, lessThan(_barBottom + 80));

    gate.complete(true);
    await tester.pumpAndSettle();
    expect(indicator, findsNothing);
  }, variant: platforms);

  testWidgets('tarikan pendek cukup, sentuhan kecil tidak memicu', (
    tester,
  ) async {
    var calls = 0;
    await _pump(tester, () async {
      calls++;
      return true;
    });
    await _pull(tester, 40);
    await tester.pumpAndSettle();
    expect(calls, 0);

    await _pull(tester, 130);
    await tester.pumpAndSettle();
    expect(calls, 1);
  }, variant: platforms);

  testWidgets('Android: tarikan dibatalkan saat jari kembali ke atas', (
    tester,
  ) async {
    var calls = 0;
    await _pump(tester, () async {
      calls++;
      return true;
    });
    await _pull(tester, 100, back: 60);
    await tester.pumpAndSettle();
    expect(calls, 0);
  });

  testWidgets('gagal memuat ulang menampilkan pesan', (tester) async {
    await _pump(tester, () async => false);
    await _pull(tester, 160);
    await tester.pump(const Duration(seconds: 1));
    expect(
      find.text('Gagal memperbarui. Coba lagi dalam beberapa saat.'),
      findsOneWidget,
    );
    await tester.pumpAndSettle(const Duration(seconds: 6));
  }, variant: platforms);
}
