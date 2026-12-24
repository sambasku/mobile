import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/features/explore/presentation/providers/regions_providers.dart';
import 'package:sambasku_mobile/features/layanan/presentation/widgets/layanan_filter_sheet.dart';
import 'package:sambasku_mobile/features/usaha/presentation/widgets/usaha_filter_sheet.dart';

import '../../helpers/l10n_delegates.dart';

const _topInset = 40.0;
const _bottomInset = 34.0;

void main() {
  Future<void> open(
    WidgetTester tester,
    Future<void> Function(BuildContext context) show,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(363, 806)
      ..padding = const FakeViewPadding(top: _topInset, bottom: _bottomInset)
      ..viewPadding = const FakeViewPadding(
        top: _topInset,
        bottom: _bottomInset,
      );
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          regionsKecamatanProvider.overrideWith((ref) async => const []),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationDelegates,
          locale: appTestLocale,
          supportedLocales: appTestSupportedLocales,
          builder: (_, child) =>
              FTheme(data: FTheme.neutral.dark.touch, child: child!),
          home: Builder(
            builder: (context) => Center(
              child: FButton(
                onPress: () => show(context),
                child: const Text('Buka'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Buka'));
    await tester.pumpAndSettle();
  }

  /// Latar panel harus sampai tepi layar, isinya tetap di dalam area aman.
  void expectFullHeight(WidgetTester tester, String title) {
    final background = FTheme.neutral.dark.touch.colors.background;
    final panel = find.ancestor(
      of: find.text(title),
      matching: find.byWidgetPredicate(
        (w) =>
            (w is Material && w.color == background) ||
            (w is ColoredBox && w.color == background),
      ),
    );
    final rect = tester.getRect(panel.first);
    expect(rect.top, 0);
    expect(rect.bottom, 806);
    expect(rect.right, 363);

    expect(tester.getTopLeft(find.text(title)).dy, greaterThan(_topInset));
    expect(
      tester.getBottomLeft(find.widgetWithText(FButton, 'Terapkan')).dy,
      lessThanOrEqualTo(806 - _bottomInset),
    );
  }

  testWidgets('filter usaha setinggi layar dan mengembalikan pilihan', (
    tester,
  ) async {
    UsahaFilterSelection? result;
    await open(tester, (context) async {
      result = await showUsahaFilterSheet(context, selectedRegionId: 'r1');
    });
    expectFullHeight(tester, 'Filter usaha');

    await tester.tap(find.text('Terapkan'));
    await tester.pumpAndSettle();
    expect(result?.regionId, 'r1');
  });

  testWidgets('filter layanan setinggi layar dan mengembalikan pilihan', (
    tester,
  ) async {
    LayananFilterSelection? result;
    await open(tester, (context) async {
      result = await showLayananFilterSheet(context, selectedRegionId: 'r1');
    });
    expectFullHeight(tester, 'Filter layanan');

    await tester.tap(find.text('Terapkan'));
    await tester.pumpAndSettle();
    expect(result?.regionId, 'r1');
  });
}
