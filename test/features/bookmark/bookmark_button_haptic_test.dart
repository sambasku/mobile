import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/bookmark/presentation/widgets/bookmark_button.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

void main() {
  late List<String> haptics;

  setUp(() {
    haptics = [];
    TestWidgetsFlutterBinding.ensureInitialized()
        .defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            haptics.add(call.arguments as String);
          }
          return null;
        });
  });

  tearDown(() {
    TestWidgetsFlutterBinding.ensureInitialized()
        .defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  Widget wrap(Widget child) {
    return MaterialApp(
      theme: foruiPalettes['zinc']!.light.touch.toApproximateMaterialTheme(),
      localizationsDelegates: [
        ...AppLocalizations.localizationsDelegates,
        ...FLocalizations.localizationsDelegates,
      ],
      supportedLocales: const [Locale('id')],
      locale: const Locale('id'),
      home: FTheme(
        data: foruiPalettes['zinc']!.light.touch,
        child: Scaffold(body: Center(child: child)),
      ),
    );
  }

  testWidgets('tap bookmark = satu getar light', (tester) async {
    var pressed = 0;
    await tester.pumpWidget(
      wrap(
        BookmarkButton(
          isBookmarked: false,
          onPress: () async {
            pressed++;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    haptics.clear();

    await tester.tap(find.byType(BookmarkButton));
    await tester.pumpAndSettle();

    expect(pressed, 1);
    expect(
      haptics.where((h) => h == 'HapticFeedbackType.lightImpact').length,
      1,
    );
  });
}
