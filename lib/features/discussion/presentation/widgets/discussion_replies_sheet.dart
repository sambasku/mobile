import 'dart:async';

import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../core/utils/format_datetime.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/entity_comments/comments_sheet_scroll.dart';
import '../../../../shared/entity_comments/entity_comments_section.dart';
import '../../../../shared/report/content_report_api.dart';
import '../../../../shared/report/content_report_sheet.dart';
import '../../../../shared/report/user_block_sheet.dart';
import '../../../../shared/stickers/sticker_providers.dart';
import '../../../../shared/stickers/sticker_sheet.dart';
import '../../../../shared/stickers/sticker_view.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../../shared/utils/public_account_name.dart';
import '../../../../shared/utils/thread_reply_draft.dart';
import '../../../../shared/widgets/slide_fade_in.dart';
import '../../../../shared/widgets/thread_edit_sheets.dart';
import '../../../../shared/widgets/thread_message.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../../comment/presentation/providers/mention_suggest_providers.dart';
import '../../../comment/presentation/widgets/mention_suggest_overlay.dart';
import '../../../user_profile/user_profile_router.dart';
import '../../../vote/presentation/widgets/vote_buttons.dart';
import '../../data/discussion_providers.dart';
import '../../domain/discussion_models.dart';
import '../providers/discussion_list_providers.dart';
import 'discussion_lemma_actions.dart';
import 'discussion_reply_audio_player.dart';
import 'record_discussion_reply_sheet.dart';

/// Reply pertama yang langsung dikutip di composer (mis. dari tombol balas OP).
typedef DiscussionReplyTarget = ({String? username, String? body});

/// Sheet balasan diskusi - gaya sama dengan sheet komentar halaman lain
/// ([showCommentsSheet]); data tetap dari `discussion_replies`.
Future<void> showDiscussionRepliesSheet(
  BuildContext context, {
  required String discussionId,
  DiscussionReplyTarget? replyTo,
}) {
  unawaited(
    AnalyticsService.instance.logDiscussionRepliesOpen(
      discussionId: discussionId,
    ),
  );
  return showCommentsSheet(
    context,
    builder: (_, scrollController) => DiscussionRepliesSheet(
      discussionId: discussionId,
      replyTo: replyTo,
      scrollController: scrollController,
    ),
  );
}

class DiscussionRepliesSheet extends ConsumerStatefulWidget {
  const DiscussionRepliesSheet({
    super.key,
    required this.discussionId,
    this.replyTo,
    this.scrollController,
  });

  final String discussionId;
  final DiscussionReplyTarget? replyTo;

  /// Dari [DraggableScrollableSheet] supaya swipe-turun di isi menutup sheet.
  final ScrollController? scrollController;

  @override
  ConsumerState<DiscussionRepliesSheet> createState() =>
      _DiscussionRepliesSheetState();
}

