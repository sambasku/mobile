import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:sambasku_ui/sambasku_ui.dart';

import '../../../../core/error/unexpected_error.dart';
import '../../../../core/theme/f_colors_x.dart';
import '../../../../core/utils/format_datetime.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/widgets/pending_review_badge_icon.dart';
import '../../../../shared/widgets/app_state_views.dart';
import '../../../dictionary/domain/failures/dictionary_failure.dart';
import '../../../dictionary/presentation/providers/word_detail_providers.dart';
import '../../domain/entities/my_submission.dart';
import '../../domain/failures/my_contribution_failure.dart';
import '../my_contribution_labels.dart';
import '../providers/my_contributions_providers.dart';

/// Detail satu usulan milik user - GET /api/v1/contributions/my/:kind/:id.
class MyContributionDetailPage extends ConsumerWidget {
  const MyContributionDetailPage({
    super.key,
    required this.kind,
    required this.id,
  });

  final String kind;
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(myContributionDetailProvider(kind, id));
    final item = async.asData?.value;
    final wordId = item != null && item.canOpenWord ? item.wordId : null;
    final word = wordId == null ? null : ref.watch(wordDetailProvider(wordId));
    final wordMissing =
        word != null &&
        word.hasError &&
        word.error is DictionaryFailure &&
        (word.error! as DictionaryFailure).errorCode == 'WORD_NOT_FOUND';
    final showOpenWord =
        wordId != null && word != null && !word.isLoading && !wordMissing;

    return FScaffold(
      childPad: true,
      footer: !showOpenWord
          ? null
          : SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                child: FButton(
                  onPress: () => context.push('/words/$wordId'),
                  child: Text(l10n.myContributionOpenWord),
                ),
              ),
            ),
      header: FHeader.nested(
        title: Text(
          async.maybeWhen(
            data: (d) => mySubmissionTitle(l10n, d),
            orElse: () => l10n.reviewEntityOther,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        prefixes: [FHeaderAction.back(onPress: () => context.pop())],
      ),
      child: async.hasError
          ? _errorView(context, ref, async.error!)
          : async.when(
              loading: () => const Center(child: FCircularProgress()),
              error: (_, _) => const SizedBox.shrink(),
              data: (item) => _DetailBody(item: item),
            ),
    );
  }

  Widget _errorView(BuildContext context, WidgetRef ref, Object error) {
    final l10n = AppLocalizations.of(context);
    if (error is MyContributionFailure && error.isNotFound) {
      return AppStateView(
        icon: FLucideIcons.searchX,
        title: l10n.myContributionNotFound,
      );
    }
    return LoadErrorView(
      title: error is MyContributionFailure
          ? error.message
          : safeErrorText(error),
      onRetry: () => ref.invalidate(myContributionDetailProvider(kind, id)),
    );
  }
}

class _DetailBody extends ConsumerWidget {
  const _DetailBody({required this.item});

  final MySubmission item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final created = formatDateTimeIso(item.createdAt);
    final reviewed = formatDateTimeIso(item.reviewedAt);
    final comment = item.reviewComment?.trim();
    final reason = item.reason?.trim();
    final reasonCode = item.reasonCode?.trim();

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        FTileGroup(
          children: [
            FTile(
              title: Text(l10n.myContributionStatus),
              subtitle: Text(
                mySubmissionStatusLabel(l10n, item.status),
                style: TextStyle(
                  color: switch (item.status) {
                    'approved' => context.theme.colors.success,
                    'rejected' => context.theme.colors.destructive,
                    'corrected' => context.theme.colors.primary,
                    _ => context.theme.colors.warning,
                  },
                  fontWeight: FontWeight.w600,
                ),
              ),
              prefix: item.isPendingReview
                  ? Semantics(
                      button: true,
                      label: l10n.myContributionPending,
                      child: GestureDetector(
                        onTap: () => showPendingReviewInfo(context),
                        child: const PendingReviewBadgeIcon(size: 16),
                      ),
                    )
                  : null,
            ),
            FTile(
              title: Text(l10n.myContributionKind),
              subtitle: Text(mySubmissionKindLabel(l10n, item.entityType)),
            ),
            if (created.isNotEmpty)
              FTile(
                title: Text(l10n.myContributionSubmitted),
                subtitle: Text(created),
              ),
            if (reviewed.isNotEmpty)
              FTile(
                title: Text(l10n.myContributionReviewed),
                subtitle: Text(reviewed),
              ),
            if (item.action != null && item.action!.isNotEmpty)
              FTile(
                title: Text(l10n.myContributionAction),
                subtitle: Text(item.action!),
              ),
            if (reasonCode != null && reasonCode.isNotEmpty)
              FTile(
                title: Text(l10n.myContributionReasonCode),
                subtitle: Text(reasonCode),
              ),
            if (reason != null && reason.isNotEmpty)
              FTile(
                title: Text(l10n.myContributionChangeReason),
                subtitle: Text(reason),
              ),
            if (comment != null && comment.isNotEmpty)
              FTile(
                title: Text(l10n.myContributionReviewerNote),
                subtitle: Text(comment),
              ),
          ],
        ),
      ],
    );
  }
}
