import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/explore/presentation/widgets/street_view_confirm_sheet.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

void main() {
  Future<BuildContext> pump(WidgetTester tester) async {
    late BuildContext ctx;
    await tester.pumpWidget(
      FTheme(
        data: foruiPalettes['zinc']!.light.touch,
        child: MaterialApp(
          localizationsDelegates: [
            ...AppLocalizations.localizationsDelegates,
            ...FLocalizations.localizationsDelegates,
          ],
          supportedLocales: const [Locale('id')],
          locale: const Locale('id'),
          home: Scaffold(
            body: Builder(
              builder: (context) {
                ctx = context;
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      ),
    );
    return ctx;
  }

  testWidgets('lima aksi tampil sebagai tombol, bukan tile tinggi', (
    tester,
  ) async {
    final ctx = await pump(tester);
    final future = showStreetViewConfirmSheet(ctx, meters: 12);
    await tester.pumpAndSettle();

    expect(find.text('Lihat sekitar'), findsOneWidget);
    expect(find.byType(FTile), findsNothing);
    expect(find.text('Google Maps'), findsOneWidget);
    expect(find.text('Street View'), findsOneWidget);
    expect(find.text('Maps'), findsOneWidget);
    expect(find.text('Rute'), findsOneWidget);
    expect(find.text('Wisata'), findsOneWidget);
    expect(find.text('Usaha'), findsOneWidget);

    await tester.tap(find.text('Rute'));
    await tester.pumpAndSettle();
    expect(await future, StreetViewAction.route);
  });

  testWidgets('titik jauh menampilkan peringatan jarak', (tester) async {
    final ctx = await pump(tester);
    final future = showStreetViewConfirmSheet(ctx, meters: 3596, far: true);
    await tester.pumpAndSettle();

    expect(
      find.textContaining(
        'Lokasi ini berjarak sekitar 3.596 m dari jalan terdekat.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('jalan terdekat, sekitar'), findsNothing);

    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(await future, isNull);
  });
}
