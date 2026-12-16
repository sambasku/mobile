import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/features/explore/domain/sambas_map_config.dart';

void main() {
  test('street style follows brightness', () {
    expect(
      SambasMapConfig.styleFor(MapBasemap.street, Brightness.dark),
      SambasMapConfig.styleUrlDark,
    );
    expect(
      SambasMapConfig.styleFor(MapBasemap.street, Brightness.light),
      SambasMapConfig.styleUrlLight,
    );
  });

  test('satellite style is valid Esri raster JSON, theme independent', () {
    final dark = SambasMapConfig.styleFor(
      MapBasemap.satellite,
      Brightness.dark,
      esriApiKey: 'KEY',
    );
    final light = SambasMapConfig.styleFor(
      MapBasemap.satellite,
      Brightness.light,
      esriApiKey: 'KEY',
    );
    expect(dark, light);
    final style = jsonDecode(dark) as Map<String, dynamic>;
    final source = (style['sources'] as Map)['esri'] as Map;
    expect(style['glyphs'], contains('{fontstack}/{range}'));
    expect(source['type'], 'raster');
    expect(source['maxzoom'], 18);
    expect(
      (source['tiles'] as List).single,
      allOf(contains('{z}/{y}/{x}'), endsWith('token=KEY')),
    );
  });

  test('satellite without key falls back to street', () {
    expect(
      SambasMapConfig.styleFor(MapBasemap.satellite, Brightness.light),
      SambasMapConfig.styleUrlLight,
    );
    expect(
      SambasMapConfig.styleFor(
        MapBasemap.satellite,
        Brightness.dark,
        esriApiKey: '',
      ),
      SambasMapConfig.styleUrlDark,
    );
  });
}
