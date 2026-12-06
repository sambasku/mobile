import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/chat/presentation/pages/chat_page.dart';
import 'package:sambasku_mobile/features/chat/presentation/providers/chat_messages_provider.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

class _FakeChatMessages extends ChatMessagesController {
  @override
  Future<ChatMessagesState> build() async => const ChatMessagesState();
}

/// Regresi #446: subtree sheet wajib Theme+FTheme+ProviderScope, bukan Material polos.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('shell voice chat sheet menampilkan ChatPage', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [chatMessagesProvider.overrideWith(_FakeChatMessages.new)],
        child: FTheme(
          data: foruiPalettes['zinc']!.light.touch,
          child: MaterialApp(
            localizationsDelegates: [
              ...AppLocalizations.localizationsDelegates,
              ...FLocalizations.localizationsDelegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) {
                final container = ProviderScope.containerOf(context);
                final fTheme = FTheme.of(context);
                final materialTheme = Theme.of(context);
                return UncontrolledProviderScope(
                  container: container,
                  child: Theme(
                    data: materialTheme,
                    child: FTheme(
                      data: fTheme,
                      child: Material(
                        color: fTheme.colors.background,
                        child: const SizedBox(
                          height: 640,
                          width: 400,
                          child: SafeArea(
                            child: ChatPage(embeddedInSheet: true),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ChatPage), findsOneWidget);
    expect(find.text('Belum ada pesan'), findsOneWidget);
    expect(find.textContaining('Chat ('), findsOneWidget);
  });
}