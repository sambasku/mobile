import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/f_colors_x.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/core/widgets/pending_review_badge_icon.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

Future<void> _pump(
  WidgetTester tester, {
  required Brightness brightness,
  required Widget home,
}) async {
  final theme = brightness == Brightness.dark
      ? foruiPalettes['zinc']!.dark.touch
      : foruiPalettes['zinc']!.light.touch;
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('id'),
      localizationsDelegates: [
        ...AppLocalizations.localizationsDelegates,
        ...FLocalizations.localizationsDelegates,
      ],
      supportedLocales: const [Locale('id')],
      builder: (context, child) => FTheme(
        data: theme,
        child: FToaster(child: child!),
      ),
      home: home,
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('ikon pending pakai kuning brand di tema gelap', (tester) async {
    await _pump(
      tester,
      brightness: Brightness.dark,
      home: const PendingReviewBadgeIcon(size: 16),
    );
    final icon = tester.widget<Icon>(find.byType(Icon));
    expect(icon.icon, FLucideIcons.clock);
    expect(icon.size, 16);
    expect(icon.color, brandYellow);
  });

  testWidgets('ikon pending pakai kuning brand di tema terang', (tester) async {
    await _pump(
      tester,
      brightness: Brightness.light,
      home: const PendingReviewBadgeIcon(),
    );
    final icon = tester.widget<Icon>(find.byType(Icon));
    expect(icon.size, 18);
    expect(icon.color, brandYellow);
  });

  testWidgets('toast pending kata', (tester) async {
    await _pump(
      tester,
      brightness: Brightness.light,
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => showPendingReviewInfo(context),
          child: const Text('info'),
        ),
      ),
    );
    await tester.tap(find.text('info'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Menunggu persetujuan'), findsOneWidget);
    expect(
      find.text(
        'Kata ini belum disetujui. Makna atau terjemahannya bisa saja kurang tepat.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('toast pending audio', (tester) async {
    await _pump(
      tester,
      brightness: Brightness.dark,
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => showPendingAudioReviewInfo(context),
          child: const Text('audio'),
        ),
      ),
    );
    await tester.tap(find.text('audio'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Menunggu persetujuan'), findsOneWidget);
    expect(
      find.text(
        'Audio ini belum disetujui. Pelafalannya bisa saja kurang tepat.',
      ),
      findsOneWidget,
    );
  });
}
