import 'dart:async';

import '../../../../core/error/unexpected_error.dart';
import '../dictionary_labels.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../core/theme/app_fonts.dart';
import '../../../../core/theme/f_colors_x.dart';
import '../../../../core/utils/ulid.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../../review/domain/entities/review_contribution.dart';
import '../../../review/domain/review_access.dart';
import '../../../review/presentation/providers/review_providers.dart';
import '../../../review/presentation/utils/open_pending_word_review.dart';
import '../../../review/presentation/providers/review_submit_queue.dart';
import '../../../review/presentation/widgets/reject_reason_sheet.dart';
import '../../../bookmark/presentation/providers/bookmark_providers.dart';
import '../../../bookmark/presentation/widgets/bookmark_button.dart';
import '../../../../shared/entity_comments/entity_comment.dart';
import '../../../../shared/entity_comments/entity_comments_section.dart';
import '../../../comment/presentation/providers/comment_providers.dart';
import '../../../jinye/jinye_router.dart';
import '../../../jinye/presentation/widgets/jinye_used_in_word_section.dart';
import '../../../karya/presentation/widgets/karya_used_in_word_section.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/in_app_review_service.dart';
import '../../../../core/utils/format_datetime.dart';
import '../../../../core/widgets/image_preview.dart';
import '../../../../core/widgets/pending_review_badge_icon.dart';
import '../../../../core/widgets/verified_badge_icon.dart';
import '../../../../core/widgets/word_approved_badge_icon.dart';
import '../../../../shared/widgets/content_related_section.dart';
import '../../../../shared/widgets/image_credit.dart';
import '../../../../shared/widgets/word_image_view.dart';
import '../../../vote/presentation/providers/meaning_vote_providers.dart';
import '../../../vote/presentation/widgets/meaning_vote_row.dart';
import '../../domain/entities/word_detail.dart';
import '../../domain/entities/meaning_visibility.dart';
import '../../domain/pronunciation_format.dart';
import '../../domain/failures/dictionary_failure.dart';
import '../../domain/word_notes.dart';
import '../../data/providers/dictionary_data_providers.dart';
import '../../domain/providers/dictionary_domain_providers.dart';
import '../providers/word_detail_providers.dart';
import '../../../../shared/utils/public_account_name.dart';
import '../../../user_profile/user_profile_router.dart';
import '../../../share/data/share_background_repository.dart';
import '../../../share/domain/word_public_url.dart';
import '../../../share/presentation/share_sheet.dart';
import '../../../../core/network/connectivity_provider.dart';
import '../../../../core/network/network_providers.dart';
import '../../application/word_clipboard.dart';
import '../../data/dataset/lemma_data_source_kind.dart';
import '../../data/dataset/lemma_dataset_providers.dart';
import '../widgets/audio_player_tile.dart';
import '../widgets/pronunciation_section.dart';
import '../widgets/written_pronunciation_line.dart';
import '../../../word_report/data/word_report_providers.dart';
import '../../../word_report/presentation/report_word_sheet.dart';
import '../../data/meaning_moderation_repository.dart';
import '../../../contribution/presentation/utils/invalidate_word_detail.dart';
import '../../../suggest_edit/domain/suggest_category.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/entity_comments/photo_comment_key.dart';

bool _lemmaUsesLocalCorpus(WidgetRef ref) {
  final offline = ref.watch(isOfflineProvider);
  final source = ref.watch(lemmaDataSourceKindControllerProvider);
  return offline || source == LemmaDataSourceKind.local;
}

Future<void> _recordWordView(WidgetRef ref, String wordId) async {
  try {
    await ref.read(dictionaryRepositoryProvider).recordView(wordId);
  } catch (_) {
    // best-effort
  }
}

/// Halaman detail kata publik - GET /api/v1/words/:id.
class WordDetailPage extends HookConsumerWidget {
  const WordDetailPage({
    super.key,
    required this.wordId,
    this.initialMeaningId,
    this.includeUnverified = false,
  });

  final String wordId;

  /// Dari Periksa Kata (`?meaning=`): makna fokus boleh menunggu pengecekan.
  final String? initialMeaningId;

  /// Dari feed usulan / lemma-makna baru (`?include_unverified=1`).
  final bool includeUnverified;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    useEffect(() {
      AnalyticsService.instance.logWordOpen(wordId: wordId, source: 'detail');
      return null;
    }, [wordId]);

    final focusMeaningId = initialMeaningId?.trim();
    final hasFocus = focusMeaningId != null && focusMeaningId.isNotEmpty;
    final needsCommunity = hasFocus || includeUnverified;
    final communityQuery = needsCommunity
        ? (
            id: wordId,
            meaningId: hasFocus ? focusMeaningId : null,
            includeUnverified: includeUnverified,
          )
        : null;
    final async = communityQuery != null
        ? ref.watch(wordDetailCommunityProvider(communityQuery))
        : ref.watch(wordDetailProvider(wordId));
    final theme = context.theme;
    final recordedView = useRef<String?>(null);

    // Metrik popularitas (docs/api/59-api-word-views.md) - sekali saat
    // detail siap; best-effort, gagal jaringan tidak boleh ganggu tampilan.
    useEffect(() {
      final detail = async.asData?.value;
      if (detail == null) return null;
      if (recordedView.value == detail.id) return null;
      recordedView.value = detail.id;
      unawaited(_recordWordView(ref, detail.id));
      return null;
    }, [async.asData?.value.id]);

    // Deep link lemma → ganti URL ke ULID kanonis supaya history/bookmark
    // dan navigasi internal selalu pakai id.
    useEffect(() {
      final detail = async.asData?.value;
      if (detail == null) return null;
      if (looksLikeUlid(wordId) && detail.id == wordId) return null;
      if (detail.id == wordId) return null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        final params = <String, String>{
          if (focusMeaningId != null && focusMeaningId.isNotEmpty)
            'meaning': focusMeaningId,
          if (includeUnverified) 'include_unverified': '1',
        };
        final q = params.isEmpty
            ? ''
            : '?${Uri(queryParameters: params).query}';
        context.replace('/words/${detail.id}$q');
      });
      return null;
    }, [async, wordId]);

    final resolvedId = async.asData?.value.id ?? wordId;

    return StopAudioOnLeave(
      wordId: resolvedId,
      child: FScaffold(
        // childPad false: padding horizontal di-handle [_DetailBody].
        childPad: false,
        header: FHeader.nested(
          title: Text(
            async.maybeWhen(
              data: (d) => d.lemma,
              orElse: () => AppLocalizations.of(context).dictDetailTitle,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          prefixes: [FHeaderAction.back(onPress: () => context.pop())],
          suffixes: [
            FHeaderAction(
              icon: const Icon(FLucideIcons.history),
              semanticsLabel: AppLocalizations.of(context).dictChangeHistory,
              onPress: () => context.push('/words/$resolvedId/history'),
            ),
            if (!_lemmaUsesLocalCorpus(ref))
              _WordBookmarkHeaderAction(wordId: resolvedId),
            if (async.asData?.value case final detail?)
              FHeaderAction(
                icon: const Icon(FLucideIcons.ellipsis),
                semanticsLabel: AppLocalizations.of(context).dictActionMore,
                onPress: () => _showWordActionsSheet(
                  context,
                  ref: ref,
                  detail: detail,
                  wordId: resolvedId,
                ),
              ),
          ],
        ),
        child: async.when(
          loading: () => const _DetailSkeleton(),
          error: (error, _) {
            final failure = error is DictionaryFailure
                ? error
                : DictionaryFailure(safeErrorText(error));
            final isNotFound = failure.errorCode == 'WORD_NOT_FOUND';
            return Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isNotFound
                          ? FLucideIcons.searchX
                          : FLucideIcons.circleAlert,
                      size: 40,
                      color: theme.colors.mutedForeground,
                    ),
                    const Gap(10),
                    Text(
                      isNotFound
                          ? AppLocalizations.of(context).dictWordNotFound
                          : AppLocalizations.of(context).commonLoadFailed,
                      style: theme.typography.body.md.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const Gap(6),
                    Text(
                      failure.message,
                      style: theme.typography.body.sm.copyWith(
                        color: theme.colors.mutedForeground,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const Gap(16),
                    FButton(
                      variant: FButtonVariant.outline,
                      onPress: () => communityQuery != null
                          ? ref.invalidate(
                              wordDetailCommunityProvider(communityQuery),
                            )
                          : ref.invalidate(wordDetailProvider(wordId)),
                      child: Text(AppLocalizations.of(context).commonRetry),
                    ),
                  ],
                ),
              ),
            );
          },
          data: (detail) {
            final role = ref.watch(authStatusProvider).value?.role;
            final visible = visibleMeaningsForPublicDetail(
              detail.meanings,
              viewerIsVerifier: isVerifierRole(role),
              focusMeaningId: focusMeaningId,
              includeUnverified: includeUnverified,
            );
            final shown = detail.meanings.length == visible.length
                ? detail
                : detail.withMeanings(visible);
            return _DetailBody(
              detail: shown,
              wordId: detail.id,
              focusMeaningId: focusMeaningId,
              communityQuery: communityQuery,
            );
          },
        ),
      ),
    );
  }
}

