import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/search_miss/domain/entities/search_miss.dart';
import 'package:sambasku_mobile/features/search_miss/presentation/pages/search_miss_list_page.dart';
import 'package:sambasku_mobile/features/search_miss/presentation/providers/search_miss_list_providers.dart';
import 'package:sambasku_mobile/shared/widgets/simple_list.dart';

import '../../helpers/l10n_delegates.dart';

void main() {
  const sample = SearchMiss(
    id: 'miss-1',
    term: 'kepayang',
    searchIn: 'lemma',
    hitCount: 12,
  );

  testWidgets('daftar search miss tidak memakai SimpleList di dalam sliver', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          searchMissListProvider(30).overrideWith((_) async => [sample]),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationDelegates,
          locale: appTestLocale,
          supportedLocales: appTestSupportedLocales,
          theme: foruiPalettes['zinc']!.light.touch
              .toApproximateMaterialTheme(),
          home: FTheme(
            data: foruiPalettes['zinc']!.light.touch,
            child: const SearchMissListPage(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(CustomScrollView), findsOneWidget);
    expect(find.byType(SimpleList<SearchMiss>), findsNothing);
    expect(find.text('kepayang'), findsOneWidget);
    expect(find.byType(SimpleListRow), findsOneWidget);
  });
}