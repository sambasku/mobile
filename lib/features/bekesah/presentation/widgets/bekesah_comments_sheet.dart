import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../core/utils/format_datetime.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/entity_comments/comments_sheet_scroll.dart';
import '../../../../shared/entity_comments/entity_comments_section.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../../shared/utils/public_account_name.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../../user_profile/user_profile_router.dart';
import '../../data/bekesah_providers.dart';
import '../../domain/bekesah_models.dart';
import 'bekesah_reactions_bar.dart';

/// Sheet komentar 1 tingkat. Bukan [EntityCommentsSection]: API Bekesah
/// menolak balasan, stiker, dan foto, dan reaksi komentar punya path sendiri.
Future<void> showBekesahCommentsSheet(
  BuildContext context, {
  required String bekesahId,
}) {
  return showCommentsSheet(
    context,
    builder: (_, scrollController) => BekesahCommentsSheet(
      bekesahId: bekesahId,
      scrollController: scrollController,
    ),
  );
}

class BekesahCommentsSheet extends ConsumerStatefulWidget {
  const BekesahCommentsSheet({
    super.key,
    required this.bekesahId,
    required this.scrollController,
  });

  final String bekesahId;
  final ScrollController scrollController;

  @override
  ConsumerState<BekesahCommentsSheet> createState() =>
      _BekesahCommentsSheetState();
}