void openWordShareSheet(
  BuildContext context,
  WidgetRef ref,
  WordDetail detail,
) {
  final repo = ShareBackgroundRepository(ref.read(dioProvider));
  final isAuth = ref.read(authStatusProvider).value?.isAuth ?? false;
  showWordShareSheet(
    context,
    detail: detail,
    backgrounds: repo,
    onShared: isAuth ? () => repo.recordCardShare(detail.id) : null,
  );
}

/// Share teks + URL kanonik `/id/words/<lemma>` ke sheet sistem.
Future<void> shareWordPublicLink(
  BuildContext context,
  WordDetail detail,
) async {
  final text = wordShareLinkMessage(detail.lemma);
  if (text.trim().isEmpty) return;
  AnalyticsService.instance.log(
    AnalyticsEvents.shareStart,
    params: {'word_id': detail.id, 'surface': 'link'},
  );
  final box = context.findRenderObject() as RenderBox?;
  await SharePlus.instance.share(
    ShareParams(
      text: text,
      sharePositionOrigin: box == null
          ? null
          : box.localToGlobal(Offset.zero) & box.size,
    ),
  );
  AnalyticsService.instance.log(
    AnalyticsEvents.shareComplete,
    params: {'word_id': detail.id, 'surface': 'link'},
  );
}

/// Pull-to-refresh: hard miss L1 detail dulu, lalu invalidate family
/// (+ vote/bookmark/komentar) dan tunggu fetch supaya indikator selesai.
Future<void> _refreshWordDetail(
  WidgetRef ref,
  String wordId, {
  WordDetailQuery? communityQuery,
}) async {
  final key = wordId.trim();
  if (communityQuery == null) {
    if (looksLikeUlid(key)) {
      await ref.read(getWordByIdUseCaseProvider)(key, forceRefresh: true);
    } else {
      await ref.read(getWordByLemmaUseCaseProvider)(key, forceRefresh: true);
    }
  }
  ref.invalidate(wordDetailProvider(wordId));
  if (communityQuery != null) {
    ref.invalidate(wordDetailCommunityProvider(communityQuery));
  }
  ref.invalidate(bookmarkToggleControllerProvider(wordId));
  ref.invalidate(commentListControllerProvider(wordId));
  final detailFuture = communityQuery != null
      ? ref.read(wordDetailCommunityProvider(communityQuery).future)
      : ref.read(wordDetailProvider(wordId).future);
  final commentsFuture = ref.read(commentListControllerProvider(wordId).future);
  final detail = await detailFuture;
  await commentsFuture;
  // Vote menempel di MAKNA (0101), bukan kata: muat ulang counts makna
  // setelah detail segar diketahui. Tanpa ini tarik-refresh tidak
  // memperbarui angka vote yang tampil.
  final meaningIds = detail.meanings.map((m) => m.id).toList(growable: false);
  if (meaningIds.isNotEmpty) {
    await ref.read(meaningVotesControllerProvider.notifier).load(meaningIds);
  }
}

Future<void> _openWordReview(
  BuildContext context,
  WidgetRef ref,
  String wordId,
) => openPendingWordReview(context, ref, wordId);

Future<void> _approveInPlace(
  BuildContext context,
  WidgetRef ref,
  String wordId, {
  required String meaningId,
}) async {
  final l10n = AppLocalizations.of(context);
  final connection = await ref
      .read(reviewRepositoryProvider)
      .list(status: 'pending', wordId: wordId, limit: 20);
  if (!context.mounted) return;

  ReviewItem? wordPending;
  final listError = connection.fold((failure) => failure.message, (page) {
    final picked = pickPendingWord(page.items, wordId);
    if (picked != null &&
        picked.entityType == 'word' &&
        picked.entityId == wordId) {
      wordPending = picked;
    }
    return null;
  });
  if (listError != null) {
    showFToast(
      context: context,
      title: Text(listError),
      variant: FToastVariant.destructive,
    );
    return;
  }

  final pendingWord = wordPending;
  if (pendingWord != null) {
    final pendingId = pendingWord.id;
    final errorSeqBefore = ref.read(reviewSubmitQueueProvider).errorSeq;
    final queue = ref.read(reviewSubmitQueueProvider.notifier);
    queue.enqueueApprove(pendingId);
    await queue.waitUntilDone(pendingId);
    if (!context.mounted) return;
    final queueState = ref.read(reviewSubmitQueueProvider);
    if (queueState.failedContributionId == pendingId ||
        (queueState.errorSeq > errorSeqBefore &&
            queueState.errorMessage != null)) {
      showFToast(
        context: context,
        title: Text(
          queueState.errorMessage ?? l10n.reviewRepoDecisionSaveFailed,
        ),
        variant: FToastVariant.destructive,
      );
      return;
    }
    unawaited(
      AnalyticsService.instance.logWordVerifyFromDetail(
        wordId: wordId,
        meaningId: meaningId,
        via: 'contribution',
      ),
    );
    showFToast(
      context: context,
      title: Text(l10n.reviewSuggestionApprovedToast),
      variant: FToastVariant.primary,
    );
    await _refreshDetailAfterDecision(ref, wordId);
    return;
  }

  // Antrean kosong: flip trust makna langsung (#478).
  final result = await ref
      .read(reviewRepositoryProvider)
      .verifyMeaning(meaningId);
  if (!context.mounted) return;
  await result.match(
    (failure) async {
      showFToast(
        context: context,
        title: Text(failure.message),
        variant: FToastVariant.destructive,
      );
    },
    (_) async {
      unawaited(
        AnalyticsService.instance.logWordVerifyFromDetail(
          wordId: wordId,
          meaningId: meaningId,
          via: 'verify_meaning',
        ),
      );
      showFToast(
        context: context,
        title: Text(l10n.reviewSuggestionApprovedToast),
        variant: FToastVariant.primary,
      );
      await _refreshDetailAfterDecision(ref, wordId);
    },
  );
}

Future<void> _rejectInPlace(
  BuildContext context,
  WidgetRef ref,
  String wordId,
) async {
  final comment = await showRejectReasonSheet(context);
  if (comment == null || !context.mounted) return;
  final l10n = AppLocalizations.of(context);
  final connection = await ref
      .read(reviewRepositoryProvider)
      .list(status: 'pending', wordId: wordId, limit: 20);
  if (!context.mounted) return;
  final pendingId = connection.match((failure) {
    showFToast(
      context: context,
      title: Text(failure.message),
      variant: FToastVariant.destructive,
    );
    return null;
  }, (page) => pickPendingWord(page.items, wordId)?.id);
  if (pendingId == null) {
    showFToast(context: context, title: Text(l10n.reviewPendingNotFound));
    return;
  }
  final errorSeqBefore = ref.read(reviewSubmitQueueProvider).errorSeq;
  final queue = ref.read(reviewSubmitQueueProvider.notifier);
  queue.enqueueReject(pendingId, comment: comment);
  await queue.waitUntilDone(pendingId);
  if (!context.mounted) return;
  final queueState = ref.read(reviewSubmitQueueProvider);
  if (queueState.failedContributionId == pendingId ||
      (queueState.errorSeq > errorSeqBefore &&
          queueState.errorMessage != null)) {
    showFToast(
      context: context,
      title: Text(queueState.errorMessage ?? l10n.reviewRepoDecisionSaveFailed),
      variant: FToastVariant.destructive,
    );
    return;
  }
  showFToast(
    context: context,
    title: Text(l10n.reviewSuggestionRejectedToast),
    variant: FToastVariant.primary,
  );
  await _refreshDetailAfterDecision(ref, wordId);
}

