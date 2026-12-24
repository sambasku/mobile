import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/l10n_delegates.dart';
import 'package:forui/forui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:sambasku_mobile/features/explore/domain/entities/cuisine.dart';
import 'package:sambasku_mobile/features/explore/presentation/pages/cuisine_list_page.dart';
import 'package:sambasku_mobile/features/explore/presentation/providers/cuisine_providers.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';

Cuisine _cuisine(String name) => Cuisine(
  id: name,
  slug: name.toLowerCase().replaceAll(' ', '-'),
  name: name,
  description: 'Deskripsi $name',
  images: const [],
  ingredients: '- Beras',
  region: 'Kota Sambas',
  tags: const [],
  servingSuggestion: null,
  sources: const [],
);

final _items = [_cuisine('Bubur Pedas'), _cuisine('Terubuk Asap')];

Future<void> _pump(WidgetTester tester) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [cuisineProvider.overrideWith((ref) async => _items)],
      child: MaterialApp(
      localizationsDelegates: appLocalizationDelegates,
      locale: appTestLocale,
      supportedLocales: appTestSupportedLocales,
        home: FTheme(
          data: foruiPalettes['zinc']!.light.touch,
          child: const FToaster(child: CuisineListPage()),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('grid kuliner tampil 3 kolom lalu filter via search', (
    tester,
  ) async {
    await _pump(tester);

    // Konten pakai SliverGrid di CustomScrollView (GridView hanya skeleton).
    expect(find.byType(SliverGrid), findsOneWidget);
    final grid = tester.widget<SliverGrid>(find.byType(SliverGrid));
    expect(
      (grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount)
          .crossAxisCount,
      3,
    );
    expect(find.text('Bubur Pedas'), findsOneWidget);
    expect(find.text('Terubuk Asap'), findsOneWidget);
    // Daerah asal tidak ditampilkan: promosi kuliner di level kabupaten.
    expect(find.text('Kota Sambas'), findsNothing);

    await tester.enterText(find.byType(EditableText), 'terubuk');
    await tester.pumpAndSettle();
    expect(find.text('Terubuk Asap'), findsOneWidget);
    expect(find.text('Bubur Pedas'), findsNothing);
  });

  testWidgets('gagal memuat menampilkan error + retry', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          cuisineProvider.overrideWith((ref) async => throw Exception('offline')),
        ],
        child: MaterialApp(
      localizationsDelegates: appLocalizationDelegates,
      locale: appTestLocale,
      supportedLocales: appTestSupportedLocales,
          home: FTheme(
            data: foruiPalettes['zinc']!.light.touch,
            child: const FToaster(child: CuisineListPage()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Gagal memuat'), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget);
  });
}

// Pastikan entity cuisine reuse tipe image dari place.
// ignore: unused_element
void _typeCheck(PlaceImage img) {
  Cuisine(
    id: 'x',
    name: 'x',
    slug: 'x',
    description: 'x',
    images: [img],
    ingredients: null,
    region: 'x',
    tags: const [],
    sources: const [],
  );

  testWidgets('refresh gagal: daftar lama tetap tampil + pesan, satu fetch', (
    tester,
  ) async {
    var calls = 0;
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          cuisineProvider.overrideWith((ref) async {
            if (++calls > 1) throw Exception('offline');
            return _items;
          }),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationDelegates,
          locale: appTestLocale,
          supportedLocales: appTestSupportedLocales,
          home: FTheme(
            data: foruiPalettes['zinc']!.light.touch,
            child: const FToaster(child: CuisineListPage()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.drag(find.byType(CustomScrollView), const Offset(0, 200));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(calls, 2);
    expect(find.text('Bubur Pedas'), findsOneWidget);
    expect(
      find.text('Gagal memperbarui. Coba lagi dalam beberapa saat.'),
      findsOneWidget,
    );
    await tester.pumpAndSettle(const Duration(seconds: 6));
  });
}
