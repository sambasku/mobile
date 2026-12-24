import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/profile/presentation/widgets/allow_notification_shortcut.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

const _permissionChannel = MethodChannel(
  'flutter.baseflow.com/permissions/methods',
);

void main() {
  testWidgets('tombol Pengaturan membuka pengaturan app', (tester) async {
    final calls = <String>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(_permissionChannel, (call) async {
      calls.add(call.method);
      return true;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(_permissionChannel, null),
    );

    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('id'),
        localizationsDelegates: const [
          ...AppLocalizations.localizationsDelegates,
          ...FLocalizations.localizationsDelegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (_, child) => FTheme(
          data: foruiPalettes[defaultPalette]!.light.touch,
          child: child!,
        ),
        home: Builder(
          builder: (c) {
            context = c;
            return const SizedBox();
          },
        ),
      ),
    );
    final result = showAllowNotificationSettingsSheet(context);
    await tester.pumpAndSettle();
    await tester.tap(
      find.text(AppLocalizations.of(context).profileOpenSettings),
    );
    await tester.pumpAndSettle();

    expect(await result, isTrue);
    expect(calls, ['openAppSettings']);
  });
}
