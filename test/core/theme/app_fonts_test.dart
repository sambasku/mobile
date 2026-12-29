import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/core/theme/app_fonts.dart';
import 'package:sambasku_mobile/features/about/domain/oss_direct_packages.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('keluarga AppFonts terdaftar dengan face yang tepat', () async {
    final manifest =
        jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
    final faces = <String, Set<String>>{};
    for (final entry in manifest.cast<Map<String, dynamic>>()) {
      for (final font
          in (entry['fonts'] as List).cast<Map<String, dynamic>>()) {
        (faces[entry['family'] as String] ??= {}).add(
          '${font['weight'] ?? 400}${font['style'] == 'italic' ? 'i' : ''}',
        );
        await rootBundle.load(font['asset'] as String);
      }
    }

    // Face di luar daftar ini mengubah tampilan (engine berhenti mensintesis).
    const expected = {
      AppFonts.charisSilFamily: {'400', '400i'},
      AppFonts.interFamily: {'400', '600', '700'},
      AppFonts.orbitronFamily: {'400'},
      AppFonts.playfairDisplayFamily: {'600', '700'},
      AppFonts.frauncesFamily: {'700'},
      AppFonts.outfitFamily: {'700'},
      AppFonts.plusJakartaSansFamily: {'500'},
      AppFonts.sourceSans3Family: {'500'},
      AppFonts.dmSansFamily: {'500', '700', '900'},
    };
    for (final MapEntry(key: family, value: weights) in expected.entries) {
      expect(faces[family], weights, reason: family);
    }
  });

  test('lisensi OFL tiap font terdaftar dan tampil di About', () async {
    AppFonts.registerLicenses();
    final licensed = <String>{};
    await for (final entry in LicenseRegistry.licenses) {
      final text = entry.paragraphs.map((p) => p.text).join(' ');
      if (text.contains('SIL OPEN FONT LICENSE')) {
        licensed.addAll(entry.packages);
      }
    }
    expect(licensed, containsAll(AppFonts.licenseFolders.keys));
    expect(kDirectOssPackages, containsAll(AppFonts.licenseFolders.keys));
  });

  test('helper TextStyle memakai family masing-masing', () {
    expect(AppFonts.charisSil().fontFamily, AppFonts.charisSilFamily);
    expect(AppFonts.inter().fontFamily, AppFonts.interFamily);
    expect(
      AppFonts.playfairDisplay().fontFamily,
      AppFonts.playfairDisplayFamily,
    );
    expect(AppFonts.fraunces().fontFamily, AppFonts.frauncesFamily);
    expect(AppFonts.outfit().fontFamily, AppFonts.outfitFamily);
    expect(
      AppFonts.plusJakartaSans().fontFamily,
      AppFonts.plusJakartaSansFamily,
    );
    expect(AppFonts.sourceSans3().fontFamily, AppFonts.sourceSans3Family);
    expect(AppFonts.dmSans().fontFamily, AppFonts.dmSansFamily);
  });
}
