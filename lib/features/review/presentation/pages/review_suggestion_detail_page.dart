import 'package:flutter/widgets.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../core/utils/format_datetime.dart';
import '../../../dictionary/presentation/dictionary_labels.dart';
import '../../../dictionary/presentation/providers/categories_provider.dart';
import '../../../suggest_edit/domain/suggest_category.dart';
import '../../domain/entities/word_suggestion_review.dart';
import '../../domain/failures/review_failure.dart';
import '../providers/review_suggestions_providers.dart';
import '../review_labels.dart';
import '../widgets/reject_reason_sheet.dart';
import '../widgets/review_change_widgets.dart';

/// Detail usulan edit + Setujui / Tolak.
class ReviewSuggestionDetailPage extends ConsumerWidget {
  const ReviewSuggestionDetailPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(reviewSuggestionDetailProvider(id));

    return async.when(
      loading: () => const _SuggestionScaffold(
        child: Center(child: FCircularProgress()),
      ),
      error: (error, _) => _SuggestionScaffold(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                error is ReviewFailure
                    ? error.message
                    : AppLocalizations.of(context).commonLoadFailed,
                textAlign: TextAlign.center,
              ),
              const Gap(12),
              FButton(
                variant: FButtonVariant.outline,
                onPress: () =>
                    ref.invalidate(reviewSuggestionDetailProvider(id)),
                child: Text(AppLocalizations.of(context).commonRetry),
              ),
            ],
          ),
        ),
      ),
      data: (detail) => _SuggestionDetailBody(detail: detail),
    );
  }
}

class _SuggestionScaffold extends StatelessWidget {
  const _SuggestionScaffold({required this.child, this.footer});

  final Widget child;
  final Widget? footer;

  @override
  Widget build(BuildContext context) => FScaffold(
    childPad: true,
    header: FHeader.nested(
      title: Text(AppLocalizations.of(context).reviewSuggestionDetailTitle),
      prefixes: [FHeaderAction.back(onPress: () => context.pop())],
    ),
    footer: footer,
    child: child,
  );
}

class _SuggestionDetailBody extends ConsumerStatefulWidget {
  const _SuggestionDetailBody({required this.detail});

  final WordSuggestionDetail detail;

  @override
  ConsumerState<_SuggestionDetailBody> createState() =>
      _SuggestionDetailBodyState();
}

class _SuggestionDetailBodyState extends ConsumerState<_SuggestionDetailBody> {
  bool _busy = false;

  WordSuggestionDetail get detail => widget.detail;

  Future<void> _approve() async {
    if (_busy || !detail.isPending) return;
    setState(() => _busy = true);
    final result = await ref
        .read(wordSuggestionReviewRepositoryProvider)
        .approve(detail.id);
    if (!mounted) return;
    setState(() => _busy = false);
    result.fold(
      (failure) {
        showFToast(context: context, title: Text(failure.message));
      },
      (_) {
        ref
            .read(reviewSuggestionsListProvider.notifier)
            .drop(detail.id);
        invalidateReviewSuggestions(ref);
        showFToast(
          context: context,
          title: Text(AppLocalizations.of(context).reviewSuggestionApprovedToast),
        );
        context.pop();
      },
    );
  }

