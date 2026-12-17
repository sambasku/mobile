import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/bejelujor/presentation/widgets/bejelujor_go_offline_flow.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

Future<AppLocalizations> _pumpSheet(
  WidgetTester tester, {
  required Future<int?> Function() loadOtherMemberCount,
  required Future<void> Function() run,
}) async {
  late AppLocalizations l10n;
  final theme = foruiPalettes['zinc']!.light.touch;
  await tester.pumpWidget(
    MaterialApp(
      theme: theme.toApproximateMaterialTheme(),
      locale: const Locale('id'),
      localizationsDelegates: [
        ...AppLocalizations.localizationsDelegates,
        ...FLocalizations.localizationsDelegates,
      ],
      supportedLocales: const [Locale('id')],
      builder: (context, child) => FTheme(data: theme, child: child!),
      home: Builder(
        builder: (context) {
          l10n = AppLocalizations.of(context);
          return Scaffold(
            body: Center(
              child: FButton(
                onPress: () {
                  showModalBottomSheet<void>(
                    context: context,
                    useRootNavigator: true,
                    isScrollControlled: true,
                    builder: (_) => BejelujorGoOfflineSheet(
                      run: run,
                      loadOtherMemberCount: loadOtherMemberCount,
                    ),
                  );
                },
                child: const Text('open'),
              ),
            ),
          );
        },
      ),
    ),
  );
  await tester.pump();
  await tester.tap(find.text('open'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  return l10n;
}

FButton _confirmButton(WidgetTester tester, String label) {
  return tester.widget<FButton>(
    find
        .ancestor(
          of: find.text(label),
          matching: find.byType(FButton),
        )
        .first,
  );
}

void main() {
  testWidgets('CTA disabled sampai ack dicentang', (tester) async {
    var ran = 0;
    final l10n = await _pumpSheet(
      tester,
      loadOtherMemberCount: () async => 2,
      run: () async {
        ran++;
      },
    );
    await tester.pump(); // selesai load count

    expect(find.text(l10n.bejelujorGoOfflineBodyWithCount(2)), findsOneWidget);
    expect(
      _confirmButton(tester, l10n.bejelujorGoOfflineConfirm).onPress,
      isNull,
    );

    await tester.tap(find.text(l10n.bejelujorGoOfflineAck));
    await tester.pump();
    expect(
      _confirmButton(tester, l10n.bejelujorGoOfflineConfirm).onPress,
      isNotNull,
    );

    await tester.tap(find.text(l10n.bejelujorGoOfflineConfirm));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(ran, 1);
  });

  testWidgets('fallback body bila count gagal dimuat', (tester) async {
    final l10n = await _pumpSheet(
      tester,
      loadOtherMemberCount: () async => null,
      run: () async {},
    );
    await tester.pump();

    expect(find.text(l10n.bejelujorGoOfflineBody), findsOneWidget);
  });
}
