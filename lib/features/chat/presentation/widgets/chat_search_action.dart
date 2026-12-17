import 'dart:async';

import 'package:forui/forui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/header_action_icon.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/chat_messages_provider.dart';
import '../providers/chat_search_jump_provider.dart';
import 'chat_search_sheet.dart';

/// Tombol header: sheet search → jumpAround → minta [ChatPage] scroll.
class ChatSearchAction extends ConsumerWidget {
  const ChatSearchAction({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return FHeaderAction(
      icon: Icon(
        FLucideIcons.search,
        size: kHeaderActionIconSize,
        semanticLabel: l10n.chatSearchAction,
      ),
      onPress: () => unawaited(_open(context, ref, l10n)),
    );
  }

  Future<void> _open(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) async {
    final id = await showChatSearchSheet(context);
    if (id == null || id.isEmpty || !context.mounted) return;

    final ok = await ref.read(chatMessagesProvider.notifier).jumpAround(id);
    if (!context.mounted) return;
    if (!ok) {
      showFToast(context: context, title: Text(l10n.chatSearchJumpFailed));
      return;
    }
    ref.read(chatSearchJumpRequestProvider.notifier).request(id);
  }
}
