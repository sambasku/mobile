import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/chat/presentation/pages/chat_page.dart';
import 'package:sambasku_mobile/features/chat/presentation/providers/chat_messages_provider.dart';
import 'package:sambasku_mobile/features/voice/presentation/widgets/voice_chat_sheet.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

class _FakeChatMessages extends ChatMessagesController {
  @override
  Future<ChatMessagesState> build() async => const ChatMessagesState();
}

/// Regresi #452: buka sheet dari rute Home (`/`) seperti VoiceRoomMiniBar.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('showVoiceChatSheet dari Home menampilkan chat bertema', (
    tester,
  ) async {
    const homePath = '/';
    final fTheme = foruiPalettes['zinc']!.light.touch;

    final router = GoRouter(
      initialLocation: homePath,
      routes: [
        GoRoute(
          path: homePath,
          builder: (context, state) {
            return Scaffold(
              body: Center(
                child: FButton(
                  onPress: () {
                    // ignore: discarded_futures
                    showVoiceChatSheet(context);
                  },
                  child: const Text('open_chat'),
                ),
              ),
            );
          },
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [chatMessagesProvider.overrideWith(_FakeChatMessages.new)],
        child: FTheme(
          data: fTheme,
          child: MaterialApp.router(
            theme: fTheme.toApproximateMaterialTheme(),
            localizationsDelegates: [
              ...AppLocalizations.localizationsDelegates,
              ...FLocalizations.localizationsDelegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('open_chat'));
    await tester.pumpAndSettle();

    expect(find.byType(ChatPage), findsOneWidget);
    expect(find.text('Belum ada pesan'), findsOneWidget);
    expect(find.textContaining('Chat ('), findsOneWidget);

    final chatFinder = find.byType(ChatPage);
    final sheetMaterial = tester.widget<Material>(
      find
          .ancestor(
            of: chatFinder,
            matching: find.byType(Material),
          )
          .first,
    );
    expect(sheetMaterial.color, fTheme.colors.background);
    expect(
      sheetMaterial.color,
      isNot(ThemeData.fallback().scaffoldBackgroundColor),
    );
  });
}