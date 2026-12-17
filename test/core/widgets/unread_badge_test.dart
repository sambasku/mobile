import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/core/widgets/notification_header_action.dart';

Future<void> _pump(WidgetTester tester, int count) => tester.pumpWidget(
  MaterialApp(
    home: FTheme(
      data: foruiPalettes['zinc']!.light.touch,
      child: UnreadBadge(count: count),
    ),
  ),
);

void main() {
  testWidgets('tampil angka apa adanya', (tester) async {
    await _pump(tester, 5);
    expect(find.text('5'), findsOneWidget);
  });

  testWidgets('di atas 99 jadi 99+', (tester) async {
    await _pump(tester, 120);
    expect(find.text('99+'), findsOneWidget);
  });

  testWidgets('tepat 99 tidak diberi plus', (tester) async {
    await _pump(tester, 99);
    expect(find.text('99'), findsOneWidget);
  });
}
