import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/core/widgets/sponsor_badge_icon.dart';
import 'package:sambasku_mobile/core/widgets/verified_badge_icon.dart';
import 'package:sambasku_mobile/features/chat/domain/chat_models.dart';
import 'package:sambasku_mobile/features/chat/presentation/widgets/chat_bubble.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';
import 'package:sambasku_mobile/shared/widgets/public_account_name.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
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
}

ChatMessage _peerMessage({
  bool isVerifier = false,
  bool isSponsor = false,
  String? sponsorTier,
  String? displayedRoleBadge,
}) => ChatMessage(
  id: 'msg-peer',
  channel: 'public',
  userId: 'peer',
  username: 'rani',
  displayName: 'Rani',
  kind: ChatMessageKind.text,
  body: 'halo',
  createdAt: '2026-11-17T14:02:00.000Z',
  isVerifier: isVerifier,
  isSponsor: isSponsor,
  sponsorTier: sponsorTier,
  displayedRoleBadge: displayedRoleBadge,
);

void main() {
  test('ChatMessage.fromJson parse field lencana peran', () {
    final msg = ChatMessage.fromJson({
      'id': 'm1',
      'channel': 'public',
      'user_id': 'u1',
      'username': 'rani',
      'display_name': 'Rani',
      'avatar_url': null,
      'is_verifier': true,
      'is_sponsor': true,
      'sponsor_tier': 'emas',
      'displayed_role_badge': 'verifier',
      'kind': 'text',
      'body': 'halo',
      'sticker_id': null,
      'audio_url': null,
      'duration_ms': null,
      'reply_to_id': null,
      'reply_snippet': null,
      'reply_username': null,
      'edited_at': null,
      'deleted_at': null,
      'created_at': '2026-11-17T14:02:00.000Z',
    });

    expect(msg.isVerifier, isTrue);
    expect(msg.isSponsor, isTrue);
    expect(msg.sponsorTier, 'emas');
    expect(msg.displayedRoleBadge, 'verifier');
  });

  test('ChatMessage.fromJson tanpa field peran → default false/null', () {
    final msg = ChatMessage.fromJson({
      'id': 'm2',
      'channel': 'public',
      'user_id': 'u2',
      'kind': 'text',
      'body': 'hai',
      'created_at': '2026-11-17T14:02:00.000Z',
    });
    expect(msg.isVerifier, isFalse);
    expect(msg.isSponsor, isFalse);
    expect(msg.sponsorTier, isNull);
    expect(msg.displayedRoleBadge, isNull);
  });

  testWidgets('ChatBubble lawan: PublicAccountName + badge sponsor', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        ChatBubble(
          message: _peerMessage(isVerifier: true, isSponsor: true, sponsorTier: 'emas'),
          mine: false,
          showName: true,
          onReply: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(PublicAccountName), findsOneWidget);
    expect(find.byType(SponsorBadgeIcon), findsOneWidget);
    expect(find.byType(VerifiedBadgeIcon), findsNothing);
    expect(find.text('Rani'), findsOneWidget);
  });

  testWidgets('ChatBubble lawan: badge verifier saat preferensi verifier', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        ChatBubble(
          message: _peerMessage(
            isVerifier: true,
            isSponsor: true,
            sponsorTier: 'emas',
            displayedRoleBadge: 'verifier',
          ),
          mine: false,
          showName: true,
          onReply: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(VerifiedBadgeIcon), findsOneWidget);
    expect(find.byType(SponsorBadgeIcon), findsNothing);
  });

  testWidgets('ChatBubble milik sendiri: tanpa nama/badge di atas bubble', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        ChatBubble(
          message: _peerMessage(isVerifier: true, isSponsor: true),
          mine: true,
          showName: true,
          onReply: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(PublicAccountName), findsNothing);
  });
}
