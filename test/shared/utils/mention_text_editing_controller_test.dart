import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/shared/utils/mention_text_editing_controller.dart';

void main() {
  testWidgets('MentionTextEditingController bolds @username in editor span', (
    tester,
  ) async {
    final controller = MentionTextEditingController(text: 'halo @budi ya');
    addTearDown(controller.dispose);

    late TextSpan span;
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => FTheme(
          data: foruiPalettes[defaultPalette]!.light.touch,
          child: child!,
        ),
        home: Builder(
          builder: (context) {
            span = controller.buildTextSpan(
              context: context,
              style: const TextStyle(fontWeight: FontWeight.w600),
              withComposing: false,
            );
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    final flat = <String, FontWeight?>{};
    void walk(InlineSpan node) {
      if (node is TextSpan) {
        if (node.text != null && node.text!.isNotEmpty) {
          flat[node.text!] = node.style?.fontWeight;
        }
        final children = node.children;
        if (children != null) {
          for (final child in children) {
            walk(child);
          }
        }
      }
    }

    walk(span);
    expect(flat['@budi'], FontWeight.w800);
    // Teks biasa mewarisi baseStyle lewat parent (style lokal null).
    expect(flat.containsKey('halo '), isTrue);
    expect(flat['halo '], isNot(FontWeight.w800));
  });

  testWidgets('mention span ikut alpha style field (hindari teks dobel unfocus)', (
    tester,
  ) async {
    final controller = MentionTextEditingController(text: '@budi');
    addTearDown(controller.dispose);

    late TextSpan span;
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => FTheme(
          data: foruiPalettes[defaultPalette]!.light.touch,
          child: child!,
        ),
        home: Builder(
          builder: (context) {
            span = controller.buildTextSpan(
              context: context,
              style: const TextStyle(
                color: Color(0x00FFFFFF), // alpha 0 = unfocus Jinye
              ),
              withComposing: false,
            );
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    Color? mentionColor;
    void walk(InlineSpan node) {
      if (node is TextSpan) {
        if (node.text == '@budi') {
          mentionColor = node.style?.color;
        }
        final children = node.children;
        if (children != null) {
          for (final child in children) {
            walk(child);
          }
        }
      }
    }

    walk(span);
    expect(mentionColor, isNotNull);
    expect(mentionColor!.a, 0);
  });
}
