import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/jinye/domain/jinye_models.dart';
import 'package:sambasku_mobile/features/jinye/presentation/widgets/jinye_ask_card.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

void main() {
  testWidgets('quote tengah: lead di atas, lemma di bawah tanpa dobel', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: foruiPalettes['zinc']!.light.touch.toApproximateMaterialTheme(),
        localizationsDelegates: [
          ...AppLocalizations.localizationsDelegates,
          ...FLocalizations.localizationsDelegates,
        ],
        supportedLocales: const [Locale('id')],
        locale: const Locale('id'),
        home: FTheme(
          data: foruiPalettes['zinc']!.light.touch,
          child: const Scaffold(body: JinyeAskCenterQuote(lemma: 'batang')),
        ),
      ),
    );

    expect(find.text('Nak betanyak, ape ratinye'), findsOneWidget);
    expect(find.text(JinyeAskCenterQuote.quoted('batang')), findsOneWidget);
    expect(find.text('batang'), findsNothing);
    final style = tester
        .widget<Text>(find.text(JinyeAskCenterQuote.quoted('batang')))
        .style;
    expect(style?.fontSize, greaterThanOrEqualTo(30));
  });

  testWidgets('kartu tanya menampilkan lemma dan status jawaban', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: foruiPalettes['zinc']!.light.touch.toApproximateMaterialTheme(),
        localizationsDelegates: [
          ...AppLocalizations.localizationsDelegates,
          ...FLocalizations.localizationsDelegates,
        ],
        supportedLocales: const [Locale('id')],
        locale: const Locale('id'),
        home: FTheme(
          data: foruiPalettes['zinc']!.light.touch,
          child: const Scaffold(
            body: JinyeAskCard(
              lemma: 'batang',
              answers: [
                JinyeAskAnswer(
                  commentId: 'c1',
                  body: 'pohon',
                  wordId: 'w1',
                  meaningId: 'm1',
                  verified: false,
                  rejected: false,
                  displayName: 'Siti',
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text('Nak betanyak, ape ratinye'), findsOneWidget);
    expect(find.text(JinyeAskCenterQuote.quoted('batang')), findsOneWidget);
    expect(find.textContaining('Siti: pohon'), findsOneWidget);
    expect(find.textContaining('Menunggu pengecekan'), findsOneWidget);
    expect(find.text('Usul'), findsNothing);
  });

  testWidgets('footer tanpa hero hanya jawaban', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: foruiPalettes['zinc']!.light.touch.toApproximateMaterialTheme(),
        localizationsDelegates: [
          ...AppLocalizations.localizationsDelegates,
          ...FLocalizations.localizationsDelegates,
        ],
        supportedLocales: const [Locale('id')],
        locale: const Locale('id'),
        home: FTheme(
          data: foruiPalettes['zinc']!.light.touch,
          child: const Scaffold(
            body: JinyeAskCard(
              lemma: 'batang',
              showHero: false,
              answers: [
                JinyeAskAnswer(
                  commentId: 'c1',
                  body: 'pohon',
                  wordId: 'w1',
                  meaningId: 'm1',
                  verified: true,
                  rejected: false,
                  displayName: 'Siti',
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text('batang'), findsNothing);
    expect(find.textContaining('Siti: pohon'), findsOneWidget);
  });

  testWidgets('pratinjau ketik menampilkan lemma yang sudah ada', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: foruiPalettes['zinc']!.light.touch.toApproximateMaterialTheme(),
        localizationsDelegates: [
          ...AppLocalizations.localizationsDelegates,
          ...FLocalizations.localizationsDelegates,
        ],
        supportedLocales: const [Locale('id')],
        locale: const Locale('id'),
        home: FTheme(
          data: foruiPalettes['zinc']!.light.touch,
          child: const Scaffold(
            body: JinyeAskLemmaPreview(
              preview: JinyeAskPreview(
                found: true,
                lemma: 'batang',
                meanings: ['pohon'],
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Sudah ada di kamus.'), findsOneWidget);
    expect(find.text('pohon'), findsOneWidget);
  });

  testWidgets('kutip compose merapat ke teks dan ikut memanjang', (
    tester,
  ) async {
    final controller = TextEditingController(text: 'ab');
    addTearDown(controller.dispose);
    final focus = FocusNode();
    addTearDown(focus.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: foruiPalettes['zinc']!.light.touch.toApproximateMaterialTheme(),
        localizationsDelegates: [
          ...AppLocalizations.localizationsDelegates,
          ...FLocalizations.localizationsDelegates,
        ],
        supportedLocales: const [Locale('id')],
        locale: const Locale('id'),
        home: FTheme(
          data: foruiPalettes['zinc']!.light.touch,
          child: Scaffold(
            body: JinyeAskComposeOverlay(
              controller: controller,
              focusNode: focus,
              textColor: const Color(0xFFFFFFFF),
              enabled: true,
              bodyLength: 2,
              maxLength: 80,
              countStyle: const TextStyle(fontSize: 12),
              hint: 'Tulis kosakata sambas',
            ),
          ),
        ),
      ),
    );

    double quoteGap() {
      final open = tester.getRect(find.text('\u201C'));
      final close = tester.getRect(find.text('\u201D'));
      return close.left - open.right;
    }

    final shortGap = quoteGap();
    expect(tester.getTopLeft(find.text('\u201C')).dx, greaterThan(40));

    controller.value = const TextEditingValue(
      text: 'batangpanjangsekali',
      selection: TextSelection.collapsed(offset: 19),
    );
    await tester.pump();

    expect(quoteGap(), greaterThan(shortGap + 40));
    expect(
      tester.getTopLeft(find.text('\u201C')).dx,
      lessThan(tester.getTopLeft(find.text('\u201D')).dx),
    );
  });
}