class _DiscussionRepliesSheetState extends ConsumerState<DiscussionRepliesSheet>
    with DiscussionLemmaActions<DiscussionRepliesSheet> {
  late final TextEditingController _replyCtrl;
  final _composerFocus = FocusNode();
  ThreadReplyDraft? _replyDraft;
  String? _replyChipHandle;
  String? _stagingStickerId;
  bool _repliesHydrated = false;
  final Set<String> _seenReplyIds = <String>{};
  final Set<String> _justAddedReplyIds = <String>{};

  @override
  String get discussionId => widget.discussionId;

  void _syncSeenReplies(List<DiscussionReply> replies) {
    if (!_repliesHydrated) {
      for (final r in replies) {
        _seenReplyIds.add(r.id);
      }
      _repliesHydrated = true;
      return;
    }
    for (final r in replies) {
      if (_seenReplyIds.add(r.id)) {
        _justAddedReplyIds.add(r.id);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _replyCtrl = TextEditingController();
    _replyCtrl.addListener(_onReplyChanged);
    final target = widget.replyTo;
    if (target != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // Tunggu animasi sheet (~300ms) supaya fokus tidak hilang.
        Future<void>.delayed(const Duration(milliseconds: 320), () {
          if (!mounted) return;
          _startReply(username: target.username, body: target.body);
        });
      });
    }
  }

  @override
  void dispose() {
    _replyCtrl.removeListener(_onReplyChanged);
    _replyCtrl.dispose();
    _composerFocus.dispose();
    super.dispose();
  }

  void _startReply({required String? username, required String? body}) {
    if (!_isAuth()) {
      _promptLogin();
      return;
    }
    final auth = ref.read(authStatusProvider).value;
    final draft = buildThreadReplyDraft(
      username: username,
      body: body,
      currentUsername: auth?.username,
    );
    final chipHandle = isLinkablePublicUsername(username) ? username : null;
    setState(() {
      _replyDraft = draft;
      _replyChipHandle = chipHandle;
    });
    _replyCtrl
      ..text = draft.text
      ..selection = TextSelection.collapsed(offset: draft.cursor);
    _composerFocus.requestFocus();
  }

  void _dismissReply({bool clearComposerPrefix = true}) {
    final draft = _replyDraft;
    if (draft != null && clearComposerPrefix) {
      final rest = stripLeadingReplyDraft(_replyCtrl.text, draft.prefix);
      _replyCtrl
        ..text = rest
        ..selection = TextSelection.collapsed(offset: rest.length);
    }
    if (_replyDraft != null || _replyChipHandle != null) {
      setState(() {
        _replyDraft = null;
        _replyChipHandle = null;
      });
    }
  }

  void _onReplyChanged() {
    ref
        .read(mentionSuggestControllerProvider.notifier)
        .onTextChanged(_replyCtrl.text, _replyCtrl.selection.baseOffset);
  }

  Widget _buildReplyMentionSuggest(BuildContext context) {
    return MentionSuggestOverlay(
      controller: _replyCtrl,
      onSelect: (username) {
        insertIntoComposer(_replyCtrl, username);
      },
    );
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

  Future<void> _toggleVote(DiscussionReply reply, int value) async {
    if (!_isAuth()) {
      _promptLogin(message: AppLocalizations.of(context).discussionLoginToVote);
      return;
    }
    final failure = await ref
        .read(discussionDetailProvider(widget.discussionId).notifier)
        .toggleVote(reply, value);
    if (!mounted || failure == null) return;
    showFToast(
      context: context,
      title: Text(failure.message),
      variant: FToastVariant.destructive,
    );
  }

  void _clearStagingSticker() {
    setState(() => _stagingStickerId = null);
  }

  Future<void> _pickReplySticker() async {
    if (!_isAuth()) {
      _promptLogin();
      return;
    }
    final stickerId = await showCatalogStickerSheet(context);
    if (!mounted || stickerId == null) return;
    setState(() => _stagingStickerId = stickerId);
  }

  Widget? _buildStickerPreview(BuildContext context) {
    final stickerId = _stagingStickerId;
    if (stickerId == null) return null;
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final sticker = ref.watch(stickerLookupProvider(stickerId)).asData?.value;
    return Row(
      children: [
        StickerIdView(stickerId: stickerId, sticker: sticker, size: 56),
        const Gap(8),
        Expanded(
          child: Text(
            l10n.commentAddSticker,
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
        ),
        FButton.icon(
          variant: FButtonVariant.ghost,
          onPress: _clearStagingSticker,
          child: Icon(
            FLucideIcons.x,
            size: 16,
            color: theme.colors.destructive,
            semanticLabel: l10n.commentRemoveSticker,
          ),
        ),
      ],
    );
  }

  Widget? _replyMedia(DiscussionReply reply) {
    if (!reply.isPublished) return null;
    final parts = <Widget>[];
    if (reply.hasAudio) {
      parts.add(
        DiscussionReplyAudioPlayer(
          url: reply.audioUrl!,
          durationMs: reply.audioDurationMs,
        ),
      );
    }
    if (reply.hasSticker) {
      final sticker = ref
          .watch(stickerLookupProvider(reply.stickerId!))
          .asData
          ?.value;
      parts.add(
        Align(
          alignment: Alignment.centerLeft,
          child: StickerIdView(
            stickerId: reply.stickerId!,
            sticker: sticker,
            size: 96,
          ),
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

  Future<void> _sendReply() async {
    if (!_isAuth()) {
      _promptLogin();
      return;
    }
    final stickerId = _stagingStickerId;
    final failure = await ref
        .read(discussionDetailProvider(widget.discussionId).notifier)
        .createReply(_replyCtrl.text, stickerId: stickerId);
    if (!mounted) return;
    if (failure == null) {
      _replyCtrl.clear();
      _clearStagingSticker();
      _dismissReply(clearComposerPrefix: false);
      showFToast(
        context: context,
        title: Text(AppLocalizations.of(context).discussionReplySent),
        variant: FToastVariant.primary,
      );
      return;
    }
    if (failure.errorCode == 'RATE_LIMITED') {
      showFToast(context: context, title: Text(failure.message));
      return;
    }
    await showAppErrorSheet(context, message: failure.message);
  }

  Future<void> _recordAudioReply() async {
    if (!_isAuth()) {
      _promptLogin();
      return;
    }
    _clearStagingSticker();
    final caption = _replyCtrl.text.trim();
    await showRecordDiscussionReplySheet(
      context,
      onSubmit: ({required audioFile, required durationMs}) async {
        final failure = await ref
            .read(discussionDetailProvider(widget.discussionId).notifier)
            .createReplyAudio(
              audioFile: audioFile,
              durationMs: durationMs,
              body: caption.isEmpty ? null : caption,
            );
        if (failure == null) {
          if (mounted) {
            _replyCtrl.clear();
            _dismissReply(clearComposerPrefix: false);
          }
          return null;
        }
        return failure.message;
      },
    );
  }

  Future<void> _editReply(DiscussionReply reply) async {
    final l10n = AppLocalizations.of(context);
    final saved = await showThreadTextEditSheet(
      context,
      title: l10n.discussionReplyEditTitle,
      initialBody: reply.body?.trim() ?? '',
      saveLabel: l10n.discussionReplyEditSave,
      onSave: (body) async {
        if (body.isEmpty) return l10n.discussionReplyEditEmpty;
        final failure = await ref
            .read(discussionDetailProvider(widget.discussionId).notifier)
            .updateReply(reply, body);
        return failure?.message;
      },
    );
    if (!mounted || saved == null) return;
    showFToast(
      context: context,
      title: Text(l10n.discussionReplyEditSuccess),
      variant: FToastVariant.primary,
    );
  }

  Future<void> _showReplyEditHistory(DiscussionReply reply) async {
    final l10n = AppLocalizations.of(context);
    final result = await ref
        .read(discussionRepositoryProvider)
        .replyEditHistory(reply.id);
    if (!mounted) return;
    result.match(
      (failure) => showAppErrorSheet(context, message: failure.message),
      (history) => showThreadTextEditHistorySheet(
        context,
        title: l10n.discussionReplyEditHistoryTitle,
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

  Future<void> _deleteReply(DiscussionReply reply) async {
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
                    title: Text(l10n.discussionReplyDeleteTitle),
                    subtitle: Text(l10n.discussionReplyDeleteBody),
                  ),
                  FTile(
                    title: const Text(''),
                    suffix: FButton(
                      variant: FButtonVariant.destructive,
                      onPress: () => Navigator.of(sheetContext).pop(true),
                      child: Text(l10n.commonDelete),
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
        .read(discussionDetailProvider(widget.discussionId).notifier)
        .deleteReply(reply);
    if (!mounted) return;
    showFToast(
      context: context,
      title: Text(
        failure == null
            ? AppLocalizations.of(context).discussionReplyDeleted
            : failure.message,
      ),
      variant: failure == null
          ? FToastVariant.primary
          : FToastVariant.destructive,
    );
  }

  Widget _replyRow(
    BuildContext context, {
    required DiscussionItem item,
    required DiscussionReply reply,
    required dynamic auth,
    required bool isAuth,
    required bool canReply,
  }) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    return SlideFadeIn(
      key: ValueKey('discussion-reply-${reply.id}'),
      animate: _justAddedReplyIds.contains(reply.id),
      child: ThreadMessageRow(
        username: reply.username,
        displayName: reply.displayName,
        avatarUrl: reply.avatarUrl,
        isVerifier: reply.isVerifier,
        body: !reply.isPublished
            ? (reply.status == 'taken_down'
                  ? l10n.discussionRepliesRemovedModerator
                  : l10n.discussionRepliesRemovedAuthor)
            : (reply.body?.trim() ?? ''),
        bodyWidget: reply.isPublished
            ? lemmaBodyWidget(
                bodyStyle: theme.typography.body.xs.copyWith(height: 1.35),
                rawBody: reply.body,
                links: item.lemmaLinks
                    .where((l) => l.replyId == reply.id)
                    .toList(),
                enableTap: true,
                isOwner: reply.isOwner(auth?.userId),
                isVerifier: isDiscussionVerifierRole(auth?.role),
                isAuth: isAuth,
                replyId: reply.id,
                onMentionTap: (mentionedUsername) =>
                    UserProfileRouter.open(context, mentionedUsername),
              )
            : null,
        dateLabel: formatRelativeCompact(DateTime.tryParse(reply.createdAt)),
        metaParts: [
          if (reply.isPinned) AppLocalizations.of(context).discussionPinned,
        ],
        isRedacted: !reply.isPublished,
        highlighted: reply.isPinned && reply.isPublished,
        media: _replyMedia(reply),
        isEdited: reply.isEdited,
        editedLabel: l10n.commentEdited,
        onShowEditHistory: reply.isEdited
            ? () => _showReplyEditHistory(reply)
            : null,
        onEdit: reply.isPublished && reply.isOwner(auth?.userId)
            ? () => _editReply(reply)
            : null,
        onDelete: reply.isPublished && reply.isOwner(auth?.userId)
            ? () => _deleteReply(reply)
            : null,
        onReport: reply.isPublished && !reply.isOwner(auth?.userId)
            ? () => reportContentFromUi(
                context,
                ref,
                targetType: ContentReportTargetType.discussion,
                targetId: item.id,
              )
            : null,
        onBlockAuthor:
            reply.isPublished &&
                !reply.isOwner(auth?.userId) &&
                reply.userId.isNotEmpty
            ? () => blockUserFromUi(
                context,
                ref,
                userId: reply.userId,
                username: reply.username,
                displayName: reply.displayName,
              )
            : null,
        onUsernameTap: isLinkablePublicUsername(reply.username)
            ? () => UserProfileRouter.open(context, reply.username!)
            : null,
        onMentionTap: (mentionedUsername) =>
            UserProfileRouter.open(context, mentionedUsername),
        onReply: reply.isPublished && canReply
            ? () => _startReply(username: reply.username, body: reply.body)
            : null,
        footer: reply.isPublished
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  VoteButtons(
                    upvotes: reply.upvotes,
                    downvotes: reply.downvotes,
                    myVote: reply.myVote,
                    onVote: (value) => _toggleVote(reply, value),
                    compact: true,
                    target: reply.voteTarget,
                  ),
                  const Gap(6),
                  Text(
                    AppLocalizations.of(context).discussionHelpfulQuestion,
                    style: theme.typography.body.sm.copyWith(
                      color: theme.colors.mutedForeground,
                      fontSize: 11,
                    ),
                  ),
                ],
              )
            : null,
      ),
    );
  }

  List<Widget> _replyListSlivers({
    required BuildContext context,
    required AppLocalizations l10n,
    required AsyncValue<DiscussionDetailState> async,
    required List<DiscussionReply> replies,
    required bool canReply,
    required bool isAuth,
    required dynamic auth,
  }) {
    final theme = context.theme;
    return async.when(
      loading: () => [
        const SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: FCircularProgress()),
        ),
      ],
      error: (_, _) => [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: Text(l10n.discussionDetailLoadFailed)),
        ),
      ],
      data: (state) {
        final item = state.item;
        if (replies.isEmpty) {
          return [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              sliver: SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    l10n.discussionRepliesEmpty,
                    textAlign: TextAlign.center,
                    style: theme.typography.body.sm.copyWith(
                      color: theme.colors.mutedForeground,
                    ),
                  ),
                ),
              ),
            ),
          ];
        }
        _syncSeenReplies(replies);
        return [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => _replyRow(
                  context,
                  item: item,
                  reply: replies[index],
                  auth: auth,
                  isAuth: isAuth,
                  canReply: canReply,
                ),
                childCount: replies.length,
              ),
            ),
          ),
        ];
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final auth = ref.watch(authStatusProvider).value;
    final isAuth = auth?.isAuth ?? false;
    final async = ref.watch(discussionDetailProvider(widget.discussionId));
    final data = async.value;
    final item = data?.item;
    final replies = item?.orderedReplies ?? const <DiscussionReply>[];
    final canReply = item?.isPublished ?? false;
    final headerTitle = '${l10n.discussionRepliesLabel} (${replies.length})';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: CustomScrollView(
            controller: widget.scrollController,
            physics: commentsSheetScrollPhysicsFor(widget.scrollController),
            slivers: [
              SliverPersistentHeader(
                pinned: true,
                delegate: CommentsSheetPinnedHeaderDelegate(
                  title: headerTitle,
                  backgroundColor: theme.colors.background,
                ),
              ),
              ..._replyListSlivers(
                context: context,
                l10n: l10n,
                async: async,
                replies: replies,
                canReply: canReply,
                isAuth: isAuth,
                auth: auth,
              ),
            ],
          ),
        ),
        if (canReply)
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: !isAuth
                  ? ThreadLoginPrompt(
                      message: l10n.discussionReplyLoginCta,
                      onLogin: _promptLogin,
                    )
                  : ThreadComposer(
                      controller: _replyCtrl,
                      focusNode: _composerFocus,
                      isSubmitting: data?.isSubmittingReply ?? false,
                      onSubmit: _sendReply,
                      onRecordAudio: _recordAudioReply,
                      onPickSticker: _pickReplySticker,
                      attachmentPreview: _buildStickerPreview(context),
                      hint: l10n.discussionReplyHint,
                      replyBanner: _replyDraft == null
                          ? null
                          : ThreadReplyBanner(
                              title: _replyChipHandle != null
                                  ? l10n.threadReplyingTo(_replyChipHandle!)
                                  : l10n.threadReply,
                              subtitle: _replyDraft!.quotePreview,
                              onDismiss: _dismissReply,
                            ),
                      suggestBuilder: _buildReplyMentionSuggest,
                    ),
            ),
          ),
      ],
    );
  }
}