class _BekesahCommentsSheetState extends ConsumerState<BekesahCommentsSheet> {
  final _body = TextEditingController();
  var _loading = true;
  var _loadingMore = false;
  var _sending = false;
  String? _loadError;
  String? _cursor;
  var _hasMore = false;
  List<BekesahComment> _items = const [];

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _body.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final result = await ref
        .read(bekesahRepositoryProvider)
        .listComments(widget.bekesahId);
    if (!mounted) return;
    result.match(
      (failure) => setState(() {
        _loading = false;
        _loadError = failure.message;
      }),
      (page) => setState(() {
        _loading = false;
        _loadError = null;
        _items = page.items;
        _cursor = page.nextCursor;
        _hasMore = page.hasMore;
      }),
    );
  }

  Future<void> _loadMore() async {
    if (_loadingMore || !_hasMore) return;
    setState(() => _loadingMore = true);
    final result = await ref
        .read(bekesahRepositoryProvider)
        .listComments(widget.bekesahId, cursor: _cursor);
    if (!mounted) return;
    result.match(
      (failure) {
        setState(() => _loadingMore = false);
        showAppErrorSheet(context, message: failure.message);
      },
      (page) => setState(() {
        _loadingMore = false;
        _items = [..._items, ...page.items];
        _cursor = page.nextCursor;
        _hasMore = page.hasMore;
      }),
    );
  }

  Future<void> _send() async {
    if (_sending) return;
    final l10n = AppLocalizations.of(context);
    final text = _body.text.trim();
    if (text.isEmpty) {
      showAppErrorSheet(context, message: l10n.bekesahCommentEmpty);
      return;
    }
    if (text.length > bekesahCommentMax) {
      showAppErrorSheet(context, message: l10n.bekesahCommentTooLong);
      return;
    }
    setState(() => _sending = true);
    final result = await ref
        .read(bekesahRepositoryProvider)
        .createComment(bekesahId: widget.bekesahId, body: text);
    if (!mounted) return;
    setState(() => _sending = false);
    result.match(
      (failure) {
        if (failure.errorCode == 'RATE_LIMITED') {
          showFToast(context: context, title: Text(failure.message));
          return;
        }
        showAppErrorSheet(context, message: failure.message);
      },
      (comment) {
        _body.clear();
        setState(() => _items = [comment, ..._items]);
        unawaited(
          AnalyticsService.instance.logBekesahCommentSubmit(
            bekesahId: widget.bekesahId,
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(BekesahComment comment) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => Padding(
        padding: MediaQuery.viewInsetsOf(sheetContext),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FTileGroup(
              children: [
                FTile(
                  title: Text(l10n.commentDeleteTitle),
                  subtitle: Text(l10n.commentDeleteBody),
                ),
                FTile(
                  title: Text(l10n.commentDeleteConfirm),
                  onPress: () => Navigator.pop(sheetContext, true),
                ),
                FTile(
                  title: Text(l10n.commentDeleteCancel),
                  onPress: () => Navigator.pop(sheetContext, false),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    if (ok != true || !mounted) return;
    final result = await ref
        .read(bekesahRepositoryProvider)
        .deleteComment(bekesahId: widget.bekesahId, commentId: comment.id);
    if (!mounted) return;
    result.match(
      (failure) {
        showAppErrorSheet(context, message: failure.message);
      },
      (_) {
        setState(
          () => _items = _items.where((row) => row.id != comment.id).toList(),
        );
        showFToast(context: context, title: Text(l10n.commentDeleted));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final auth = ref.watch(authStatusProvider).value;
    final isAuth = auth?.isAuth ?? false;
    final myId = auth?.userId;

    final headerTitle = l10n.bekesahCommentsEntry(_items.length);

    return Column(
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
              if (_loading)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: FCircularProgress()),
                )
              else if (_loadError != null)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: FAlert(
                      variant: FAlertVariant.destructive,
                      title: Text(_loadError!),
                    ),
                  ),
                )
              else if (_items.isEmpty)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                  sliver: SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Text(
                        l10n.bekesahCommentsEmpty,
                        textAlign: TextAlign.center,
                        style: theme.typography.body.sm.copyWith(
                          color: theme.colors.mutedForeground,
                        ),
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        if (index < _items.length) {
                          final comment = _items[index];
                          return _CommentTile(
                            comment: comment,
                            bekesahId: widget.bekesahId,
                            mine: myId != null && myId == comment.userId,
                            onDelete: () => _confirmDelete(comment),
                          );
                        }
                        if (!_hasMore) return null;
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: FButton(
                            variant: FButtonVariant.ghost,
                            onPress: _loadingMore ? null : _loadMore,
                            prefix: _loadingMore
                                ? const FCircularProgress(size: .sm)
                                : null,
                            child: Text(
                              _loadingMore
                                  ? l10n.commentLoading
                                  : l10n.commentLoadMore,
                            ),
                          ),
                        );
                      },
                      childCount: _items.length + (_hasMore ? 1 : 0),
                    ),
                  ),
                ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: !isAuth
                ? FButton(
                    onPress: () => context.push('/login'),
                    child: Text(l10n.commentLoginComposerPrompt),
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FTextField(
                        control: FTextFieldControl.managed(controller: _body),
                        enabled: !_sending,
                        hint: l10n.bekesahCommentHint,
                        keyboardType: TextInputType.multiline,
                        textInputAction: TextInputAction.newline,
                        minLines: 1,
                        maxLines: 4,
                        maxLength: bekesahCommentMax,
                      ),
                      const Gap(8),
                      FButton(
                        onPress: _sending ? null : _send,
                        prefix: _sending ? const FCircularProgress() : null,
                        child: Text(
                          _sending
                              ? l10n.bekesahSending
                              : l10n.bekesahComposeCta,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}

class _CommentTile extends StatelessWidget {
  const _CommentTile({
    required this.comment,
    required this.bekesahId,
    required this.mine,
    required this.onDelete,
  });

  final BekesahComment comment;
  final String bekesahId;
  final bool mine;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);
    final name = displayPublicAccountLabel(
      displayName: comment.displayName,
      username: comment.username,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          UserAvatar(
            name: name,
            imageUrl: comment.avatarUrl,
            userId: comment.userId,
            username: comment.username,
            size: 28,
          ),
          const Gap(8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: FTappable(
                        onPress: isLinkablePublicUsername(comment.username)
                            ? () => UserProfileRouter.open(
                                context,
                                comment.username,
                                displayName: comment.displayName,
                              )
                            : null,
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.typography.body.sm.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const Gap(6),
                    Text(
                      formatRelativeCompact(comment.createdAt),
                      style: theme.typography.body.xs.copyWith(
                        color: theme.colors.mutedForeground,
                      ),
                    ),
                    if (mine) ...[
                      const Gap(4),
                      FTappable(
                        onPress: onDelete,
                        child: Semantics(
                          button: true,
                          label: l10n.commentDeleteTitle,
                          child: Icon(
                            FLucideIcons.trash,
                            size: 16,
                            color: theme.colors.mutedForeground,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                BekesahReactionsBar(
                  bekesahId: bekesahId,
                  commentId: comment.id,
                  showHint: false,
                  child: Text(comment.body, style: theme.typography.body.sm),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
