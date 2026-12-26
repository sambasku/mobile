import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../../../shared/widgets/simple_list.dart';
import '../../domain/entities/exploration_proposal.dart';
import '../../domain/exploration_reject_reasons.dart';
import '../../domain/failures/review_failure.dart';
import '../../review_router.dart';
import '../providers/exploration_review_providers.dart';

class ExplorationReviewListPage extends ConsumerStatefulWidget {
  const ExplorationReviewListPage({super.key, required this.domain});

  final ExplorationReviewDomain domain;

  @override
  ConsumerState<ExplorationReviewListPage> createState() =>
      _ExplorationReviewListPageState();
}

class _ExplorationReviewListPageState
    extends ConsumerState<ExplorationReviewListPage> {
  final _search = TextEditingController();
  var _decided = false;
  var _q = '';
  Timer? _debounce;

  ExplorationReviewDomain get domain => widget.domain;

  bool get _searchable => domain.supportsListSearch;

  ExplorationListArgs get _args => ExplorationListArgs(
        domain: domain,
        decided: _searchable && _decided,
        q: _searchable ? _q : '',
      );

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      setState(() => _q = value.trim());
    });
  }

  Future<void> _refresh() async {
    ref.invalidate(explorationListProvider(_args));
    await ref.read(explorationListProvider(_args).future);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(explorationListProvider(_args));

    return FScaffold(
      childPad: true,
      header: FHeader.nested(
        title: Text(_listTitle(l10n)),
        prefixes: [FHeaderAction.back(onPress: () => context.pop())],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_searchable) ...[
            FTextField(
              control: FTextFieldControl.managed(
                controller: _search,
                onChange: (value) => _onSearchChanged(value.text),
              ),
              hint: l10n.reviewExploreEventSearchHint,
              textInputAction: TextInputAction.search,
              clearable: (value) => value.text.isNotEmpty,
              prefixBuilder: (context, style, variants) =>
                  FTextField.prefixIconBuilder(
                    context,
                    style,
                    variants,
                    const Icon(FLucideIcons.search),
                  ),
            ),
            const Gap(8),
            Row(
              children: [
                GestureDetector(
                  onTap: () => setState(() => _decided = false),
                  child: FBadge(
                    variant: !_decided
                        ? FBadgeVariant.primary
                        : FBadgeVariant.secondary,
                    child: Text(l10n.reviewExploreEventTabPeriksa),
                  ),
                ),
                const Gap(6),
                GestureDetector(
                  onTap: () => setState(() => _decided = true),
                  child: FBadge(
                    variant: _decided
                        ? FBadgeVariant.primary
                        : FBadgeVariant.secondary,
                    child: Text(l10n.reviewExploreEventTabRiwayat),
                  ),
                ),
              ],
            ),
            const Gap(8),
          ],
          Expanded(
            child: async.when(
              loading: () {
                final viewportHeight = MediaQuery.sizeOf(context).height;
                final skeletonPerPage = (viewportHeight ~/ 80) + 2;
                return _ListSkeleton(
                  itemCount: skeletonPerPage,
                  domain: widget.domain,
                );
              },
              error: (error, _) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      error is ReviewFailure
                          ? error.message
                          : l10n.reviewExploreLoadFailed,
                      style: theme.typography.body.sm.copyWith(
                        color: theme.colors.mutedForeground,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const Gap(12),
                    FButton(
                      variant: FButtonVariant.outline,
                      onPress: () =>
                          ref.invalidate(explorationListProvider(_args)),
                      child: Text(l10n.commonRetry),
                    ),
                  ],
                ),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: _refresh,
                    child: LayoutBuilder(
                      builder: (context, constraints) => ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          SizedBox(
                            height: constraints.maxHeight,
                            child: Center(
                              child: Text(
                                l10n.reviewExploreEmpty,
                                style: theme.typography.body.sm.copyWith(
                                  color: theme.colors.mutedForeground,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 24),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return _ProposalTile(
                        domain: domain,
                        item: item,
                        // Riwayat: jangan buka detail approve (item sudah diputus).
                        openDetail: item.isPending,
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _listTitle(AppLocalizations l10n) => switch (domain) {
        .usaha => l10n.reviewExploreUsahaListTitle,
        .place => l10n.reviewExplorePlaceListTitle,
        .culinary => l10n.reviewExploreCulinaryListTitle,
        .event => l10n.reviewExploreEventListTitle,
        .layanan => l10n.reviewExploreLayananListTitle,
      };
}

IconData _explorationDomainIcon(ExplorationReviewDomain domain) =>
    switch (domain) {
      .usaha => FLucideIcons.store,
      .place => FLucideIcons.mapPin,
      .culinary => FLucideIcons.utensilsCrossed,
      .event => FLucideIcons.calendar,
      .layanan => FLucideIcons.phone,
    };

class _ProposalTile extends StatelessWidget {
  const _ProposalTile({
    required this.domain,
    required this.item,
    this.openDetail = true,
  });

  final ExplorationReviewDomain domain;
  final ExplorationProposal item;
  final bool openDetail;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final kindLabel = explorationKindLabel(domain, item.kind, l10n);
    // Tab riwayat: tanpa hasilnya, baris yang disetujui dan ditolak sama saja.
    final decision = switch (item.status) {
      'approved' => l10n.usahaStatusApproved,
      'rejected' => l10n.usahaStatusRejected,
      'needs_revision' => l10n.usahaStatusNeedsRevision,
      _ => null,
    };
    return SimpleListRow(
      leading: simpleListSkeletonLeading(
        context,
        icon: _explorationDomainIcon(domain),
      ),
      title: item.title,
      subtitle: Text(
        [
          ?decision,
          l10n.reviewExploreMetaKindDate(kindLabel, item.createdAtLabel),
        ].join(' · '),
      ),
      showChevron: openDetail,
      onTap: openDetail
          ? () => context
              .push(ReviewRouter.explorationDetailPath(domain, item.id))
          : null,
    );
  }
}

class _ListSkeleton extends StatelessWidget {
  const _ListSkeleton({required this.itemCount, required this.domain});

  final int itemCount;
  final ExplorationReviewDomain domain;

  @override
  Widget build(BuildContext context) {
    return SimpleListLoadingSkeleton(
      itemCount: itemCount,
      itemBuilder: (_) => _SkeletonTile(domain: domain),
    );
  }
}

class _SkeletonTile extends StatelessWidget {
  const _SkeletonTile({required this.domain});

  final ExplorationReviewDomain domain;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SimpleListRow(
      leading: simpleListSkeletonLeading(
        context,
        icon: _explorationDomainIcon(domain),
      ),
      title: l10n.reviewSkeletonLemma,
      subtitle: Text(l10n.reviewSkeletonProposalMeta),
    );
  }
}
