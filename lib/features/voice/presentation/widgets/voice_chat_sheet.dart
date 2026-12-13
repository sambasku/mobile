import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../chat/presentation/pages/chat_page.dart';
import '../../../discussion/discussion_router.dart';

/// Buka Chat Publik di bottom sheet dari overlay openmic.
///
/// Tinggi fraksi (~0.92) supaya muat di navigator di bawah banner
/// [MaterialApp.builder] (issue #462). No-op jika sudah di tab Chat
/// (`/discussions/chat`) - strip voice di sana.
Future<void> showVoiceChatSheet(BuildContext context) {
  final path = GoRouterState.of(context).uri.path;
  if (path == DiscussionRouter.chat.path) {
    return Future<void>.value();
  }

  final container = ProviderScope.containerOf(context);
  final fTheme = FTheme.of(context);
  final materialTheme = Theme.of(context);

  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: false,
    enableDrag: true,
    backgroundColor: fTheme.colors.background,
    builder: (sheetContext) {
      final size = MediaQuery.sizeOf(sheetContext);
      final viewInsets = MediaQuery.viewInsetsOf(sheetContext);
      // Route modal root navigator tidak selalu warisi Theme/FTheme/Riverpod.
      // Material + FTheme + ProviderScope eksplisit (issue #446, #452, #462).
      return UncontrolledProviderScope(
        container: container,
        child: Theme(
          data: materialTheme,
          child: FTheme(
            data: fTheme,
            child: TickerMode(
              enabled: true,
              child: Material(
                color: fTheme.colors.background,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final maxH = constraints.maxHeight.isFinite
                        ? constraints.maxHeight
                        : size.height;
                    final sheetH = math.min(maxH, size.height * 0.92);
                    return SizedBox(
                      width: size.width,
                      height: sheetH,
                      child: Padding(
                        padding: EdgeInsets.only(bottom: viewInsets.bottom),
                        child: const SafeArea(
                          child: ChatPage(embeddedInSheet: true),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}
