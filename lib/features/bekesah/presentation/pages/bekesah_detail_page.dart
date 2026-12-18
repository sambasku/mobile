import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/models/external_link.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/utils/format_datetime.dart';
import '../../../../core/widgets/header_action_icon.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../../shared/utils/public_account_name.dart';
import '../../../../shared/entity_comments/entity_comments_section.dart';
import '../../../../shared/widgets/markdown/app_markdown_view.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../../user_profile/user_profile_router.dart';
import '../../bekesah_router.dart';
import '../../data/bekesah_providers.dart';
import '../../domain/bekesah_hashtag_linkify.dart';
import '../../domain/bekesah_models.dart';
import '../providers/bekesah_detail_provider.dart';
import '../providers/bekesah_feed_provider.dart';
import '../widgets/bekesah_comments_sheet.dart';
import '../widgets/bekesah_reactions_bar.dart';
import '../widgets/bekesah_repost_button.dart';

class BekesahDetailPage extends ConsumerStatefulWidget {
  const BekesahDetailPage({super.key, required this.id});

  final String id;

  @override
  ConsumerState<BekesahDetailPage> createState() => _BekesahDetailPageState();
}

class _BekesahDetailPageState extends ConsumerState<BekesahDetailPage> {
  var _deleting = false;

  @override
  void initState() {
    super.initState();
    if (widget.id.isNotEmpty) {
      unawaited(AnalyticsService.instance.logBekesahOpen(bekesahId: widget.id));
    }
  }

  Future<void> _confirmDelete(BekesahCard card) async {
    if (_deleting) return;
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
                  title: Text(l10n.bekesahDeleteTitle),
                  subtitle: Text(l10n.bekesahDeleteBody),
                ),
                FTile(
                  prefix: Icon(
                    FLucideIcons.trash,
                    size: 18,
                    color: sheetContext.theme.colors.destructive,
                  ),
                  title: Text(l10n.commonDelete),
                  onPress: () => Navigator.pop(sheetContext, true),
                ),
                FTile(
                  title: Text(l10n.commonCancel),
                  onPress: () => Navigator.pop(sheetContext, false),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _deleting = true);
    final result = await ref.read(bekesahRepositoryProvider).delete(card.id);
    if (!mounted) return;
    setState(() => _deleting = false);
    result.match(
      (failure) {
        if (failure.errorCode == 'RATE_LIMITED') {
          showFToast(context: context, title: Text(failure.message));
          return;
        }
        showAppErrorSheet(context, message: failure.message);
      },
      (_) {
        ref.invalidate(bekesahFeedProvider);
        ref.invalidate(bekesahDetailProvider(card.id));
        showFToast(context: context, title: Text(l10n.bekesahDeleted));
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(BekesahRouter.feed.path);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(bekesahDetailProvider(widget.id));
    final myId = ref.watch(authStatusProvider).value?.userId;
    final card = async.asData?.value;
    final isOwner = card != null && myId != null && myId == card.userId;

    return FScaffold(
      footer: card == null
          ? null
          : CommentEntryBar(
              label: l10n.bekesahCommentsEntry(card.commentCount),
              onTap: () {
                unawaited(
                  showBekesahCommentsSheet(context, bekesahId: card.id).then((
                    _,
                  ) {
                    if (context.mounted) {
                      ref.invalidate(bekesahDetailProvider(card.id));
                    }
                  }),
                );
              },
            ),
      header: FHeader.nested(
        title: Text(l10n.bekesahTitle),
        prefixes: [
          FHeaderAction.back(
            onPress: () => context.canPop() ? context.pop() : context.go('/'),
          ),
        ],
        suffixes: [
          if (isOwner)
            FHeaderAction(
              icon: _deleting
                  ? const FCircularProgress(size: .sm)
                  : const Icon(FLucideIcons.trash, size: kHeaderActionIconSize),
              semanticsLabel: l10n.bekesahDeleteTitle,
              onPress: _deleting ? null : () => _confirmDelete(card),
            ),
        ],
      ),
      child: async.when(
        loading: () => const Center(child: FCircularProgress()),
        error: (error, _) => ListView(
          padding: const EdgeInsets.fromLTRB(12, 24, 12, 24),
          children: [
            FAlert(
              variant: .destructive,
              title: Text(
                error is BekesahFailure
                    ? error.message
                    : l10n.bekesahLoadFailed,
              ),
            ),
            const Gap(12),
            FButton(
              onPress: () => ref.invalidate(bekesahDetailProvider(widget.id)),
              child: Text(l10n.bekesahRetry),
            ),
          ],
        ),
        data: (item) => _BekesahDetailBody(card: item, viewerId: myId),
      ),
    );
  }
}

class _BekesahDetailBody extends StatelessWidget {
  const _BekesahDetailBody({required this.card, required this.viewerId});

