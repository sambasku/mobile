import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/dictionary/domain/entities/word_detail.dart';
import 'package:sambasku_mobile/features/share/data/share_background_repository.dart';
import 'package:sambasku_mobile/features/share/domain/share_models.dart';
import 'package:sambasku_mobile/features/share/presentation/share_sheet.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

/// Detail minimal 2 makna (contoh aktif di makna pertama).
WordDetail detailFixture() => const WordDetail(
      id: '01EEEEEEEEEE',
      lemma: 'apam',
      languageId: 'lang-1',
      wordType: 'word',
      status: 'published',
      isVerified: true,
      isCorrected: false,
      meanings: [
        WordMeaning(
          id: 'm1',
          orderIndex: 0,
          wordClassCode: 'n',
          definition: 'kue apam',
          translations: [WordTranslation(text: 'kumis', type: 'direct')],
          examples: [
            WordExample(id: 'e1', sourceSentence: 'Contoh aba-aba'),
          ],
        ),
        WordMeaning(
          id: 'm2',
          orderIndex: 1,
          definition: 'def2',
          translations: [WordTranslation(text: 'kumiskudu', type: 'direct')],
        ),
      ],
      categories: [WordCategory(id: 'cat-hewan', name: 'hewan')],
      variants: [
        WordVariant(form: 'apam', variantType: 'alternative'),
        WordVariant(form: 'apamban', variantType: 'alternative'),
      ],
    );

class _FakeBg extends ShareBackgroundRepository {
  _FakeBg(this.result) : super(Dio());

  final ShareBackgroundsResult result;
  int calls = 0;

  @override
  Future<ShareBackgroundsResult> listBackgrounds(
    String query, {
    int page = 1,
    String sort = 'relevant',
    String provider = 'unsplash',
    int limit = 3,
    String media = 'photo',
    String? orientation,
  }) async {
    calls++;
    return result;
  }
}

ShareBackgroundsResult stockResult() => const ShareBackgroundsResult(
      items: [
        ShareBackground(
          id: 'bg1',
          url: 'https://i.example.com/1.jpg',
          photographer: 'LP',
          username: 'lp',
          attributionUrl: 'https://unsplash.example.com/LP',
          provider: 'unsplash',
        ),
      ],
      page: 1,
      degraded: false,
    );

ShareBackgroundsResult emptyResult() => const ShareBackgroundsResult(
      items: [],
      page: 1,
      degraded: false,
    );

/// Harness: FToaster wajib (sheet memanggil showFToast saat stok gagal).
Widget shareApp(ShareBackgroundRepository backgrounds, {WordDetail? detail}) {
  return MaterialApp(
    locale: const Locale('id'),
    localizationsDelegates: [
      ...AppLocalizations.localizationsDelegates,
      ...FLocalizations.localizationsDelegates,
    ],
    supportedLocales: const [Locale('id')],
    builder: (context, child) => FTheme(
      data: foruiPalettes['zinc']!.light.touch,
      child: FToaster(child: child!),
    ),
    home: Builder(
      builder: (context) => Scaffold(
        body: FButton(
          onPress: () => showWordShareSheet(
            context,
            detail: detail ?? detailFixture(),
            backgrounds: backgrounds,
          ),
          child: const Text('buka sheet'),
        ),
      ),
    ),
  );
}

Future<void> scrollToText(WidgetTester tester, String text) async {
  // ListView lazy: item di luar viewport belum di tree, jadi drag manual
  // sampai finder menemukan target (bukan scrollUntilVisible).
  final scrollable = find
      .byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      )
      .first;
  for (var i = 0; i < 15; i++) {
    if (find.text(text).evaluate().isNotEmpty) break;
    await tester.drag(scrollable, const Offset(0, -180));
    await tester.pumpAndSettle();
  }
  await tester.pumpAndSettle();
}

Future<void> openSheet(WidgetTester tester) async {
  await tester.tap(find.text('buka sheet'));
  await tester.pump(); // showModalBottomSheet masuk
  await tester.pumpAndSettle(); // animasi + postFrame _loadBackgrounds
  await tester.pumpAndSettle(); // rebuild hasil load
}

