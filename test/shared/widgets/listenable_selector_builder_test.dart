import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/shared/widgets/listenable_selector_builder.dart';

void main() {
  testWidgets('rebuild hanya saat hasil selector berubah', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    var builds = 0;

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ListenableSelectorBuilder<bool>(
          listenable: controller,
          selector: () => controller.text.trim().isEmpty,
          builder: (context, isEmpty) {
            builds++;
            return Text(isEmpty ? 'kosong' : 'isi');
          },
        ),
      ),
    );
    expect(builds, 1);
    expect(find.text('kosong'), findsOneWidget);

    controller.text = 'a';
    await tester.pump();
    expect(builds, 2);
    expect(find.text('isi'), findsOneWidget);

    controller.text = 'ab';
    await tester.pump();
    controller.text = 'abc';
    await tester.pump();
    expect(builds, 2);

    controller.text = '';
    await tester.pump();
    expect(builds, 3);
    expect(find.text('kosong'), findsOneWidget);
  });

  testWidgets('pindah listenable lepas listener lama', (tester) async {
    final a = ValueNotifier<int>(0);
    final b = ValueNotifier<int>(10);
    addTearDown(a.dispose);
    addTearDown(b.dispose);

    Widget build(ValueNotifier<int> n) => Directionality(
      textDirection: TextDirection.ltr,
      child: ListenableSelectorBuilder<int>(
        listenable: n,
        selector: () => n.value,
        builder: (context, v) => Text('$v'),
      ),
    );

    await tester.pumpWidget(build(a));
    expect(find.text('0'), findsOneWidget);

    await tester.pumpWidget(build(b));
    expect(find.text('10'), findsOneWidget);

    a.value = 5;
    await tester.pump();
    expect(find.text('10'), findsOneWidget);

    b.value = 11;
    await tester.pump();
    expect(find.text('11'), findsOneWidget);
  });
}
