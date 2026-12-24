import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Tampilan tidak memanggil API sendiri: taruh panggilannya di `data/`,
/// lalu baca lewat provider.
void main() {
  // Bukan data aplikasi: ukur latensi host, dan unduh gambar untuk disunting.
  const allowed = {
    'lib/features/profile/presentation/widgets/api_host_tile.dart',
    'lib/features/review/presentation/widgets/discussion_image_censor_editor.dart',
  };
  final call = RegExp(
    r'(?:\b_?dio|\bDio\(\)|\(dioProvider\))\s*\.(?:get|post|put|patch|delete|fetch|request)\b',
  );

  test('presentation dan shared/widgets tidak memanggil HTTP langsung', () {
    final offenders = [
      for (final file in Directory('lib').listSync(recursive: true))
        if (file is File && file.path.endsWith('.dart'))
          if (file.path.replaceAll(r'\', '/') case final path
              when (path.contains('/presentation/') ||
                      path.startsWith('lib/shared/widgets/')) &&
                  !path.endsWith('_uploader.dart') &&
                  !allowed.contains(path) &&
                  call.hasMatch(file.readAsStringSync()))
            path,
    ];
    expect(offenders, isEmpty);
  });
}