  final BekesahCard card;
  final String? viewerId;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);
    final name = displayPublicAccountLabel(
      displayName: card.displayName,
      username: card.username,
    );
    final body = card.bodyMarkdown.trim();
    final location = card.locationLabel;
    final canRepost =
        viewerId != null && viewerId != card.userId && !card.isRepost;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        12,
        8,
        12,
        MediaQuery.paddingOf(context).bottom + 12,
      ),
      children: [
        Row(
          children: [
            UserAvatar(
              name: name,
              imageUrl: card.avatarUrl,
              userId: card.userId,
              username: card.username,
              size: 36,
            ),
            const Gap(8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FTappable(
                    onPress: isLinkablePublicUsername(card.username)
                        ? () => UserProfileRouter.open(
                            context,
                            card.username,
                            displayName: card.displayName,
                          )
                        : null,
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.typography.body.md.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    formatRelativeCompact(card.createdAt),
                    style: theme.typography.body.xs.copyWith(
                      color: theme.colors.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (card.isRepost) ...[
          const Gap(8),
          FTappable(
            onPress: () {
              final originalId = card.repostOfId;
              if (originalId == null || originalId.isEmpty) return;
              context.push(BekesahRouter.detailPath(originalId));
            },
            child: Text(
              l10n.bekesahOpenOriginal,
              style: theme.typography.body.sm.copyWith(
                color: theme.colors.primary,
              ),
            ),
          ),
        ],
        if (body.isNotEmpty) ...[
          const Gap(8),
          BekesahReactionsBar(
            bekesahId: card.id,
            child: AppMarkdownView(
              data: linkifyBekesahHashtags(body),
              onTapLink: (ctx, uri) {
                final tag = bekesahHashtagTagFromUri(uri);
                if (tag != null) {
                  ctx.push('/hashtags/$tag');
                  return;
                }
                openAppMarkdownLink(ctx, uri);
              },
            ),
          ),
        ] else ...[
          const Gap(8),
          BekesahReactionsBar(bekesahId: card.id),
        ],
        if (canRepost) ...[
          const Gap(8),
          Align(
            alignment: Alignment.centerLeft,
            child: BekesahRepostButton(bekesahId: card.id),
          ),
        ],
        if (card.hasLocation) ...[
          const Gap(8),
          FTappable(
            onPress: () {
              final lat = card.lat;
              final lng = card.lng;
              if (lat == null || lng == null) return;
              unawaited(
                launchExternalUrl(
                  Uri.https('www.google.com', '/maps/search/', {
                    'api': '1',
                    'query': '$lat,$lng',
                  }),
                ),
              );
            },
            child: Semantics(
              button: true,
              label: l10n.bekesahOpenMap,
              child: Row(
                children: [
                  Icon(
                    FLucideIcons.mapPin,
                    size: 16,
                    color: theme.colors.mutedForeground,
                  ),
                  const Gap(6),
                  Expanded(
                    child: Text(
                      location ??
                          '${card.lat!.toStringAsFixed(5)}, ${card.lng!.toStringAsFixed(5)}',
                      style: theme.typography.body.sm.copyWith(
                        color: theme.colors.mutedForeground,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
