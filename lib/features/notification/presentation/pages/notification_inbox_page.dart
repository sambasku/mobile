import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/notification_navigation.dart';
import '../../../../core/utils/display_image_url.dart';
import '../../../../core/utils/format_datetime.dart';
import '../../../../core/widgets/image_preview.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/cached_network_image_with_fallback.dart';
import '../../../../shared/widgets/simple_list.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../domain/entities/inbox_notification.dart';
import '../../domain/failures/notification_failure.dart';
import '../../domain/providers/notification_domain_providers.dart';
import '../../notification_router.dart';
import '../notification_labels.dart';
import '../providers/notification_providers.dart';

class NotificationInboxPage extends HookConsumerWidget {
  const NotificationInboxPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    useEffect(() {
      AnalyticsService.instance.log(AnalyticsEvents.inboxOpen);
      return null;
    }, const []);

    final auth = ref.watch(authStatusProvider);
    final isAuth = auth.value?.isAuth == true;
    final unreadCount = isAuth
        ? (ref.watch(unreadNotificationCountControllerProvider).value ?? 0)
        : 0;
    final markingAll = useState(false);
    final canMarkAll = isAuth && unreadCount > 0 && !markingAll.value;
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;

    Future<void> markAllRead() async {
      if (!canMarkAll) return;
      markingAll.value = true;
      final result = await ref.read(markAllNotificationsReadUseCaseProvider)();
      if (!context.mounted) return;
      result.match(
        (failure) {
          markingAll.value = false;
          showFToast(context: context, title: Text(failure.message));
        },
        (_) {
          ref
              .read(notificationInboxListControllerProvider.notifier)
              .markAllLocalRead();
          ref.read(unreadNotificationCountControllerProvider.notifier).clear();
          markingAll.value = false;
        },
      );
    }

    return FScaffold(
      childPad: true,
      header: FHeader.nested(
        title: Text(l10n.notificationTitle),
        prefixes: [FHeaderAction.back(onPress: () => context.pop())],
        suffixes: [
          if (isAuth)
            FHeaderAction(
              icon: markingAll.value
                  ? const FCircularProgress(size: .sm)
                  : Icon(
                      FLucideIcons.broom,
                      color: canMarkAll
                          ? theme.colors.foreground
                          : theme.colors.mutedForeground,
                    ),
              onPress: canMarkAll ? markAllRead : null,
              semanticsLabel: l10n.notificationMarkAllRead,
            ),
        ],
      ),
      child: auth.when(
        loading: () => const Center(child: FCircularProgress()),
        error: (_, _) => const _GuestState(),
        data: (status) =>
            status.isAuth ? const _InboxList() : const _GuestState(),
      ),
    );
  }
}

class _GuestState extends StatelessWidget {
  const _GuestState();

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              FLucideIcons.bell,
              size: 40,
              color: theme.colors.mutedForeground,
            ),
            const Gap(10),
            Text(
              AppLocalizations.of(context).notificationLoginRequired,
              style: theme.typography.body.md.copyWith(fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
            const Gap(16),
            FButton(
              variant: FButtonVariant.outline,
              onPress: () => context.push('/login'),
              child: Text(AppLocalizations.of(context).commonLoginRequiredShort),
            ),
          ],
        ),
      ),
    );
  }
}

class _InboxList extends HookConsumerWidget {
  const _InboxList();

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(notificationInboxListControllerProvider);
    ref.invalidate(unreadNotificationCountControllerProvider);
    await ref.read(notificationInboxListControllerProvider.future);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    useEffect(() {
      unawaited(_refresh(ref));
      return null;
    }, const []);

    final theme = context.theme;
    final async = ref.watch(notificationInboxListControllerProvider);

