import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/core/services/analytics_service.dart';

void main() {
  test('event analytics eksplorasi terdaftar sebagai konstanta', () {
    // Guard: nama event tidak boleh typo/berubah tanpa sadar.
    expect(AnalyticsEvents.exploreCategoryTap, 'explore_category_tap');
    expect(AnalyticsEvents.poiOpen, 'poi_open');
    expect(AnalyticsEvents.wilayahKecSelect, 'wilayah_kec_select');
    expect(AnalyticsEvents.wilayahDesaSelect, 'wilayah_desa_select');
    expect(AnalyticsEvents.wilayahDesaDeselect, 'wilayah_desa_deselect');
    expect(AnalyticsEvents.cuisineOpen, 'cuisine_open');
    expect(AnalyticsEvents.wilayahStatisticTabOpen, 'wilayah_statistic_tab_open');
    expect(
      AnalyticsEvents.wilayahStatisticChartShow,
      'wilayah_statistic_chart_show',
    );
    expect(
      AnalyticsEvents.wilayahStatisticChartView,
      'wilayah_statistic_chart_view',
    );
    expect(
      AnalyticsEvents.wilayahStatisticProviderTap,
      'wilayah_statistic_provider_tap',
    );
    expect(
      AnalyticsEvents.wilayahStatisticCompareOpen,
      'wilayah_statistic_compare_open',
    );
    expect(
      AnalyticsEvents.wilayahStatisticCompareSelect,
      'wilayah_statistic_compare_select',
    );
  });
}