  Future<void> _reject() async {
    if (_busy || !detail.isPending) return;
    final comment = await showRejectReasonSheet(context);
    if (!mounted || comment == null || comment.trim().isEmpty) return;

    setState(() => _busy = true);
    final result = await ref
        .read(wordSuggestionReviewRepositoryProvider)
        .reject(detail.id, comment: comment.trim());
    if (!mounted) return;
    setState(() => _busy = false);
    result.fold(
      (failure) {
        showFToast(context: context, title: Text(failure.message));
      },
      (_) {
        ref
            .read(reviewSuggestionsListProvider.notifier)
            .drop(detail.id);
        invalidateReviewSuggestions(ref);
        showFToast(
          context: context,
          title: Text(AppLocalizations.of(context).reviewSuggestionRejectedToast),
        );
        context.pop();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);
    final muted = theme.typography.body.sm.copyWith(
      color: theme.colors.mutedForeground,
    );
    final kind = reviewSuggestionKindLabel(
      detail.reasonCode,
      detail.reason,
      l10n,
    );
    final reason = detail.reason.trim();

    return _SuggestionScaffold(
      footer: detail.isPending ? _footer(l10n) : null,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: FBadge(
              variant: FBadgeVariant.secondary,
              child: Text(kind),
            ),
          ),
          const Gap(8),
          Text(
            detail.wordLemma,
            style: theme.typography.body.xl.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const Gap(4),
          Text(
            l10n.reviewSuggestionFrom(
              detail.contributorLabel ?? l10n.reviewContributorFallback,
              formatDateTimeIso(detail.createdAt),
            ),
            style: muted,
          ),
          if (reason.isNotEmpty && reason.toLowerCase() != kind.toLowerCase())
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                l10n.reviewSuggestionReason(reason),
                style: theme.typography.body.sm,
              ),
            ),
          const Gap(12),
          ReviewInfoNote(
            text: !detail.isPending
                ? l10n.reviewSuggestionStatus(
                    reviewStatusLabel(detail.status, l10n),
                  )
                : detail.imageUrlsAdded.isNotEmpty
                ? l10n.reviewSuggestionApproveNote
                : l10n.reviewSuggestionEffect,
          ),
          ReviewSectionTitle(l10n.reviewSuggestionComparison),
          if (!detail.hasAnyDiff)
            Text(l10n.reviewSuggestionNoDiff, style: muted),
          ..._changes(l10n),
        ],
      ),
    );
  }

  List<Widget> _changes(AppLocalizations l10n) {
    final categoryNames = detail.categories.isEmpty
        ? const <String, String>{}
        : {
            for (final c in ref.watch(categoriesProvider).value ?? const [])
              c.id: c.name,
          };
    List<String> named(List<String> ids) => [
      for (final id in ids) categoryNames[id] ?? l10n.reviewExploreUnknownRef,
    ];

    return [
      for (final (label, diff) in [
        (l10n.historyFieldLemma, detail.lemmaDiff),
        (l10n.historyFieldNotes, detail.notesDiff),
        (l10n.reviewSuggestionEntryType, detail.wordTypeDiff),
      ])
        if (diff.changed)
          ReviewChangeBlock(
            label: label,
            current: diff.current,
            proposed: diff.proposed,
          ),
      for (var i = 0; i < detail.meanings.length; i++)
        _ItemDiffGroup(
          title: detail.meanings[i].isNew
              ? l10n.reviewSuggestionMeaningNew
              : l10n.reviewSuggestionMeaningIndex('${i + 1}'),
          item: detail.meanings[i],
        ),
      for (final item in detail.examples)
        _ItemDiffGroup(title: l10n.historyFieldExample, item: item),
      for (final item in detail.pronunciations)
        _ItemDiffGroup(title: l10n.historyFieldPronunciation, item: item),
      ReviewListChangeBlock(
        label: l10n.historyFieldCategory,
        added: named(detail.categories.added),
        removed: named(detail.categories.removed),
      ),
      for (final (label, diff) in [
        (l10n.historyFieldRelation, detail.relations),
        (l10n.historyFieldVariant, detail.variants),
        (l10n.historyFieldGroups, detail.groups),
      ])
        ReviewListChangeBlock(
          label: label,
          added: diff.added,
          removed: diff.removed,
        ),
      ReviewListChangeBlock(
        label: l10n.historyFieldUsageLabels,
        added: [
          for (final code in detail.usageLabels.added)
            usageLabelLabel(code, l10n),
        ],
        removed: [
          for (final code in detail.usageLabels.removed)
            usageLabelLabel(code, l10n),
        ],
      ),
      if (detail.imageUrlsAdded.isNotEmpty) ...[
        ReviewSectionTitle(l10n.historyFieldImage),
        ReviewImageStrip(urls: detail.imageUrlsAdded),
      ],
      if (detail.imagesRemoved > 0)
        Text(l10n.reviewSuggestionImagesRemoved('${detail.imagesRemoved}')),
      if (detail.primaryImageChanged) Text(l10n.reviewSuggestionPrimaryImage),
    ];
  }

  Widget _footer(AppLocalizations l10n) {
    final canCorrect = reviewCorrectableCategory(detail.reasonCode) != null;
    return SafeArea(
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
                    onPress: _busy ? null : _reject,
                    child: Text(l10n.commonReject),
                  ),
                ),
                if (canCorrect) ...[
                  const Gap(8),
                  Expanded(
                    child: FButton(
                      variant: FButtonVariant.outline,
                      onPress: _busy
                          ? null
                          : () => context.push(
                              '/suggest-edit/${detail.wordId}'
                              '?review=${detail.id}',
                            ),
                      child: Text(l10n.reviewSuggestionCorrectButton),
                    ),
                  ),
                ],
              ],
            ),
            const Gap(8),
            FButton(
              onPress: _busy ? null : _approve,
              prefix: _busy ? const FCircularProgress() : null,
              child: Text(
                _busy ? l10n.reviewHistoryProcessing : l10n.commonApprove,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _kindLabel(AppLocalizations l10n, WordSuggestionDiffKind kind) =>
    switch (kind) {
      WordSuggestionDiffKind.wordClass => l10n.suggestWordClassLabelShort,
      WordSuggestionDiffKind.definition => l10n.historyFieldDefinition,
      WordSuggestionDiffKind.translation => l10n.historyFieldTranslation,
      WordSuggestionDiffKind.example => l10n.historyFieldExample,
      WordSuggestionDiffKind.exampleTranslation =>
        l10n.reviewSuggestionExampleTranslation,
      WordSuggestionDiffKind.pronunciation => l10n.historyFieldPronunciation,
      WordSuggestionDiffKind.other => l10n.historyFieldMeaning,
    };

/// Satu item (makna / contoh / pelafalan) dengan baris Sekarang/Usulan per field.
class _ItemDiffGroup extends StatelessWidget {
  const _ItemDiffGroup({required this.title, required this.item});

  final String title;
  final WordSuggestionItemDiff item;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.typography.body.md.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const Gap(8),
          for (final change in item.changes)
            ReviewChangeBlock(
              label: _kindLabel(l10n, change.kind),
              current: change.current,
              proposed: change.proposed,
            ),
        ],
      ),
    );
  }
}