/// Bypass L1 cache (forceRefresh) lalu invalidate family + await — persis
/// pola `_refreshWordDetail` tapi tanpa invalidasi provider lain (vote/
/// bookmark/komentar) yang bukan bagian dari keputusan review.
Future<void> _refreshDetailAfterDecision(WidgetRef ref, String wordId) async {
  final key = wordId.trim();
  if (looksLikeUlid(key)) {
    await ref.read(getWordByIdUseCaseProvider)(key, forceRefresh: true);
  } else {
    await ref.read(getWordByLemmaUseCaseProvider)(key, forceRefresh: true);
  }
  ref.invalidate(wordDetailProvider(wordId));
  ref.invalidate(wordDetailCommunityProvider);
  await ref.read(wordDetailProvider(wordId).future);
}

/// Status pemeriksaan tiap makna: ikon + teks. Tap = penjelasan / tinjau.
class _MeaningTrustBadge extends StatelessWidget {
  const _MeaningTrustBadge({
    required this.meaning,
    this.offerReview = false,
    this.onReview,
    this.onApprove,
    this.onReject,
  });

  final WordMeaning meaning;
  final bool offerReview;
  final VoidCallback? onReview;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (meaning.isVerified) {
      return Semantics(
        button: true,
        label: l10n.dictMeaningVerified,
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => showFToast(
            context: context,
            title: Text(l10n.dictMeaningVerified),
            description: Text(l10n.dictMeaningVerifiedBody),
          ),
          child: _statusRow(
            context,
            icon: const WordApprovedBadgeIcon(size: 16),
            label: l10n.dictLemmaTrustVerified,
            color: context.theme.colors.success,
          ),
        ),
      );
    }
    return Semantics(
      button: true,
      label: l10n.dictMeaningPendingCheck,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (offerReview &&
              onReview != null &&
              onApprove != null &&
              onReject != null) {
            showPendingReviewSheet(
              context,
              onReview: onReview!,
              onApprove: onApprove,
              onReject: onReject,
            );
            return;
          }
          showPendingReviewInfo(context);
        },
        child: _statusRow(
          context,
          icon: const PendingReviewBadgeIcon(size: 16),
          label: l10n.pendingCheckTitle,
          color: context.theme.colors.warning,
        ),
      ),
    );
  }

  Widget _statusRow(
    BuildContext context, {
    required Widget icon,
    required String label,
    required Color color,
  }) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        icon,
        const Gap(4),
        Text(
          label,
          style: context.theme.typography.body.xs.copyWith(
            color: color,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    ),
  );
}

