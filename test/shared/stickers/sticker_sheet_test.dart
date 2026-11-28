import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/auth/presentation/models/auth_status_state.dart';
import 'package:sambasku_mobile/features/auth/presentation/providers/auth_status_providers.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';
import 'package:sambasku_mobile/shared/stickers/sticker_models.dart';
import 'package:sambasku_mobile/shared/stickers/sticker_providers.dart';
import 'package:sambasku_mobile/shared/stickers/sticker_repository.dart';
import 'package:sambasku_mobile/shared/stickers/sticker_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeStickerRepository extends StickerRepository {
  _FakeStickerRepository() : super(Dio());

  @override
  Future<StickerCatalogPage> fetchPage({
    String? q,
    String? categorySlug,
    String? cursor,
    int limit = 40,
  }) async {
    return const StickerCatalogPage(items: [], categories: []);
  }

  @override
  Future<List<CatalogSticker>> fetchFavorites(String userId) async => const [];

  @override
  Future<List<CatalogSticker>> fetchMine(String userId) async => const [];
}

class _StaticAuthStatus extends AuthStatusNotifier {
  _StaticAuthStatus(this._status);
  final AuthStatusState _status;

  @override
  Future<AuthStatusState> build() async => _status;
}

Widget _wrap({required FThemeData theme}) {
  return ProviderScope(
    overrides: [
      stickerRepositoryProvider.overrideWithValue(_FakeStickerRepository()),
      authStatusProvider.overrideWith(
        () => _StaticAuthStatus(
          const AuthStatusState(isAuth: true, userId: 'user-1'),
        ),
      ),
    ],
    child: FTheme(
      data: theme,
      child: MaterialApp(
        localizationsDelegates: [
          ...AppLocalizations.localizationsDelegates,
          ...FLocalizations.localizationsDelegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => FScaffold(
            child: Center(
              child: FButton(
                onPress: () => showCatalogStickerSheet(context),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  for (final entry in {
    'dark': foruiPalettes['zinc']!.dark.touch,
    'light': foruiPalettes['zinc']!.light.touch,
  }.entries) {
    testWidgets(
      'ikon tab Milikku dan Favorit adaptif terhadap tema ${entry.key}',
      (tester) async {
        final theme = entry.value;
        await tester.pumpWidget(_wrap(theme: theme));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        // Awal: tab katalog aktif, Favorit & Milikku tidak aktif.
        expect(
          tester.widget<Icon>(find.byIcon(FLucideIcons.star)).color,
          theme.colors.secondaryForeground,
        );
        expect(
          tester.widget<Icon>(find.byIcon(FLucideIcons.smilePlus)).color,
          theme.colors.secondaryForeground,
        );

        // Tap tab Milikku -> ikon Milikku pakai primaryForeground, Favorit tetap secondaryForeground.
        await tester.tap(find.byIcon(FLucideIcons.smilePlus));
        await tester.pumpAndSettle();

        expect(
          tester.widget<Icon>(find.byIcon(FLucideIcons.smilePlus)).color,
          theme.colors.primaryForeground,
        );
        expect(
          tester.widget<Icon>(find.byIcon(FLucideIcons.star)).color,
          theme.colors.secondaryForeground,
        );

        // Tap tab Favorit -> ikon Favorit pakai primaryForeground, Milikku kembali secondaryForeground.
        await tester.tap(find.byIcon(FLucideIcons.star));
        await tester.pumpAndSettle();

        expect(
          tester.widget<Icon>(find.byIcon(FLucideIcons.star)).color,
          theme.colors.primaryForeground,
        );
        expect(
          tester.widget<Icon>(find.byIcon(FLucideIcons.smilePlus)).color,
          theme.colors.secondaryForeground,
        );
      },
    );
  }

  testWidgets(
    'cari id stiker: kontainer tetap di atas keyboard tanpa overflow',
    (tester) async {
      final theme = foruiPalettes['zinc']!.light.touch;
      await tester.pumpWidget(_wrap(theme: theme));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      // Simulasi keyboard 300 logis (viewInsets dalam pixel fisik).
      const keyboardLogical = 300.0;
      tester.view.viewInsets = FakeViewPadding(
        bottom: keyboardLogical * tester.view.devicePixelRatio,
      );
      addTearDown(tester.view.resetViewInsets);

      final searchField = find.byType(EditableText);
      await tester.enterText(searchField, 'stiker-123');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);

      final screenHeight =
          tester.view.physicalSize.height / tester.view.devicePixelRatio;
      final keyboardTop = screenHeight - keyboardLogical;
      final l10n = AppLocalizations.of(tester.element(searchField));
      final emptyResult = find.text(l10n.stickerSearchEmpty);

      expect(emptyResult, findsOneWidget);
      expect(
        tester.getBottomLeft(searchField).dy,
        lessThanOrEqualTo(keyboardTop),
      );
      expect(
        tester.getBottomLeft(emptyResult).dy,
        lessThanOrEqualTo(keyboardTop),
      );
    },
  );
}
