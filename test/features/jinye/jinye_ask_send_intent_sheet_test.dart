import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/jinye/presentation/widgets/jinye_ask_send_intent_sheet.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

void main() {
  group('jinyeAskSendNeedsIntent', () {
    test('teks polos di Jinye tanya perlu sheet', () {
      expect(
        jinyeAskSendNeedsIntent(
          isAsk: true,
          isReply: false,
          hasSticker: false,
          hasImage: false,
        ),
        isTrue,
      );
    });

    test('stiker, foto, balasan, atau bukan tanya tidak perlu sheet', () {
      expect(
        jinyeAskSendNeedsIntent(
          isAsk: true,
          isReply: false,
          hasSticker: true,
          hasImage: false,
        ),
        isFalse,
      );
      expect(
        jinyeAskSendNeedsIntent(
          isAsk: true,
          isReply: false,
          hasSticker: false,
          hasImage: true,
        ),
        isFalse,
      );
      expect(
        jinyeAskSendNeedsIntent(
          isAsk: true,
          isReply: true,
          hasSticker: false,
          hasImage: false,
        ),
        isFalse,
      );
      expect(
        jinyeAskSendNeedsIntent(
          isAsk: false,
          isReply: false,
          hasSticker: false,
          hasImage: false,
        ),
        isFalse,
      );
    });
  });

  testWidgets('Ini maknanya mengembalikan true', (tester) async {
    final result = await _openAndChoose(tester, 'Ini maknanya');
    expect(result, isTrue);
  });

  testWidgets('Komentar biasa mengembalikan false', (tester) async {
    final result = await _openAndChoose(tester, 'Komentar biasa');
    expect(result, isFalse);
  });

  testWidgets('tutup sheet mengembalikan null', (tester) async {
    bool? result = false;
    var settled = false;
    await _pumpOpener(tester, (context) async {
      result = await showJinyeAskSendIntentSheet(context, lemma: 'batang');
      settled = true;
    });
    await tester.tap(find.text('OPEN'));
    await tester.pumpAndSettle();

    expect(
      find.text('Ini makna "batang", atau komentar biasa?'),
      findsOneWidget,
    );

    navigatorOf(tester).pop();
    await tester.pumpAndSettle();

    expect(settled, isTrue);
    expect(result, isNull);
  });
}

NavigatorState navigatorOf(WidgetTester tester) {
  return tester.state<NavigatorState>(find.byType(Navigator));
}

Future<bool?> _openAndChoose(WidgetTester tester, String label) async {
  bool? result;
  var settled = false;
  await _pumpOpener(tester, (context) async {
    result = await showJinyeAskSendIntentSheet(context, lemma: 'batang');
    settled = true;
  });
  await tester.tap(find.text('OPEN'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
  expect(settled, isTrue);
  return result;
}

Future<void> _pumpOpener(
  WidgetTester tester,
  Future<void> Function(BuildContext context) open,
) async {
  final theme = foruiPalettes['zinc']!.light.touch;
  await tester.pumpWidget(
    MaterialApp(
      theme: theme.toApproximateMaterialTheme(),
      localizationsDelegates: [
        ...AppLocalizations.localizationsDelegates,
        ...FLocalizations.localizationsDelegates,
      ],
      supportedLocales: const [Locale('id')],
      locale: const Locale('id'),
      builder: (context, child) =>
          FTheme(data: theme, child: FToaster(child: child!)),
      home: Builder(
        builder: (context) =>
            FButton(onPress: () => open(context), child: const Text('OPEN')),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
