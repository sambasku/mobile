import 'package:material_ui/material_ui.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:sambasku_mobile/shared/widgets/sambasku_markdown.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

/// Issue #160: ukuran heading/spasi artikel + edge case input.
Widget _host(Widget child) => MaterialApp(
  theme: foruiPalettes['zinc']!.light.touch.toApproximateMaterialTheme(),
  localizationsDelegates: [
    ...AppLocalizations.localizationsDelegates,
    ...FLocalizations.localizationsDelegates,
  ],
  supportedLocales: const [Locale('id')],
  locale: const Locale('id'),
  builder: (context, appChild) => MediaQuery.withNoTextScaling(child: appChild!),
  home: FTheme(
    data: foruiPalettes['zinc']!.light.touch,
    child: Scaffold(body: SingleChildScrollView(child: child)),
  ),
);

double? _sizeOf(WidgetTester t, String text) {
  final rich = t.widgetList<RichText>(find.byType(RichText)).firstWhere(
    (w) => w.text.toPlainText() == text,
  );
  // Style heading ada di span anak, bukan di span akar RichText.
  double? size;
  rich.text.visitChildren((span) {
    if (span is TextSpan && (span.text ?? '').isNotEmpty) {
      size = span.style?.fontSize;
      return false;
    }
    return true;
  });
  return size ?? rich.text.style?.fontSize;
}

void main() {
  testWidgets('heading h1-h5 punya ukuran berjenjang dan di bawah skala lama', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        const SambaskuMarkdown(
          selectable: false,
          data: '# A1\n\n## A2\n\n### A3\n\n#### A4\n\n##### A5\n\nbody',
        ),
      ),
    );
    final typo = foruiPalettes['zinc']!.light.touch.typography.body;
    // Sama dengan sambaskuMarkdownStyleSheet: h1 xl > h2 lg > h3 md > h4 sm > h5 xs > p sm.
    final expected = [
      typo.xl.fontSize,
      typo.lg.fontSize,
      typo.md.fontSize,
      typo.sm.fontSize,
      typo.xs.fontSize,
      typo.sm.fontSize,
    ];
    final sizes = [
      for (final t in ['A1', 'A2', 'A3', 'A4', 'A5', 'body']) _sizeOf(tester, t)!,
    ];
    for (var i = 0; i < expected.length; i++) {
      expect(sizes[i], closeTo(expected[i]!, 0.01));
    }
    final stockXl2 = FTypography.inherit(
      colors: foruiPalettes['zinc']!.light.touch.colors,
      touch: true,
    ).body.xl2.fontSize;
    expect(sizes.first, lessThan(stockXl2!),
        reason: 'h1 bawah skala lama (xl2)');
  });

  testWidgets('input kosong atau spasi saja tidak menggambar apa pun', (
    tester,
  ) async {
    for (final data in ['', '   \n\t ']) {
      await tester.pumpWidget(_host(SambaskuMarkdown(data: data)));
      expect(find.byType(MarkdownBody), findsNothing);
    }
  });

  testWidgets('tabel 7 kolom dan teks panjang tidak overflow', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _host(
        const SambaskuMarkdown(
          selectable: false,
          data:
              '| a | b | c | d | e | f | g |\n| - | - | - | - | - | - | - |\n'
              '| Ratu Sepudak | 10,40 | 2,98 | 2 | 3 | 9 | Muhkarti Setya Budi Pranyoto |\n\n'
              '# Judul yang sangat panjang sekali supaya membungkus beberapa baris di layar sempit',
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(Table), findsOneWidget);
  });

  testWidgets('elemen dasar GFM tampil tanpa exception', (tester) async {
    const data = '''
# Judul satu

## Judul dua

### Judul tiga

1. satu
2. dua

- poin

> kutipan singkat

`inline`

```
blok
kode
```

~~coret~~

---

paragraf akhir
''';
    await tester.pumpWidget(
      _host(
        const SambaskuMarkdown(
          selectable: false,
          data: data,
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Judul satu'), findsWidgets);
    expect(find.textContaining('kutipan singkat'), findsWidgets);
    expect(find.textContaining('inline'), findsWidgets);
    expect(find.textContaining('coret'), findsWidgets);
    expect(find.textContaining('paragraf akhir'), findsWidgets);
  });

  testWidgets('link https: chip teks tautan + icon, bukan URL panjang', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        const SambaskuMarkdown(
          selectable: false,
          data:
              'Baca [sumber panjang](https://contoh.example/path/sangat/panjang/artikel).',
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('sumber panjang'), findsOneWidget);
    expect(find.byIcon(FLucideIcons.link), findsOneWidget);
    expect(
      find.textContaining('https://contoh.example'),
      findsNothing,
      reason: 'URL panjang diganti chip label',
    );
  });

  testWidgets('link https tanpa teks: chip fallback Tautan', (tester) async {
    await tester.pumpWidget(
      _host(
        const SambaskuMarkdown(
          selectable: false,
          data: 'Kunjungi [](https://contoh.example/path).',
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Tautan'), findsOneWidget);
    expect(find.byIcon(FLucideIcons.link), findsOneWidget);
    expect(find.textContaining('https://contoh.example'), findsNothing);
  });
}
