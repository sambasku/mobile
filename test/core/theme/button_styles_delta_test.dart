import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/app.dart';
import 'package:sambasku_mobile/core/theme/button_styles_delta.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';

void main() {
  testWidgets('tombol ringkas: md 36, sm 32, xs 28 (mobile#411)', (t) async {
    final theme = foruiPalettes[defaultPalette]!.light.touch.copyWith(
      buttonStyles: compactButtonStylesDelta(),
    );
    Future<double> heightOf(FButtonSizeVariant? size) async {
      await t.pumpWidget(
        MaterialApp(
          home: FTheme(
            data: theme,
            child: Center(
              child: FButton(
                size: size ?? FButtonSizeVariant.md,
                onPress: () {},
                child: const Text('Ok'),
              ),
            ),
          ),
        ),
      );
      return t.getSize(find.byType(FButton)).height;
    }

    expect(await heightOf(null), 36);
    expect(await heightOf(FButtonSizeVariant.sm), 32);
    expect(await heightOf(FButtonSizeVariant.xs), 28);
  });

  testWidgets('IconButton + TextButton ikut 36 (mobile#411)', (t) async {
    final f = foruiPalettes[defaultPalette]!.light.touch;
    await t.pumpWidget(
      MaterialApp(
        theme: App.materialTheme(f),
        home: Scaffold(
          body: Column(
            children: [
              IconButton(
                key: const Key('i'),
                onPressed: () {},
                icon: const Icon(Icons.close, size: 20),
              ),
              TextButton(
                key: const Key('t'),
                onPressed: () {},
                child: const Text('Ok'),
              ),
            ],
          ),
        ),
      ),
    );
    expect(t.getSize(find.byKey(const Key('i'))), const Size(36, 36));
    expect(t.getSize(find.byKey(const Key('t'))).height, 36);
  });
}
