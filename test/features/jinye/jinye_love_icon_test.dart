import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart'
    show Builder, ColorFiltered, MaterialApp, Scaffold, Widget;
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/jinye/presentation/widgets/jinye_op_reactions.dart';
import 'package:sambasku_mobile/shared/widgets/thread_message.dart';

Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  FTheme(
    data: foruiPalettes['zinc']!.light.touch,
    child: MaterialApp(home: Scaffold(body: child)),
  ),
);

void main() {
  testWidgets('love belum di-tap: siluet netral (ColorFiltered)', (t) async {
    await _pump(
      t,
      Builder(
        builder: (c) => jinyeLoveIcon(c, selected: false, size: 15),
      ),
    );
    expect(find.byType(ColorFiltered), findsOneWidget);
  });

  testWidgets('love sudah di-tap: hati merah penuh (tanpa filter)', (t) async {
    await _pump(
      t,
      Builder(builder: (c) => jinyeLoveIcon(c, selected: true, size: 15)),
    );
    expect(find.byType(ColorFiltered), findsNothing);
  });

  testWidgets('ThreadMessageRow long-press memanggil onLongPress', (t) async {
    var hit = 0;
    await _pump(
      t,
      ThreadMessageRow(
        username: 'bujang',
        body: 'isi komentar',
        onLongPress: () => hit++,
      ),
    );
    await t.longPress(find.byType(ThreadMessageRow));
    expect(hit, 1);
  });
}
