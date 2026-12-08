import 'package:forui/forui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../core/utils/format_datetime.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../../data/jinye_providers.dart';

/// Bottom sheet daftar penonton Jinye (hanya author, login).
void showJinyeViewersSheet(BuildContext context, {required String jinyeId}) {
  showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (_) => JinyeViewersSheet(jinyeId: jinyeId),
  );
}

class JinyeViewersSheet extends ConsumerWidget {
  const JinyeViewersSheet({super.key, required this.jinyeId});

  final String jinyeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(jinyeViewersProvider(jinyeId));
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          12,
          8,
          12,
          12 + MediaQuery.paddingOf(context).bottom,
        ),
        child: async.when(
          data: (page) {
            if (page.items.isEmpty) {
              return FTileGroup(
                label: Text(l10n.jinyeCircleViewersTitle),
                children: [
                  FTile(
                    title: Text(
                      l10n.jinyeCircleViewersEmpty,
                      style: theme.typography.body.sm.copyWith(
                        color: theme.colors.mutedForeground,
                      ),
                    ),
                  ),
                ],
              );
            }
            return FTileGroup(
              label: Text(l10n.jinyeCircleViewersTitle),
              children: [
                for (final item in page.items)
                  FTile(
                    prefix: UserAvatar(
                      name: item.displayName ?? item.username,
                      imageUrl: item.avatarUrl,
                      size: 32,
                      userId: item.userId,
                      username: item.username,
                    ),
                    title: Text(
                      item.displayName ??
                          item.username ??
                          l10n.jinyeDetailTitle,
                    ),
                    subtitle: Text(formatRelativeCompact(item.seenAt)),
                  ),
              ],
            );
          },
          loading: () => const _JinyeViewersSheetSkeleton(),
          error: (_, _) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Text(l10n.jinyeDetailLoadFailed),
          ),
        ),
      ),
    );
  }
}

class _JinyeViewersSheetSkeleton extends StatelessWidget {
  const _JinyeViewersSheetSkeleton();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return IgnorePointer(
      child: Skeletonizer(
        enabled: true,
        child: FTileGroup(
          label: Text(l10n.jinyeCircleViewersTitle),
          children: [
            for (var i = 0; i < 4; i++)
              FTile(
                title: Text(l10n.jinyeCircleViewersTitle),
                subtitle: Text(l10n.jinyeCircleViewersEmpty),
              ),
          ],
        ),
      ),
    );
  }
}