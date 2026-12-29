import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/f_colors_x.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';

void main() {
  final light = foruiPalettes['zinc']!.light.touch.colors;
  final dark = foruiPalettes['zinc']!.dark.touch.colors;

  test('warning sama kuning brand di terang dan gelap', () {
    expect(brandYellow, const Color(0xFFF5C435));
    expect(light.warning, brandYellow);
    expect(dark.warning, brandYellow);
  });

  test('success dan onSuccess adaptif terang/gelap', () {
    expect(light.success, const Color(0xFF16A34A));
    expect(dark.success, const Color(0xFF4ADE80));
    expect(light.onSuccess, const Color(0xFFFAFAFA));
    expect(dark.onSuccess, const Color(0xFF09090B));
  });

  test('jinyeUnseen sama kuning brand', () {
    expect(light.jinyeUnseen, brandYellow);
    expect(dark.jinyeUnseen, brandYellow);
  });

  test('verifierBlue adaptif terang/gelap', () {
    expect(light.verifierBlue, const Color(0xFF2A66FF));
    expect(dark.verifierBlue, const Color(0xFF5B8CFF));
  });

  test('sponsorTierColor per tier dan fallback emas', () {
    expect(light.sponsorTierColor('perak'), const Color(0xFF64748B));
    expect(dark.sponsorTierColor('perak'), const Color(0xFF94A3B8));
    expect(light.sponsorTierColor('intan'), const Color(0xFF0E7490));
    expect(dark.sponsorTierColor('intan'), const Color(0xFF22D3EE));
    expect(light.sponsorTierColor('mustika'), const Color(0xFF7C3AED));
    expect(dark.sponsorTierColor('mustika'), const Color(0xFFA78BFA));
    expect(light.sponsorTierColor(null), const Color(0xFFD97706));
    expect(dark.sponsorTierColor('emas'), const Color(0xFFFBBF24));
  });
}
