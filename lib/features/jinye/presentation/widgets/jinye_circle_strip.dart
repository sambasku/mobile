import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../data/jinye_providers.dart';
import '../../domain/jinye_models.dart';
import '../../jinye_router.dart';
import '../pages/jinye_circle_viewer_page.dart';

class JinyeCircleStrip extends ConsumerWidget {
  const JinyeCircleStrip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authStatusProvider).value;
    final circles = ref.watch(jinyeCirclesProvider);

    return circles.when(
      loading: () => const SizedBox(
        height: 74,
        child: Center(child: FCircularProgress()),
      ),
      error: (_, _) => const SizedBox.shrink(),
      data: (page) {
        final own = page.me;
        final others = page.items;
        if ((own?.jinyeId == null) && others.isEmpty) {
          return const SizedBox.shrink();
        }
        return SizedBox(
          height: 84,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              if (own != null)
                _CircleTile(
                  name: own.displayName ?? own.username ?? l10n.jinyeDetailTitle,
                  avatarUrl: own.avatarUrl,
                  seen: own.seen,
                  isOwn: true,
                  onTap: () {
                    if (own.jinyeId == null) {
                      context.push(JinyeRouter.create.path);
                      return;
                    }
                    _openViewer(
                      context,
                      auth?.userId,
                      [
                        JinyeCircleViewerEntry(
                          userId: own.userId,
                          displayName: own.displayName ?? own.username,
                          avatarUrl: own.avatarUrl,
                          jinyeId: own.jinyeId!,
                        ),
                      ],
                    );
                  },
                ),
              for (final item in others)
                _CircleTile(
                  name: item.displayName ?? item.username ?? l10n.jinyeDetailTitle,
                  avatarUrl: item.avatarUrl,
                  seen: item.seen,
                  onTap: () {
                    if (auth?.isAuth != true) {
                      context.push('/login');
                      return;
                    }
                    _openViewer(
                      context,
                      auth?.userId,
                      _mapEntries(others),
                      initialIndex: others.indexOf(item),
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  List<JinyeCircleViewerEntry> _mapEntries(List<JinyeCircleItem> items) {
    return [
      for (final item in items)
        JinyeCircleViewerEntry(
          userId: item.userId,
          displayName: item.displayName ?? item.username,
          avatarUrl: item.avatarUrl,
          jinyeId: item.jinyeId,
        ),
    ];
  }

  void _openViewer(
    BuildContext context,
    String? authUserId,
    List<JinyeCircleViewerEntry> entries, {
    int initialIndex = 0,
  }) {
    if (entries.isEmpty) return;
    context.push(
      JinyeRouter.circlesViewer.path,
      extra: JinyeCircleViewerArgs(
        entries: entries,
        initialIndex: initialIndex,
        authUserId: authUserId,
      ),
    );
  }
}

class _CircleTile extends StatelessWidget {
  const _CircleTile({
    required this.name,
    required this.avatarUrl,
    required this.seen,
    required this.onTap,
    this.isOwn = false,
  });

  final String name;
  final String? avatarUrl;
  final bool seen;
  final bool isOwn;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ringColor = seen
        ? context.theme.colors.mutedForeground
        : context.theme.colors.primary;
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: 62,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: ringColor, width: 2),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: UserAvatar(
                    name: name,
                    imageUrl: avatarUrl,
                    size: 44,
                  ),
                ),
              ),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
