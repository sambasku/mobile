import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/auth/presentation/models/auth_status_state.dart';
import 'package:sambasku_mobile/features/auth/presentation/providers/auth_status_providers.dart';
import 'package:sambasku_mobile/features/dictionary/domain/entities/word_detail.dart';
import 'package:sambasku_mobile/features/dictionary/presentation/providers/word_detail_providers.dart';
import 'package:sambasku_mobile/features/suggest_edit/data/suggest_edit_api.dart';
import 'package:sambasku_mobile/features/suggest_edit/domain/suggest_category.dart';
import 'package:sambasku_mobile/features/suggest_edit/presentation/pages/suggest_edit_page.dart';
import 'package:sambasku_mobile/shared/state/local_form_draft_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/l10n_delegates.dart';

const _wordId = '01SUGGESTPAGETESTAAAAAAAAA';

WordMeaning _meaning(
  String id,
  String padanan, {
  List<WordExample> examples = const [],
}) => WordMeaning(
  id: id,
  wordClassId: 'noun',
  wordClassCode: 'n',
  wordClassName: 'Nomina',
  definition: 'definisi $padanan',
  orderIndex: 0,
  translations: [
    WordTranslation(text: padanan, type: 'direct', languageId: 'idn'),
  ],
  examples: examples,
);

WordDetail _detail({bool verified = true}) => WordDetail(
  id: _wordId,
  lemma: 'apam',
  languageId: 'lang-1',
  wordType: 'word',
  status: 'published',
  isVerified: verified,
  isCorrected: false,
  meanings: [
    _meaning(
      'm1',
      'kue apem',
      examples: const [
        WordExample(
          id: 'e1',
          sourceSentence: 'Umak muat apam.',
          targetSentence: 'Ibu membuat apem.',
        ),
      ],
    ),
    _meaning('m2', 'serabi'),
  ],
  usageLabels: const ['informal'],
  relatedWords: const [
    RelatedWord(wordId: 'w2', lemma: 'serabik', relationType: 'synonym'),
  ],
);

class _FakeAuthStatus extends AuthStatusNotifier {
  @override
  Future<AuthStatusState> build() async => const AuthStatusState(
    isAuth: true,
    username: 'tester',
    role: 'contributor',
  );
}

typedef _Sent = ({
  Map<String, dynamic> changes,
  String reasonCode,
  String? reasonText,
});

class _FakeApi implements SuggestEditApi {
  final sent = <_Sent>[];

