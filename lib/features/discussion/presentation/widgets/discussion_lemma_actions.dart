import 'package:dio/dio.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../jinye/domain/jinye_models.dart';
import '../../../jinye/presentation/widgets/jinye_lemma_body.dart';
import '../../../jinye/presentation/widgets/jinye_link_lemma_sheet.dart';
import '../../../jinye/presentation/widgets/jinye_word_meaning_sheet.dart';
import '../../../jinye/presentation/widgets/jinye_word_picker_sheet.dart';
import '../../../user_profile/user_profile_router.dart';
import '../../data/discussion_providers.dart';
import '../../domain/discussion_models.dart';
import '../providers/discussion_list_providers.dart';

/// Body ber-lemma (tap kata, tautan, aksi koreksi) untuk OP dan balasan
/// diskusi; dipakai halaman detail dan sheet balasan.
mixin DiscussionLemmaActions<T extends ConsumerStatefulWidget>
    on ConsumerState<T> {
  String get discussionId;

  Widget? lemmaBodyWidget({
    required TextStyle bodyStyle,
    required String? rawBody,
    required List<DiscussionLemmaLink> links,
    required bool enableTap,
    required bool isOwner,
    required bool isVerifier,
    required bool isAuth,
    required String? replyId,
    ValueChanged<String>? onMentionTap,
  }) {
    final body = rawBody ?? '';
    if (body.trim().isEmpty) return null;
    final jinyeLinks = links.map(asJinyeLemmaLink).toList();
    return ThreadLemmaBody(
      body: body,
      links: jinyeLinks,
      style: bodyStyle,
      onMentionTap: onMentionTap,
      onLinkLongPress: (link) => _showLemmaLinkActions(
        link: link,
        sourceBody: body,
        isAuth: isAuth,
        isOwner: isOwner,
        isVerifier: isVerifier,
      ),
      onWordTap: enableTap
          ? (span, link) => _showWordMeaning(
              span: span,
              link: link,
              isAuth: isAuth,
              replyId: replyId,
            )
          : null,
    );
  }

  Future<void> _showWordMeaning({
    required JinyeSpanSelection span,
    required JinyeLemmaLink? link,
    required bool isAuth,
    required String? replyId,
  }) async {
    final mention = jinyeMentionUsernameFromToken(span.text);
    if (mention != null) {
      UserProfileRouter.open(context, mention);
      return;
    }
    if (jinyeTokenLooksLikeMention(span.text)) return;
    final result = await showJinyeWordMeaningSheet(
      context,
      jinyeId: discussionId,
      span: span,
      link: link,
      isAuth: isAuth,
      onLinked: () => ref.invalidate(discussionDetailProvider(discussionId)),
      onCreateLink:
          ({required int start, required int end, required String wordId}) {
            return ref
                .read(discussionRepositoryProvider)
                .createLemmaLink(
                  discussionId: discussionId,
                  start: start,
                  end: end,
                  wordId: wordId,
                  replyId: replyId,
                );
          },
    );
    if (!mounted) return;
    handleJinyeWordMeaningSheetResult(context, result);
  }

  Future<void> _showLemmaLinkActions({
    required JinyeLemmaLink link,
    required String sourceBody,
    required bool isAuth,
    required bool isOwner,
    required bool isVerifier,
  }) async {
    final l10n = AppLocalizations.of(context);
    final action = await showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: MediaQuery.of(context).viewInsets,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FTileGroup(
              children: [
                FTile(
                  title: Text(l10n.jinyeLemmaOpenWord),
                  onPress: () => Navigator.pop(context, 'open'),
                ),
                if (isAuth && !link.isPendingCorrection)
                  FTile(
                    title: Text(l10n.jinyeLemmaProposeCorrection),
                    onPress: () => Navigator.pop(context, 'correct'),
                  ),
                if (link.isPendingCorrection && isVerifier) ...[
                  FTile(
                    title: Text(l10n.jinyeLemmaApproveCorrection),
                    onPress: () => Navigator.pop(context, 'approve'),
                  ),
                  FTile(
                    title: Text(l10n.jinyeLemmaRejectCorrection),
                    onPress: () => Navigator.pop(context, 'reject'),
                  ),
                ],
                if (isOwner || isVerifier)
                  FTile(
                    title: Text(l10n.jinyeLemmaDeleteLink),
                    onPress: () => Navigator.pop(context, 'delete'),
                  ),
                FTile(
                  title: Text(l10n.commonCancel),
                  onPress: () => Navigator.pop(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    if (action == null || !mounted) return;

    final repo = ref.read(discussionRepositoryProvider);
    try {
      switch (action) {
        case 'open':
          context.push('/words/${link.wordId}');
          return;
        case 'correct':
          if (!isAuth) {
            showFToast(context: context, title: Text(l10n.jinyeLoginFirst));
            context.push('/login');
            return;
          }
          final word = await showJinyeWordPickerSheet(
            context,
            initialQuery:
                link.lemma ??
                (link.start < sourceBody.length && link.end <= sourceBody.length
                    ? sourceBody.substring(link.start, link.end)
                    : ''),
          );
          if (word == null || !mounted) return;
          await repo.proposeLemmaCorrection(
            discussionId: discussionId,
            linkId: link.id,
            wordId: word.id,
          );
          if (mounted) {
            showFToast(
              context: context,
              title: Text(l10n.jinyeLemmaCorrectionSuccess),
            );
          }
        case 'approve':
        case 'reject':
          await repo.resolveLemmaCorrection(
            discussionId: discussionId,
            linkId: link.id,
            action: action,
          );
          if (mounted) {
            showFToast(
              context: context,
              title: Text(l10n.jinyeLemmaResolveSuccess),
            );
          }
        case 'delete':
          await repo.deleteLemmaLink(
            discussionId: discussionId,
            linkId: link.id,
          );
          if (mounted) {
            showFToast(
              context: context,
              title: Text(l10n.jinyeLemmaDeleteSuccess),
            );
          }
        default:
          return;
      }
      ref.invalidate(discussionDetailProvider(discussionId));
    } on DioException catch (e) {
      if (!mounted) return;
      final msg = e.response?.data is Map
          ? (e.response!.data as Map)['message']
          : null;
      final fallback = switch (action) {
        'correct' => l10n.jinyeLemmaCorrectionFailed,
        'approve' || 'reject' => l10n.jinyeLemmaResolveFailed,
        'delete' => l10n.jinyeLemmaDeleteFailed,
        _ => l10n.jinyeOwnerActionFailed,
      };
      await showAppErrorSheet(
        context,
        message: msg is String && msg.isNotEmpty ? msg : fallback,
      );
    } catch (_) {
      if (!mounted) return;
      await showAppErrorSheet(
        context,
        message: switch (action) {
          'correct' => l10n.jinyeLemmaCorrectionFailed,
          'approve' || 'reject' => l10n.jinyeLemmaResolveFailed,
          'delete' => l10n.jinyeLemmaDeleteFailed,
          _ => l10n.jinyeOwnerActionFailed,
        },
      );
    }
  }
}

bool isDiscussionVerifierRole(String? role) =>
    role == 'admin' || role == 'root' || role == 'reviewer';

JinyeLemmaLink asJinyeLemmaLink(DiscussionLemmaLink link) {
  return JinyeLemmaLink(
    id: link.id,
    jinyeId: link.discussionId,
    commentId: link.replyId,
    start: link.start,
    end: link.end,
    wordId: link.wordId,
    lemma: link.lemma,
    status: link.status,
    source: link.source,
    proposedWordId: link.proposedWordId,
    proposedLemma: link.proposedLemma,
    proposedBy: link.proposedBy,
  );
}
