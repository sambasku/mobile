import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:fpdart/fpdart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/models/api_response.dart';
import 'package:sambasku_mobile/core/network/network_providers.dart';
import 'package:sambasku_mobile/core/services/analytics_service.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/contribution/domain/entities/submit_word_result.dart';
import 'package:sambasku_mobile/features/contribution/domain/failures/contribution_failure.dart';
import 'package:sambasku_mobile/features/contribution/domain/providers/contribution_domain_providers.dart';
import 'package:sambasku_mobile/features/contribution/domain/usecases/submit_anon_word_use_case.dart';
import 'package:sambasku_mobile/features/contribution/presentation/pages/contribute_page.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';
import 'package:sambasku_mobile/shared/state/form_draft_attachments.dart';
import 'package:sambasku_mobile/shared/state/local_form_draft_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _ReferenceAdapter implements HttpClientAdapter {
  static const _data = <String, List<Map<String, Object?>>>{
    'word-classes': [
      {'id': 'wc-umum', 'name': 'Umum', 'code': 'umum'},
      {'id': 'wc-v', 'name': 'Verba', 'code': 'v'},
    ],
    'languages': [
      {'id': 'lang-sbs', 'name': 'Sambas', 'code': 'SBS'},
      {'id': 'lang-idn', 'name': 'Indonesia', 'code': 'IDN'},
    ],
    'dialects': [
      {'id': 'd-umum', 'name': 'Umum', 'code': 'umum', 'is_default': true},
      {'id': 'd-pmk', 'name': 'Pemangkat', 'code': 'pmk'},
    ],
  };

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString(
    jsonEncode({'data': _data[options.uri.pathSegments.last] ?? const []}),
    200,
    headers: {
      Headers.contentTypeHeader: ['application/json'],
    },
  );

  @override
  void close({bool force = false}) {}
}

class _CapturingSubmit implements SubmitAnonWordUseCase {
  _CapturingSubmit([
    this.failure = const ContributionFailure(
      'berhenti',
      errorCode: 'RATE_LIMITED',
    ),
  ]);

  final ContributionFailure failure;
  SubmitAnonWordParams? params;

  @override
  Future<Either<ContributionFailure, SubmitWordResult>> call(
    SubmitAnonWordParams params,
  ) async {
    this.params = params;
    return Either.left(failure);
  }
}

