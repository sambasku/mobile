import 'dart:io';

import 'package:flutter/services.dart';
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

  testWidgets('haptic fires on letter and submit, not when disabled', (
    tester,
  ) async {
    final haptics = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          haptics.add(call.arguments);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    Future<void> pump({required bool haptic}) => tester.pumpWidget(
      FTheme(
        data: FTheme.neutral.light.touch,
        child: MaterialApp(
          home: Scaffold(
            body: SambaskuLetterPad(
              onLetter: (_) {},
              onBackspace: () {},
              onSubmit: () {},
              submitLabel: 'Kirim',
              haptic: haptic,
            ),
          ),
        ),
      ),
    );

    await pump(haptic: true);
    await tester.tap(find.text('A'));
    await tester.tap(find.text('Kirim'));
    await tester.pumpAndSettle();
    expect(haptics, [
      'HapticFeedbackType.selectionClick',
      'HapticFeedbackType.lightImpact',
    ]);

    haptics.clear();
    await pump(haptic: false);
    await tester.tap(find.text('A'));
    await tester.tap(find.text('Kirim'));
    await tester.pumpAndSettle();
    expect(haptics, isEmpty);
  });

  testWidgets('search button shows beside help and fires onSearch', (
    tester,
  ) async {
    var searches = 0;
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      FTheme(
        data: FTheme.neutral.light.touch,
        child: MaterialApp(
          home: Scaffold(
            body: SambaskuLetterPad(
              onLetter: (_) {},
              onBackspace: () {},
              onSubmit: () {},
              submitLabel: 'Kirim',
              helpLabel: 'Bantu',
              onHelp: () {},
              searchSemanticsLabel: 'Cari kamus',
              onSearch: () => searches++,
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byIcon(FLucideIcons.search));
    await tester.pumpAndSettle();
    expect(searches, 1);
    expect(find.text('Bantu'), findsOneWidget);
    expect(find.text('Kirim'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('help button shows beside submit and fires onHelp', (
    tester,
  ) async {
    var helps = 0;
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      FTheme(
        data: FTheme.neutral.light.touch,
        child: MaterialApp(
          home: Scaffold(
            body: SambaskuLetterPad(
              onLetter: (_) {},
              onBackspace: () {},
              onSubmit: () {},
              submitLabel: 'Kirim',
              helpLabel: 'Bantu',
              onHelp: () => helps++,
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Bantu'));
    await tester.pumpAndSettle();
    expect(helps, 1);
    expect(find.text('Kirim'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('help search and submit fit 360dp without overflow', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      FTheme(
        data: FTheme.neutral.light.touch,
        child: MaterialApp(
          home: Scaffold(
            body: SambaskuLetterPad(
              onLetter: (_) {},
              onBackspace: () {},
              onSubmit: () {},
              submitLabel: 'Kirim tebakan',
              helpLabel: 'Cara main',
              onHelp: () {},
              searchSemanticsLabel: 'Cari kamus',
              onSearch: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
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

  testWidgets('letter and backspace hapus is 1.5x letter width, same height', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      FTheme(
        data: FTheme.neutral.light.touch,
        child: MaterialApp(
          home: Scaffold(
            body: SambaskuLetterPad(
              onLetter: (_) {},
              onBackspace: () {},
              backspaceSemanticsLabel: 'Hapus',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    Size slotOf(Finder inner) {
      final slot = find.ancestor(of: inner, matching: find.byType(SizedBox));
      return tester.getSize(slot.first);
    }

    final q = slotOf(find.text('Q'));
    final a = slotOf(find.text('A'));
    final z = slotOf(find.text('Z'));
    final hapus = slotOf(find.bySemanticsLabel('Hapus'));

    expect(q.width, a.width);
    expect(a.width, z.width);
    expect(hapus.width, closeTo(z.width * 1.5 + 2, 0.01));
    expect(q.height, a.height);
    expect(a.height, z.height);
    expect(z.height, hapus.height);
  });

  testWidgets('canBackspace false blocks hapus', (tester) async {
    var backspaces = 0;

    await tester.pumpWidget(
      FTheme(
        data: FTheme.neutral.light.touch,
        child: MaterialApp(
          home: Scaffold(
            body: SambaskuLetterPad(
              onLetter: (_) {},
              onBackspace: () => backspaces++,
              canBackspace: false,
              backspaceSemanticsLabel: 'Hapus',
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.bySemanticsLabel('Hapus'));
    await tester.pumpAndSettle();
    expect(backspaces, 0);
  });

  testWidgets('hold hapus repeats backspace', (tester) async {
    var backspaces = 0;

    await tester.pumpWidget(
      FTheme(
        data: FTheme.neutral.light.touch,
        child: MaterialApp(
          home: Scaffold(
            body: SambaskuLetterPad(
              onLetter: (_) {},
              onBackspace: () => backspaces++,
              backspaceSemanticsLabel: 'Hapus',
            ),
          ),
        ),
      ),
    );

    final hapus = find.bySemanticsLabel('Hapus');
    final gesture = await tester.startGesture(tester.getCenter(hapus));
    await tester.pump();
    expect(backspaces, 1);

    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 160));
    expect(backspaces, greaterThan(1));

    await gesture.up();
    await tester.pump();
  });

  testWidgets('holding one letter only fires once until release', (tester) async {
    final letters = <String>[];

    await tester.pumpWidget(
      FTheme(
        data: FTheme.neutral.light.touch,
        child: MaterialApp(
          home: Scaffold(
            body: SambaskuLetterPad(
              onLetter: letters.add,
              onBackspace: () {},
            ),
          ),
        ),
      ),
    );

    final key = find.text('A');
    final gesture = await tester.startGesture(tester.getCenter(key));
    await tester.pump(const Duration(milliseconds: 300));
    expect(letters, ['A']);
    await gesture.up();
    await tester.pump();
    expect(letters, ['A']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('rapid burst taps enqueue all letters without exception', (
    tester,
  ) async {
    final letters = <String>[];

    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      FTheme(
        data: FTheme.neutral.light.touch,
        child: MaterialApp(
          home: Scaffold(
            body: SambaskuLetterPad(
              onLetter: letters.add,
              onBackspace: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    const burst = 'QWERTYUIOP';
    for (final ch in burst.split('')) {
      final gesture = await tester.startGesture(
        tester.getCenter(find.text(ch)),
      );
      await tester.pump(const Duration(milliseconds: 12));
      await gesture.up();
      await tester.pump(const Duration(milliseconds: 4));
    }

    expect(letters.join(), burst);
    expect(tester.takeException(), isNull);
  });

  testWidgets('colored keyStates still tappable', (tester) async {
    final letters = <String>[];

    await tester.pumpWidget(
      FTheme(
        data: FTheme.neutral.light.touch,
        child: MaterialApp(
          home: Scaffold(
            body: SambaskuLetterPad(
              onLetter: letters.add,
              onBackspace: () {},
              keyStates: const {
                'A': LetterPadKeyState.correct,
                'B': LetterPadKeyState.present,
                'C': LetterPadKeyState.absent,
              },
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('A'));
    await tester.tap(find.text('B'));
    await tester.tap(find.text('C'));
    await tester.pumpAndSettle();
    expect(letters, ['A', 'B', 'C']);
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
