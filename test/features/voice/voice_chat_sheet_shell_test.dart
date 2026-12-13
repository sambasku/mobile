import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/auth/presentation/models/auth_status_state.dart';
import 'package:sambasku_mobile/features/auth/presentation/providers/auth_status_providers.dart';
import 'package:sambasku_mobile/features/chat/presentation/pages/chat_page.dart';
import 'package:sambasku_mobile/features/chat/presentation/providers/chat_messages_provider.dart';
import 'package:sambasku_mobile/features/chat/presentation/providers/chat_ping_provider.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';
import 'package:sambasku_mobile/shared/report/blocked_users_provider.dart';

class _FakeChatMessages extends ChatMessagesController {
  @override
  Future<ChatMessagesState> build() async => const ChatMessagesState();
}

class _FakeAuthLoggedIn extends AuthStatusNotifier {
  @override
  Future<AuthStatusState> build() async => const AuthStatusState(
        isAuth: true,
        userId: 'user-1',
        username: 'tester',
      );
}

class _FakeChatPing extends ChatPingController {
  @override
  ChatPingUiState build() => const ChatPingUiState();
}

/// Regresi #446/#462: subtree sheet + FHeader untuk ChatPing saat login.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('shell voice chat sheet menampilkan ChatPage', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chatMessagesProvider.overrideWith(_FakeChatMessages.new),
          authStatusProvider.overrideWith(_FakeAuthLoggedIn.new),
          chatPingProvider.overrideWith(_FakeChatPing.new),
          blockedUserIdsProvider.overrideWith((ref) async => <String>{}),
        ],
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
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(tester.takeException(), isNull);
    expect(find.byType(ChatPage), findsOneWidget);
    expect(find.text('Belum ada pesan'), findsOneWidget);
    expect(find.textContaining('Chat ('), findsOneWidget);
    expect(find.byType(FHeaderAction), findsWidgets);
    expect(find.bySemanticsLabel('Tutup'), findsOneWidget);
  });
}
