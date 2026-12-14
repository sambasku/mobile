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

  testWidgets('SambaskuMarkdownView keeps leading bold as paragraph not list', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        const SambaskuMarkdownView(selectable: false, data: '**test**'),
      ),
    );
    expect(find.text('test'), findsOneWidget);
    expect(find.text('•'), findsNothing);
  });

  testWidgets('SambaskuMarkdownView renders strikethrough with lineThrough', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        const SambaskuMarkdownView(selectable: false, data: '~~hapus~~'),
      ),
    );
    expect(find.text('hapus'), findsOneWidget);
    final rich = tester.widget<RichText>(find.byType(RichText));
    var sawStrike = false;
    rich.text.visitChildren((span) {
      if (span is TextSpan &&
          span.text == 'hapus' &&
          span.style?.decoration == TextDecoration.lineThrough) {
        sawStrike = true;
        expect(span.style?.decorationColor, isNotNull);
        expect(span.style?.decorationThickness, 1.5);
      }
      return true;
    });
    expect(sawStrike, isTrue);
  });

  testWidgets('sambaskuMarkdownStyleSheet inline styles omit fontSize', (
    tester,
  ) async {
    late MarkdownStyleSheet sheet;
    await tester.pumpWidget(
      _host(
        Builder(
          builder: (context) {
            sheet = sambaskuMarkdownStyleSheet(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(sheet.strong?.fontSize, isNull);
    expect(sheet.em?.fontSize, isNull);
    expect(sheet.del?.fontSize, isNull);
    expect(sheet.a?.fontSize, isNull);
    expect(sheet.code?.fontSize, isNull);
    expect(sheet.strong?.fontWeight, FontWeight.w700);
    expect(sheet.em?.fontStyle, FontStyle.italic);
    expect(sheet.del?.decoration, TextDecoration.lineThrough);
    expect(sheet.del?.decorationColor, isNotNull);
    expect(sheet.del?.decorationThickness, 1.5);
  });

  testWidgets('sambaskuMarkdownStyleSheet heading scale steps above body', (
    tester,
  ) async {
    late MarkdownStyleSheet sheet;
    await tester.pumpWidget(
      _host(
        Builder(
          builder: (context) {
            sheet = sambaskuMarkdownStyleSheet(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    final h1 = sheet.h1!.fontSize!;
    final h2 = sheet.h2!.fontSize!;
    final h3 = sheet.h3!.fontSize!;
    final h4 = sheet.h4!.fontSize!;
    final p = sheet.p!.fontSize!;
    expect(h1, greaterThan(h2));
    expect(h2, greaterThan(h3));
    expect(h3, greaterThan(h4));
    expect(h3, greaterThan(p));
  });

  testWidgets('SambaskuMarkdownView keeps HR without turning into list', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        const SambaskuMarkdownView(
          selectable: false,
          data: 'atas\n\n---\n\nbawah',
        ),
      ),
    );
    expect(find.text('atas'), findsOneWidget);
    expect(find.text('bawah'), findsOneWidget);
    expect(find.text('•'), findsNothing);
  });

  testWidgets('SambaskuMarkdownView keeps italic line as emphasis not list', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        const SambaskuMarkdownView(selectable: false, data: '*miring*'),
      ),
    );
    expect(find.text('miring'), findsOneWidget);
    expect(find.text('•'), findsNothing);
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
