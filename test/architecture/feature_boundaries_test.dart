import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Menjaga arah ketergantungan antarfolder di `lib/`.
///
/// Daftar `known…` berisi pelanggaran lama. Jangan ditambah: pindahkan kode
/// yang dipakai bersama ke `lib/shared/`. Bila satu pelanggaran sudah
/// dibereskan, tes meminta barisnya dihapus.
void main() {
  final imports = _readImports();

  test('shared dan core tidak bergantung pada fitur', () {
    // Tempat merangkai fitur: app, router, tujuan notifikasi, dan alat developer.
    const composition = [
      'lib/main.dart',
      'lib/app.dart',
      'lib/core/router/',
      'lib/core/services/notification_navigation.dart',
      'lib/shared/dev_tool/',
      'lib/shared/widgets/markdown_editor/spike/',
    ];
    const known = {
      'core/services -> app_engagement',
      'core/services -> device',
      'core/widgets -> notification',
      'shared/entity_comments -> chat',
      'shared/entity_comments -> comment',
      'shared/entity_comments -> jinye',
      'shared/entity_comments -> tutur_adat',
      'shared/profile -> achievement',
      'shared/profile -> activity',
      'shared/profile -> user_profile',
      'shared/report -> jinye',
      'shared/report -> report_bug',
      'shared/span_lemma -> jinye',
      'shared/splash -> about',
      'shared/widgets -> dictionary',
      'shared/widgets -> presence',
      'shared/widgets -> user_profile',
    };

    _expectOnlyKnown(known, {
      for (final (:from, :to) in imports)
        if (_feature(from) == null &&
            _feature(to) != null &&
            !composition.any(from.startsWith) &&
            !_isPublic(to))
          '${from.split('/').skip(1).take(2).join('/')} -> ${_feature(to)}',
    });
  });

  test('data dan domain tidak mengimpor presentation', () {
    const known = {
      'features/jinye/data/jinye_providers.dart -> '
          'features/activity/presentation/providers/activity_feed_providers.dart',
      'features/jinye/data/jinye_providers.dart -> '
          'features/user_profile/presentation/providers/user_profile_providers.dart',
    };

    _expectOnlyKnown(known, {
      for (final (:from, :to) in imports)
        if ((from.contains('/data/') || from.contains('/domain/')) &&
            to.contains('/presentation/') &&
            !_isPublic(to))
          '${from.substring(4)} -> ${to.substring(4)}',
    });
  });

  test('dua fitur tidak saling mengimpor', () {
    const known = <String>{
      'activity <-> contribution',
      'activity <-> dictionary',
      'activity <-> user_profile',
      'baleho <-> user_profile',
      'bookmark <-> dictionary',
      'chat <-> voice',
      'comment <-> jinye',
      'contribution <-> dictionary',
      'contribution <-> review',
      'contribution <-> suggest_edit',
      'dictionary <-> jinye',
      'dictionary <-> karya',
      'dictionary <-> review',
      'dictionary <-> share',
      'dictionary <-> suggest_edit',
      'dictionary <-> vote',
      'dictionary <-> word_report',
      'event <-> explore',
      'explore <-> layanan',
      'explore <-> usaha',
      'jinye <-> user_profile',
      'review <-> suggest_edit',
      'share <-> tujuman',
    };

    final edges = {
      for (final (:from, :to) in imports)
        if (_feature(from) case final a?)
          if (_feature(to) case final b? when a != b && !_isPublic(to)) (a, b),
    };
    _expectOnlyKnown(known, {
      for (final (a, b) in edges)
        if (a.compareTo(b) < 0 && edges.contains((b, a))) '$a <-> $b',
    });
  });
}

typedef _Import = ({String from, String to});

void _expectOnlyKnown(Set<String> known, Set<String> found) {
  expect(
    found.difference(known),
    isEmpty,
    reason: 'Pelanggaran baru. Pindahkan kode bersama ke lib/shared/.',
  );
  expect(
    known.difference(found),
    isEmpty,
    reason: 'Sudah dibereskan. Hapus barisnya dari daftar known.',
  );
}

/// Boleh diimpor dari mana saja: rute fitur dan status login.
bool _isPublic(String path) =>
    path.endsWith('_router.dart') ||
    path.endsWith('/auth_status_providers.dart') ||
    path.endsWith('/auth_status_state.dart');

String? _feature(String path) =>
    RegExp(r'^lib/features/([^/]+)/').firstMatch(path)?.group(1);

List<_Import> _readImports() {
  const package = 'package:sambasku_mobile/';
  final directive = RegExp(
    r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''',
    multiLine: true,
  );
  final result = <_Import>[];
  for (final file in Directory('lib').listSync(recursive: true)) {
    if (file is! File || !file.path.endsWith('.dart')) continue;
    final from = file.path.replaceAll(r'\', '/');
    for (final match in directive.allMatches(file.readAsStringSync())) {
      final uri = match.group(1)!;
      if (uri.startsWith(package)) {
        result.add((from: from, to: 'lib/${uri.substring(package.length)}'));
      } else if (!uri.contains(':')) {
        result.add((from: from, to: Uri.parse(from).resolve(uri).path));
      }
    }
  }
  return result;
}
