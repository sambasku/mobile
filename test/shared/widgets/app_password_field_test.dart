import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';
import 'package:sambasku_mobile/shared/widgets/app_password_field.dart';

void main() {
  testWidgets('sembunyi tanpa obscureText, nilai controller tetap asli', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(_wrap(AppPasswordField(
      controller: controller,
      label: const Text('Password'),
    )));
    await tester.enterText(find.byType(EditableText), 'secret');
    await tester.pump();

    final field = tester.widget<EditableText>(find.byType(EditableText));
    expect(field.obscureText, isFalse);
    expect(controller.text, 'secret');
    final hidden = field.controller.buildTextSpan(
      context: tester.element(find.byType(EditableText)),
      withComposing: false,
    );
    expect(hidden.toPlainText(), '••••••');

    await tester.tap(find.bySemanticsLabel('Tampilkan kata sandi'));
    await tester.pump();

    final revealed = tester.widget<EditableText>(find.byType(EditableText));
    expect(revealed.obscureText, isFalse);
    final shown = revealed.controller.buildTextSpan(
      context: tester.element(find.byType(EditableText)),
      withComposing: false,
    );
    expect(shown.toPlainText(), 'secret');
    await tester.pump(const Duration(milliseconds: 200));
  });
}

Widget _wrap(Widget child) {
  return MaterialApp(
    locale: const Locale('id'),
    localizationsDelegates: const [
      ...AppLocalizations.localizationsDelegates,
      ...FLocalizations.localizationsDelegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: FTheme(
      data: foruiPalettes['zinc']!.light.touch,
      child: FScaffold(child: child),
    ),
  );
}
