import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/auth/presentation/models/auth_status_state.dart';
import 'package:sambasku_mobile/features/auth/presentation/providers/auth_status_providers.dart';
import 'package:sambasku_mobile/features/chat/presentation/pages/chat_page.dart';
import 'package:sambasku_mobile/features/chat/presentation/providers/chat_messages_provider.dart';
import 'package:sambasku_mobile/features/chat/presentation/providers/chat_ping_provider.dart';
import 'package:sambasku_mobile/features/voice/presentation/widgets/voice_chat_sheet.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';
import 'package:sambasku_mobile/shared/report/blocked_users_provider.dart';

class _FakeChatMessages extends ChatMessagesController {
  @override
  Future<ChatMessagesState> build() async => const ChatMessagesState();
}

/// Login palsu: ChatPingAction baru render FHeaderAction (butuh FHeaderData).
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

/// Regresi #452 / #462: buka sheet dari Home dengan tree mirip app.dart
/// (Column + banner + Expanded navigator) supaya tinggi sheet tidak overflow.
/// Auth login memastikan ChatPingAction + FHeaderData (crash sebelumnya).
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
        overrides: [
          chatMessagesProvider.overrideWith(_FakeChatMessages.new),
          authStatusProvider.overrideWith(_FakeAuthLoggedIn.new),
          chatPingProvider.overrideWith(_FakeChatPing.new),
          blockedUserIdsProvider.overrideWith((ref) async => <String>{}),
        ],
        child: MaterialApp.router(
          theme: fTheme.toApproximateMaterialTheme().copyWith(
            bottomSheetTheme: const BottomSheetThemeData(
              clipBehavior: Clip.antiAlias,
            ),
          ),
          localizationsDelegates: [
            ...AppLocalizations.localizationsDelegates,
            ...FLocalizations.localizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          // Mirror app.dart: banners di atas + navigator di Expanded.
          builder: (context, child) {
            return FTheme(
              data: fTheme,
              child: Column(
                children: [
                  const SizedBox(
                    height: 48,
                    child: ColoredBox(color: Color(0xFFCCCCCC)),
                  ),
                  Expanded(child: child ?? const SizedBox.shrink()),
                ],
              ),
            );
          },
          routerConfig: router,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    await tester.tap(find.text('open_chat'));
    // Jangan pumpAndSettle: ChatPage cleanup mention.dismiss post-frame.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(tester.takeException(), isNull);
    expect(find.byType(ChatPage), findsOneWidget);
    expect(find.text('Belum ada pesan'), findsOneWidget);
    expect(find.textContaining('Chat ('), findsOneWidget);
    // FHeader.nested runtimeType != FHeader (sealed); assert action + Tutup.
    expect(find.byType(FHeaderAction), findsWidgets);
    expect(find.bySemanticsLabel('Tutup'), findsOneWidget);

    final chatSize = tester.getSize(find.byType(ChatPage));
    expect(chatSize.height, greaterThan(100));
    // Bottomsheet fraksi (#462): jangan full MediaQuery di bawah banner.
    expect(chatSize.height, lessThan(tester.view.physicalSize.height));

    expect(find.byType(ListView), findsWidgets);
    await tester.drag(find.byType(ListView).first, const Offset(0, -40));
    await tester.pump();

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
