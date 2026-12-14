import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_markdown/sambasku_markdown.dart';

FThemeData _testTheme() {
  final colors = FColors(
    brightness: Brightness.light,
    systemOverlayStyle: SystemUiOverlayStyle.dark,
    barrier: const Color(0x33000000),
    background: const Color(0xFFFFFFFF),
    foreground: const Color(0xFF0A0A0A),
    primary: const Color(0xFF171717),
    primaryForeground: const Color(0xFFFAFAFA),
    secondary: const Color(0xFFF5F5F5),
    secondaryForeground: const Color(0xFF171717),
    muted: const Color(0xFFF5F5F5),
    mutedForeground: const Color(0xFF737373),
    destructive: const Color(0xFFE7000B),
    destructiveForeground: const Color(0xFFFAFAFA),
    error: const Color(0xFFE7000B),
    errorForeground: const Color(0xFFFAFAFA),
    card: const Color(0xFFFFFFFF),
    border: const Color(0xFFE5E5E5),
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
    builder: (_, content) => FTheme(data: theme, child: content!),
    home: child,
  );
}

void main() {
  testWidgets('onChanged fires on text edit and skips cursor-only changes', (
    tester,
  ) async {
    final changes = <String>[];

    await tester.pumpWidget(
      _host(
        MarkdownEditorPage(
          initialMarkdown: 'Awal',
          onChanged: changes.add,
        ),
      ),
    );

    final field = find.byType(TextField);
    expect(field, findsOneWidget);

    await tester.enterText(field, 'Awal **tebal**');
    await tester.pump();
    expect(changes, ['Awal **tebal**']);

    // Selection-only move should not trigger another onChanged call.
    final tf = tester.widget<TextField>(field);
    tf.controller!.selection = const TextSelection.collapsed(offset: 2);
    await tester.pump();
    expect(changes, ['Awal **tebal**']);
  });

  testWidgets('Selesai pops edited markdown and Buang pops null', (
    tester,
  ) async {
    String? popped = '__unset__';
    final changes = <String>[];

    await tester.pumpWidget(
      _host(
        Builder(
          builder: (context) => FButton(
            onPress: () async {
              popped = await Navigator.of(context).push<String>(
                MaterialPageRoute<String>(
                  builder: (_) => MarkdownEditorPage(
                    initialMarkdown: 'Lama',
                    onChanged: changes.add,
                  ),
                ),
              );
            },
            child: const Text('Buka'),
          ),
        ),
      ),
    );

    // Case 1: Edit and tap Selesai
    await tester.tap(find.text('Buka'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Baru');
    await tester.pump();
    await tester.tap(find.text('Selesai'));
    await tester.pumpAndSettle();

    expect(popped, 'Baru');
    expect(changes, ['Baru']);

    // Case 2: Edit, tap Back, pick Buang perubahan
    popped = '__unset__';
    changes.clear();
    await tester.tap(find.text('Buka'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Batal ini');
    await tester.pump();
    expect(changes, ['Batal ini']);

    await tester.tap(find.byType(FHeaderAction).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buang'));
    await tester.pumpAndSettle();

    expect(popped, isNull);
  });

  testWidgets('formattingEnabled false hides style tools, keeps undo/preview', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        const MarkdownEditorPage(
          initialMarkdown: 'Cuplikan',
          formattingEnabled: false,
        ),
      ),
    );

    expect(find.bySemanticsLabel('Tebal'), findsNothing);
    expect(find.bySemanticsLabel('Miring'), findsNothing);
    expect(find.bySemanticsLabel('Tabel'), findsNothing);
    expect(find.bySemanticsLabel('Tautan'), findsNothing);
    expect(find.bySemanticsLabel('Gambar'), findsNothing);
    expect(find.bySemanticsLabel('Urungkan'), findsOneWidget);
    expect(find.bySemanticsLabel('Pratinjau'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets(
    'formattingEnabled false preview keeps single Enter as line breaks',
    (tester) async {
      const lyrics = 'line1\nline2\n\nline3';

      await tester.pumpWidget(
        _host(
          const MarkdownEditorPage(
            initialMarkdown: lyrics,
            formattingEnabled: false,
          ),
        ),
      );

      // Header eye toggles inline preview (not the toolbar sheet).
      await tester.tap(find.byType(FHeaderAction).last);
      await tester.pumpAndSettle();

      expect(find.byType(TextField), findsNothing);
      expect(find.byType(MarkdownPlainTextPreview), findsOneWidget);
      expect(find.byType(SambaskuMarkdownView), findsNothing);

      final preview = tester.widget<MarkdownPlainTextPreview>(
        find.byType(MarkdownPlainTextPreview),
      );
      expect(preview.data, lyrics);
      // Collapsed-by-GFM form must not appear as the sole text.
      expect(find.text('line1 line2  line3'), findsNothing);
      expect(find.text(lyrics), findsOneWidget);
    },
  );

  testWidgets(
    'formattingEnabled false quick preview sheet uses plain text',
    (tester) async {
      const lyrics = 'bait A\nbait B';

      await tester.pumpWidget(
        _host(
          const MarkdownEditorPage(
            initialMarkdown: lyrics,
            formattingEnabled: false,
          ),
        ),
      );

      await tester.tap(find.bySemanticsLabel('Pratinjau'));
      await tester.pumpAndSettle();

      expect(find.byType(MarkdownPlainTextPreview), findsOneWidget);
      final preview = tester.widget<MarkdownPlainTextPreview>(
        find.byType(MarkdownPlainTextPreview),
      );
      expect(preview.data, lyrics);
      expect(find.text('bait A bait B'), findsNothing);
    },
  );
}
