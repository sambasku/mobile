import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/core/widgets/image_preview.dart';
import 'package:sambasku_mobile/shared/profile/own_avatar_actions.dart';

import '../helpers/l10n_delegates.dart';

void main() {
  testWidgets('#601 sheet avatar sendiri: Lihat foto buka preview', (
    tester,
  ) async {
    final uploading = ValueNotifier(false);
    addTearDown(uploading.dispose);

    await tester.pumpWidget(
      ProviderScope(
        child: FTheme(
          data: foruiPalettes['zinc']!.light.touch,
          child: MaterialApp(
            localizationsDelegates: appLocalizationDelegates,
            supportedLocales: appTestSupportedLocales,
            locale: appTestLocale,
            home: Consumer(
              builder: (context, ref, _) => FScaffold(
                child: FButton(
                  onPress: () => showOwnAvatarActions(
                    context: context,
                    ref: ref,
                    uploadingAvatar: uploading,
                    username: 'budi',
                    avatarUrl: 'https://example.com/avatar.jpg',
                  ),
                  child: const Text('avatar'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('avatar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Lihat foto'), findsOneWidget);
    expect(find.text('Ganti foto profil'), findsOneWidget);
    expect(find.text('Ubah bingkai profil'), findsOneWidget);

    await tester.tap(find.text('Lihat foto'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(ImagePreview), findsOneWidget);
  });

  testWidgets('#601 sheet tanpa foto: tidak ada Lihat foto', (tester) async {
    final uploading = ValueNotifier(false);
    addTearDown(uploading.dispose);

    await tester.pumpWidget(
      ProviderScope(
        child: FTheme(
          data: foruiPalettes['zinc']!.light.touch,
          child: MaterialApp(
            localizationsDelegates: appLocalizationDelegates,
            supportedLocales: appTestSupportedLocales,
            locale: appTestLocale,
            home: Consumer(
              builder: (context, ref, _) => FScaffold(
                child: FButton(
                  onPress: () => showOwnAvatarActions(
                    context: context,
                    ref: ref,
                    uploadingAvatar: uploading,
                    username: 'budi',
                  ),
                  child: const Text('avatar'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('avatar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Lihat foto'), findsNothing);
    expect(find.text('Ganti foto profil'), findsOneWidget);
  });
}
