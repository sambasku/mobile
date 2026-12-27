import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../core/models/external_link.dart';

import '../../../../core/utils/display_image_url.dart';
import '../../../../core/utils/format_datetime.dart';
import '../../../../core/widgets/image_preview.dart';

import '../../../../shared/report/blocked_users_provider.dart';
import '../../../../shared/report/content_report_api.dart';
import '../../../../shared/report/content_report_sheet.dart';
import '../../../../shared/report/user_block_sheet.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../../shared/utils/public_account_name.dart';
import '../../../../shared/widgets/thread_edit_sheets.dart';
import '../../../../shared/widgets/thread_message.dart';
import '../../data/discussion_providers.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../../user_profile/user_profile_router.dart';
import '../../../vote/presentation/widgets/vote_buttons.dart';
import '../../domain/discussion_models.dart';
import '../providers/discussion_list_providers.dart';
import '../widgets/discussion_image_thumb.dart';
import '../widgets/discussion_lemma_actions.dart';
import '../widgets/discussion_replies_sheet.dart';
import '../widgets/discussion_reply_audio_player.dart';
import '../../../../shared/entity_comments/entity_comments_section.dart'
    show CommentEntryBar;
import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';

/// Detail diskusi + thread balasan.
class DiscussionDetailPage extends ConsumerStatefulWidget {
  const DiscussionDetailPage({super.key, required this.id});

  final String id;

  @override
  ConsumerState<DiscussionDetailPage> createState() =>
      _DiscussionDetailPageState();
}

