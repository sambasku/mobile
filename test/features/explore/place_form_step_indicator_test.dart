import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/explore/presentation/widgets/place_form_step_indicator.dart';

Widget _wrap(Widget child) => MaterialApp(
  home: FTheme(
    data: foruiPalettes['zinc']!.light.touch,
    child: Scaffold(
      body: Padding(padding: const EdgeInsets.all(12), child: child),
    ),
  ),
);

void main() {
  const labels = ['Informasi umum', 'Lokasi', 'Kontak', 'Foto'];

  testWidgets('shows all step labels and semantics for current step', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const PlaceFormStepIndicator(
          currentStep: 1,
          labels: labels,
          semanticsLabel: 'Langkah 2 dari 4: Lokasi',
        ),
      ),
    );

    for (final label in labels) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.text('1'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.bySemanticsLabel('Langkah 2 dari 4: Lokasi'), findsOneWidget);
  });

  testWidgets('indicator has no tap targets', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const PlaceFormStepIndicator(
          currentStep: 0,
          labels: labels,
          semanticsLabel: 'Langkah 1 dari 4: Informasi umum',
        ),
      ),
    );

    expect(find.byType(GestureDetector), findsNothing);
    expect(find.byType(InkWell), findsNothing);
  });
}
