import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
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
    expect(find.text('Verifikasi'), findsNothing);
  });

  testWidgets('tombol promote hanya untuk jawaban pending', (tester) async {
    JinyeAskAnswer? promoted;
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
            body: JinyeAskCard(
              lemma: 'batang',
              showHero: false,
              canPromote: true,
              onPromote: (answer) => promoted = answer,
              answers: const [
                JinyeAskAnswer(
                  commentId: 'c1',
                  body: 'pohon',
                  wordId: 'w1',
                  meaningId: 'm1',
                  verified: false,
                  rejected: false,
                  displayName: 'Siti',
                ),
                JinyeAskAnswer(
                  commentId: 'c2',
                  body: 'kayu',
                  wordId: 'w1',
                  meaningId: 'm2',
                  verified: true,
                  rejected: false,
                  displayName: 'Ali',
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text('Verifikasi'), findsOneWidget);
    await tester.tap(find.text('Verifikasi'));
    await tester.pumpAndSettle();
    expect(promoted?.commentId, 'c1');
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
              maxLength: 80,
              countStyleForLength: (_) => const TextStyle(fontSize: 12),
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

    await tester.tap(find.byType(EditableText));
    await tester.pump();
    expect(find.text('19/80'), findsOneWidget);
  });

  testWidgets('prompt kosong bila lemma kosong', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: foruiPalettes['zinc']!.light.touch.toApproximateMaterialTheme(),
        localizationsDelegates: [
          ...AppLocalizations.localizationsDelegates,
          ...FLocalizations.localizationsDelegates,
        ],
        supportedLocales: const [Locale('id')],
        locale: const Locale('id'),
        home: Builder(
          builder: (context) {
            final l10n = AppLocalizations.of(context);
            return Text(jinyeAskPromptText(l10n, askLemma: '  ') ?? 'none');
          },
        ),
      ),
    );
    expect(find.text('none'), findsOneWidget);
  });

  testWidgets('pratinjau loading, kosong, dan belum ada', (tester) async {
    Future<void> pumpPreview(JinyeAskPreview? preview) {
      return tester.pumpWidget(
        MaterialApp(
          theme: foruiPalettes['zinc']!.light.touch
              .toApproximateMaterialTheme(),
          localizationsDelegates: [
            ...AppLocalizations.localizationsDelegates,
            ...FLocalizations.localizationsDelegates,
          ],
          supportedLocales: const [Locale('id')],
          locale: const Locale('id'),
          home: FTheme(
            data: foruiPalettes['zinc']!.light.touch,
            child: Scaffold(body: JinyeAskLemmaPreview(preview: preview)),
          ),
        ),
      );
    }

    await pumpPreview(null);
    expect(find.byType(FCircularProgress), findsOneWidget);

    await pumpPreview(
      const JinyeAskPreview(found: false, lemma: '', meanings: []),
    );
    expect(find.text('Belum ada di kamus.'), findsNothing);

    await pumpPreview(
      const JinyeAskPreview(found: false, lemma: 'xyz', meanings: []),
    );
    expect(find.text('Belum ada di kamus.'), findsOneWidget);
  });

  testWidgets('kartu canvas, ditolak, kosong, dan tap lemma', (tester) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(
            body: JinyeAskCard(
              lemma: 'batang',
              onCanvas: true,
              answers: const [
                JinyeAskAnswer(
                  commentId: 'c1',
                  body: 'salah',
                  wordId: 'w1',
                  meaningId: 'm1',
                  verified: false,
                  rejected: true,
                  displayName: 'Siti',
                ),
                JinyeAskAnswer(
                  commentId: 'c2',
                  body: 'tanpa kata',
                  wordId: '',
                  meaningId: 'm2',
                  verified: false,
                  rejected: false,
                ),
              ],
            ),
          ),
        ),
        GoRoute(
          path: '/words/:id',
          builder: (_, _) => const Scaffold(body: Text('halaman kata')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(
        theme: foruiPalettes['zinc']!.light.touch.toApproximateMaterialTheme(),
        localizationsDelegates: [
          ...AppLocalizations.localizationsDelegates,
          ...FLocalizations.localizationsDelegates,
        ],
        supportedLocales: const [Locale('id')],
        locale: const Locale('id'),
        routerConfig: router,
        builder: (context, child) =>
            FTheme(data: foruiPalettes['zinc']!.light.touch, child: child!),
      ),
    );

    expect(find.textContaining('Tidak dipakai'), findsOneWidget);
    await tester.tap(find.textContaining('Siti: salah'));
    await tester.pumpAndSettle();
    expect(find.text('halaman kata'), findsOneWidget);
  });

  testWidgets('footer tanpa jawaban tidak menampilkan apa pun', (tester) async {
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
            body: JinyeAskCard(lemma: 'batang', showHero: false, answers: []),
          ),
        ),
      ),
    );
    expect(find.byType(JinyeAskCard), findsOneWidget);
    expect(find.textContaining('Menunggu'), findsNothing);
  });
}