void main() {
  group('buildShareQuery', () {
    WordDetail detail({
      List<WordMeaning> meanings = const [],
      List<WordCategory> categories = const [
        WordCategory(id: 'cat-hewan', name: 'hewan'),
      ],
    }) =>
        WordDetail(
          id: '01DDDDDDDD',
          lemma: 'apam',
          languageId: 'lang-1',
          wordType: 'word',
          status: 'published',
          isVerified: true,
          isCorrected: false,
          meanings: meanings,
          categories: categories,
        );

    test('padanan direct + kategori', () {
      const meaning = WordMeaning(
        id: 'm1',
        orderIndex: 0,
        translations: [WordTranslation(text: 'kumis', type: 'direct')],
      );
      expect(buildShareQuery(detail(meanings: [meaning]), meaning),
          'kumis hewan');
    });

    test('tanpa padanan & kategori -> fallback umum', () {
      const meaning = WordMeaning(id: 'm1', orderIndex: 0);
      expect(buildShareQuery(detail(meanings: [meaning], categories: const []),
          meaning), 'indonesia culture');
    });

    test('tanpa direct -> terjemahan pertama', () {
      const meaning = WordMeaning(
        id: 'm1',
        orderIndex: 0,
        translations: [
          WordTranslation(text: 'kumis', type: 'descriptive'),
          WordTranslation(text: 'jenggot', type: 'idiomatic'),
        ],
      );
      expect(buildShareQuery(detail(meanings: [meaning]), meaning),
          'kumis hewan');
    });

    test('trim & buang kategori kosong', () {
      const meaning = WordMeaning(
        id: 'm1',
        orderIndex: 0,
        translations: [WordTranslation(text: '  kumis  ', type: 'direct')],
      );
      expect(
        buildShareQuery(
          detail(
            meanings: [meaning],
            categories: const [WordCategory(id: 'x', name: '  ')],
          ),
          meaning,
        ),
        'kumis',
      );
    });
  });

  group('pickPadanan', () {
    test('null bila tanpa terjemahan', () {
      expect(pickPadanan(const WordMeaning(id: 'm1', orderIndex: 0)), isNull);
    });

    test('direct diutamakan di antara terjemahan', () {
      const m = WordMeaning(
        id: 'm1',
        orderIndex: 0,
        translations: [
          WordTranslation(text: 'ok', type: 'descriptive'),
          WordTranslation(text: 'selamat', type: 'direct'),
        ],
      );
      expect(pickPadanan(m), 'selamat');
    });
  });

  group('senseLineFromMeaning', () {
    test('definition "-" / kosong -> null', () {
      const m = WordMeaning(
        id: 'm1',
        orderIndex: 0,
        wordClassCode: 'n',
        definition: '- ',
        translations: [WordTranslation(text: 'kumis', type: 'direct')],
      );
      final line = senseLineFromMeaning(m);
      expect(line.definition, isNull);
      expect(line.padanan, 'kumis');
      expect(line.wordClassBracket, '[n]');
    });
  });

  group('senseLinesForCard', () {
    final meanings = [
      const WordMeaning(
        id: 'm2',
        orderIndex: 2,
        definition: 'd2',
        translations: [WordTranslation(text: 'a2', type: 'direct')],
      ),
      const WordMeaning(
        id: 'm0',
        orderIndex: 0,
        definition: 'd0',
        translations: [WordTranslation(text: 'a0', type: 'direct')],
      ),
      const WordMeaning(
        id: 'm1',
        orderIndex: 1,
        definition: 'd1',
        translations: [WordTranslation(text: 'a1', type: 'direct')],
      ),
      const WordMeaning(
        id: 'm3',
        orderIndex: 3,
        definition: 'd3',
        translations: [WordTranslation(text: 'a3', type: 'direct')],
      ),
    ];

    test('allMeanings false -> hanya makna terpilih', () {
      final out = senseLinesForCard(
        meanings,
        allMeanings: false,
        selected: meanings[0],
      );
      expect(out.length, 1);
      expect(out.first.definition, 'd2');
    });

    test('semua makna urut orderIndex, maks 3', () {
      final out = senseLinesForCard(
        meanings,
        allMeanings: true,
        selected: meanings[0],
        max: 3,
      );
      expect(out.map((e) => e.definition).toList(), ['d0', 'd1', 'd2']);
    });

    test('satu makna -> tetap list 1 walau all true', () {
      const single = WordMeaning(
        id: 'm1',
        orderIndex: 0,
        definition: 'd1',
        translations: [WordTranslation(text: 'k1', type: 'direct')],
      );
      final out = senseLinesForCard(
        [single],
        allMeanings: true,
        selected: single,
      );
      expect(out.length, 1);
    });
  });

  group('spellingVariantsLine', () {
    test('dedupe case-insensitive + buang kosong', () {
      const detail = WordDetail(
        id: '01D',
        lemma: 'apam',
        languageId: 'lang-1',
        wordType: 'word',
        status: 'published',
        isVerified: true,
        isCorrected: false,
        variants: [
          WordVariant(form: 'apam', variantType: 'alternative'),
          WordVariant(form: 'Apam', variantType: 'alternative'),
          WordVariant(form: '', variantType: 'alternative'),
          WordVariant(form: 'apamban', variantType: 'alternative'),
        ],
      );
      expect(spellingVariantsLine(detail), 'apamban');
    });

    test('tanpa varian -> null', () {
      const detail = WordDetail(
        id: '01D',
        lemma: 'apam',
        languageId: 'lang-1',
        wordType: 'word',
        status: 'published',
        isVerified: true,
        isCorrected: false,
      );
      expect(spellingVariantsLine(detail), isNull);
    });
  });

  group('buildCardData', () {
    const meaning = WordMeaning(
      id: 'm1',
      orderIndex: 0,
      wordClassCode: 'n',
      wordClassName: 'kata benda',
      definition: 'def',
      translations: [WordTranslation(text: 'kumis', type: 'direct')],
      examples: [WordExample(id: 'e1', sourceSentence: 'Contoh aba-aba')],
    );

    WordDetail detail(List<WordMeaning> meanings) => WordDetail(
          id: '01DDDDDDDD',
          lemma: 'apam',
          languageId: 'lang-1',
          wordType: 'word',
          status: 'published',
          isVerified: true,
          isCorrected: false,
          meanings: meanings,
          variants: const [
            WordVariant(form: 'apamban', variantType: 'alternative'),
          ],
        );

    test('field lengkap + contoh + varian', () {
      final data = buildCardData(
        detail: detail([meaning]),
        meaning: meaning,
        settings: const ShareEditorSettings(showExample: true),
        photographer: 'LP',
        provider: 'unsplash',
        license: 'CC BY 2.0',
        source: 'flickr',
      );
      expect(data.lemma, 'apam');
      expect(data.padanan, 'kumis');
      expect(data.exampleSentence, 'Contoh aba-aba');
      expect(data.variantsLine, 'apamban');
      expect(data.trustLabel, 'Terverifikasi');
      expect(data.wordClassBracket, '[n]');
      expect(data.senses.length, 1);
    });

    test('showExample false -> exampleSentence null', () {
      final data = buildCardData(
        detail: detail([meaning]),
        meaning: meaning,
        settings: const ShareEditorSettings(showExample: false),
      );
      expect(data.exampleSentence, isNull);
    });

    test('allMeanings true -> senses semua makna (maks 3, urut)', () {
      final m2 = const WordMeaning(
        id: 'm2',
        orderIndex: 1,
        definition: 'def2',
        translations: [WordTranslation(text: 'kumiskudu', type: 'direct')],
      );
      final data = buildCardData(
        detail: detail([meaning, m2]),
        meaning: meaning,
        settings: const ShareEditorSettings(showAllMeanings: true),
      );
      expect(data.senses.map((s) => s.definition), ['def', 'def2']);
    });
  });

  group('sheet share kata', () {
    testWidgets('render: judul, chip rasio, template, tombol', (tester) async {
      await tester.pumpWidget(shareApp(_FakeBg(stockResult())));
      await openSheet(tester);

      expect(find.text('Bagikan kartu'), findsOneWidget);
      expect(find.text('9:16'), findsOneWidget);
      expect(find.text('Penuh'), findsOneWidget);
      expect(find.text('Simpan'), findsOneWidget);
      expect(find.text('Bagikan'), findsOneWidget);

      // Seksi editor di bawah ListView: perlu scroll dulu.
      await scrollToText(tester, 'Klasik');
      expect(find.text('Klasik'), findsOneWidget);
      await scrollToText(tester, 'Semua');
      expect(find.text('Semua'), findsOneWidget);
      expect(find.text('Makna 2'), findsOneWidget);
    });

    testWidgets('stok gagal -> chip Tanpa latar terpilih + toast', (tester) async {
      await tester.pumpWidget(shareApp(_FakeBg(emptyResult())));
      await openSheet(tester);

      expect(find.text('Tanpa\nlatar'), findsOneWidget);
      // Hint di dalam sheet + toast dari FToaster.
      expect(
        find.textContaining('Latar stok tidak tersedia'),
        findsWidgets,
      );
    });

    testWidgets('ganti template poster (tanpa foto) -> chip none', (tester) async {
      await tester.pumpWidget(shareApp(_FakeBg(stockResult())));
      await openSheet(tester);

      await tester.tap(find.text('Poster'));
      await tester.pumpAndSettle();

      // forcesNoPhoto -> sumber latar dipaksa none.
      expect(find.text('Tanpa\nlatar'), findsOneWidget);
    });

    testWidgets('kontrol editor: switch & slider ukuran teks', (tester) async {
      await tester.pumpWidget(shareApp(_FakeBg(stockResult())));
      await openSheet(tester);

      // Switch: scroll ke baris pertama, lalu tap semua FSwitch terlihat.
      await scrollToText(tester, 'Tampilkan kelas kata');
      for (var i = 0; i < 6; i++) {
        final sw = find.byType(FSwitch);
        if (sw.evaluate().length <= i) break;
        await tester.tap(sw.at(i));
        await tester.pumpAndSettle();
      }

      // Slider lemma & body (ubah nilai -> onChanged).
      final sliders = find.byType(Slider);
      expect(sliders, findsAtLeastNWidgets(2));
      await tester.drag(sliders.first, const Offset(30, 0));
      await tester.pumpAndSettle();
      await tester.drag(sliders.at(1), const Offset(30, 0));
      await tester.pumpAndSettle();

      // Slider overlay (template default unsplash pakai overlay).
      if (sliders.evaluate().length >= 3) {
        await tester.drag(sliders.at(2), const Offset(30, 0));
        await tester.pumpAndSettle();
      }

    });

    testWidgets('template bolak-balik: poster lalu penuh kembali', (tester) async {
      await tester.pumpWidget(shareApp(_FakeBg(stockResult())));
      await openSheet(tester);

      // Poster: forcesNoPhoto -> bgSource none.
      await tester.tap(find.text('Poster'));
      await tester.pumpAndSettle();
      expect(find.text('Tanpa\nlatar'), findsOneWidget);

      // Kembali ke Penuh: bgSource none + items ada -> balik ke stock.
      await tester.tap(find.text('Penuh'));
      await tester.pumpAndSettle();
    });

    testWidgets('tutup sheet lewat tombol silang', (tester) async {
      await tester.pumpWidget(shareApp(_FakeBg(stockResult())));
      await openSheet(tester);

      await tester.tap(find.byIcon(Icons.close).first);
      await tester.pumpAndSettle();

      expect(find.text('Bagikan kartu'), findsNothing);
      expect(find.text('buka sheet'), findsOneWidget);
    });

    testWidgets('pilih makna kedua -> reload latar', (tester) async {
      final bg = _FakeBg(stockResult());
      await tester.pumpWidget(shareApp(bg));
      await openSheet(tester);
      final callsAfterOpen = bg.calls;

      await scrollToText(tester, 'Makna 2');
      await tester.tap(find.text('Makna 2'));
      await tester.pumpAndSettle();
      await tester.pumpAndSettle();

      expect(bg.calls, greaterThan(callsAfterOpen));
    });
  });
}
