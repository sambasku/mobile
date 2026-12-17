import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/tujuman/domain/tujuman_share.dart';
import 'package:sambasku_mobile/features/tujuman/presentation/widgets/tujuman_share_sheet.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

void main() {
  testWidgets('sheet pilihan mengembalikan tujuan yang dipilih', (tester) async {
    TujumanShareTarget? picked;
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
    final future = showTujumanShareSheet(ctx).then((v) => picked = v);
    await tester.pumpAndSettle();
    expect(find.text('Linimasa'), findsOneWidget);
    expect(find.text('Jinye'), findsOneWidget);
    await tester.tap(find.text('Jinye'));
    await tester.pumpAndSettle();
    await future;
    expect(picked, TujumanShareTarget.jinye);
  });

  testWidgets('konfirmasi: Batal = null, Bagikan kosong = empty string', (
    tester,
  ) async {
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
    var f = showTujumanShareConfirmSheet(
      ctx,
      target: TujumanShareTarget.linimasa,
      templatePreview: 'Menyelesaikan Tujuman harian dalam 2 tebakan',
      captionMax: kTujumanShareCaptionMax,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(await f, isNull);

    f = showTujumanShareConfirmSheet(
      ctx,
      target: TujumanShareTarget.jinye,
      templatePreview: 'Menyelesaikan Tujuman harian dalam 2 tebakan',
      captionMax: kTujumanShareCaptionMax,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bagikan'));
    await tester.pumpAndSettle();
    expect(await f, '');
  });
}