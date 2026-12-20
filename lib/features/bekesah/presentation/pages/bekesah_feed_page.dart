import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../core/widgets/header_action_icon.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../bekesah_router.dart';
import '../../domain/bekesah_models.dart';
import '../providers/bekesah_feed_provider.dart';
import '../widgets/bekesah_card.dart';

class BekesahFeedPage extends ConsumerStatefulWidget {
  const BekesahFeedPage({super.key});

  @override
  ConsumerState<BekesahFeedPage> createState() => _BekesahFeedPageState();
}

class _BekesahFeedPageState extends ConsumerState<BekesahFeedPage> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    unawaited(AnalyticsService.instance.logBekesahOpen());
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() => _maybeLoadMore();

  void _maybeLoadMore() {
    if (!_scroll.hasClients) return;
    final pos = _scroll.position;
    if (pos.maxScrollExtent - pos.pixels < 200) {
      ref.read(bekesahFeedProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(bekesahFeedProvider);

    ref.listen(bekesahFeedProvider.select((s) => s.value?.loadMoreError), (
      _,
      next,
    ) {
      if (next == null || !context.mounted) return;
      showAppErrorSheet(context, message: next).whenComplete(() {
        if (context.mounted) {
          ref.read(bekesahFeedProvider.notifier).clearLoadMoreError();
        }
      });
    });

    return FScaffold(
      header: FHeader.nested(
        title: Text(l10n.bekesahTitle),
        prefixes: [
          FHeaderAction.back(
            onPress: () => context.canPop() ? context.pop() : context.go('/'),
          ),
        ],
        suffixes: [
          FHeaderAction(
            icon: const Icon(FLucideIcons.penLine, size: kHeaderActionIconSize),
            semanticsLabel: l10n.bekesahComposeTitle,
            onPress: () => context.push(BekesahRouter.compose.path),
          ),
        ],
      ),
      child: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(bekesahFeedProvider);
          try {
            await ref.read(bekesahFeedProvider.future);
          } catch (_) {
            // Error tampil di body.
          }
        },
        child: async.when(
          skipLoadingOnReload: true,
          skipLoadingOnRefresh: true,
          loading: () => const Center(child: FCircularProgress()),
          error: (error, _) => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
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
                onPress: () => ref.invalidate(bekesahFeedProvider),
                child: Text(l10n.bekesahRetry),
              ),
            ],
          ),
          data: (feed) {
            if (feed.hasMore && !feed.isLoadingMore) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) _maybeLoadMore();
              });
            }
            if (feed.items.isEmpty) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(12, 32, 12, 24),
                children: [
                  Text(
                    l10n.bekesahEmptyFollowing,
                    textAlign: TextAlign.center,
                    style: context.theme.typography.body.sm.copyWith(
                      color: context.theme.colors.mutedForeground,
                    ),
                  ),
                ],
              );
            }
            return ListView.builder(
              controller: _scroll,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.only(
                bottom: MediaQuery.paddingOf(context).bottom + 8,
              ),
              itemCount: feed.items.length + (feed.isLoadingMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index >= feed.items.length) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Center(child: FCircularProgress(size: .sm)),
                  );
                }
                final card = feed.items[index];
                return BekesahCardTile(
                  card: card,
                  onTap: () => context.push(BekesahRouter.detailPath(card.id)),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
