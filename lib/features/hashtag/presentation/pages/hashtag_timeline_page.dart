import 'dart:async';

import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../core/utils/format_datetime.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/public_account_name.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../../../user_profile/user_profile_router.dart';
import '../../domain/hashtag_timeline.dart';
import '../hashtag_navigation.dart';
import '../providers/hashtag_providers.dart'
    show HashtagTimelineState, hashtagTimelineProvider;

class HashtagTimelinePage extends ConsumerStatefulWidget {
  const HashtagTimelinePage({super.key, required this.tag});

  final String tag;

  @override
  ConsumerState<HashtagTimelinePage> createState() =>
      _HashtagTimelinePageState();
}

class _HashtagTimelinePageState extends ConsumerState<HashtagTimelinePage> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    Future<void>.microtask(() {
      if (!mounted) return;
      final tag = widget.tag.trim().toLowerCase();
      if (tag.isEmpty) return;
      unawaited(AnalyticsService.instance.logHashtagOpen(tag: tag));
    });
  }

  @override
  void dispose() {
    _scroll
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    final pos = _scroll.position;
    if (pos.pixels < pos.maxScrollExtent - 240) return;
    unawaited(ref.read(hashtagTimelineProvider(widget.tag).notifier).loadMore());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tag = widget.tag.trim().toLowerCase();
    final state = ref.watch(hashtagTimelineProvider(tag));

    return FScaffold(
      header: FHeader.nested(
        title: Text(
          l10n.hashtagTimelineTitle(tag.isEmpty ? '-' : tag),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        prefixes: [
          FHeaderAction.back(
            onPress: () => context.canPop() ? context.pop() : context.go('/'),
          ),
        ],
      ),
      child: _buildBody(context, l10n, tag, state),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AppLocalizations l10n,
    String tag,
    HashtagTimelineState state,
  ) {
    final theme = context.theme;
    if (state.isLoading && !state.hasLoaded) {
      return const Center(child: FCircularProgress());
    }
    if (state.error && state.items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.hashtagTimelineError,
                textAlign: TextAlign.center,
                style: theme.typography.body.sm.copyWith(
                  color: theme.colors.mutedForeground,
                ),
              ),
              const Gap(12),
              FButton(
                onPress: () => unawaited(
                  ref.read(hashtagTimelineProvider(tag).notifier).reload(),
                ),
                child: Text(l10n.hashtagTimelineRetry),
              ),
            ],
          ),
        ),
      );
    }
    if (state.hasLoaded && state.items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            l10n.hashtagTimelineEmpty,
            textAlign: TextAlign.center,
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: () =>
          ref.read(hashtagTimelineProvider(tag).notifier).reload(),
      child: ListView.separated(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
        itemCount: state.items.length + (state.isLoadingMore ? 1 : 0),
        separatorBuilder: (_, _) => const Gap(6),
        itemBuilder: (context, index) {
          if (index >= state.items.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Center(child: FCircularProgress()),
            );
          }
          return _HashtagTimelineTile(item: state.items[index]);
        },
      ),
    );
  }
}

class _HashtagTimelineTile extends StatelessWidget {
  const _HashtagTimelineTile({required this.item});

  final HashtagTimelineItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final path = hashtagSourcePath(kind: item.kind, id: item.id);
    final kindLabel = _kindLabel(l10n, item.kind);
    final when = formatRelativeCompact(item.createdAt);
    final name = displayPublicAccountLabel(
      displayName: item.authorDisplayName,
      username: item.authorUsername,
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: path == null
            ? null
            : () {
                FocusManager.instance.primaryFocus?.unfocus();
                context.push(path);
              },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: item.authorUsername.isEmpty
                    ? null
                    : () => UserProfileRouter.open(
                        context,
                        item.authorUsername,
                      ),
                child: UserAvatar(
                  imageUrl: item.authorAvatarUrl,
                  name: name,
                  size: 36,
                ),
              ),
              const Gap(10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.typography.body.md.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Gap(2),
                    Text(
                      [
                        if (kindLabel.isNotEmpty) kindLabel,
                        if (when.isNotEmpty) when,
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.typography.body.sm.copyWith(
                        color: theme.colors.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
              if (path != null)
                Icon(
                  FLucideIcons.chevronRight,
                  size: 16,
                  color: theme.colors.mutedForeground,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

String _kindLabel(AppLocalizations l10n, String kind) {
  switch (kind) {
    case 'jinye':
      return l10n.hashtagTimelineKindJinye;
    case 'chat':
      return l10n.hashtagTimelineKindChat;
    case 'comment':
      return l10n.hashtagTimelineKindComment;
    case 'pantun':
      return l10n.hashtagTimelineKindPantun;
    case 'pantun_reply':
      return l10n.hashtagTimelineKindPantunReply;
    case 'discussion':
      return l10n.hashtagTimelineKindDiscussion;
    case 'discussion_reply':
      return l10n.hashtagTimelineKindDiscussionReply;
    case 'bekesah':
      return l10n.hashtagTimelineKindBekesah;
    default:
      return kind;
  }
}
