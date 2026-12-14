import 'dart:io';
import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_letter_pad/sambasku_letter_pad.dart';

void main() {
  testWidgets('pad emits letter backspace submit', (tester) async {
    final letters = <String>[];
    var backspaces = 0;
    var submits = 0;

    await tester.pumpWidget(
      FTheme(
        data: FTheme.neutral.light.touch,
        child: MaterialApp(
          home: Scaffold(
            body: SambaskuLetterPad(
              onLetter: letters.add,
              onBackspace: () => backspaces++,
              onSubmit: () => submits++,
              submitLabel: 'Kirim',
              backspaceSemanticsLabel: 'Hapus',
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('A'));
    await tester.tap(find.bySemanticsLabel('Hapus'));
    await tester.tap(find.text('Kirim'));
    await tester.pumpAndSettle();

    expect(letters, ['A']);
    expect(backspaces, 1);
    expect(submits, 1);
  });

  testWidgets('pad fits 360dp width without overflow', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      FTheme(
        data: FTheme.neutral.light.touch,
        child: MaterialApp(
          home: Scaffold(
            body: SambaskuLetterPad(onLetter: (_) {}, onBackspace: () {}),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Q'), findsOneWidget);
    expect(find.text('A'), findsOneWidget);
    expect(find.text('P'), findsOneWidget);
  });

  test('package sources never call TextInput.show or FocusNode', () {
    final cwd = Directory.current.path;
    final candidates = [
      Directory('$cwd/packages/sambasku_letter_pad/lib'),
      Directory('$cwd/lib'),
    ];
    final root = candidates.firstWhere((d) => d.existsSync());
    final dartFiles = root
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'));
    for (final file in dartFiles) {
      final src = file.readAsStringSync();
      expect(src.contains('TextInput.show'), isFalse, reason: file.path);
      expect(src.contains('FocusNode'), isFalse, reason: file.path);
      expect(src.contains('TextField'), isFalse, reason: file.path);
    }
  });
}
