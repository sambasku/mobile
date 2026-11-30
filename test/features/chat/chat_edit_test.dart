import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/chat/domain/chat_models.dart';
import 'package:sambasku_mobile/features/chat/presentation/providers/chat_typing_provider.dart';
import 'package:sambasku_mobile/features/chat/presentation/widgets/chat_bubble.dart';
import 'package:sambasku_mobile/features/chat/presentation/widgets/chat_composer.dart';
import 'package:sambasku_mobile/features/chat/presentation/widgets/chat_edit_bar.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';
import 'package:sambasku_mobile/shared/widgets/user_avatar.dart';

ChatMessage _textMessage({
  String body = 'halo sambas',
  String? editedAt,
  String? deletedAt,
  bool pending = false,
  String userId = 'me',
  String? username,
  String? displayName,
  String? avatarUrl,
}) => ChatMessage(
  id: 'msg-1',
  channel: 'public',
  userId: userId,
  username: username,
  displayName: displayName,
  avatarUrl: avatarUrl,
  kind: ChatMessageKind.text,
  body: deletedAt != null ? null : body,
  createdAt: '2026-11-17T14:02:00.000Z',
  editedAt: editedAt,
  deletedAt: deletedAt,
  pending: pending,
);

Widget _testApp({
  required Widget child,
  ProviderContainer? container,
}) {
  final app = MaterialApp(
    localizationsDelegates: const [
      ...AppLocalizations.localizationsDelegates,
      ...FLocalizations.localizationsDelegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, inner) => FTheme(
      data: foruiPalettes[defaultPalette]!.light.touch,
      child: inner!,
    ),
    home: Scaffold(body: child),
  );
  if (container == null) return app;
  return UncontrolledProviderScope(container: container, child: app);
}

