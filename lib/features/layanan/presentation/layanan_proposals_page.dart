import 'dart:async';

import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../core/services/analytics_service.dart';
import '../../../l10n/app_localizations.dart';
import 'layanan_providers.dart';

class LayananProposalsPage extends HookConsumerWidget {
  const LayananProposalsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    useEffect(() {
      unawaited(AnalyticsService.instance.logUsulanLayananOpen());
      return null;
    }, const []);

    final l10n = AppLocalizations.of(context);
    final async = ref.watch(layananMineProvider);
    return FScaffold(
      header: FHeader.nested(
        title: Text(l10n.layananMyProposals),
        prefixes: [FHeaderAction.back(onPress: () => context.pop())],
      ),
      child: async.when(
        loading: () => const _LayananProposalsSkeleton(),
        error: (_, _) => Center(child: Text(l10n.layananLoadFailed)),
        data: (items) {
          if (items.isEmpty) {
            return Center(child: Text(l10n.layananProposalsEmpty));
          }
          // Horizontal dari childPad FScaffold - jangan dobel padding ListView.
          return ListView(
            padding: const EdgeInsets.fromLTRB(0, 8, 0, 24),
            children: [
              FTileGroup(
                children: [
                  for (final item in items)
                    FTile(
                      title: Text(item.name),
                      subtitle: Text(
                        '${item.phones.map((p) => p.phone).join(', ')}\n${_status(l10n, item.status)}${item.revisionNote == null ? '' : '\n${item.revisionNote}'}',
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  String _status(AppLocalizations l10n, String status) => switch (status) {
    'pending' => l10n.layananStatusPending,
    'needs_revision' => l10n.layananStatusRevision,
    'approved' => l10n.layananStatusApproved,
    'rejected' => l10n.layananStatusRejected,
    _ => status,
  };
}

class _LayananProposalsSkeleton extends StatelessWidget {
  const _LayananProposalsSkeleton();

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(0, 8, 0, 24),
        children: [
          FTileGroup(
            children: [
              for (var i = 0; i < 4; i++)
                FTile(
                  title: Bone.text(words: i.isEven ? 3 : 2),
                  subtitle: Bone.multiText(lines: 2),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
