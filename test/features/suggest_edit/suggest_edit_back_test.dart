import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/auth/presentation/models/auth_status_state.dart';
import 'package:sambasku_mobile/features/auth/presentation/providers/auth_status_providers.dart';
import 'package:sambasku_mobile/features/dictionary/domain/entities/word_detail.dart';
import 'package:sambasku_mobile/features/dictionary/presentation/providers/word_detail_providers.dart';
import 'package:sambasku_mobile/features/suggest_edit/presentation/pages/suggest_edit_page.dart';

import '../../helpers/l10n_delegates.dart';

const _wordId = '01SUGGESTBACKTESTAAAAAAAAA';

WordDetail _detail() => const WordDetail(
  id: _wordId,
  lemma: 'apam',
  languageId: 'lang-1',
  wordType: 'word',
  status: 'published',
  isVerified: true,
  isCorrected: false,
  meanings: [],
  images: [],
);

class _FakeAuthStatus extends AuthStatusNotifier {
  @override
  Future<AuthStatusState> build() async => const AuthStatusState(
    isAuth: true,
    username: 'tester',
    role: 'contributor',
  );
}

Future<GoRouter> _openSuggest(WidgetTester tester) async {
  final router = GoRouter(
    initialLocation: '/home',
    routes: [
      GoRoute(
        path: '/home',
        builder: (_, _) => const Scaffold(body: Text('halaman awal')),
      ),
      GoRoute(
        path: '/suggest-edit/:wordId',
        builder: (_, state) =>
            SuggestEditPage(wordId: state.pathParameters['wordId']!),
      ),
    ],
  );

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authStatusProvider.overrideWith(_FakeAuthStatus.new),
        wordDetailProvider(_wordId).overrideWith((ref) async => _detail()),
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

  router.push('/suggest-edit/$_wordId');
  await tester.pumpAndSettle();
  return router;
}

Future<void> _openPhotoForm(WidgetTester tester) async {
  expect(find.text('Apa yang mau diubah dari "apam"?'), findsOneWidget);
  expect(find.text('halaman awal'), findsNothing);

  // Tambah foto selalu tersedia (tidak butuh makna/gambar existing).
  await tester.tap(find.text('Tambah foto'));
  await tester.pumpAndSettle();

  expect(find.text('Kirim usulan'), findsOneWidget);
  expect(find.text('Apa yang mau diubah dari "apam"?'), findsNothing);
}

/// Gesture tepi kiri, sama dengan swipe back iOS (lebar zona 20).
Future<void> _swipeBack(WidgetTester tester) async {
  final gesture = await tester.startGesture(const Offset(5, 300));
  await gesture.moveBy(const Offset(500, 0));
  await gesture.up();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    '#264: back dari form kategori kembali ke listing, bukan keluar',
    (tester) async {
      await _openSuggest(tester);
      await _openPhotoForm(tester);

      await tester.tap(find.byType(FHeaderAction).first);
      await tester.pumpAndSettle();

      expect(find.text('Apa yang mau diubah dari "apam"?'), findsOneWidget);
      expect(find.text('halaman awal'), findsNothing);

      await tester.tap(find.byType(FHeaderAction).first);
      await tester.pumpAndSettle();

      expect(find.text('halaman awal'), findsOneWidget);
    },
  );

  testWidgets(
    '#425: swipe back dari form kategori kembali ke listing, lalu keluar',
    (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);

      await _openSuggest(tester);
      await _openPhotoForm(tester);

      await _swipeBack(tester);

      expect(find.text('Apa yang mau diubah dari "apam"?'), findsOneWidget);
      expect(find.text('halaman awal'), findsNothing);

      await _swipeBack(tester);

      expect(find.text('halaman awal'), findsOneWidget);
    },
  );
}