/// Baris "Tambah info lain": tiap baris membuka panel, dan isinya ikut
/// terkirim bersama form utama.
void main() {
  setUpAll(() async {
    // Font asli: huruf font tes bawaan dua kali lebih lebar, jadi cek "muat
    // di layar kecil" tidak bermakna.
    final font = FontLoader(FTypeface.defaultFontFamily)
      ..addFont(rootBundle.load('packages/forui/assets/fonts/inter/Inter.ttf'));
    await font.load();
  });

  setUp(() {
    AnalyticsService.debugReset();
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    LocalFormDraftStore.instance.clearMemoryOnly();
  });

  tearDown(AnalyticsService.debugReset);

  Future<void> pumpForm(
    WidgetTester tester, {
    _CapturingSubmit? usecase,
    Size size = const Size(400, 1000),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final theme = foruiPalettes['zinc']!.light.touch;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dioProvider.overrideWithValue(
            Dio()..httpClientAdapter = _ReferenceAdapter(),
          ),
          submitAnonWordUseCaseProvider.overrideWithValue(
            usecase ?? _CapturingSubmit(),
          ),
        ],
        child: MaterialApp(
          theme: theme.toApproximateMaterialTheme(),
          localizationsDelegates: const [
            ...AppLocalizations.localizationsDelegates,
            ...FLocalizations.localizationsDelegates,
          ],
          supportedLocales: const [Locale('id')],
          locale: const Locale('id'),
          // Seperti app.dart: tema di atas Navigator supaya panel ikut.
          builder: (_, child) => FTheme(
            data: theme,
            child: FToaster(child: child!),
          ),
          home: const ContributePage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder field(int index) => find.byType(EditableText).at(index);

  /// Field teks di panel yang sedang terbuka.
  Finder panelField(int index) => find
      .descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(EditableText),
      )
      .at(index);

  Future<void> tapText(WidgetTester tester, String text) async {
    final target = find.text(text).last;
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Future<void> fillMain(WidgetTester tester) async {
    await tester.enterText(field(0), 'makatn');
    await tester.enterText(field(1), 'makan');
    await tester.pumpAndSettle();
  }

  Future<SubmitAnonWordParams> submit(
    WidgetTester tester,
    _CapturingSubmit usecase,
  ) async {
    await tester.tap(find.text('Kirim'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(usecase.params, isNotNull);
    // Habiskan timer toast.
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    return usecase.params!;
  }

  testWidgets('jenis yang dipilih di panel ikut terkirim', (tester) async {
    final usecase = _CapturingSubmit();
    await pumpForm(tester, usecase: usecase);
    await fillMain(tester);

    await tapText(tester, 'Jenis dan kategori');
    await tapText(tester, 'Peribahasa');
    await tapText(tester, 'Simpan');
    expect(find.text('Peribahasa'), findsOneWidget);

    expect((await submit(tester, usecase)).wordType, 'peribahasa');
  });

  testWidgets('panel makna: makna kedua wajib terisi, lalu ikut terkirim', (
    tester,
  ) async {
    final usecase = _CapturingSubmit();
    await pumpForm(tester, usecase: usecase);
    await fillMain(tester);

    await tapText(tester, 'Makna');
    expect(find.text('Makna 1'), findsOneWidget);
    // Terjemahan dari form utama terbawa.
    expect(find.text('makan'), findsNWidgets(2));
    await tapText(tester, 'Tambah makna');
    await tapText(tester, 'Simpan');
    // Panel tetap terbuka dengan pesan.
    expect(find.text('Makna 2'), findsOneWidget);

    await tester.ensureVisible(panelField(3));
    await tester.enterText(panelField(3), 'menyantap hidangan');
    await tester.pumpAndSettle();
    await tapText(tester, 'Simpan');
    expect(find.text('2 makna · makan, menyantap hidangan'), findsOneWidget);

    final meanings = (await submit(tester, usecase)).meanings;
    expect(meanings, hasLength(2));
    expect(meanings[0].translationTexts, ['makan']);
    expect(meanings[0].definition, '-');
    expect(meanings[0].isHaveDefinition, isFalse);
    expect(meanings[1].translationTexts, isEmpty);
    expect(meanings[1].isHaveTranslation, isFalse);
    expect(meanings[1].definition, 'menyantap hidangan');
    expect(meanings[1].isHaveDefinition, isTrue);
    expect(meanings[1].wordClassId, 'wc-umum');
  });

  testWidgets('menutup panel tanpa Simpan membuang perubahan', (tester) async {
    await pumpForm(tester);
    await tapText(tester, 'Jenis dan kategori');
    await tapText(tester, 'Peribahasa');
    await tester.tap(find.byTooltip('Tutup'));
    await tester.pumpAndSettle();
    expect(find.text('Peribahasa'), findsNothing);
    expect(find.text('Kata atau peribahasa, dan topiknya'), findsOneWidget);
  });

  testWidgets('gaya bahasa yang bertentangan ditolak di panel', (tester) async {
    final usecase = _CapturingSubmit();
    await pumpForm(tester, usecase: usecase);
    await fillMain(tester);

    await tapText(tester, 'Gaya bahasa');
    await tapText(tester, 'Halus');
    await tapText(tester, 'Kasar');
    final l10n = AppLocalizations.of(
      tester.element(find.byType(ContributePage)),
    );
    expect(find.text(l10n.contributeRegisterConflict), findsOneWidget);
    await tapText(tester, 'Simpan');

    expect((await submit(tester, usecase)).usageLabels, ['halus']);
  });

  testWidgets('cara baca dan dialek ikut terkirim', (tester) async {
    final usecase = _CapturingSubmit();
    await pumpForm(tester, usecase: usecase);
    await fillMain(tester);

    await tapText(tester, 'Cara baca dan dialek');
    await tester.enterText(panelField(0), 'makatn');
    await tapText(tester, 'Umum');
    await tapText(tester, 'Pemangkat');
    await tapText(tester, 'Simpan');
    expect(find.text('makatn · Pemangkat'), findsOneWidget);

    final params = await submit(tester, usecase);
    expect(params.pronunciationValue, 'makatn');
    expect(params.dialectId, 'd-pmk');
  });

  testWidgets('error server untuk isian di panel tampil di barisnya', (
    tester,
  ) async {
    final usecase = _CapturingSubmit(
      const ContributionFailure(
        'Gagal validasi',
        errorCode: 'VALIDATION_ERROR',
        details: [
          ApiErrorDetail(
            field: 'meanings.0.word_class_id',
            message: 'Kelas kata tidak dikenal',
          ),
        ],
      ),
    );
    await pumpForm(tester, usecase: usecase);
    await fillMain(tester);
    await submit(tester, usecase);
    expect(find.text('Kelas kata tidak dikenal'), findsOneWidget);
  });

  testWidgets('tombol kosongkan muncul saat ada isian dan mengosongkan semua', (
    tester,
  ) async {
    await pumpForm(tester);
    expect(find.byIcon(FLucideIcons.trash), findsNothing);
    await fillMain(tester);
    await tapText(tester, 'Jenis dan kategori');
    await tapText(tester, 'Peribahasa');
    await tapText(tester, 'Simpan');

    await tester.tap(find.byIcon(FLucideIcons.trash));
    await tester.pumpAndSettle();
    await tapText(tester, 'Kosongkan');

    expect(find.text('makan'), findsNothing);
    expect(find.text('Peribahasa'), findsNothing);
    expect(find.byIcon(FLucideIcons.trash), findsNothing);
  });

  group('draft dari versi dua mode', () {
    setUp(() {
      // path_provider tidak ada di widget test: pakai folder tmp.
      final dir = Directory.systemTemp.createTempSync('contribute_draft_test');
      formDraftDocumentsRootOverride = dir;
      addTearDown(() {
        formDraftDocumentsRootOverride = null;
        dir.deleteSync(recursive: true);
      });
    });

    Future<void> seed(Map<String, dynamic> payload) =>
        LocalFormDraftStore.instance.save('lemma:contribute:new:blank', {
          'lemma': 'makatn',
          'meanings': [
            {'definition': '-', 'translation': 'santap'},
          ],
          'standardTranslation': 'makan',
          'standardDefinition': 'memasukkan makanan',
          ...payload,
        });

    testWidgets('mode Sederhana memakai isian terpisahnya', (tester) async {
      await seed({'advanced': false});
      await pumpForm(tester);
      expect(find.text('makan'), findsOneWidget);
      expect(find.text('memasukkan makanan'), findsOneWidget);
    });

    testWidgets('mode Lengkap memakai daftar maknanya', (tester) async {
      await seed({'advanced': true});
      await pumpForm(tester);
      expect(find.text('santap'), findsOneWidget);
      // Tanda strip lama tidak ikut tampil sebagai penjelasan arti.
      expect(find.text('-'), findsNothing);
    });
  });

  testWidgets('form dan semua panel muat di layar kecil berhuruf besar', (
    tester,
  ) async {
    await pumpForm(tester, size: const Size(320, 568), textScale: 1.5);
    for (final row in const [
      'Makna',
      'Jenis dan kategori',
      'Gaya bahasa',
      'Ejaan lain dan sinonim',
      'Cara baca dan dialek',
    ]) {
      await tester.scrollUntilVisible(
        find.text(row),
        80,
        scrollable: find.byType(Scrollable).first,
      );
      await tapText(tester, row);
      expect(find.byType(BottomSheet), findsOneWidget, reason: row);
      expect(tester.takeException(), isNull, reason: row);
      await tapText(tester, 'Simpan');
      expect(find.byType(BottomSheet), findsNothing, reason: row);
    }
  });
}
