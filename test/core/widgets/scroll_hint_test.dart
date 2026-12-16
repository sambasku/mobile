import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/widgets/scroll_hint.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';

Widget _host(int count) => MaterialApp(
  home: FTheme(
    data: foruiPalettes['zinc']!.light.touch,
    child: Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        height: 100,
        child: ScrollHint(
          child: ListView(
            children: [
              for (var i = 0; i < count; i++) const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('chevron bawah tampil saat meluap, hilang saat muat', (t) async {
    await t.pumpWidget(_host(10));
    await t.pumpAndSettle();
    expect(find.byIcon(FLucideIcons.chevronDown), findsOneWidget);
    expect(find.byIcon(FLucideIcons.chevronUp), findsNothing);

    await t.drag(find.byType(ListView), const Offset(0, -1000));
    await t.pumpAndSettle();
    expect(find.byIcon(FLucideIcons.chevronDown), findsNothing);
    expect(find.byIcon(FLucideIcons.chevronUp), findsOneWidget);

    await t.pumpWidget(_host(1));
    await t.pumpAndSettle();
    expect(find.byIcon(FLucideIcons.chevronDown), findsNothing);
    expect(find.byIcon(FLucideIcons.chevronUp), findsNothing);
  });
}