void showPendingReviewSheet(
  BuildContext context, {
  required VoidCallback onReview,
  VoidCallback? onApprove,
  VoidCallback? onReject,
}) {
  showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sheetContext) {
      final theme = sheetContext.theme;
      return Material(
        color: Theme.of(sheetContext).colorScheme.surface,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        AppLocalizations.of(sheetContext).dictPendingCheck,
                        style: theme.typography.body.lg.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                Text(
                  AppLocalizations.of(sheetContext).dictUnverifiedWarning,
                  style: theme.typography.body.sm,
                ),
                const Gap(12),
                if (onApprove != null && onReject != null) ...[
                  Row(
                    children: [
                      Expanded(
                        child: FButton(
                          variant: FButtonVariant.outline,
                          onPress: () {
                            Navigator.of(sheetContext).pop();
                            onReject();
                          },
                          child: Text(
                            AppLocalizations.of(sheetContext).commonReject,
                          ),
                        ),
                      ),
                      const Gap(8),
                      Expanded(
                        child: FButton(
                          onPress: () {
                            Navigator.of(sheetContext).pop();
                            onApprove();
                          },
                          child: Text(
                            AppLocalizations.of(sheetContext).commonApprove,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Gap(8),
                ],
                FButton(
                  onPress: () {
                    Navigator.of(sheetContext).pop();
                    onReview();
                  },
                  child: Text(AppLocalizations.of(sheetContext).dictReview),
                ),
                const Gap(8),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _DetailBody extends HookConsumerWidget {
  const _DetailBody({
    required this.detail,
    required this.wordId,
    this.focusMeaningId,
    this.communityQuery,
  });

  final WordDetail detail;
  final String wordId;
  final String? focusMeaningId;
  final WordDetailQuery? communityQuery;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.theme;
    final violenceRevealed = useState(false);
    useEffect(() {
      violenceRevealed.value = false;
      return null;
    }, [wordId]);

    // Vote per makna: 1 batch (counts + my-votes) untuk semua makna kata
    // ini. Gagal load tidak boleh blok halaman - tombol vote tetap tampil
    // dengan angka 0 dan toggle tetap jalan (server yang-source state).
    useEffect(() {
      final ids = detail.meanings.map((m) => m.id).toList(growable: false);
      if (ids.isEmpty) return null;
      ref
          .read(meaningVotesControllerProvider.notifier)
          .load(ids)
          .catchError((_) {});
      return null;
    }, [detail.id]);

    // Foto utama dulu, sisanya urutan API.
    final orderedImages = [
      ...detail.images.where((i) => i.isPrimary),
      ...detail.images.where((i) => !i.isPrimary),
    ];
    final allSpelling = detail.variants.every((v) => v.isSpellingVariant);
    // Ejaan alternatif hanya form pendek, tanpa afiks. Badge-nya mengalir
    // horizontal. Catatan (jarang) tetap satu baris supaya teksnya tidak hilang.
    final compactSpelling =
        allSpelling &&
        detail.variants.every((v) => v.notes == null || v.notes!.isEmpty);

    Future<void> requestRevealViolence() async {
      final ok = await confirmRevealViolenceImage(context);
      if (ok) {
        violenceRevealed.value = true;
        AnalyticsService.instance.log(
          AnalyticsEvents.imageViolenceReveal,
          params: {'word_id': wordId},
        );
      }
    }

    Future<void> openPreview(WordImage source) async {
      // Pending images have no real URL - don't open gallery.
      if (source.isPendingReview || isKnownPendingPlaceholderUrl(source.url)) {
        showFToast(
          context: context,
          title: Text(AppLocalizations.of(context).dictImageUnderReview),
        );
        return;
      }
      if (source.hasViolenceWarning && !violenceRevealed.value) {
        await requestRevealViolence();
        if (!violenceRevealed.value) return;
      }
      if (!context.mounted) return;
      // Preview list: exclude pending images (no valid URL).
      final previewImages = detail.images
          .where(
            (i) => !i.isPendingReview && !isKnownPendingPlaceholderUrl(i.url),
          )
          .toList(growable: false);
      if (previewImages.isEmpty) return;
      final idx = previewImages.indexWhere((i) => i.id == source.id);
      await showImagePreview(
        context,
        urls: previewImages.map((i) => i.url).toList(growable: false),
        credits: previewImages
            .map((i) => i.attribution)
            .toList(growable: false),
        photoKeys: previewImages
            .map((i) => photoCommentKey('word', i.id))
            .toList(growable: false),
        initialIndex: idx < 0 ? 0 : idx,
      );
    }

    Future<void> reportImageViolence(WordImage image) async {
      final auth = await ref.read(authStatusProvider.future);
      if (!context.mounted) return;
      if (!auth.isAuth) {
        showFToast(
          context: context,
          title: Text(AppLocalizations.of(context).dictLoginToReportPhoto),
        );
        context.push('/login');
        return;
      }
      final sent = await showReportWordSheet(
        context,
        wordId,
        imageId: image.id,
      );
      if (!context.mounted || !sent) return;
      showFToast(
        context: context,
        title: Text(AppLocalizations.of(context).dictPhotoReportSent),
      );
    }

    // Per-makna "oleh X" hanya jika multi-makna dan kontributornya beda.
    final meaningContributorKeys = detail.meanings
        .map((m) => _meaningContributorKey(m, detail))
        .whereType<String>()
        .where((u) => u.isNotEmpty)
        .toSet();
    final showPerMeaningBy =
        detail.meanings.length > 1 && meaningContributorKeys.length > 1;

    final primaryImage = orderedImages.isEmpty ? null : orderedImages.first;
    final notes = splitWordNotes(detail.notes);

    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: () =>
                _refreshWordDetail(ref, wordId, communityQuery: communityQuery),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(0, 8, 0, 24),
              children: [
                if (_lemmaUsesLocalCorpus(ref))
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                    child: FBadge(
                      variant: FBadgeVariant.destructive,
                      child: Text(
                        AppLocalizations.of(context).lemmaLocalModeChip,
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  detail.lemma,
                                  style: theme.typography.body.lg.copyWith(
                                    fontWeight: FontWeight.w700,
                                    height: 1.15,
                                  ),
                                ),
                                const Gap(4),
                                WrittenPronunciationLine(
                                  wordId: wordId,
                                  detail: detail,
                                ),
                                const Gap(6),
                                Text(
                                  wordDetailTypeLabel(
                                    detail,
                                    AppLocalizations.of(context),
                                  ),
                                  style: theme.typography.body.sm.copyWith(
                                    color: theme.colors.mutedForeground,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (primaryImage != null) ...[
                            const Gap(16),
                            _LemmaImageThumb(
                              image: primaryImage,
                              imageCount: orderedImages.length,
                              revealed: violenceRevealed.value,
                              onRequestReveal: requestRevealViolence,
                              onOpenPreview: () => openPreview(primaryImage),
                              onReportImage: () =>
                                  reportImageViolence(primaryImage),
                            ),
                          ],
                        ],
                      ),
                      if (detail.audios.isNotEmpty) ...[
                        const Gap(12),
                        PronunciationSection(
                          wordId: wordId,
                          languageId: detail.languageId,
                          audios: detail.audios,
                          spokenText: detail.lemma,
                          compact: true,
                          showRecord: false,
                        ),
                      ],
                      if (primaryImage case final img?
                          when !img.isPendingReview &&
                              img.attribution != null) ...[
                        const Gap(8),
                        ImageCredit(
                          attribution: img.attribution!,
                          fontSize: 11,
                        ),
                      ],
                      if (primaryImage case final img?
                          when !img.isPendingReview &&
                              img.sourceJinyeId != null) ...[
                        const Gap(8),
                        GestureDetector(
                          onTap: () => context.push(
                            JinyeRouter.detailPath(img.sourceJinyeId!),
                          ),
                          child: Text(
                            AppLocalizations.of(context)
                                .jinyePromoteImageSourceLabel,
                            style: theme.typography.body.xs.copyWith(
                              color: theme.colors.mutedForeground,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],

                      if (detail.usageLabels.isNotEmpty ||
                          detail.categories.isNotEmpty) ...[
                        const Gap(12),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final code in detail.usageLabels)
                              FBadge(
                                variant: isProminentUsageLabel(code)
                                    ? FBadgeVariant.primary
                                    : FBadgeVariant.secondary,
                                child: Text(
                                  usageLabelLabel(
                                    code,
                                    AppLocalizations.of(context),
                                  ),
                                ),
                              ),
                            for (final c in detail.categories)
                              FBadge(
                                variant: FBadgeVariant.secondary,
                                child: Text(c.name),
                              ),
                          ],
                        ),
                      ],

                      if (detail.meanings.isNotEmpty) ...[
                        const Gap(20),
                        _SectionLabel(
                          detail.meanings.length > 1
                              ? AppLocalizations.of(context)
                                    .dictMeaningsSectionCount(
                                      detail.meanings.length,
                                    )
                              : AppLocalizations.of(context)
                                    .dictMeaningsSection,
                        ),
                        const Gap(10),
                        for (var i = 0; i < detail.meanings.length; i++) ...[
                          if (i > 0)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: FDivider(
                                style: FDividerStyleDelta.delta(
                                  padding: EdgeInsetsGeometryDelta.value(
                                    EdgeInsets.zero,
                                  ),
                                ),
                              ),
                            ),
                          _MeaningBlock(
                            index: i + 1,
                            showIndex: detail.meanings.length > 1,
                            lemma: detail.lemma,
                            meaning: detail.meanings[i],
                            wordId: wordId,
                            languageId: detail.languageId,
                            meaningCount: detail.meanings.length,
                            showPerMeaningBy: showPerMeaningBy,
                            contributor: showPerMeaningBy
                                ? (detail.meanings[i].createdBy ??
                                      detail.createdBy)
                                : null,
                            contributorName: showPerMeaningBy
                                ? (detail.meanings[i].contributorName ??
                                      detail.contributorName)
                                : null,
                          ),
                        ],
                      ],
                      if (notes.note case final note?) ...[
                        const Gap(8),
                        _SectionLabel(
                          AppLocalizations.of(context).dictNotesSection,
                        ),
                        const Gap(8),
                        Text(
                          note,
                          style: theme.typography.body.sm.copyWith(height: 1.5),
                        ),
                      ],

                      if (detail.variants.isNotEmpty) ...[
                        const Gap(24),
                        _SectionLabel(
                          allSpelling
                              ? AppLocalizations.of(context).dictVariantsTitle
                              : AppLocalizations.of(context)
                                    .dictVariantsAndDerived,
                        ),
                        const Gap(8),
                        if (compactSpelling)
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              for (final variant in detail.variants)
                                FBadge(
                                  variant: FBadgeVariant.secondary,
                                  child: Text(variant.form),
                                ),
                            ],
                          )
                        else
                          ...detail.variants.map(
                            (v) => _VariantRow(variant: v),
                          ),
                      ],

                      ..._relatedSections(
                        detail.relatedWords,
                        AppLocalizations.of(context),
                      ),

                      ..._meaningGroupSections(
                        detail.meaningGroups,
                        AppLocalizations.of(context),
                      ),

                      ..._appearsInSections(
                        detail.appearsIn,
                        AppLocalizations.of(context),
                      ),

                      const Gap(24),
                      _HelpCompleteSection(detail: detail, wordId: wordId),

                      if (notes.source case final source?) ...[
                        const Gap(20),
                        Text(
                          AppLocalizations.of(context).dictSourceLine(source),
                          style: theme.typography.body.sm.copyWith(
                            color: theme.colors.mutedForeground,
                          ),
                        ),
                      ],
                      if (combinedAttributionLabel(
                                detail,
                                AppLocalizations.of(context),
                              ) !=
                              null ||
                          creatorAttributionLabel(
                                detail,
                                AppLocalizations.of(context),
                              ) !=
                              null ||
                          verifierAttributionLabel(
                                detail,
                                AppLocalizations.of(context),
                              ) !=
                              null) ...[
                        Gap(notes.source == null ? 20 : 4),
                        if (combinedAttributionLabel(
                              detail,
                              AppLocalizations.of(context),
                            ) !=
                            null)
                          _AttributionLine(
                            label: combinedAttributionLabel(
                              detail,
                              AppLocalizations.of(context),
                            )!,
                            username:
                                detail.verifiedBy?.username ??
                                detail.createdBy!.username,
                            showCheck: detail.combinedByVerifier,
                          )
                        else ...[
                          if (creatorAttributionLabel(
                                detail,
                                AppLocalizations.of(context),
                              ) !=
                              null)
                            _AttributionLine(
                              label: creatorAttributionLabel(
                                detail,
                                AppLocalizations.of(context),
                              )!,
                              username: detail.createdBy?.username,
                              showCheck: isVerifierRole(detail.createdBy?.role),
                            ),
                          if (verifierAttributionLabel(
                                detail,
                                AppLocalizations.of(context),
                              ) !=
                              null) ...[
                            const Gap(4),
                            _AttributionLine(
                              label: verifierAttributionLabel(
                                detail,
                                AppLocalizations.of(context),
                              )!,
                              username: detail.verifiedBy!.username,
                              showCheck: isVerifierRole(
                                detail.verifiedBy!.role,
                              ),
                            ),
                          ],
                        ],
                      ],

                      ContentRelatedSection(
                        items: detail.related,
                        title: AppLocalizations.of(context)
                            .contentRelatedArticlesSection,
                        filterKinds: const {'article'},
                      ),
                      ContentRelatedSection(
                        items: detail.related
                            .where((e) => e.kind != 'article')
                            .toList(),
                      ),

                      KaryaUsedInWordSection(
                        appearances: detail.appearsInKarya,
                      ),

                      if (!_lemmaUsesLocalCorpus(ref))
                        JinyeUsedInWordSection(wordId: wordId),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (!_lemmaUsesLocalCorpus(ref))
          EntityCommentEntryBar(
            target: EntityCommentTarget.word,
            entityId: wordId,
          )
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Text(
              AppLocalizations.of(context).lemmaSocialNeedsInternet,
              style: theme.typography.body.sm.copyWith(
                color: theme.colors.mutedForeground,
              ),
            ),
          ),
      ],
    );
  }

  /// PRD relasi-lemma 8.3: render kelompok makna ("Makna terkait").
  /// Grup kosong tidak dirender; label = nama grup bila >1 grup, kalau
  /// satu pakai label tetap "Makna terkait".
  static List<Widget> _meaningGroupSections(
    List<MeaningGroup> groups,
    AppLocalizations l10n,
  ) {
    if (groups.isEmpty) return const [];
    final useGroupNames = groups.length > 1;
    return [
      for (final g in groups) ...[
        const Gap(20),
        _SectionLabel(useGroupNames ? g.name : l10n.dictRelatedMeanings),
        const Gap(8),
        _MeaningGroupChipWrap(members: g.members),
      ],
    ];
  }

  /// Kelompokkan relasi per tipe (Sinonim, Antonim, …) supaya jelas di UI.
  static List<Widget> _relatedSections(
    List<RelatedWord> related,
    AppLocalizations l10n,
  ) => _groupedRelationSections(related, l10n, labelFor: relationLabel);

  /// Relasi masuk (`appears_in`) - label arah kebalikan dari related_words.
  static List<Widget> _appearsInSections(
    List<RelatedWord> related,
    AppLocalizations l10n,
  ) =>
      _groupedRelationSections(related, l10n, labelFor: appearsInRelationLabel);

  static List<Widget> _groupedRelationSections(
    List<RelatedWord> related,
    AppLocalizations l10n, {
    required String Function(String, AppLocalizations) labelFor,
  }) {
    if (related.isEmpty) return const [];

    const order = [
      // PRD relasi-lemma 8.1/8.2: bentuk tidak baku & variasi paling atas,
      // lalu turunan, baru sinonim/antonim dan sisanya.
      'nonstandard_of',
      'variant_of',
      'derived_from',
      'synonym',
      'antonym',
      'has_component',
      'see_also',
    ];
    final grouped = <String, List<RelatedWord>>{};
    for (final r in related) {
      grouped.putIfAbsent(r.relationType, () => []).add(r);
    }

    final keys = [
      ...order.where(grouped.containsKey),
      ...grouped.keys.where((k) => !order.contains(k)),
    ];

    return [
      for (final key in keys) ...[
        const Gap(20),
        _SectionLabel(labelFor(grouped[key]!.first.relationType, l10n)),
        const Gap(8),
        _RelatedChipWrap(items: grouped[key]!),
      ],
    ];
  }
}

/// Semua ajakan melengkapi kata, dikumpulkan setelah makna supaya arti kata
/// tidak terdesak. Hanya bagian yang masih kosong + rekam + usul makna.
class _HelpCompleteSection extends ConsumerWidget {
  const _HelpCompleteSection({required this.detail, required this.wordId});

  final WordDetail detail;
  final String wordId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final canSuggest = !_lemmaUsesLocalCorpus(ref);
    final hasWritten = pronunciationsDisplayLine(
      detail.pronunciations.map((p) => p.value),
    ).isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionLabel(l10n.dictHelpCompleteSection),
        const Gap(8),
        if (canSuggest) ...[
          ContributionCtaTile(
            icon: FLucideIcons.plus,
            label: l10n.dictAddMeaningCta,
            onTap: () => _openSuggestEdit(
              context,
              ref,
              wordId,
              category: SuggestCategory.addMeaning.code,
            ),
          ),
          const Gap(6),
          if (detail.images.isEmpty) ...[
            ContributionCtaTile(
              icon: FLucideIcons.imagePlus,
              label: l10n.suggestCategoryAddPhoto,
              onTap: () => _openSuggestEdit(
                context,
                ref,
                wordId,
                category: SuggestCategory.addPhoto.code,
                autoPickPhoto: true,
              ),
            ),
            const Gap(6),
          ],
        ],
        if (!hasWritten) ...[
          ContributionCtaTile(
            icon: FLucideIcons.type,
            label: l10n.dictAddPronunciation,
            onTap: () => openAddWrittenPronunciation(
              context,
              ref,
              wordId: wordId,
              lemma: detail.lemma,
            ),
          ),
          const Gap(6),
        ],
        PronunciationSection(
          wordId: wordId,
          languageId: detail.languageId,
          audios: detail.audios,
          spokenText: detail.lemma,
          compact: true,
          showAudios: false,
        ),
      ],
    );
  }
}

