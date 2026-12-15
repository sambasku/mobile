import 'package:flutter_test/flutter_test.dart';

import '../../helpers/l10n_delegates.dart';

import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:sambasku_mobile/features/explore/domain/entities/cuisine.dart';
import 'package:sambasku_mobile/features/explore/presentation/pages/explore_category_page.dart';
import 'package:sambasku_mobile/features/explore/presentation/providers/cuisine_providers.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';

const _dummy = Cuisine(
  id: 'x',
  slug: 'bubur-pedas-sambas',
  name: 'Bubur Pedas Sambas',
  description: 'desc',
  images: [],
  ingredients: null,
  region: 'Sambas',
  tags: [],
  servingSuggestion: null,
  sources: [],
);

/// Regresi: kartu kategori 'kuliner' wajib membuka CuisineListPage,
/// bukan fallback "Segera hadir" (bug id mismatch pasca rename).
void main() {
  Future<void> pump(WidgetTester tester, String categoryId) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          cuisineProvider.overrideWith((ref) async => const [_dummy]),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationDelegates,
          locale: appTestLocale,
          supportedLocales: appTestSupportedLocales,
          home: FTheme(
            data: foruiPalettes['zinc']!.light.touch,
            child: FToaster(child: ExploreCategoryPage(categoryId: categoryId)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets("kategori kuliner membuka daftar cuisine, bukan coming soon", (
    tester,
  ) async {
    await pump(tester, 'kuliner');

    // Fallback "Segera hadir" tampil kalau routing salah.
    expect(find.text('Segera hadir'), findsNothing);
    expect(find.text('Bubur Pedas Sambas'), findsOneWidget);
  });

  testWidgets('kategori tak dikenal tetap coming soon', (tester) async {
    await pump(tester, 'ngasal');

    expect(find.text('Segera hadir'), findsOneWidget);
  });

  testWidgets('kategori statistik membuka halaman segera hadir', (
    tester,
  ) async {
    await pump(tester, 'statistik');

    expect(find.text('Segera hadir'), findsOneWidget);
    expect(find.text('Data & Statistik'), findsWidgets);
  });

  testWidgets('kategori permainan membuka hub grid, bukan feed pantun', (
    tester,
  ) async {
    await pump(tester, 'hiburan');

    // Hub Permainan: Tujuman. Pantun sudah kategori Eksplorasi sendiri.
    expect(find.text('Permainan'), findsWidgets);
    expect(find.text('Tujuman'), findsOneWidget);
    expect(find.text('Pantun'), findsNothing);
  });
}