    if (async.hasError) {
      final error = async.error!;
      return Center(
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
                error is NotificationFailure
                    ? error.message
                    : AppLocalizations.of(context).notificationLoadFailed,
                style: theme.typography.body.sm.copyWith(
                  color: theme.colors.mutedForeground,
                ),
                textAlign: TextAlign.center,
              ),
              const Gap(16),
              FButton(
                variant: FButtonVariant.outline,
                onPress: () =>
                    ref.invalidate(notificationInboxListControllerProvider),
                child: Text(AppLocalizations.of(context).commonRetry),
              ),
            ],
          ),
        ),
      );
    }

    if (async.isLoading) {
      final viewportHeight = MediaQuery.sizeOf(context).height;
      final skeletonPerPage = (viewportHeight ~/ 80) + 2;
      return _ListSkeleton(itemCount: skeletonPerPage);
    }

    final state = async.requireValue;

    if (state.items.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => _refresh(ref),
        child: LayoutBuilder(
          builder: (context, constraints) => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              SizedBox(
                height: constraints.maxHeight,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        FLucideIcons.bell,
                        size: 40,
                        color: theme.colors.mutedForeground,
                      ),
                      const Gap(10),
                      Text(
                        AppLocalizations.of(context).notificationEmpty,
                        style: theme.typography.body.md.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const Gap(4),
                      Text(
                        AppLocalizations.of(context).notificationEmptyBody,
                        style: theme.typography.body.sm.copyWith(
                          color: theme.colors.mutedForeground,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _refresh(ref),
      child: SimpleList<InboxNotification>(
        items: state.items,
        hasMore: state.hasMore,
        onLoadMore: () => ref
            .read(notificationInboxListControllerProvider.notifier)
            .loadMore(),
        builder: (context, item) => _NotificationTile(item: item),
      ),
    );
  }
}

class _NotificationTile extends ConsumerWidget {
  const _NotificationTile({required this.item});

  final InboxNotification item;

  Future<void> _onTap(BuildContext context, WidgetRef ref) async {
    AnalyticsService.instance.log(
      AnalyticsEvents.notificationItemTap,
      params: {'type': item.type, 'target_kind': item.targetKind},
    );
    // Optimistic: UI + navigasi dulu; mark-read API di belakang
    // supaya tap tidak terasa lag menunggu jaringan.
    if (item.isUnread) {
      final previousUnread =
          ref.read(unreadNotificationCountControllerProvider).value ?? 0;
      final notificationId = item.id;
      ref
          .read(notificationInboxListControllerProvider.notifier)
          .markLocalRead(notificationId);
      ref.read(unreadNotificationCountControllerProvider.notifier).decrement();
      unawaited(() async {
        final result = await ref.read(markNotificationReadUseCaseProvider)(
          notificationId,
        );
        result.match(
          (_) {
            ref
                .read(notificationInboxListControllerProvider.notifier)
                .revertLocalUnread(notificationId);
            ref
                .read(unreadNotificationCountControllerProvider.notifier)
                .setCount(previousUnread);
          },
          (_) {},
        );
      }());
    }
    if (!context.mounted) return;
    final isCampaign = item.type == 'campaign' || item.targetKind == 'campaign';
    if (isCampaign) {
      context.push(NotificationRouter.detailPath(item.id), extra: item);
      return;
    }
    await navigateFromInboxNotification(context, item);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final date = formatDateTimeIso(item.createdAt);
    final theme = context.theme;
    final thumbUrl = displayImageUrl(item.imageUrl, width: 64, height: 64);
    final rawImage = item.imageUrl?.trim();
    return SimpleListRow(
      leading: Badge(
        isLabelVisible: item.isUnread,
        backgroundColor: theme.colors.destructive,
        smallSize: 8,
        child: Icon(
          FLucideIcons.bell,
          size: 18,
          color: item.isUnread
              ? theme.colors.foreground
              : theme.colors.mutedForeground,
        ),
      ),
      title: item.title,
      subtitle: Text(
        [
          notificationTypeLabel(l10n, item.type),
          if (date.isNotEmpty) date,
          item.body,
        ].join(' · '),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: thumbUrl == null
          ? null
          : Semantics(
              button: true,
              label: l10n.notificationViewImage,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: rawImage == null || rawImage.isEmpty
                    ? null
                    : () => showImagePreview(context, urls: [rawImage]),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    width: 32,
                    height: 32,
                    child: CachedNetworkImageWithFallback(
                      imageUrl: thumbUrl,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            ),
      onTap: () => unawaited(_onTap(context, ref)),
    );
  }
}

class _ListSkeleton extends StatelessWidget {
  const _ListSkeleton({required this.itemCount});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    final materialBrightness = Theme.of(context).brightness;
    final isDark = materialBrightness == Brightness.dark;
    final muted = context.theme.colors.muted;
    PaintingEffect shimmerResolver(Brightness brightness) => ShimmerEffect(
      baseColor: isDark
          ? muted.withValues(alpha: 0.35)
          : const Color(0xFFE7E7EA),
      highlightColor: isDark
          ? muted.withValues(alpha: 0.55)
          : const Color(0xFFF4F4F5),
      duration: const Duration(milliseconds: 1500),
    );

    return SkeletonizerConfig(
      data: SkeletonizerConfigData(effectResolver: shimmerResolver),
      child: IgnorePointer(
        child: Skeletonizer(
          enabled: true,
          child: ListView.separated(
            padding: const EdgeInsets.only(bottom: 24),
            itemCount: itemCount,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (_, _) => const _SkeletonTile(),
          ),
        ),
      ),
    );
  }
}

class _SkeletonTile extends StatelessWidget {
  const _SkeletonTile();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SimpleListRow(
      title: l10n.notificationSkeletonTitle,
      subtitle: Text(l10n.notificationSkeletonMeta),
    );
  }
}