/// Thumbnail 72px di kanan lemma. Tap buka gallery; badge jumlah bila >1 foto.
class _LemmaImageThumb extends StatelessWidget {
  const _LemmaImageThumb({
    required this.image,
    required this.imageCount,
    required this.revealed,
    required this.onRequestReveal,
    required this.onOpenPreview,
    required this.onReportImage,
  });

  final WordImage image;
  final int imageCount;
  final bool revealed;
  final Future<void> Function() onRequestReveal;
  final VoidCallback onOpenPreview;
  final VoidCallback onReportImage;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);
    final pending =
        image.isPendingReview || isKnownPendingPlaceholderUrl(image.url);
    return Semantics(
      button: !pending,
      label: pending
          ? l10n.dictImagePendingReview
          : image.hasViolenceWarning && !revealed
          ? l10n.dictViolenceImage
          : l10n.dictImagePreview,
      child: GestureDetector(
        onTap: onOpenPreview,
        onLongPress: pending ? null : onReportImage,
        child: SizedBox(
          width: 72,
          height: 72,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: WordImageView(
                  image: image,
                  width: 72,
                  height: 72,
                  fit: BoxFit.cover,
                  revealed: revealed,
                  onRequestReveal: onRequestReveal,
                ),
              ),
              if (imageCount > 1)
                Positioned(
                  right: 4,
                  bottom: 4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      l10n.dictPhotoCountBadge(imageCount),
                      style: theme.typography.body.xs.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tombol bookmark di header detail kata (16-api-bookmark.md). Widget
/// tombolnya murni tampilan - guard login + toast failure ada di sini
/// (pola _vote pada vote per makna).
class _WordBookmarkHeaderAction extends ConsumerWidget {
  const _WordBookmarkHeaderAction({required this.wordId});

  final String wordId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(bookmarkToggleControllerProvider(wordId));

    // Error seed → tetap tampilkan tombol (unbookmarked) supaya user bisa
    // coba toggle; jangan SizedBox.shrink (hilang tanpa pesan).
    return async.when(
      loading: () =>
          const BookmarkButton(isBookmarked: false, busy: true, onPress: _noop),
      error: (_, _) => BookmarkButton(
        isBookmarked: false,
        onPress: () => _toggle(context, ref),
      ),
      data: (status) => BookmarkButton(
        isBookmarked: status.isBookmarked,
        onPress: () => _toggle(context, ref),
      ),
    );
  }

  static Future<void> _noop() async {}

  Future<void> _toggle(BuildContext context, WidgetRef ref) async {
    final auth = ref.read(authStatusProvider).value;
    if (!(auth?.isAuth ?? false)) {
      showFToast(
        context: context,
        title: Text(AppLocalizations.of(context).dictLoginToSave),
        variant: FToastVariant.primary,
      );
      context.push('/login');
      return;
    }
    final failure = await ref
        .read(bookmarkToggleControllerProvider(wordId).notifier)
        .toggle();
    if (failure != null && context.mounted) {
      showFToast(
        context: context,
        title: Text(failure.message),
        variant: FToastVariant.destructive,
      );
      return;
    }
    // Bookmark sukses = momen positif; service memutuskan kapan prompt.
    unawaited(InAppReviewService.maybePrompt());
  }
}

Future<void> _openSuggestEdit(
  BuildContext context,
  WidgetRef ref,
  String wordId, {
  String? meaningId,
  String? category,
  bool autoPickPhoto = false,
}) async {
  final auth = await ref.read(authStatusProvider.future);
  if (!context.mounted) return;
  if (!auth.isAuth) {
    showFToast(
      context: context,
      title: Text(AppLocalizations.of(context).dictLoginToSuggest),
    );
    context.push('/login');
    return;
  }
  final q = <String>[
    if (category != null && category.isNotEmpty) 'category=$category',
    if (meaningId != null && meaningId.isNotEmpty) 'meaning=$meaningId',
    if (autoPickPhoto) 'autoPick=1',
  ];
  final path = q.isEmpty
      ? '/suggest-edit/$wordId'
      : '/suggest-edit/$wordId?${q.join('&')}';
  await context.push(path);
  if (context.mounted) {
    ref.invalidate(wordDetailProvider(wordId));
    ref.invalidate(wordDetailCommunityProvider);
  }
}

Future<void> _reportEntry(
  BuildContext context,
  WidgetRef ref,
  String wordId,
) async {
  final auth = await ref.read(authStatusProvider.future);
  if (!context.mounted) return;
  if (!auth.isAuth) {
    showFToast(
      context: context,
      title: Text(AppLocalizations.of(context).dictLoginToReportEntry),
    );
    context.push('/login');
    return;
  }
  final sent = await showReportWordSheet(context, wordId);
  if (!context.mounted || !sent) return;
  showFToast(
    context: context,
    title: Text(AppLocalizations.of(context).dictEntryReportSent),
  );
}

Future<void> _reportMeaning(
  BuildContext context,
  WidgetRef ref,
  String wordId,
  String meaningId,
) async {
  final auth = await ref.read(authStatusProvider.future);
  if (!context.mounted) return;
  if (!auth.isAuth) {
    showFToast(
      context: context,
      title: Text(AppLocalizations.of(context).dictLoginToReportMeaning),
    );
    context.push('/login');
    return;
  }
  final sent = await showReportWordSheet(context, wordId, meaningId: meaningId);
  if (!context.mounted || !sent) return;
  showFToast(
    context: context,
    title: Text(AppLocalizations.of(context).dictMeaningReportSent),
  );
}

Future<void> _confirmDeleteMeaning(
  BuildContext context,
  WidgetRef ref, {
  required String wordId,
  required String meaningId,
  required String lemma,
  required int meaningCount,
}) async {
  final l10n = AppLocalizations.of(context);
  if (meaningCount <= 1) {
    showFToast(
      context: context,
      title: Text(l10n.dictDeleteMeaningLastBlocked),
    );
    return;
  }
  final ok = await showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sheetContext) => Padding(
      padding: MediaQuery.of(sheetContext).viewInsets,
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FTileGroup(
              children: [
                FTile(
                  title: Text(l10n.dictDeleteMeaningConfirmTitle),
                  subtitle: Text(l10n.dictDeleteMeaningConfirmBody),
                ),
                FTile(
                  title: Text(l10n.dictDeleteMeaningConfirm),
                  onPress: () => Navigator.pop(sheetContext, true),
                ),
                FTile(
                  title: Text(l10n.dictDeleteMeaningCancel),
                  onPress: () => Navigator.pop(sheetContext, false),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  if (ok != true || !context.mounted) return;
  try {
    await ref
        .read(meaningModerationRepositoryProvider)
        .softDelete(wordId: wordId, meaningId: meaningId);
    if (!context.mounted) return;
    await invalidateWordDetailCaches(ref, wordId, lemma);
    if (!context.mounted) return;
    showFToast(context: context, title: Text(l10n.dictDeleteMeaningSuccess));
  } on MeaningModerationFailure catch (error) {
    if (!context.mounted) return;
    await showAppErrorSheet(context, message: error.message);
  }
}

Future<void> _showMeaningActionsSheet(
  BuildContext context,
  WidgetRef ref, {
  required String wordId,
  required String lemma,
  required WordMeaning meaning,
  required int meaningCount,
  required bool allowSuggest,
}) async {
  final l10n = AppLocalizations.of(context);
  final role = ref.read(authStatusProvider).value?.role;
  final canDelete = canReviewQueue(role);
  final muted = context.theme.colors.mutedForeground;
  final action = await showModalBottomSheet<String>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sheetContext) {
      var handled = false;
      void go(String value) {
        if (handled) return;
        handled = true;
        Navigator.of(sheetContext).pop(value);
      }

      return Padding(
        padding: MediaQuery.of(sheetContext).viewInsets,
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FTileGroup(
                label: Text(l10n.dictMeaningActionsTitle),
                children: [
                  if (allowSuggest)
                    FTile(
                      prefix: const Icon(FLucideIcons.penLine),
                      title: Text(l10n.dictSuggestMeaning),
                      subtitle: Text(l10n.dictSuggestMeaningSubtitle),
                      suffix: Icon(
                        FLucideIcons.chevronRight,
                        size: 16,
                        color: muted,
                      ),
                      onPress: () => go('suggest'),
                    ),
                  FTile(
                    prefix: const Icon(FLucideIcons.copy),
                    title: Text(l10n.dictCopyMeaning),
                    onPress: () => go('copy'),
                  ),
                  if (canDelete)
                    FTile(
                      prefix: Icon(
                        FLucideIcons.trash2,
                        color: context.theme.colors.destructive,
                      ),
                      title: Text(l10n.dictDeleteMeaning),
                      subtitle: Text(l10n.dictDeleteMeaningSubtitle),
                      onPress: () => go('delete'),
                    )
                  else
                    FTile(
                      prefix: const Icon(FLucideIcons.flag),
                      title: Text(l10n.dictReportMeaning),
                      subtitle: Text(l10n.dictReportMeaningSubtitle),
                      onPress: () => go('report'),
                    ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
  if (!context.mounted || action == null) return;
  switch (action) {
    case 'suggest':
      await _openSuggestEdit(
        context,
        ref,
        wordId,
        meaningId: meaning.id,
        category: SuggestCategory.changeMeaning.code,
      );
    case 'copy':
      await copyWordMeaningToClipboard(context, lemma: lemma, meaning: meaning);
    case 'report':
      await _reportMeaning(context, ref, wordId, meaning.id);
    case 'delete':
      await _confirmDeleteMeaning(
        context,
        ref,
        wordId: wordId,
        meaningId: meaning.id,
        lemma: lemma,
        meaningCount: meaningCount,
      );
  }
}

Future<void> _reportPrimaryPhoto(
  BuildContext context,
  WidgetRef ref,
  WordDetail detail,
  String wordId,
) async {
  final auth = await ref.read(authStatusProvider.future);
  if (!context.mounted) return;
  if (!auth.isAuth) {
    showFToast(
      context: context,
      title: Text(AppLocalizations.of(context).dictLoginToReportPhoto),
    );
    context.push('/login');
    return;
  }
  final imageId =
      (detail.images.where((i) => i.isPrimary).firstOrNull ??
              detail.images.first)
          .id;
  final sent = await showReportWordSheet(context, wordId, imageId: imageId);
  if (!context.mounted || !sent) return;
  showFToast(
    context: context,
    title: Text(AppLocalizations.of(context).dictPhotoReportThanks),
  );
}

/// Sheet aksi detail kata (header ⋯): bagikan, usulkan, lapor, kartu, foto.
Future<void> _showWordActionsSheet(
  BuildContext context, {
  required WidgetRef ref,
  required WordDetail detail,
  required String wordId,
}) {
  final l10n = AppLocalizations.of(context);
  final muted = context.theme.colors.mutedForeground;
  final localCorpus = _lemmaUsesLocalCorpus(ref);
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sheetContext) {
      final viewInsets = MediaQuery.viewInsetsOf(sheetContext);
      return SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + viewInsets.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.dictWordActionsTitle,
                style: sheetContext.theme.typography.body.lg.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Gap(8),
              FTileGroup(
                children: [
                  FTile(
                    prefix: const Icon(FLucideIcons.link),
                    title: Text(l10n.dictShareLink),
                    subtitle: Text(l10n.dictShareLinkSubtitle),
                    suffix: Icon(
                      FLucideIcons.chevronRight,
                      size: 16,
                      color: muted,
                    ),
                    onPress: () {
                      Navigator.pop(sheetContext);
                      shareWordPublicLink(context, detail);
                    },
                  ),
                  FTile(
                    prefix: const Icon(FLucideIcons.image),
                    title: Text(l10n.dictShareCard),
                    subtitle: Text(l10n.dictShareCardSubtitle),
                    suffix: Icon(
                      FLucideIcons.chevronRight,
                      size: 16,
                      color: muted,
                    ),
                    onPress: () {
                      Navigator.pop(sheetContext);
                      openWordShareSheet(context, ref, detail);
                    },
                  ),
                  if (!localCorpus)
                    FTile(
                      prefix: const Icon(FLucideIcons.penLine),
                      title: Text(l10n.dictActionSuggest),
                      subtitle: Text(l10n.dictSuggestEditSubtitle),
                      suffix: Icon(
                        FLucideIcons.chevronRight,
                        size: 16,
                        color: muted,
                      ),
                      onPress: () {
                        Navigator.pop(sheetContext);
                        _openSuggestEdit(context, ref, wordId);
                      },
                    ),
                  FTile(
                    prefix: const Icon(FLucideIcons.flag),
                    title: Text(l10n.dictReportEntry),
                    subtitle: Text(l10n.dictReportEntrySubtitle),
                    suffix: Icon(
                      FLucideIcons.chevronRight,
                      size: 16,
                      color: muted,
                    ),
                    onPress: () {
                      Navigator.pop(sheetContext);
                      _reportEntry(context, ref, wordId);
                    },
                  ),
                  if (detail.images.isNotEmpty)
                    FTile(
                      prefix: const Icon(FLucideIcons.imageOff),
                      title: Text(l10n.dictReportPhoto),
                      subtitle: Text(l10n.dictReportPhotoSubtitle),
                      suffix: Icon(
                        FLucideIcons.chevronRight,
                        size: 16,
                        color: muted,
                      ),
                      onPress: () {
                        Navigator.pop(sheetContext);
                        _reportPrimaryPhoto(context, ref, detail, wordId);
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Text(
      text.toUpperCase(),
      style: theme.typography.body.sm.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: 0.06,
        color: theme.colors.mutedForeground,
        fontSize: 11,
      ),
    );
  }
}

class _MeaningBlock extends ConsumerWidget {
  const _MeaningBlock({
    required this.index,
    required this.showIndex,
    required this.lemma,
    required this.meaning,
    required this.wordId,
    required this.languageId,
    required this.meaningCount,
    required this.showPerMeaningBy,
    this.contributor,
    this.contributorName,
  });

  final int index;
  final bool showIndex;
  final String lemma;
  final WordMeaning meaning;
  final String wordId;
  final String languageId;
  final int meaningCount;

  /// Multi-makna + kontributor beda: tampilkan "oleh …" di bawah contoh.
  final bool showPerMeaningBy;

  final WordVerifier? contributor;
  final String? contributorName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);
    final definition = meaning.definitionText;
    final translations = meaning.translationTexts;
    final classLabel = wordClassLabel(meaning, l10n);
    final username = contributor?.username;
    final offlineName = contributorName?.trim();
    final onlineName = contributor == null
        ? null
        : displayPublicAccountLabel(
            displayName: contributor?.displayName,
            username: username,
          );
    final byName = (onlineName != null && onlineName.isNotEmpty)
        ? onlineName
        : (offlineName != null && offlineName.isNotEmpty ? offlineName : null);
    final canLink = isLinkablePublicUsername(username);
    final showByLine =
        showPerMeaningBy &&
        byName != null &&
        (canLink || username == null || username.isEmpty);
    final byLabel = showByLine ? l10n.dictContributionBy(byName) : null;
    // Vote + progress di luar Row (bukan di Expanded sebelah ⋯) supaya
    // track progress full width kartu makna.
    // Trust badge + ⋯ sejajar baris label kelas kata (bukan di atas blok
    // definisi yang membuat ikon terasa melayang).
    final allowSuggest = !_lemmaUsesLocalCorpus(ref);
    final labelStyle = theme.typography.body.sm.copyWith(
      color: theme.colors.mutedForeground,
      fontWeight: FontWeight.w500,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (showIndex)
                SizedBox(
                  width: 22,
                  child: Text(
                    '$index.',
                    style: theme.typography.body.sm.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colors.mutedForeground,
                    ),
                  ),
                ),
              Expanded(
                child: classLabel != null
                    ? Text(classLabel, style: labelStyle)
                    : const SizedBox.shrink(),
              ),
              const Gap(8),
              // Makna kosong tidak punya isi yang bisa disebut terverifikasi.
              if (!(meaning.isBlank && meaning.isVerified))
                _MeaningTrustBadge(
                  meaning: meaning,
                  offerReview:
                      !meaning.isVerified &&
                      canReviewQueue(ref.watch(authStatusProvider).value?.role),
                  onReview: () => _openWordReview(context, ref, wordId),
                  onApprove: () => _approveInPlace(
                    context,
                    ref,
                    wordId,
                    meaningId: meaning.id,
                  ),
                  onReject: () => _rejectInPlace(context, ref, wordId),
                ),
              IconButton(
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                tooltip: l10n.dictMeaningActionsTitle,
                onPressed: () => _showMeaningActionsSheet(
                  context,
                  ref,
                  wordId: wordId,
                  lemma: lemma,
                  meaning: meaning,
                  meaningCount: meaningCount,
                  allowSuggest: allowSuggest,
                ),
                icon: Icon(
                  FLucideIcons.ellipsisVertical,
                  size: 16,
                  color: theme.colors.mutedForeground,
                ),
              ),
            ],
          ),
          // Padanan dulu: itu yang dicari pembaca. Padanan berupa penjelasan
          // panjang tidak dibesarkan supaya tetap nyaman dibaca.
          for (final text in translations) ...[
            const Gap(4),
            Text(
              text,
              style: theme.typography.body.md.copyWith(
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),
          ],
          if (definition != null) ...[
            const Gap(4),
            Text(
              definition,
              style: theme.typography.body.sm.copyWith(height: 1.5),
            ),
          ],
          if (meaning.isBlank)
            if (allowSuggest)
              Align(
                alignment: Alignment.centerLeft,
                child: FButton(
                  variant: FButtonVariant.outline,
                  mainAxisSize: MainAxisSize.min,
                  prefix: const Icon(FLucideIcons.penLine, size: 16),
                  onPress: () => _openSuggestEdit(
                    context,
                    ref,
                    wordId,
                    meaningId: meaning.id,
                    category: SuggestCategory.changeMeaning.code,
                  ),
                  child: Flexible(child: Text(l10n.dictMeaningEmptyCta)),
                ),
              )
            else
              Text(l10n.dictMeaningEmpty, style: labelStyle),
          if (meaning.examples.isNotEmpty) ...[
            const Gap(8),
            ...meaning.examples.map((e) {
              final translation = e.targetSentence?.trim();
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    decoration: BoxDecoration(
                      color: theme.colors.muted.withValues(alpha: 0.35),
                      border: Border(
                        left: BorderSide(
                          color: theme.colors.primary.withValues(alpha: 0.45),
                          width: 3,
                        ),
                      ),
                    ),
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          e.sourceSentence,
                          style: theme.typography.body.sm.copyWith(
                            fontStyle: FontStyle.italic,
                            height: 1.4,
                          ),
                        ),
                        if (translation != null && translation.isNotEmpty) ...[
                          const Gap(2),
                          Text(
                            translation,
                            style: theme.typography.body.sm.copyWith(
                              color: theme.colors.mutedForeground,
                              height: 1.4,
                            ),
                          ),
                        ],
                        const Gap(6),
                        PronunciationSection(
                          wordId: wordId,
                          languageId: languageId,
                          audios: e.audios,
                          exampleId: e.id,
                          compact: true,
                          sectionLabel: l10n.dictExampleAudio,
                          spokenText: e.sourceSentence,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
          if (byLabel != null) ...[
            const Gap(8),
            Semantics(
              button: canLink,
              label: byLabel,
              child: canLink
                  ? FTappable(
                      onPress: () => UserProfileRouter.open(context, username!),
                      child: Text(
                        byLabel,
                        style: theme.typography.body.sm.copyWith(
                          color: theme.colors.mutedForeground,
                        ),
                      ),
                    )
                  : Text(
                      byLabel,
                      style: theme.typography.body.sm.copyWith(
                        color: theme.colors.mutedForeground,
                      ),
                    ),
            ),
          ],
          if (allowSuggest && !meaning.isBlank) ...[
            const Gap(8),
            MeaningVoteRow(
              meaningId: meaning.id,
              isVerified: meaning.isVerified,
            ),
          ],
        ],
      ),
    );
  }
}

class _RelatedChipWrap extends StatelessWidget {
  const _RelatedChipWrap({required this.items});

  final List<RelatedWord> items;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final related in items)
          FTappable(
            onPress: () => context.push('/words/${related.wordId}'),
            child: FBadge(
              variant: FBadgeVariant.secondary,
              child: Text(related.lemma),
            ),
          ),
      ],
    );
  }
}

class _MeaningGroupChipWrap extends StatelessWidget {
  const _MeaningGroupChipWrap({required this.members});

  final List<MeaningGroupMember> members;

  @override
  Widget build(BuildContext context) {
    final withNotes = members.any(
      (m) => m.notes != null && m.notes!.trim().isNotEmpty,
    );
    if (withNotes) {
      return Column(
        children: [for (final m in members) _MeaningGroupRow(member: m)],
      );
    }
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final member in members)
          FTappable(
            onPress: () => context.push('/words/${member.wordId}'),
            child: FBadge(
              variant: FBadgeVariant.secondary,
              child: Text(member.lemma),
            ),
          ),
      ],
    );
  }
}

class _MeaningGroupRow extends StatelessWidget {
  const _MeaningGroupRow({required this.member});

  final MeaningGroupMember member;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final notes = member.notes;
    return GestureDetector(
      onTap: () => context.push('/words/${member.wordId}'),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    member.lemma,
                    style: theme.typography.body.sm.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (notes != null && notes.isNotEmpty)
                    Text(
                      notes,
                      style: theme.typography.body.xs.copyWith(
                        color: theme.colors.mutedForeground,
                      ),
                    ),
                ],
              ),
            ),
            Icon(
              FLucideIcons.chevronRight,
              size: 14,
              color: theme.colors.mutedForeground,
            ),
          ],
        ),
      ),
    );
  }
}

