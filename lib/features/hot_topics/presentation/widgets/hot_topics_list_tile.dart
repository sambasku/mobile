import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/format_datetime.dart';
import '../../../../core/utils/format_number.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../dictionary/dictionary_router.dart';
import '../../domain/hot_topics.dart';

({String title, String meta}) hotTopicRowData({
  required AppLocalizations l10n,
  required HotTopicItem? item,
}) {
  return switch (item) {
    null => (title: l10n.hotTopicsEmptySlot, meta: ''),
    HotSearchedItem(:final term, :final direction, :final hitCount) => (
        title: term,
        meta:
            '${direction == 'translation' ? l10n.dictLangIndonesia : l10n.dictLangSambas}'
            ' · ${l10n.searchMissHitCount(formatRibuan(hitCount))}',
      ),
    HotProposedItem(:final lemma) => (
        title: lemma,
        meta: l10n.hotTopicsProposedSubtitle,
      ),
    HotViewedItem(:final lemma, :final viewCount) => (
        title: lemma,
        meta: l10n.hotTopicsViewCount(formatRibuan(viewCount)),
      ),
    HotVerifiedItem(:final lemma, :final verifiedAt) => (
        title: lemma,
        meta: l10n.hotTopicsVerifiedMeta(formatRelativeCompact(verifiedAt)),
      ),
    HotCommentedItem(
      :final lemma,
      :final commentCount,
      :final lastCommentedAt,
    ) =>
      (
        title: lemma,
        meta: l10n.hotTopicsCommentedMeta(
          formatRibuan(commentCount),
          formatRelativeCompact(lastCommentedAt),
        ),
      ),
    HotCheckItem(:final lemma, :final downvotes) => (
        title: lemma,
        meta: l10n.hotTopicsDownvoteCount(formatRibuan(downvotes)),
      ),
  };
}

void _navigateHotTopic(BuildContext context, HotTopicItem item) {
  switch (item) {
    case HotSearchedItem(
        :final id,
        :final term,
        :final direction,
      ):
      final q = Uri(
        queryParameters: {
          'lemma': term,
          'search_in': direction,
          'miss_id': id,
        },
      ).query;
      context.push('/contribute?$q');
    case HotProposedItem(:final wordId):
      context.push(wordDetailPath(wordId, includeUnverified: true));
    case HotViewedItem(:final wordId):
    case HotVerifiedItem(:final wordId):
    case HotCommentedItem(:final wordId):
      context.push(wordDetailPath(wordId));
    case HotCheckItem(:final wordId, :final meaningId):
      context.push(wordDetailPath(wordId, meaningId: meaningId));
  }
}

class HotTopicListTile extends StatelessWidget {
  const HotTopicListTile({
    super.key,
    required this.l10n,
    required this.rank,
    required this.item,
    this.compact = false,
    this.showOutsideWindowBadge = false,
  });

  final AppLocalizations l10n;
  final int rank;
  final HotTopicItem? item;
  final bool compact;
  final bool showOutsideWindowBadge;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final empty = item == null;
    final data = hotTopicRowData(l10n: l10n, item: item);

    final rankStyle = theme.typography.body.xs.copyWith(
      color: empty ? theme.colors.mutedForeground : theme.colors.primary,
      fontWeight: FontWeight.w700,
      fontSize: compact ? 11 : 12,
      fontFeatures: const [FontFeature.tabularFigures()],
      height: 1,
    );

    final mutedOutside =
        showOutsideWindowBadge && item != null && !item!.inWindow;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: empty || item == null
          ? null
          : () => _navigateHotTopic(context, item!),
      child: Opacity(
        opacity: empty ? 0.55 : (mutedOutside ? 0.72 : 1),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: theme.colors.secondary,
                borderRadius: BorderRadius.circular(6),
              ),
              child: SizedBox(
                width: compact ? 22 : 28,
                height: compact ? 22 : 28,
                child: Center(
                  child: Text(
                    '$rank',
                    textAlign: TextAlign.center,
                    style: rankStyle,
                  ),
                ),
              ),
            ),
            const Gap(8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    data.title,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: theme.typography.body.sm.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: compact ? 13 : 15,
                      height: 1.15,
                      color: empty ? theme.colors.mutedForeground : null,
                    ),
                  ),
                  if (!empty) ...[
                    const Gap(2),
                    Text(
                      data.meta,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      style: theme.typography.body.xs.copyWith(
                        color: theme.colors.mutedForeground,
                        fontSize: compact ? 10 : 12,
                        height: 1.1,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (mutedOutside)
              Padding(
                padding: const EdgeInsets.only(left: 6),
                child: FBadge(
                  variant: FBadgeVariant.secondary,
                  child: Text(
                    l10n.hotTopicsOutsideWindow,
                    style: theme.typography.body.xs.copyWith(fontSize: 9),
                  ),
                ),
              ),
            Icon(
              FLucideIcons.chevronRight,
              size: compact ? 14 : 18,
              color: theme.colors.mutedForeground.withValues(
                alpha: empty ? 0.35 : 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String hotTopicsTitleForWindow(AppLocalizations l10n, int windowDays) {
  return switch (windowDays) {
    7 => l10n.hotTopicsTitleWindow7d,
    30 => l10n.hotTopicsTitleWindow30d,
    _ => l10n.hotTopicsTitleWindow24h,
  };
}

String hotTopicsBackfillHintForDays(AppLocalizations l10n, int days) {
  return l10n.hotTopicsBackfillHintDays(days);
}