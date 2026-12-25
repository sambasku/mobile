import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/review/data/repositories/word_suggestion_review_repository_impl.dart';
import 'package:sambasku_mobile/features/review/domain/entities/word_suggestion_review.dart';
import 'package:sambasku_mobile/features/review/presentation/pages/review_suggestion_detail_page.dart';
import 'package:sambasku_mobile/features/review/presentation/providers/review_suggestions_providers.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

/// Bentuk persis `GET /admin/word-suggestions/:id` (diff dari API).
Map<String, dynamic> _body() => {
  'success': true,
  'data': {
    'suggestion': {
      'id': 's1',
      'word_id': 'w1',
      'word_lemma': 'palloh',
      'contributor_id': 'u1',
      'contributor_username': 'ngah',
      'reason': 'Ubah makna',
      'reason_code': 'other',
      'status': 'pending',
      'created_at': '2026-11-30T01:05:00.000Z',
      'proposed_changes': <String, dynamic>{},
    },
    'diff': {
      'lemma': {'current': 'palloh', 'proposed': 'palloh', 'changed': false},
      'notes': {'changed': false},
      'word_type': {'changed': false},
      'meanings': [
        {
          'meaning_id': 'm1',
          'changes': [
            {
              'label': 'Kelas kata',
              'current': 'Belum Diketahui',
              'proposed': 'Kata Sifat',
              'changed': true,
            },
            {
              'label': 'Definisi',
              'current': 'sesuatu yang lama',
              'proposed': 'sesuatu yang baru',
              'changed': true,
            },
            {
              'label': 'Definisi',
              'current': 'tidak berubah',
              'proposed': 'tidak berubah',
              'changed': false,
            },
          ],
        },
        {
          'meaning_id': null,
          'changes': [
            {'current': null, 'proposed': 'makna tambahan', 'changed': true},
            {'current': null, 'proposed': 'additional', 'changed': true},
          ],
        },
      ],
      'examples': [
        {
          'example_id': 'e1',
          'changes': [
            {
              'label': 'Kalimat contoh',
              'current': 'kalimat lama',
              'proposed': null,
              'changed': true,
            },
          ],
        },
      ],
      'pronunciations': <dynamic>[],
      'categories': {'added': <String>[], 'removed': <String>[]},
      'usage_labels': {
        'added': ['kasar'],
        'removed': <String>[],
      },
      'relations': {
        'added': [
          {'relation_type': 'synonym', 'lemma': 'indah'},
        ],
        'removed': <dynamic>[],
      },
      'variants': {'added': <dynamic>[], 'removed': <dynamic>[]},
      'groups': {
        'joined': [
          {'group_id': 'g1', 'name': 'Kelompok A'},
        ],
        'left': <dynamic>[],
        'created': <dynamic>[],
      },
      'images': {'added': <dynamic>[], 'removed': <dynamic>[]},
    },
  },
};

Dio _dio() => Dio()..httpClientAdapter = _FakeAdapter(_body());

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.body);

  final Map<String, dynamic> body;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString(
    jsonEncode(body),
    200,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}

void main() {
  test('detail usulan: isi diff makna/contoh/relasi ikut diparse', () async {
    final repo = WordSuggestionReviewRepositoryImpl(_dio());
    final detail = (await repo.detail(
      's1',
    )).getOrElse((l) => throw StateError('harus sukses'));

    expect(detail.meanings, hasLength(2));
    final first = detail.meanings[0];
    expect(first.isNew, isFalse);
    // Field tidak berubah dibuang.
    expect(first.changes, hasLength(2));
    expect(first.changes[0].kind, WordSuggestionDiffKind.wordClass);
    expect(first.changes[0].current, 'Belum Diketahui');
    expect(first.changes[0].proposed, 'Kata Sifat');
    expect(first.changes[1].kind, WordSuggestionDiffKind.definition);
    expect(first.changes[1].proposed, 'sesuatu yang baru');

    final added = detail.meanings[1];
    expect(added.isNew, isTrue);
    expect(added.changes[0].kind, WordSuggestionDiffKind.definition);
    expect(added.changes[1].kind, WordSuggestionDiffKind.translation);

    expect(detail.examples.single.changes.single.proposed, isNull);
    expect(detail.relations.added, ['indah']);
    expect(detail.usageLabels.added, ['kasar']);
    expect(detail.groups.added, ['Kelompok A']);
    expect(detail.hasAnyDiff, isTrue);
  });

  test('ganti foto utama saja tetap terbaca sebagai perubahan', () async {
    final body = _body();
    final data = body['data'] as Map<String, dynamic>;
    data['diff'] = {
      'images': {
        'added': <dynamic>[],
        'removed': <dynamic>[],
        'set_primary': [
          {'image_id': 'i1'},
        ],
      },
    };
    final repo = WordSuggestionReviewRepositoryImpl(
      Dio()..httpClientAdapter = _FakeAdapter(body),
    );
    final detail = (await repo.detail(
      's1',
    )).getOrElse((l) => throw StateError('harus sukses'));
    expect(detail.primaryImageChanged, isTrue);
    expect(detail.hasAnyDiff, isTrue);
  });

  testWidgets('halaman detail menampilkan Sekarang/Usulan, bukan hitungan', (
    tester,
  ) async {
    // ListView lazy: layar tinggi supaya semua baris ter-build.
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          wordSuggestionReviewRepositoryProvider.overrideWithValue(
            WordSuggestionReviewRepositoryImpl(_dio()),
          ),
        ],
        child: MaterialApp(
          theme: foruiPalettes['zinc']!.light.touch
              .toApproximateMaterialTheme(),
          localizationsDelegates: [
            ...AppLocalizations.localizationsDelegates,
            ...FLocalizations.localizationsDelegates,
          ],
          supportedLocales: const [Locale('id')],
          locale: const Locale('id'),
          builder: (context, child) => FTheme(
            data: foruiPalettes['zinc']!.light.touch,
            child: child!,
          ),
          home: const ReviewSuggestionDetailPage(id: 's1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Makna 1'), findsOneWidget);
    expect(find.text('Makna baru'), findsOneWidget);
    expect(find.text('Sekarang'), findsWidgets);
    expect(find.text('sesuatu yang lama'), findsOneWidget);
    expect(find.text('sesuatu yang baru'), findsOneWidget);
    expect(find.text('Dikosongkan'), findsOneWidget);
    expect(find.text('indah'), findsOneWidget);
    // Tombol keputusan selalu terlihat, tidak ikut tergulung.
    expect(
      find.descendant(
        of: find.byType(ListView),
        matching: find.text('Setujui'),
      ),
      findsNothing,
    );
    expect(find.text('Setujui'), findsOneWidget);
  });
}