  @override
  Future<String?> submit({
    required String wordId,
    required Map<String, dynamic> proposedChanges,
    required String reasonCode,
    String? reasonText,
  }) async {
    sent.add((
      changes: proposedChanges,
      reasonCode: reasonCode,
      reasonText: reasonText,
    ));
    return 'pending';
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<_FakeApi> _open(
  WidgetTester tester, {
  bool verified = true,
  SuggestCategory? category,
}) async {
  // Layar ponsel tinggi supaya semua baris daftar terpasang.
  tester.view.physicalSize = const Size(480, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final api = _FakeApi();
  final router = GoRouter(
    initialLocation: '/suggest',
    routes: [
      GoRoute(
        path: '/suggest',
        builder: (_, _) =>
            SuggestEditPage(wordId: _wordId, initialCategory: category),
      ),
      GoRoute(
        path: '/contributions',
        builder: (_, _) => const Scaffold(body: Text('daftar usulan')),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authStatusProvider.overrideWith(_FakeAuthStatus.new),
        wordDetailProvider(_wordId)
            .overrideWith((ref) async => _detail(verified: verified)),
        suggestEditApiProvider.overrideWithValue(api),
      ],
      child: MaterialApp.router(
        theme: foruiPalettes['zinc']!.light.touch.toApproximateMaterialTheme(),
        localizationsDelegates: appLocalizationDelegates,
        supportedLocales: appTestSupportedLocales,
        locale: appTestLocale,
        routerConfig: router,
        builder: (context, child) => FTheme(
          data: foruiPalettes['zinc']!.light.touch,
          child: FToaster(child: child!),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return api;
}

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

Finder _field(String text) => find.byWidgetPredicate(
  (w) => w is EditableText && w.controller.text == text,
);

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    LocalFormDraftStore.instance.clearMemoryOnly();
    final dir = Directory.systemTemp.createTempSync('suggest_edit_test');
    addTearDown(() => dir.deleteSync(recursive: true));
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (_) async => dir.path);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
  });

  testWidgets('daftar: isi sekarang terlihat, pilihan jarang dilipat', (
    tester,
  ) async {
    await _open(tester);

    expect(find.text('Sekarang: apam'), findsOneWidget);
    expect(find.text('Sekarang: n. kue apem, n. serabi'), findsOneWidget);
    expect(find.text('Sinonim'), findsNothing);

    await _tap(tester, 'Pilihan lain');

    expect(find.text('Sinonim'), findsOneWidget);
    expect(find.text('Sekarang: serabik'), findsOneWidget);
    expect(find.text('Ubah label pemakaian'), findsOneWidget);
    expect(find.text('Pilihan lain'), findsNothing);
  });

  testWidgets('ubah makna: nilai lama muncul setelah diubah, lalu terkirim', (
    tester,
  ) async {
    final api = await _open(tester);
    await _tap(tester, 'Ubah makna');

    // Makna pertama terbuka, makna kedua terlipat.
    expect(_field('kue apem'), findsOneWidget);
    expect(_field('serabi'), findsNothing);
    expect(find.text('Sekarang: kue apem'), findsNothing);
    expect(
      find.text('Usulan akan tayang setelah disetujui. Isi yang sedang tayang belum berubah.'),
      findsOneWidget,
    );

    await tester.enterText(_field('kue apem'), 'kue beras');
    await tester.pumpAndSettle();
    expect(find.text('Sekarang: kue apem'), findsOneWidget);
    expect(find.text('Diubah'), findsOneWidget);

    await _tap(tester, 'n. serabi');
    await tester.enterText(_field('definisi serabi'), 'kue bakar');
    await tester.pumpAndSettle();
    expect(find.text('Diubah'), findsNWidgets(2));

    await _tap(tester, 'Tambah alasan');
    await tester.enterText(find.byType(EditableText).last, 'dari penutur');
    await _tap(tester, 'Kirim usulan');

    expect(find.text('daftar usulan'), findsOneWidget);
    final sent = api.sent.single;
    expect(sent.reasonCode, 'change_meaning');
    expect(sent.reasonText, 'dari penutur');
    expect(sent.changes, {
      'meanings': [
        {
          'meaning_id': 'm1',
          'action': 'update',
          'translations': [
            {
              'language_id': 'idn',
              'translation_text': 'kue beras',
              'translation_type': 'direct',
            },
          ],
        },
        {'meaning_id': 'm2', 'action': 'update', 'definition': 'kue bakar'},
      ],
    });
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('tanpa perubahan tidak terkirim', (tester) async {
    final api = await _open(tester, category: SuggestCategory.lemmaNotes);
    // Spinner tombol terus berputar selama lembar error terbuka.
    await tester.tap(find.text('Kirim usulan'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Belum ada perubahan'), findsOneWidget);
    expect(api.sent, isEmpty);
  });

  testWidgets('satu contoh langsung terisi dan tidak terbawa ke contoh baru', (
    tester,
  ) async {
    await _open(tester, verified: false);
    await _tap(tester, 'Ubah contoh');
    expect(_field('Umak muat apam.'), findsOneWidget);
    expect(find.text('Langsung tayang. Persetujuan menyusul.'), findsOneWidget);

    await tester.tap(find.byType(FHeaderAction).first);
    await tester.pumpAndSettle();
    await _tap(tester, 'Tambah contoh');
    expect(_field('Umak muat apam.'), findsNothing);
  });

  testWidgets('hapus sinonim yang ada', (tester) async {
    final api = await _open(tester, category: SuggestCategory.synonym);
    await _tap(tester, 'serabik');
    await _tap(tester, 'Kirim usulan');
    expect(api.sent.single.changes, {
      'relations': [
        {'action': 'remove', 'relation_type': 'synonym', 'word_id': 'w2'},
      ],
    });
    await tester.pump(const Duration(seconds: 10));
  });

  testWidgets('draft label pemakaian tetap dibandingkan dengan data kata', (
    tester,
  ) async {
    await LocalFormDraftStore.instance.save(
      'lemma:suggest_edit:$_wordId:user',
      {
        'categoryCode': 'change_usage_labels',
        'usageLabels': ['informal', 'kasar'],
      },
    );

    final reopened = await _open(tester);
    // Muat draft menyentuh berkas sungguhan.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
    await _tap(tester, 'Kirim usulan');
    expect(reopened.sent.single.changes, {
      'usage_labels_to_add': ['kasar'],
    });
    await tester.pump(const Duration(seconds: 10));
  });
}
