import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/dictionary/data/datasources/dictionary_local_datasource.dart';
import 'package:sambasku_mobile/features/dictionary/data/providers/dictionary_data_providers.dart';
import 'package:sambasku_mobile/features/dictionary/domain/entities/word_detail.dart';
import 'package:sambasku_mobile/features/dictionary/domain/entities/word_of_day.dart';
import 'package:sambasku_mobile/features/dictionary/domain/failures/dictionary_failure.dart';
import 'package:sambasku_mobile/features/dictionary/domain/repositories/dictionary_repository.dart';
import 'package:sambasku_mobile/features/dictionary/presentation/dictionary_labels.dart';
import 'package:sambasku_mobile/features/dictionary/presentation/pages/word_detail_page.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';
import 'package:sambasku_mobile/shared/utils/public_account_name.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

final _l10n = lookupAppLocalizations(const Locale('id'));

WordDetail _detail({
  WordVerifier? createdBy,
  String? contributorName,
  List<WordMeaning> meanings = const [],
}) => WordDetail(
  id: 'w1',
  lemma: 'pais',
  languageId: 'lang-1',
  wordType: 'word',
  status: 'published',
  isVerified: true,
  isCorrected: false,
  createdBy: createdBy,
  contributorName: contributorName,
  meanings: meanings,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('label atribusi pakai contributorName jika createdBy kosong', () {
    final label = creatorAttributionLabel(
      _detail(contributorName: 'Siti Aminah'),
      _l10n,
    );
    expect(label, 'Diusulkan oleh Siti Aminah');
  });

  test('contributorName kosong tidak jadi label', () {
    expect(
      creatorAttributionLabel(_detail(contributorName: '  '), _l10n),
      isNull,
    );
  });

  test('label atribusi online tetap dari createdBy', () {
    final label = creatorAttributionLabel(
      _detail(
        createdBy: const WordVerifier(
          username: 'siti',
          displayName: 'Siti Aminah',
          role: 'contributor',
        ),
        contributorName: 'Nama Offline',
      ),
      _l10n,
    );
    expect(label, 'Diusulkan oleh Siti Aminah');
  });

  test('nama offline tanpa username tidak bisa ditaut ke profil', () {
    expect(isLinkablePublicUsername(null), isFalse);
    expect(isLinkablePublicUsername(''), isFalse);
  });

  test('withMeanings menjaga contributorName', () {
    final next = _detail(contributorName: 'Siti Aminah').withMeanings(const [
      WordMeaning(id: 'm1', orderIndex: 0, contributorName: 'Budi'),
    ]);
    expect(next.contributorName, 'Siti Aminah');
    expect(next.meanings.single.contributorName, 'Budi');
  });

  group('sqlite lokal', () {
    late Database db;
    late DictionaryLocalDatasource ds;
    late String tmpPath;

    setUpAll(() async {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    });

    tearDown(() async {
      await db.close();
      final file = File(tmpPath);
      if (file.existsSync()) file.deleteSync();
    });

    Future<void> openCopy() async {
      final asset = File('assets/data/database.sqlite');
      expect(asset.existsSync(), isTrue);
      tmpPath =
          '${Directory.systemTemp.path}/lemma_contrib_${DateTime.now().microsecondsSinceEpoch}.sqlite';
      await asset.copy(tmpPath);
      db = await openDatabase(tmpPath, singleInstance: false);
      ds = DictionaryLocalDatasource(db);
    }

    test(
      'sqlite tanpa contributor_name: detail tetap ter-map, nama null',
      () async {
        await openCopy();
        final cols = await db.rawQuery('PRAGMA table_info(words)');
        expect(cols.any((c) => c['name'] == 'contributor_name'), isFalse);
        final detail = await ds.getWordByLemma('pais');
        expect(detail, isNotNull);
        expect(detail!.createdBy, isNull);
        expect(detail.contributorName, isNull);
        expect(detail.meanings, isNotEmpty);
        expect(detail.meanings.every((m) => m.contributorName == null), isTrue);
      },
    );

    test('sqlite dengan contributor_name: lemma dan makna terisi', () async {
      await openCopy();
      await db.execute('ALTER TABLE words ADD COLUMN contributor_name TEXT');
      await db.execute('ALTER TABLE meanings ADD COLUMN contributor_name TEXT');
      final word = await db.query(
        'words',
        columns: ['id'],
        where: "lower(lemma) = 'pais' AND status = 'published'",
        limit: 1,
      );
      expect(word, isNotEmpty);
      final wordId = word.first['id']! as String;
      await db.update(
        'words',
        {'contributor_name': 'Siti Aminah'},
        where: 'id = ?',
        whereArgs: [wordId],
      );
      await db.update(
        'meanings',
        {'contributor_name': 'Budi Santoso'},
        where: 'word_id = ? AND status = ?',
        whereArgs: [wordId, 'published'],
      );

      final detail = await ds.getWordByLemma('pais');
      expect(detail, isNotNull);
      expect(detail!.createdBy, isNull);
      expect(detail.contributorName, 'Siti Aminah');
      expect(detail.meanings, isNotEmpty);
      expect(
        detail.meanings.every((m) => m.contributorName == 'Budi Santoso'),
        isTrue,
      );

      await db.update(
        'words',
        {'contributor_name': '  '},
        where: 'id = ?',
        whereArgs: [wordId],
      );
      final blank = await ds.getWordByLemma('pais');
      expect(blank!.contributorName, isNull);
    });
  });

  testWidgets('detail offline tampil nama tanpa buka profil', (tester) async {
    tester.view.physicalSize = const Size(400, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    const wordId = '01AAAAAAAAAAAAAAAAAAAAAAAA';
    final detail = WordDetail(
      id: wordId,
      lemma: 'pais',
      languageId: 'lang-1',
      wordType: 'word',
      status: 'published',
      isVerified: true,
      isCorrected: false,
      contributorName: 'Siti Aminah',
      meanings: const [
        WordMeaning(
          id: 'm1',
          orderIndex: 0,
          definition: 'lauk',
          contributorName: 'Siti Aminah',
        ),
      ],
    );

    final router = GoRouter(
      initialLocation: '/words/$wordId',
      routes: [
        GoRoute(
          path: '/words/:id',
          builder: (context, state) =>
              WordDetailPage(wordId: state.pathParameters['id']!),
        ),
        GoRoute(
          path: '/users/:username',
          builder: (context, state) => const Scaffold(body: Text('PROFILE')),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dictionaryRepositoryProvider.overrideWithValue(_DetailRepo(detail)),
        ],
        child: MaterialApp.router(
          theme: foruiPalettes['zinc']!.light.touch
              .toApproximateMaterialTheme(),
          localizationsDelegates: [
            ...AppLocalizations.localizationsDelegates,
            ...FLocalizations.localizationsDelegates,
          ],
          supportedLocales: const [Locale('id')],
          locale: const Locale('id'),
          routerConfig: router,
          builder: (context, child) => FTheme(
            data: foruiPalettes['zinc']!.light.touch,
            child: FToaster(child: child!),
          ),
        ),
      ),
    );
    await tester.runAsync(() async {
      for (var i = 0; i < 5; i++) {
        await Future<void>.delayed(Duration.zero);
      }
    });
    await tester.pumpAndSettle();

    expect(find.text('Diusulkan oleh Siti Aminah'), findsOneWidget);
    await tester.tap(find.text('Diusulkan oleh Siti Aminah'));
    await tester.pumpAndSettle();
    expect(find.text('PROFILE'), findsNothing);
    expect(find.text('Diusulkan oleh Siti Aminah'), findsOneWidget);
  });

  testWidgets('multi makna beda nama: baris oleh tampil tanpa taut profil', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    const wordId = '01BBBBBBBBBBBBBBBBBBBBBBBB';
    final detail = WordDetail(
      id: wordId,
      lemma: 'pais',
      languageId: 'lang-1',
      wordType: 'word',
      status: 'published',
      isVerified: true,
      isCorrected: false,
      meanings: const [
        WordMeaning(
          id: 'm1',
          orderIndex: 0,
          definition: 'lauk',
          contributorName: 'Siti Aminah',
        ),
        WordMeaning(
          id: 'm2',
          orderIndex: 1,
          definition: 'kue',
          contributorName: 'Budi Santoso',
        ),
      ],
    );

    final router = GoRouter(
      initialLocation: '/words/$wordId',
      routes: [
        GoRoute(
          path: '/words/:id',
          builder: (context, state) =>
              WordDetailPage(wordId: state.pathParameters['id']!),
        ),
        GoRoute(
          path: '/users/:username',
          builder: (context, state) => const Scaffold(body: Text('PROFILE')),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dictionaryRepositoryProvider.overrideWithValue(_DetailRepo(detail)),
        ],
        child: MaterialApp.router(
          theme: foruiPalettes['zinc']!.light.touch
              .toApproximateMaterialTheme(),
          localizationsDelegates: [
            ...AppLocalizations.localizationsDelegates,
            ...FLocalizations.localizationsDelegates,
          ],
          supportedLocales: const [Locale('id')],
          locale: const Locale('id'),
          routerConfig: router,
          builder: (context, child) => FTheme(
            data: foruiPalettes['zinc']!.light.touch,
            child: FToaster(child: child!),
          ),
        ),
      ),
    );
    await tester.runAsync(() async {
      for (var i = 0; i < 5; i++) {
        await Future<void>.delayed(Duration.zero);
      }
    });
    await tester.pumpAndSettle();

    expect(find.text('oleh Siti Aminah'), findsOneWidget);
    expect(find.text('oleh Budi Santoso'), findsOneWidget);
    await tester.tap(find.text('oleh Siti Aminah'));
    await tester.pumpAndSettle();
    expect(find.text('PROFILE'), findsNothing);
  });
}

class _DetailRepo implements DictionaryRepository {
  _DetailRepo(this.detail);

  final WordDetail detail;

  @override
  Future<Either<DictionaryFailure, WordDetail>> getWordById(
    String id, {
    bool forceRefresh = false,
    String? focusMeaningId,
    bool includeUnverified = false,
  }) async => Either.right(detail);

  @override
  Future<Either<DictionaryFailure, WordDetail>> getWordByLemma(
    String lemma, {
    bool forceRefresh = false,
    String? focusMeaningId,
    bool includeUnverified = false,
  }) async => Either.right(detail);

  @override
  Future<Either<DictionaryFailure, WordOfDay?>> getWordOfDay({
    bool forceRefresh = false,
  }) async => Either.right(null);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}
