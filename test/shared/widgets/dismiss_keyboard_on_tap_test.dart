import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/shared/widgets/dismiss_keyboard_on_tap.dart';
import 'package:sambasku_mobile/shared/widgets/keyboard_dismiss_exclusion.dart';

void main() {
  testWidgets('tap di luar field unfocus', (tester) async {
  final focusNode = FocusNode();
  addTearDown(focusNode.dispose);

  await tester.pumpWidget(
    MaterialApp(
      home: DismissKeyboardOnTap(
        child: Scaffold(
          body: Column(
            children: [
              TextField(focusNode: focusNode, decoration: const InputDecoration()),
              const Text('luar'),
            ],
          ),
        ),
      ),
    ),
  );

  focusNode.requestFocus();
  await tester.pump();
  expect(focusNode.hasFocus, isTrue);

  await tester.tapAt(const Offset(40, 120));
  await tester.pump();
  expect(focusNode.hasFocus, isFalse);
  });

  testWidgets('tap di dalam field fokus tidak unfocus', (tester) async {
    final focusNode = FocusNode();
    addTearDown(focusNode.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: DismissKeyboardOnTap(
          child: Scaffold(
            body: TextField(
              focusNode: focusNode,
              decoration: const InputDecoration(),
            ),
          ),
        ),
      ),
    );

    focusNode.requestFocus();
    await tester.pump();
    final box = tester.renderObject(find.byType(TextField)) as RenderBox;
    final inside = box.localToGlobal(box.size.center(Offset.zero));

    await tester.tapAt(inside);
    await tester.pump();
    expect(focusNode.hasFocus, isTrue);
  });

  testWidgets('tap di zona KeyboardDismissExclusion tidak unfocus', (tester) async {
    final focusNode = FocusNode();
    addTearDown(focusNode.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: DismissKeyboardOnTap(
          child: Scaffold(
            body: Column(
              children: [
                TextField(focusNode: focusNode, decoration: const InputDecoration()),
                KeyboardDismissExclusion(
                  child: GestureDetector(
                    onTap: () {},
                    child: const SizedBox(
                      key: Key('exclusion-zone'),
                      height: 48,
                      width: 200,
                      child: ColoredBox(color: Color(0xFFE5E5E5)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    focusNode.requestFocus();
    await tester.pump();

    final zone = tester.getTopLeft(find.byKey(const Key('exclusion-zone')));
    await tester.tapAt(zone + const Offset(20, 20));
    await tester.pump();
    expect(focusNode.hasFocus, isTrue);
  });

  testWidgets(
    'tap Paste di context menu overlay berhasil menempel teks ke field',
    (tester) async {
      const clipboardText = 'Bubur pedas khas Sambas';
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'Clipboard.getData') {
              return <String, dynamic>{'text': clipboardText};
            }
            if (call.method == 'Clipboard.hasStrings') {
              return <String, dynamic>{'value': true};
            }
            return null;
          });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null);
      });

      final controller = TextEditingController();
      final focusNode = FocusNode();
      addTearDown(controller.dispose);
      addTearDown(focusNode.dispose);

      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) =>
              DismissKeyboardOnTap(child: child ?? const SizedBox.shrink()),
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.only(top: 160, left: 16, right: 16),
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                maxLines: 4,
                decoration: const InputDecoration(),
              ),
            ),
          ),
        ),
      );

      final field = find.byType(TextField);
      await tester.tap(field);
      await tester.pumpAndSettle();
      expect(focusNode.hasFocus, isTrue);

      await tester.longPress(field);
      await tester.pumpAndSettle();

      final pasteButton = find.text('Paste');
      expect(pasteButton, findsOneWidget);

      await tester.tap(pasteButton);
      await tester.pumpAndSettle();

      expect(controller.text, clipboardText);
      expect(focusNode.hasFocus, isTrue);
    },
  );

  testWidgets('tap di dalam TextFieldTapRegion tidak unfocus', (tester) async {
    final focusNode = FocusNode();
    addTearDown(focusNode.dispose);

    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) =>
            DismissKeyboardOnTap(child: child ?? const SizedBox.shrink()),
        home: Scaffold(
          body: Column(
            children: [
              TextField(
                focusNode: focusNode,
                decoration: const InputDecoration(),
              ),
              TextFieldTapRegion(
                child: GestureDetector(
                  onTap: () {},
                  child: const SizedBox(
                    key: Key('tap-region-zone'),
                    height: 48,
                    width: 200,
                    child: ColoredBox(color: Color(0xFFE5E5E5)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    focusNode.requestFocus();
    await tester.pump();
    expect(focusNode.hasFocus, isTrue);

    final zone = tester.getTopLeft(find.byKey(const Key('tap-region-zone')));
    await tester.tapAt(zone + const Offset(20, 20));
    await tester.pump();
    expect(focusNode.hasFocus, isTrue);
  });
}