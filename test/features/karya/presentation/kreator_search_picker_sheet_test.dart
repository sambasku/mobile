import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/karya/data/karya_api.dart';
import 'package:sambasku_mobile/features/karya/domain/karya.dart';
import 'package:sambasku_mobile/features/karya/presentation/karya_providers.dart';
import 'package:sambasku_mobile/features/karya/presentation/widgets/kreator_search_picker_sheet.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

class _FakeKaryaApi extends KaryaApi {
  _FakeKaryaApi({this.onSearch}) : super(Dio());

  final Future<List<KreatorSuggest>> Function(String q)? onSearch;
  final calls = <String>[];

  @override
  Future<List<KreatorSuggest>> searchKreators(String q) async {
    calls.add(q);
    if (onSearch != null) return onSearch!(q);
    return const [
      KreatorSuggest(
        id: 'k1',
        slug: 'indra',
        displayName: 'Indra Syahnilam',
      ),
      KreatorSuggest(
        id: 'k2',
        slug: 'sn-cinema',
        displayName: 'SN CINEMA',
      ),
    ];
  }
}

void main() {
  Future<KreatorPick?> openSheet(
    WidgetTester tester, {
    required _FakeKaryaApi api,
  }) async {
    KreatorPick? result;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [karyaApiProvider.overrideWithValue(api)],
        child: MaterialApp(
          theme: foruiPalettes['zinc']!.light.touch.toApproximateMaterialTheme(),
          localizationsDelegates: [
            ...AppLocalizations.localizationsDelegates,
            ...FLocalizations.localizationsDelegates,
          ],
          supportedLocales: const [Locale('id')],
          locale: const Locale('id'),
          builder: (context, child) =>
              FTheme(data: foruiPalettes['zinc']!.light.touch, child: child!),
          home: Builder(
            builder: (context) => Scaffold(
              body: FButton(
                onPress: () async {
                  result = await showKreatorSearchPickerSheet(context);
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    return result;
  }

  testWidgets('buka sheet langsung fetch list kosong-query', (tester) async {
    final api = _FakeKaryaApi();
    await openSheet(tester, api: api);
    await tester.pumpAndSettle();

    expect(api.calls, contains(''));
    expect(find.text('Indra Syahnilam'), findsOneWidget);
    expect(find.text('SN CINEMA'), findsOneWidget);
  });

  testWidgets('tap existing mengembalikan KreatorPickExisting', (tester) async {
    final api = _FakeKaryaApi();
    KreatorPick? result;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [karyaApiProvider.overrideWithValue(api)],
        child: MaterialApp(
          theme: foruiPalettes['zinc']!.light.touch.toApproximateMaterialTheme(),
          localizationsDelegates: [
            ...AppLocalizations.localizationsDelegates,
            ...FLocalizations.localizationsDelegates,
          ],
          supportedLocales: const [Locale('id')],
          locale: const Locale('id'),
          builder: (context, child) =>
              FTheme(data: foruiPalettes['zinc']!.light.touch, child: child!),
          home: Builder(
            builder: (context) => Scaffold(
              body: FButton(
                onPress: () async {
                  result = await showKreatorSearchPickerSheet(context);
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Indra Syahnilam'));
    await tester.pumpAndSettle();

    expect(result, isA<KreatorPickExisting>());
    final existing = result! as KreatorPickExisting;
    expect(existing.id, 'k1');
    expect(existing.displayName, 'Indra Syahnilam');
  });

  testWidgets('nama baru tanpa exact match tampil CTA dan pop NewName', (
    tester,
  ) async {
    final api = _FakeKaryaApi(
      onSearch: (q) async {
        if (q.isEmpty) {
          return const [
            KreatorSuggest(id: 'k1', slug: 'indra', displayName: 'Indra'),
          ];
        }
        return const [];
      },
    );
    KreatorPick? result;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [karyaApiProvider.overrideWithValue(api)],
        child: MaterialApp(
          theme: foruiPalettes['zinc']!.light.touch.toApproximateMaterialTheme(),
          localizationsDelegates: [
            ...AppLocalizations.localizationsDelegates,
            ...FLocalizations.localizationsDelegates,
          ],
          supportedLocales: const [Locale('id')],
          locale: const Locale('id'),
          builder: (context, child) =>
              FTheme(data: foruiPalettes['zinc']!.light.touch, child: child!),
          home: Builder(
            builder: (context) => Scaffold(
              body: FButton(
                onPress: () async {
                  result = await showKreatorSearchPickerSheet(context);
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'Nama Baru');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    expect(find.textContaining('Nama Baru'), findsWidgets);
    await tester.tap(find.textContaining('sebagai kreator baru'));
    await tester.pumpAndSettle();

    expect(result, isA<KreatorPickNewName>());
    expect((result! as KreatorPickNewName).displayName, 'Nama Baru');
  });
}