class _VariantRow extends StatelessWidget {
  const _VariantRow({required this.variant});

  final WordVariant variant;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final meta = [
      if (!variant.isSpellingVariant)
        variantTypeLabel(variant.variantType, AppLocalizations.of(context)),
      if (variant.affixValue != null && variant.affixValue!.isNotEmpty)
        '"${variant.affixValue}"',
      if (variant.notes != null && variant.notes!.isNotEmpty) variant.notes!,
    ].join(' · ');

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          FBadge(variant: FBadgeVariant.secondary, child: Text(variant.form)),
          if (meta.isNotEmpty) ...[
            const Gap(8),
            Expanded(
              child: Text(
                meta,
                style: theme.typography.body.sm.copyWith(
                  color: theme.colors.mutedForeground,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DetailSkeleton extends StatelessWidget {
  const _DetailSkeleton();

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final materialBrightness = Theme.of(context).brightness;
    final isDark = materialBrightness == Brightness.dark;
    final muted = theme.colors.muted;
    PaintingEffect shimmerResolver(Brightness brightness) => ShimmerEffect(
      baseColor: isDark
          ? muted.withValues(alpha: 0.35)
          : const Color(0xFFE7E7EA),
      highlightColor: isDark
          ? muted.withValues(alpha: 0.55)
          : const Color(0xFFF4F4F5),
      duration: const Duration(milliseconds: 1500),
    );

    // Mirror struktur [_DetailBody]: lemma + thumb → makna → atribusi.
    return SkeletonizerConfig(
      data: SkeletonizerConfigData(effectResolver: shimmerResolver),
      child: IgnorePointer(
        child: Skeletonizer(
          enabled: true,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(0, 8, 0, 24),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppLocalizations.of(context).dictSkeletonLemma,
                                style: theme.typography.body.lg.copyWith(
                                  fontWeight: FontWeight.w700,
                                  height: 1.15,
                                ),
                              ),
                              const Gap(4),
                              Text(
                                '/ma.kan/',
                                style: AppFonts.charisSil(
                                  fontSize: theme.typography.body.sm.fontSize,
                                  fontWeight: FontWeight.w400,
                                  fontStyle: FontStyle.italic,
                                  height: 1.3,
                                  color: theme.colors.mutedForeground,
                                ),
                              ),
                              const Gap(6),
                              Text(
                                AppLocalizations.of(context)
                                    .dictSkeletonWordClass,
                                style: theme.typography.body.sm.copyWith(
                                  color: theme.colors.mutedForeground,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Gap(16),
                        Bone(
                          width: 72,
                          height: 72,
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ],
                    ),
                    const Gap(12),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        Bone(
                          width: 56,
                          height: 22,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        Bone(
                          width: 72,
                          height: 22,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ],
                    ),
                    const Gap(20),
                    _SectionLabel(
                      AppLocalizations.of(context).reviewEntityMeaning,
                    ),
                    const Gap(8),
                    const _MeaningSkeletonBlock(index: 1),
                    const _MeaningSkeletonBlock(index: 2),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MeaningSkeletonBlock extends StatelessWidget {
  const _MeaningSkeletonBlock({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 22,
            child: Text(
              '$index.',
              style: theme.typography.body.sm.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colors.mutedForeground,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context).dictSkeletonWordClass,
                  style: theme.typography.body.sm.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colors.primary,
                    fontSize: 12,
                  ),
                ),
                const Gap(4),
                Text(
                  'terjemahan contoh',
                  style: theme.typography.body.md.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Gap(4),
                Text(
                  AppLocalizations.of(context).dictSkeletonDefinition,
                  style: theme.typography.body.sm.copyWith(height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AttributionLine extends StatelessWidget {
  const _AttributionLine({
    required this.label,
    this.username,
    this.showCheck = false,
  });

  final String label;
  final String? username;
  final bool showCheck;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final tappable = isLinkablePublicUsername(username);
    final textStyle = theme.typography.body.sm.copyWith(
      color: theme.colors.mutedForeground,
      fontWeight: FontWeight.w500,
    );
    return Semantics(
      button: tappable,
      label: showCheck ? '$label, Verifikator' : label,
      child: GestureDetector(
        onTap: tappable
            ? () => UserProfileRouter.open(context, username!)
            : null,
        child: Text.rich(
          TextSpan(
            style: textStyle,
            children: _attributionSpans(
              label,
              showCheck: showCheck,
              style: textStyle,
            ),
          ),
        ),
      ),
    );
  }
}

/// Kalimat atribusi + centang. Menggantikan chip teks "Verifikator".
///
/// Kata terakhir digabung dengan lencana dalam satu [WidgetSpan] supaya
/// icon tidak orphan di baris sendiri saat teks wrap.
List<InlineSpan> _attributionSpans(
  String label, {
  required bool showCheck,
  TextStyle? style,
}) {
  if (!showCheck) return [TextSpan(text: label)];

  final space = label.lastIndexOf(' ');
  final prefix = space < 0 ? '' : label.substring(0, space + 1);
  final tail = space < 0 ? label : label.substring(space + 1);

  return [
    if (prefix.isNotEmpty) TextSpan(text: prefix),
    WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(tail, style: style),
          const Padding(
            padding: EdgeInsets.only(left: 4),
            child: VerifiedBadgeIcon(size: 14),
          ),
        ],
      ),
    ),
  ];
}

void showVerifierAttributionSheet(BuildContext context, WordDetail detail) {
  final verifiedAt = formatDateTimeIso(detail.verifiedAt);
  final profiles = <String>{
    if (isLinkablePublicUsername(detail.createdBy?.username))
      detail.createdBy!.username,
    if (isLinkablePublicUsername(detail.verifiedBy?.username))
      detail.verifiedBy!.username,
  };

  showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sheetContext) {
      final theme = sheetContext.theme;
      return Material(
        color: Theme.of(sheetContext).colorScheme.surface,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        AppLocalizations.of(sheetContext).dictAttribution,
                        style: theme.typography.body.lg.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                if (combinedAttributionLabel(
                      detail,
                      AppLocalizations.of(context),
                    ) !=
                    null)
                  Text.rich(
                    TextSpan(
                      style: theme.typography.body.sm,
                      children: _attributionSpans(
                        combinedAttributionLabel(
                          detail,
                          AppLocalizations.of(context),
                        )!,
                        showCheck: detail.combinedByVerifier,
                        style: theme.typography.body.sm,
                      ),
                    ),
                  )
                else ...[
                  if (creatorAttributionLabel(
                        detail,
                        AppLocalizations.of(context),
                      ) !=
                      null)
                    Text.rich(
                      TextSpan(
                        style: theme.typography.body.sm,
                        children: _attributionSpans(
                          creatorAttributionLabel(
                            detail,
                            AppLocalizations.of(context),
                          )!,
                          showCheck: isVerifierRole(detail.createdBy?.role),
                          style: theme.typography.body.sm,
                        ),
                      ),
                    ),
                  if (verifierAttributionLabel(
                        detail,
                        AppLocalizations.of(context),
                      ) !=
                      null) ...[
                    const Gap(4),
                    Text.rich(
                      TextSpan(
                        style: theme.typography.body.sm,
                        children: _attributionSpans(
                          verifierAttributionLabel(
                            detail,
                            AppLocalizations.of(context),
                          )!,
                          showCheck: isVerifierRole(detail.verifiedBy!.role),
                          style: theme.typography.body.sm,
                        ),
                      ),
                    ),
                  ],
                ],
                if (verifiedAt.isNotEmpty) ...[
                  const Gap(4),
                  Text(
                    verifiedAt,
                    style: theme.typography.body.sm.copyWith(
                      color: theme.colors.mutedForeground,
                    ),
                  ),
                ],
                for (final username in profiles) ...[
                  const Gap(12),
                  FButton(
                    onPress: () {
                      Navigator.of(sheetContext).pop();
                      UserProfileRouter.open(context, username);
                    },
                    child: Text(
                      profiles.length == 1
                          ? AppLocalizations.of(sheetContext).dictSeeProfile
                          : AppLocalizations.of(sheetContext)
                                .dictProfileOf(username),
                    ),
                  ),
                ],
                const Gap(8),
              ],
            ),
          ),
        ),
      );
    },
  );
}

String? _meaningContributorKey(WordMeaning meaning, WordDetail detail) {
  final username = (meaning.createdBy ?? detail.createdBy)?.username
      .trim()
      .toLowerCase();
  if (username != null && username.isNotEmpty) return 'u:$username';
  final name = (meaning.contributorName ?? detail.contributorName)
      ?.trim()
      .toLowerCase();
  if (name != null && name.isNotEmpty) return 'n:$name';
  return null;
}
