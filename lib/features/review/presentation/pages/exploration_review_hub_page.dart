import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/exploration_proposal.dart';
import '../../review_router.dart';
import '../providers/exploration_review_providers.dart';

/// Submenu usulan eksplorasi. Hub verifikator hanya menampilkan satu baris.
class ExplorationReviewHubPage extends ConsumerWidget {
  const ExplorationReviewHubPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return FScaffold(
      childPad: true,
      header: FHeader.nested(
        title: Text(l10n.reviewHomeExploreTitle),
        prefixes: [FHeaderAction.back(onPress: () => context.pop())],
      ),
      child: Align(
        alignment: Alignment.topCenter,
        child: FTileGroup(
          children: [
            _domainTile(
              l10n: l10n,
              icon: FLucideIcons.store,
              title: l10n.reviewHomeUsahaTitle,
              queue: _queue(ref, .usaha),
              onPress: () => context.push(ReviewRouter.usaha.path),
            ),
            _domainTile(
              l10n: l10n,
              icon: FLucideIcons.mapPin,
              title: l10n.reviewHomePlaceTitle,
              queue: _queue(ref, .place),
              onPress: () => context.push(ReviewRouter.places.path),
            ),
            _domainTile(
              l10n: l10n,
              icon: FLucideIcons.utensilsCrossed,
              title: l10n.reviewHomeCulinaryTitle,
              queue: _queue(ref, .culinary),
              onPress: () => context.push(ReviewRouter.culinary.path),
            ),
            _domainTile(
              l10n: l10n,
              icon: FLucideIcons.calendar,
              title: l10n.reviewHomeEventTitle,
              queue: _queue(ref, .event),
              onPress: () => context.push(ReviewRouter.events.path),
            ),
            _domainTile(
              l10n: l10n,
              icon: FLucideIcons.phone,
              title: l10n.reviewHomeLayananTitle,
              queue: _queue(ref, .layanan),
              onPress: () => context.push(ReviewRouter.layanan.path),
            ),
          ],
        ),
      ),
    );
  }

  AsyncValue<List<ExplorationProposal>> _queue(
    WidgetRef ref,
    ExplorationReviewDomain domain,
  ) => ref.watch(explorationPendingListProvider(domain));

  FTile _domainTile({
    required AppLocalizations l10n,
    required IconData icon,
    required String title,
    required AsyncValue<List<ExplorationProposal>> queue,
    required VoidCallback onPress,
  }) {
    final count = queue.value?.length ?? 0;
    return FTile(
      prefix: Icon(icon),
      title: Text(title),
      subtitle: Text(
        switch (queue) {
          AsyncValue(hasError: true) => l10n.reviewExploreHubLoadFailed,
          AsyncValue(hasValue: false) => l10n.reviewExploreHubLoading,
          _ when count == 0 => l10n.reviewExploreNoneWaiting,
          // API membatasi satu antrean di 100 usulan.
          _ => l10n.reviewExploreWaitingCount(count >= 100 ? '100+' : '$count'),
        },
      ),
      suffix: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (count > 0) const _PendingDot(),
          const Icon(FLucideIcons.chevronRight),
        ],
      ),
      onPress: onPress,
    );
  }
}

class _PendingDot extends StatelessWidget {
  const _PendingDot();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(right: 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Color(0xFFF59E0B),
          shape: BoxShape.circle,
        ),
        child: SizedBox(width: 8, height: 8),
      ),
    );
  }
}