class _DiscussionDetailPageState extends ConsumerState<DiscussionDetailPage>
    with DiscussionLemmaActions<DiscussionDetailPage> {
  @override
  String get discussionId => widget.id;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() {
      if (!mounted) return;
      unawaited(
        AnalyticsService.instance.logDiscussionView(discussionId: widget.id),
      );
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  bool _isAuth() => ref.read(authStatusProvider).value?.isAuth ?? false;

  void _promptLogin({String? message}) {
    final l10n = AppLocalizations.of(context);
    showFToast(
      context: context,
      title: Text(message ?? l10n.discussionLoginToReply),
      variant: FToastVariant.primary,
    );
    context.push('/login');
  }

  /// Media OP (link / foto / audio) - pola Column sama `_commentMedia`.
  Widget? _opMedia(DiscussionItem item) {
    final parts = <Widget>[];
    final link = item.linkUrl?.trim();
    if (link != null && link.isNotEmpty) {
      parts.add(
        Align(
          alignment: Alignment.centerLeft,
          child: FButton(
            variant: FButtonVariant.outline,
            onPress: () async {
              final uri = Uri.tryParse(link);
              if (uri == null) return;
              await launchExternalUrl(uri);
            },
            prefix: const Icon(FLucideIcons.externalLink, size: 14),
            child: Text(link, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ),
      );
    }
    if (item.images.isNotEmpty) {
      parts.add(_ImageRow(images: item.images));
    }
    if (item.hasAudio) {
      parts.add(
        DiscussionReplyAudioPlayer(
          url: item.audioUrl!,
          durationMs: item.audioDurationMs,
        ),
      );
    }
    if (parts.isEmpty) return null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < parts.length; i++) ...[
          if (i > 0) const Gap(6),
          parts[i],
        ],
      ],
    );
  }

  Future<void> _toggleHelpVote(int value) async {
    if (!_isAuth()) {
      _promptLogin(message: AppLocalizations.of(context).discussionLoginToVote);
      return;
    }
    final failure = await ref
        .read(discussionDetailProvider(widget.id).notifier)
        .toggleHelpVote(value);
    if (!mounted || failure == null) return;
    showFToast(
      context: context,
      title: Text(failure.message),
      variant: FToastVariant.destructive,
    );
  }

  Future<void> _editOpening(DiscussionItem item) async {
    final l10n = AppLocalizations.of(context);
    final saved = await showThreadTextEditSheet(
      context,
      title: l10n.discussionEditTitle,
      initialBody: item.body?.trim() ?? '',
      saveLabel: l10n.discussionEditSave,
      onSave: (body) async {
        if (body.isEmpty) return l10n.discussionEditEmpty;
        final failure = await ref
            .read(discussionDetailProvider(widget.id).notifier)
            .updateDiscussion(body: body, linkUrl: item.linkUrl);
        return failure?.message;
      },
    );
    if (!mounted || saved == null) return;
    showFToast(
      context: context,
      title: Text(l10n.discussionEditPublished),
      variant: FToastVariant.primary,
    );
  }

  Future<void> _showOpeningEditHistory(DiscussionItem item) async {
    final l10n = AppLocalizations.of(context);
    final result = await ref
        .read(discussionRepositoryProvider)
        .discussionEditHistory(item.id);
    if (!mounted) return;
    result.match(
      (failure) => showAppErrorSheet(context, message: failure.message),
      (history) => showThreadTextEditHistorySheet(
        context,
        title: l10n.discussionEditHistoryTitle,
        history: ThreadTextEditHistory(
          currentBody: history.currentBody,
          currentUpdatedAt: history.currentUpdatedAt,
          revisions: [
            for (final r in history.revisions)
              ThreadTextEditRevision(body: r.body, createdAt: r.createdAt),
          ],
        ),
      ),
    );
  }

  Future<void> _withdrawOpening(DiscussionItem item) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      barrierColor: Colors.black54,
      builder: (sheetContext) => Padding(
        padding: MediaQuery.of(sheetContext).viewInsets,
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FTileGroup(
                children: [
                  FTile(
                    title: Text(l10n.discussionWithdrawTitle),
                    subtitle: Text(l10n.discussionWithdrawBody),
                  ),
                  FTile(
                    title: const Text(''),
                    suffix: FButton(
                      variant: FButtonVariant.destructive,
                      onPress: () => Navigator.of(sheetContext).pop(true),
                      child: Text(l10n.discussionWithdrawConfirm),
                    ),
                  ),
                  FTile(
                    title: const Text(''),
                    suffix: FButton(
                      onPress: () => Navigator.of(sheetContext).pop(false),
                      child: Text(l10n.commonCancel),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (confirmed != true || !mounted) return;

    final failure = await ref
        .read(discussionDetailProvider(widget.id).notifier)
        .deleteDiscussion();
    if (!mounted) return;
    if (failure != null) {
      showFToast(
        context: context,
        title: Text(failure.message),
        variant: FToastVariant.destructive,
      );
      return;
    }
    showFToast(
      context: context,
      title: Text(l10n.discussionWithdrawn),
      variant: FToastVariant.primary,
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final auth = ref.watch(authStatusProvider).value;
    final isAuth = auth?.isAuth ?? false;
    final async = ref.watch(discussionDetailProvider(widget.id));
    // Balasan sudah disaring server per viewer; muat ulang setelah blokir.
    ref.listen(blockedUserIdsProvider, (prev, next) {
      if ((prev?.hasValue ?? false) && !next.isLoading && next.hasValue) {
        ref.invalidate(discussionDetailProvider(widget.id));
      }
    });

    final openItem = async.value?.item;

    return FScaffold(
      childPad: true,
      // Bar punya border atas sendiri - jangan dobel dengan footerDecoration.
      scaffoldStyle: .delta(footerDecoration: .value(const BoxDecoration())),
      footer: openItem != null && openItem.isPublished
          ? CommentEntryBar(
              label:
                  '${l10n.discussionRepliesLabel} (${openItem.orderedReplies.length})',
              onTap: () =>
                  showDiscussionRepliesSheet(context, discussionId: widget.id),
            )
          : null,
      header: FHeader.nested(
        title: async.maybeWhen(
          data: (state) => Text(
            state.item.body?.trim() ??
                AppLocalizations.of(context).discussionHelpDetailTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          orElse: () =>
              Text(AppLocalizations.of(context).discussionHelpDetailTitle),
        ),
        prefixes: [FHeaderAction.back(onPress: () => context.pop())],
      ),
      child: async.when(
        loading: () => const _DetailSkeleton(),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  FLucideIcons.circleAlert,
                  size: 40,
                  color: theme.colors.mutedForeground,
                ),
                const Gap(10),
                Text(
                  error is DiscussionFailure
                      ? error.message
                      : AppLocalizations.of(context).discussionDetailLoadFailed,
                  textAlign: TextAlign.center,
                  style: theme.typography.body.sm.copyWith(
                    color: theme.colors.mutedForeground,
                  ),
                ),
                const Gap(16),
                FButton(
                  variant: FButtonVariant.outline,
                  onPress: () =>
                      ref.invalidate(discussionDetailProvider(widget.id)),
                  child: Text(AppLocalizations.of(context).discussionRetry),
                ),
              ],
            ),
          ),
        ),
        data: (state) {
          final item = state.item;
          final canReply = item.isPublished;

          return Column(
            children: [
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(discussionDetailProvider(widget.id));
                    await ref.read(discussionDetailProvider(widget.id).future);
                  },
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(0, 8, 0, 16),
                    children: [
                      // OP = pola ThreadMessageRow sama komentar/balasan (#207).
                      ThreadMessageRow(
                        username: item.username,
                        displayName: item.displayName,
                        avatarUrl: item.avatarUrl,
                        isVerifier: item.isVerifier,
                        body: item.body?.trim() ?? '',
                        bodyWidget: lemmaBodyWidget(
                          bodyStyle: theme.typography.body.sm.copyWith(
                            height: 1.35,
                          ),
                          rawBody: item.body,
                          links: item.lemmaLinks
                              .where((l) => l.replyId == null)
                              .toList(),
                          enableTap: item.isPublished,
                          isOwner: item.isOwner(auth?.userId),
                          isVerifier: isDiscussionVerifierRole(auth?.role),
                          isAuth: isAuth,
                          replyId: null,
                          onMentionTap: (mentionedUsername) =>
                              UserProfileRouter.open(
                                context,
                                mentionedUsername,
                              ),
                        ),
                        dateLabel: formatRelativeCompact(
                          DateTime.tryParse(item.createdAt),
                        ),
                        metaParts: [
                          if (!item.isPublished) item.statusLabelOf(l10n),
                        ],
                        media: _opMedia(item),
                        isEdited: item.isEdited,
                        editedLabel: l10n.commentEdited,
                        onShowEditHistory: item.isEdited && item.isPublished
                            ? () => _showOpeningEditHistory(item)
                            : null,
                        onEdit: item.isPublished && item.isOwner(auth?.userId)
                            ? () => _editOpening(item)
                            : null,
                        onDelete: item.isPublished && item.isOwner(auth?.userId)
                            ? () => _withdrawOpening(item)
                            : null,
                        onReport:
                            item.isPublished && !item.isOwner(auth?.userId)
                            ? () => reportContentFromUi(
                                context,
                                ref,
                                targetType: ContentReportTargetType.discussion,
                                targetId: item.id,
                              )
                            : null,
                        onBlockAuthor:
                            item.isPublished &&
                                !item.isOwner(auth?.userId) &&
                                item.userId.isNotEmpty
                            ? () => blockUserFromUi(
                                context,
                                ref,
                                userId: item.userId,
                                username: item.username,
                                displayName: item.displayName,
                              )
                            : null,
                        onUsernameTap: isLinkablePublicUsername(item.username)
                            ? () => UserProfileRouter.open(
                                context,
                                item.username!,
                              )
                            : null,
                        onMentionTap: (mentionedUsername) =>
                            UserProfileRouter.open(context, mentionedUsername),
                        onReply: item.isPublished && canReply
                            ? () => showDiscussionRepliesSheet(
                                context,
                                discussionId: widget.id,
                                replyTo: (
                                  username: item.username,
                                  body: item.body,
                                ),
                              )
                            : null,
                        footer: item.isPublished
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  VoteButtons(
                                    upvotes: item.upvotes,
                                    downvotes: 0,
                                    myVote: item.myVote,
                                    onVote: _toggleHelpVote,
                                    compact: true,
                                    upvoteOnly: true,
                                    target: item.voteTarget,
                                  ),
                                  const Gap(6),
                                  Text(
                                    l10n.discussionAlsoCurious,
                                    style: theme.typography.body.sm.copyWith(
                                      color: theme.colors.mutedForeground,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              )
                            : null,
                      ),
                      if (item.status == 'rejected' &&
                          (item.rejectionNote?.trim().isNotEmpty ?? false)) ...[
                        const Gap(12),
                        FAlert(
                          variant: FAlertVariant.destructive,
                          title: Text(item.rejectionNote!.trim()),
                        ),
                      ],
                      if (!canReply) ...[
                        const Gap(16),
                        Text(
                          item.status == 'pending_review'
                              ? l10n.discussionRepliesPendingLocked
                              : l10n.discussionRepliesUnavailable,
                          style: theme.typography.body.sm.copyWith(
                            color: theme.colors.mutedForeground,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ImageRow extends StatefulWidget {
  const _ImageRow({required this.images});

  final List<DiscussionImage> images;

  @override
  State<_ImageRow> createState() => _ImageRowState();
}

class _ImageRowState extends State<_ImageRow> {
  static const _maxPages = 10;

  var _violenceRevealed = false;
  var _page = 0;

  List<DiscussionImage> get _pages =>
      widget.images.take(_maxPages).toList(growable: false);

  List<String> get _previewUrls => [
    for (final u in _pages)
      if (u.displaySource != null)
        displayImageUrl(u.displaySource!, width: 1200) ?? u.displaySource!,
  ];

  void _openPreview(int index) {
    final pages = _pages;
    if (index < 0 || index >= pages.length) return;
    final img = pages[index];
    if (img.hasViolenceWarning && !_violenceRevealed) {
      setState(() => _violenceRevealed = true);
      return;
    }
    final urls = _previewUrls;
    if (urls.isEmpty) return;
    showImagePreview(
      context,
      urls: urls,
      initialIndex: index.clamp(0, urls.length - 1),
    );
  }

  Widget _photoPage(DiscussionImage img, int index) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _openPreview(index),
      child: SizedBox.expand(
        child: DiscussionImageThumb(
          image: img,
          revealed: _violenceRevealed,
          fit: BoxFit.cover,
          onRequestReveal: () => setState(() => _violenceRevealed = true),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final pages = _pages;
    if (pages.isEmpty) return const SizedBox.shrink();

    final multi = pages.length > 1;
    final screenW = MediaQuery.sizeOf(context).width;

    // Bleed ke lebar layar (keluar dari padding FScaffold childPad).
    return LayoutBuilder(
      builder: (context, constraints) {
        final bleed = ((screenW - constraints.maxWidth) / 2).clamp(0.0, 48.0);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Transform.translate(
              offset: Offset(-bleed, 0),
              child: SizedBox(
                width: screenW,
                child: AspectRatio(
                  aspectRatio: 4 / 3,
                  child: ClipRect(
                    child: multi
                        ? PageView.builder(
                            itemCount: pages.length,
                            onPageChanged: (i) => setState(() => _page = i),
                            itemBuilder: (context, i) =>
                                _photoPage(pages[i], i),
                          )
                        : _photoPage(pages.first, 0),
                  ),
                ),
              ),
            ),
            const Gap(8),
            Text(
              multi
                  ? AppLocalizations.of(context).discussionPhotoTapHintMany
                  : AppLocalizations.of(context).discussionPhotoTapHintOne,
              textAlign: TextAlign.center,
              style: theme.typography.body.xs.copyWith(
                color: theme.colors.mutedForeground,
                height: 1.3,
              ),
            ),
            if (multi) ...[
              const Gap(8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < pages.length; i++)
                    Container(
                      width: 6,
                      height: 6,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i == _page
                            ? theme.colors.primary
                            : theme.colors.mutedForeground.withValues(
                                alpha: 0.35,
                              ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}

class _DetailSkeleton extends StatelessWidget {
  const _DetailSkeleton();

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: const [
          Bone.text(words: 3),
          Gap(12),
          Bone.multiText(lines: 3),
          Gap(12),
          AspectRatio(aspectRatio: 4 / 3, child: Bone()),
          Gap(8),
          Bone.text(words: 4),
          Gap(20),
          Bone.text(words: 2),
          Gap(8),
          Bone.multiText(lines: 2),
        ],
      ),
    );
  }
}
