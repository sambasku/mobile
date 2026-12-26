import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../core/models/external_link.dart';
import '../../../../shared/widgets/sambasku_markdown.dart';
import '../../domain/entities/exploration_proposal.dart';
import '../../domain/exploration_reject_reasons.dart';
import '../../domain/failures/review_failure.dart';
import '../providers/exploration_review_providers.dart';
import '../providers/review_suggestions_providers.dart';
import '../utils/exploration_proposal_fields.dart';
import '../widgets/exploration_reject_sheet.dart';
import '../widgets/exploration_revision_sheet.dart';
import '../widgets/review_change_widgets.dart';

class ExplorationReviewDetailPage extends ConsumerStatefulWidget {
  const ExplorationReviewDetailPage({
    super.key,
    required this.domain,
    required this.id,
  });

  final ExplorationReviewDomain domain;
  final String id;

  @override
  ConsumerState<ExplorationReviewDetailPage> createState() =>
      _ExplorationReviewDetailPageState();
}

class _ExplorationReviewDetailPageState
    extends ConsumerState<ExplorationReviewDetailPage> {
  bool _busy = false;

  /// Usulan yang baru diputus. Dipakai selama halaman menutup, karena
  /// usulannya sudah hilang dari antrean yang dimuat ulang.
  ExplorationProposal? _decided;

  void _afterDecide(
    ExplorationProposal item,
    String toast, {
    required bool published,
  }) {
    // Container tetap hidup setelah halaman ini ditutup.
    final container = ProviderScope.containerOf(context, listen: false);
    setState(() => _decided = item);
    showFToast(context: context, title: Text(toast));
    context.pop();

    _refreshQueue(container);
    invalidateExplorationMineProposals(container, widget.domain);
    if (published) {
      // Jangan ditunggu: muat ulang katalog bisa lama di jaringan lambat.
      unawaited(
        invalidateExplorationPublishedCatalog(container, widget.domain),
      );
    }
  }

  void _refreshQueue(ProviderContainer container) {
    invalidateExplorationReview(container, widget.domain);
    container.invalidate(reviewHubHasPendingProvider);
  }

  void _onDecideFailed(ReviewFailure failure) {
    showFToast(context: context, title: Text(failure.message));
    // Sudah diputus peninjau lain: antrean di HP ini basi.
    if (failure.errorCode == 'NOT_PENDING') {
      _refreshQueue(ProviderScope.containerOf(context, listen: false));
    }
  }

  Future<void> _approve(ExplorationProposal item) async {
    if (_busy || !item.isPending) return;
    setState(() => _busy = true);
    final result = await ref
        .read(explorationReviewRepositoryProvider)
        .approve(item.domain, item.id);
    if (!mounted) return;
    setState(() => _busy = false);
    result.fold(
      _onDecideFailed,
      (_) => _afterDecide(
        item,
        AppLocalizations.of(context).reviewExploreApprovedToast,
        published: true,
      ),
    );
  }

  Future<void> _reject(ExplorationProposal item) async {
    if (_busy || !item.isPending) return;
    final picked = await showExplorationRejectSheet(
      context,
      domain: item.domain,
    );
    if (!mounted || picked == null) return;

    setState(() => _busy = true);
    final result = await ref.read(explorationReviewRepositoryProvider).reject(
      item.domain,
      item.id,
      reasonCode: picked.reasonCode,
      reasonText: picked.reasonText,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    result.fold(
      _onDecideFailed,
      (_) => _afterDecide(
        item,
        AppLocalizations.of(context).reviewExploreRejectedToast,
        published: false,
      ),
    );
  }

  Future<void> _requestRevision(ExplorationProposal item) async {
    if (_busy || !item.isPending || !item.domain.supportsRevision) return;
    final note = await showExplorationRevisionSheet(context);
    if (!mounted || note == null) return;

    setState(() => _busy = true);
    final result = await ref
        .read(explorationReviewRepositoryProvider)
        .requestRevision(item.domain, item.id, note: note);
    if (!mounted) return;
    setState(() => _busy = false);
    result.fold(
      _onDecideFailed,
      (_) => _afterDecide(
        item,
        AppLocalizations.of(context).reviewExploreRevisionToast,
        published: false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final async =
        ref.watch(explorationDetailProvider((widget.domain, widget.id)));
    final l10n = AppLocalizations.of(context);
    final item = _decided ?? async.asData?.value;

    return FScaffold(
      childPad: true,
      header: FHeader.nested(
        title: Text(l10n.reviewExploreDetailTitle),
        prefixes: [FHeaderAction.back(onPress: () => context.pop())],
      ),
      footer: item != null && item.isPending
          ? SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: FButton(
                            variant: FButtonVariant.outline,
                            onPress: _busy ? null : () => _reject(item),
                            child: Text(l10n.commonReject),
                          ),
                        ),
                        if (item.domain.supportsRevision) ...[
                          const Gap(8),
                          Expanded(
                            child: FButton(
                              variant: FButtonVariant.outline,
                              onPress:
                                  _busy ? null : () => _requestRevision(item),
                              child: Text(l10n.reviewExploreRequestRevision),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const Gap(8),
                    FButton(
                      onPress: _busy ? null : () => _approve(item),
                      prefix: _busy ? const FCircularProgress() : null,
                      child: Text(
                        _busy
                            ? l10n.reviewExploreProcessing
                            : l10n.commonApprove,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
      child: item != null
          ? _ExplorationDetailContent(item: item)
          : async.when(
              loading: () => const Center(child: FCircularProgress()),
              error: (error, _) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      error is ReviewFailure
                          ? error.message
                          : l10n.commonLoadFailed,
                      textAlign: TextAlign.center,
                    ),
                    const Gap(12),
                    FButton(
                      variant: FButtonVariant.outline,
                      onPress: () => ref.invalidate(explorationListProvider),
                      child: Text(l10n.commonRetry),
                    ),
                  ],
                ),
              ),
              data: (proposal) => _ExplorationDetailContent(item: proposal),
            ),
    );
  }
}

class _ExplorationDetailContent extends ConsumerWidget {
  const _ExplorationDetailContent({required this.item});

  final ExplorationProposal item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);
    final names = ref.watch(explorationNamesProvider(item.domain));
    final current = ref.watch(explorationCurrentDataProvider(item));
    // Tunggu nama dan data pembanding, supaya isi tidak berubah saat dibaca.
    final loading = names.isLoading || current.isLoading;
    final live = current.asData?.value;

    final fields = explorationProposalFields(
      item,
      l10n,
      names: names.asData?.value ?? const {},
      current: live,
    );
    final changes = fields.where((f) => f.comparable).toList();
    final contents = fields.where((f) => !f.comparable).toList();
    final liveImages = {...explorationImageUrls(live ?? const {})};
    final imageUrls = explorationImageUrls(
      item.kind == 'item_delete' ? live ?? const {} : item.payload,
    ).where((u) => !item.isEdit || !liveImages.contains(u)).toList();
    final mapUri = explorationMapUri(item.payload);
    final contributor = item.contributorName;

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: FBadge(
            variant: FBadgeVariant.secondary,
            child: Text(explorationKindLabel(item.domain, item.kind, l10n)),
          ),
        ),
        const Gap(8),
        Text(
          item.title,
          style: theme.typography.body.xl.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const Gap(4),
        Text(
          contributor == null
              ? l10n.reviewExploreSentAt(item.createdAtLabel)
              : l10n.reviewExploreSentBy(item.createdAtLabel, contributor),
          style: theme.typography.body.sm.copyWith(
            color: theme.colors.mutedForeground,
          ),
        ),
        const Gap(12),
        ReviewInfoNote(text: explorationApproveEffect(item, l10n)),
        if (item.wantsClaim) ...[
          const Gap(8),
          ReviewInfoNote(text: l10n.reviewExploreWantsClaim),
        ],
        if (loading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: Center(child: FCircularProgress()),
          )
        else ...[
          if (imageUrls.isNotEmpty) ...[
            ReviewSectionTitle(l10n.reviewExploreImagesSection),
            ReviewImageStrip(urls: imageUrls),
          ],
          if (changes.isNotEmpty) ...[
            ReviewSectionTitle(l10n.reviewExploreChangesSection),
            for (final field in changes)
              ReviewChangeBlock(
                label: field.label,
                current: field.current,
                proposed: field.value,
              ),
          ],
          if (contents.isNotEmpty) ...[
            ReviewSectionTitle(l10n.reviewExplorePayloadSection),
            for (final field in contents) _FieldRow(field: field),
          ],
          if (item.isEdit && live == null)
            ReviewInfoNote(text: l10n.reviewExploreCurrentUnavailable)
          else if (item.isEdit && fields.isEmpty && imageUrls.isEmpty) ...[
            const Gap(16),
            Text(
              l10n.reviewExploreNoChanges,
              style: theme.typography.body.sm.copyWith(
                color: theme.colors.mutedForeground,
              ),
            ),
          ],
          if (mapUri != null) ...[
            const Gap(12),
            FButton(
              variant: FButtonVariant.outline,
              onPress: () => launchExternalUrl(mapUri),
              prefix: const Icon(FLucideIcons.mapPin),
              child: Text(l10n.reviewExploreOpenMap),
            ),
          ],
        ],
      ],
    );
  }
}

class _FieldRow extends StatelessWidget {
  const _FieldRow({required this.field});

  final ExplorationField field;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final value = field.value;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            field.label,
            style: theme.typography.body.xs.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
          const Gap(2),
          if (value != null && field.isMarkdown)
            AppMarkdownView(data: value)
          else
            SelectableText(
              value ?? AppLocalizations.of(context).reviewChangeCleared,
              style: theme.typography.body.md,
            ),
        ],
      ),
    );
  }
}
