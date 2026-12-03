import 'package:flutter/services.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_markdown/sambasku_markdown.dart';

FThemeData _testTheme() {
  final colors = FColors(
    brightness: Brightness.light,
    systemOverlayStyle: SystemUiOverlayStyle.dark,
    barrier: Color(0x33000000),
    background: Color(0xFFFFFFFF),
    foreground: Color(0xFF0A0A0A),
    primary: Color(0xFF171717),
    primaryForeground: Color(0xFFFAFAFA),
    secondary: Color(0xFFF5F5F5),
    secondaryForeground: Color(0xFF171717),
    muted: Color(0xFFF5F5F5),
    mutedForeground: Color(0xFF737373),
    destructive: Color(0xFFE7000B),
    destructiveForeground: Color(0xFFFAFAFA),
    error: Color(0xFFE7000B),
    errorForeground: Color(0xFFFAFAFA),
    card: Color(0xFFFFFFFF),
    border: Color(0xFFE5E5E5),
  );
  return FThemeData(
    colors: colors,
    touch: true,
    typography: FTypography.inherit(colors: colors, touch: true),
  );
}

Widget _host(Widget child) {
  final theme = _testTheme();
  return MaterialApp(
    theme: theme.toApproximateMaterialTheme(),
    localizationsDelegates: FLocalizations.localizationsDelegates,
    home: FTheme(
      data: theme,
      child: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
}

void main() {
  testWidgets('SambaskuMarkdownView renders GFM and triggers onTapLink', (
    tester,
  ) async {
    Uri? tapped;
    await tester.pumpWidget(
      _host(
        SambaskuMarkdownView(
          selectable: false,
          data: '# Judul\n\nBaca [sumber](https://sambasku.com/artikel).',
          onTapLink: (_, uri) => tapped = uri,
        ),
      ),
    );
    expect(find.text('Judul'), findsOneWidget);
    expect(find.text('sumber'), findsOneWidget);
    await tester.tap(find.text('sumber'));
    expect(tapped, Uri.parse('https://sambasku.com/artikel'));
  });

  testWidgets('SambaskuMarkdownView hides empty markdown', (tester) async {
    await tester.pumpWidget(_host(const SambaskuMarkdownView(data: '  \n ')));
    expect(find.byType(MarkdownBody), findsNothing);
  });

  testWidgets('MarkdownFieldTile shows stripped preview and placeholder', (
    tester,
  ) async {
    var pressed = false;
    await tester.pumpWidget(
      _host(
        MarkdownFieldTile(
          label: 'Deskripsi',
          value: '',
          placeholder: 'Tulis deskripsi',
          onPress: () => pressed = true,
        ),
      ),
    );
    expect(find.text('Deskripsi'), findsOneWidget);
    expect(find.text('Tulis deskripsi'), findsOneWidget);
    await tester.tap(find.text('Tulis deskripsi'));
    await tester.pumpAndSettle();
    expect(pressed, isTrue);

    await tester.pumpWidget(
      _host(
        MarkdownFieldTile(
          label: 'Deskripsi',
          value: '## Halo **Sambas**',
          onPress: () {},
        ),
      ),
    );
    expect(find.text('Halo Sambas'), findsOneWidget);
  });
}
