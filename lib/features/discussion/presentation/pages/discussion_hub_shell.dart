import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../chat/presentation/widgets/chat_ping_action.dart';
import '../../../chat/presentation/widgets/chat_search_action.dart';
import '../../../chat/presentation/widgets/discussion_hub_segment.dart';
import '../../discussion_router.dart';
import '../utils/discussion_hub_back.dart';

/// Chrome bersama hub Diskusi (header + tab) di atas [StatefulNavigationShell].
///
/// Branch 0 = Chat, 1 = Ruang Diskusi. State tiap branch dijaga
/// `StatefulShellRoute.indexedStack`.
class DiscussionHubShell extends StatelessWidget {
  const DiscussionHubShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final index = navigationShell.currentIndex;
    final isChat = index == 0;
    // Kedua tab ikut stack (canPop:false mematikan swipe-back, #504).
    final canPop = discussionHubCanPop(context);
    final scaffold = PopScope(
      canPop: canPop,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) leaveDiscussionHub(context, navigationShell);
      },
      child: FScaffold(
        childPad: true,
        resizeToAvoidBottomInset: !isChat,
        header: FHeader.nested(
          title: Text(l10n.discussionHubTitle),
          prefixes: [
            FHeaderAction.back(
              onPress: () => leaveDiscussionHub(context, navigationShell),
            ),
          ],
          suffixes: [
            if (isChat) ...[
              // Ping kiri search - ikon search besar sempat menekan ping.
              const ChatPingAction(),
              const ChatSearchAction(),
            ],
            if (!isChat)
              FHeaderAction(
                icon: const Icon(FLucideIcons.clipboardList),
                onPress: () => context.push(DiscussionRouter.mine.path),
              ),
          ],
        ),
        child: Column(
          children: [
            DiscussionHubSegment(
              index: index,
              onChanged: (i) {
                if (i == index) return;
                navigationShell.goBranch(i);
              },
            ),
            Expanded(child: navigationShell),
          ],
        ),
      ),
    );
    // Tanpa stack di bawah hub, iOS tidak punya swipe-back bawaan: tepi kiri
    // di Ruang Diskusi dipetakan ke "balik ke Chat" (#504).
    if (canPop || isChat) return scaffold;
    return Stack(
      children: [
        scaffold,
        PositionedDirectional(
          start: 0,
          top: 0,
          bottom: 0,
          width: 20,
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onHorizontalDragEnd: (d) {
              if ((d.primaryVelocity ?? 0) > 200) {
                leaveDiscussionHub(context, navigationShell);
              }
            },
          ),
        ),
      ],
    );
  }
}