void main() {
  test('#389 ChatMessageRevision.fromJson membaca wire revisi', () {
    final rev = ChatMessageRevision.fromJson({
      'id': 'rev-1',
      'message_id': 'msg-1',
      'editor_id': 'me',
      'body': 'versi lama',
      'created_at': '2026-11-17T14:00:00.000Z',
    });

    expect(rev.id, 'rev-1');
    expect(rev.body, 'versi lama');
    expect(rev.createdAt, '2026-11-17T14:00:00.000Z');
  });

  testWidgets('#389 ChatComposer mode sunting: banner tampil, mic disembunyikan, batal aktif', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [chatTypingProvider.overrideWith(_IdleTypingNotifier.new)],
    );
    addTearDown(container.dispose);

    final controller = TextEditingController(text: 'halo sambas');
    addTearDown(controller.dispose);

    var cleared = false;

    await tester.pumpWidget(
      _testApp(
        container: container,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: ChatComposer(
            controller: controller,
            enabled: true,
            sending: false,
            replyTarget: null,
            editTarget: _textMessage(),
            onClearReply: () {},
            onClearEdit: () => cleared = true,
            onJumpToReply: () {},
            onSendText: () {},
            onOpenStickers: () {},
            onRecordVoice: () {},
            onLoginPrompt: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(ChatComposer)));

    expect(find.byType(ChatEditBar), findsOneWidget);
    expect(find.text(l10n.chatEditBarTitle), findsOneWidget);
    expect(find.bySemanticsLabel(l10n.chatEditSave), findsOneWidget);
    expect(find.bySemanticsLabel(l10n.chatMicSemantics), findsNothing);
    expect(find.bySemanticsLabel(l10n.chatStickerSemantics), findsNothing);

    await tester.tap(find.bySemanticsLabel(l10n.chatEditCancelSemantics));
    await tester.pumpAndSettle();
    expect(cleared, isTrue);
  });

  testWidgets('#389 ChatBubble long-press memanggil Sunting, Riwayat, dan Hapus', (
    tester,
  ) async {
    var edited = false;
    var viewedHistory = false;
    var deleted = false;

    await tester.pumpWidget(
      _testApp(
        child: Center(
          child: ChatBubble(
            message: _textMessage(editedAt: '2026-11-17T14:05:00.000Z'),
            mine: true,
            onReply: () {},
            onEdit: () => edited = true,
            onViewHistory: () => viewedHistory = true,
            onDelete: () => deleted = true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(ChatBubble)));

    // 1. Tap Sunting
    await tester.longPress(find.text('halo sambas', findRichText: true));
    await tester.pumpAndSettle();
    expect(find.text(l10n.chatLongPressEdit), findsOneWidget);
    expect(find.text(l10n.chatLongPressEditHistory), findsOneWidget);
    expect(find.text(l10n.chatLongPressDelete), findsOneWidget);

    await tester.tap(find.text(l10n.chatLongPressEdit));
    await tester.pumpAndSettle();
    expect(edited, isTrue);

    // 2. Tap Riwayat suntingan
    await tester.longPress(find.text('halo sambas', findRichText: true));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.chatLongPressEditHistory));
    await tester.pumpAndSettle();
    expect(viewedHistory, isTrue);

    // 3. Tap Hapus
    await tester.longPress(find.text('halo sambas', findRichText: true));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.chatLongPressDelete));
    await tester.pumpAndSettle();
    expect(deleted, isTrue);
  });

  testWidgets('#389 ChatBubble tanpa callback menyembunyikan Sunting, Riwayat, Hapus', (
    tester,
  ) async {
    await tester.pumpWidget(
      _testApp(
        child: Center(
          child: ChatBubble(
            message: _textMessage(),
            mine: false,
            onReply: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(ChatBubble)));

    await tester.longPress(find.text('halo sambas', findRichText: true));
    await tester.pumpAndSettle();

    expect(find.text(l10n.chatLongPressReply), findsOneWidget);
    expect(find.text(l10n.chatLongPressEdit), findsNothing);
    expect(find.text(l10n.chatLongPressEditHistory), findsNothing);
    expect(find.text(l10n.chatLongPressDelete), findsNothing);
  });

  testWidgets('#389 ChatBubble pesan terhapus tidak membuka sheet aksi saat long-press', (
    tester,
  ) async {
    await tester.pumpWidget(
      _testApp(
        child: Center(
          child: ChatBubble(
            message: _textMessage(deletedAt: '2026-11-17T14:06:00.000Z'),
            mine: true,
            onReply: () {},
            onEdit: () {},
            onViewHistory: () {},
            onDelete: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(ChatBubble)));

    await tester.longPress(find.text(l10n.chatTombstone));
    await tester.pumpAndSettle();

    expect(find.text(l10n.chatLongPressReply), findsNothing);
    expect(find.text(l10n.chatLongPressEdit), findsNothing);
  });

  testWidgets('#389 ChatBubble pesan pending tidak membuka sheet aksi saat long-press', (
    tester,
  ) async {
    await tester.pumpWidget(
      _testApp(
        child: Center(
          child: ChatBubble(
            message: _textMessage(pending: true),
            mine: true,
            onReply: () {},
            onEdit: () {},
            onDelete: () {},
          ),
        ),
      ),
    );
    await tester.pump();

    final l10n = AppLocalizations.of(tester.element(find.byType(ChatBubble)));

    await tester.longPress(find.text('halo sambas', findRichText: true));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text(l10n.chatLongPressReply), findsNothing);
    expect(find.text(l10n.chatLongPressEdit), findsNothing);
  });

  testWidgets('ChatBubble lawan + showName: tampil UserAvatar', (tester) async {
    await tester.pumpWidget(
      _testApp(
        child: Center(
          child: ChatBubble(
            message: _textMessage(
              userId: 'them',
              username: 'bujang',
              displayName: 'Bujang',
            ),
            mine: false,
            showName: true,
            onReply: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(UserAvatar), findsOneWidget);
    expect(find.text('Bujang'), findsOneWidget);
  });

  testWidgets('ChatBubble milik sendiri: tanpa UserAvatar', (tester) async {
    await tester.pumpWidget(
      _testApp(
        child: Center(
          child: ChatBubble(
            message: _textMessage(username: 'aku'),
            mine: true,
            onReply: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(UserAvatar), findsNothing);
  });

  testWidgets('ChatBubble cluster lawan: spacer tanpa UserAvatar', (
    tester,
  ) async {
    await tester.pumpWidget(
      _testApp(
        child: Center(
          child: ChatBubble(
            message: _textMessage(
              userId: 'them',
              username: 'bujang',
              displayName: 'Bujang',
            ),
            mine: false,
            showName: false,
            clustered: true,
            onReply: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(UserAvatar), findsNothing);
    expect(find.text('Bujang'), findsNothing);
  });
}

class _IdleTypingNotifier extends ChatTypingController {
  @override
  List<ChatTyper> build() => const [];
}
