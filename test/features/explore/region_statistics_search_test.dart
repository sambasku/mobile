import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/explore/data/statistics_api.dart';
import 'package:sambasku_mobile/features/explore/domain/entities/region.dart';
import 'package:sambasku_mobile/features/explore/domain/statistics_list_query.dart';
import 'package:sambasku_mobile/features/explore/presentation/providers/statistics_providers.dart';
import 'package:sambasku_mobile/features/explore/presentation/widgets/region_statistics_section.dart';

import '../../helpers/l10n_delegates.dart';

StatisticListItem _item(int n) => StatisticListItem(
  slug: 's$n',
  geoScope: 'kecamatan',
  outputKind: 'chart',
  chartType: 'line',
  mapVersion: 1,
  metadataTitle: 'Statistik $n',
  titleTemplate: 'Data nomor $n {name}',
  provider: const StatisticProviderCredit(name: 'Open Data', url: 'https://x'),
);

const _listQuery = StatisticsListQuery(geoScope: 'kecamatan');

/// Server palsu: 25 item, halaman 20. `q == "kosong"` = tanpa hasil.
class _FakeApi extends StatisticsApi {
  _FakeApi() : super(Dio());

  final calls = <({String? q, String? before})>[];

  @override
  Future<StatisticListPage> listPage({
    String? geoScope,
    String? categorySlug,
    String? q,
    String? before,
    int limit = 20,
  }) async {
    calls.add((q: q, before: before));
    if (q == 'kosong') return const StatisticListPage(items: []);
    final start = before == null ? 0 : int.parse(before.substring(1));
    final end = (start + limit).clamp(0, 25);
    return StatisticListPage(
      items: [for (var i = start; i < end; i++) _item(i)],
      nextCursor: end < 25 ? 'c$end' : null,
    );
  }
}

void main() {
  test(
    'notifier: loadMore menambah halaman tanpa duplikat, cursor habis',
    () async {
      final api = _FakeApi();
      final c = ProviderContainer(
        overrides: [statisticsApiProvider.overrideWithValue(api)],
      );
      addTearDown(c.dispose);
      final sub = c.listen(statisticsListProvider(_listQuery), (_, _) {});
      addTearDown(sub.close);

      final first = await c.read(statisticsListProvider(_listQuery).future);
      expect(first.items, hasLength(20));
      expect(first.hasMore, isTrue);

      await c.read(statisticsListProvider(_listQuery).notifier).loadMore();
      final all = c.read(statisticsListProvider(_listQuery)).requireValue;
      expect(all.items, hasLength(25));
      expect(all.items.map((i) => i.slug).toSet(), hasLength(25));
      expect(all.hasMore, isFalse);
      expect(api.calls.last.before, 'c20');
    },
  );

  Future<_FakeApi> pump(WidgetTester tester) async {
    final api = _FakeApi();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [statisticsApiProvider.overrideWithValue(api)],
        child: MaterialApp(
          localizationsDelegates: appLocalizationDelegates,
          locale: appTestLocale,
          supportedLocales: appTestSupportedLocales,
          home: FTheme(
            data: foruiPalettes['zinc']!.light.touch,
            child: const FToaster(
              child: Scaffold(
                body: RegionStatisticsSection(
                  region: Region(
                    id: 'r1',
                    slug: 'sambas',
                    name: 'Sambas',
                    type: RegionType.kecamatan,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return api;
  }

  testWidgets('ketik: request ke server dengan q setelah debounce', (
    tester,
  ) async {
    final api = await pump(tester);
    expect(api.calls.single.q, anyOf(isNull, ''));

    await tester.enterText(find.byType(TextField).first, 'kosong');
    await tester.pump(const Duration(milliseconds: 100));
    expect(api.calls, hasLength(1), reason: 'masih dalam jeda debounce');

    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(api.calls.last.q, 'kosong');
    expect(
      find.text('Tidak ada statistik yang cocok. Coba kata kunci lain ya.'),
      findsOneWidget,
    );
  });

  testWidgets('scroll ke bawah: muat halaman berikut lewat cursor', (
    tester,
  ) async {
    final api = await pump(tester);
    expect(api.calls, hasLength(1));

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -4000));
    await tester.pumpAndSettle();

    expect(api.calls.map((c) => c.before), [null, 'c20']);
  });
}
