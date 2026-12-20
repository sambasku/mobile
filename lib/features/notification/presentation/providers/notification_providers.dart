import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/services/app_icon_badge.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../domain/entities/inbox_notification.dart';
import '../../domain/failures/notification_failure.dart';
import '../../domain/providers/notification_domain_providers.dart';
import '../models/notification_inbox_state.dart';

part 'notification_providers.g.dart';

@Riverpod(keepAlive: true)
class NotificationInboxListController extends _$NotificationInboxListController {
  static const _pageSize = 20;

  static List<InboxNotification> _mergeUnreadAhead(
    List<InboxNotification> main,
    List<InboxNotification> unreadOnly,
  ) {
    final seen = <String>{};
    final merged = <InboxNotification>[];
    for (final item in [...unreadOnly, ...main]) {
      if (seen.add(item.id)) merged.add(item);
    }
    return merged;
  }

  Future<NotificationInboxState> _loadFirstPage() async {
    final listUseCase = ref.read(listMyNotificationsUseCaseProvider);
    final countUseCase = ref.read(getUnreadNotificationCountUseCaseProvider);

    final result = await listUseCase(limit: _pageSize);
    if (!ref.mounted) return const NotificationInboxState();
    final page = result.match((failure) => throw failure, (p) => p);

    var items = page.items;
    final unreadResult = await countUseCase();
    if (!ref.mounted) return const NotificationInboxState();
    final unreadCount = unreadResult.match((_) => 0, (count) => count);

    if (unreadCount > 0 && !items.any((item) => item.isUnread)) {
      final unreadLimit = unreadCount > _pageSize ? _pageSize : unreadCount;
      final unreadPageResult = await listUseCase(
        limit: unreadLimit,
        unreadOnly: true,
      );
      if (!ref.mounted) return const NotificationInboxState();
      unreadPageResult.match((_) {}, (unreadPage) {
        items = _mergeUnreadAhead(items, unreadPage.items);
      });
    }

    return NotificationInboxState(
      items: items,
      nextCursor: page.nextCursor,
      hasMore: page.hasMore,
    );
  }

  @override
  Future<NotificationInboxState> build() async {
    final auth = ref.watch(authStatusProvider).value;
    if (!(auth?.isAuth ?? false)) return const NotificationInboxState();

    return _loadFirstPage();
  }

  Future<NotificationFailure?> loadMore() async {
    final current = state.value;
    if (current == null ||
        !current.hasMore ||
        current.isLoadingMore ||
        current.nextCursor == null) {
      return null;
    }

    state = AsyncData(current.copyWith(isLoadingMore: true));

    final result = await ref.watch(listMyNotificationsUseCaseProvider)(
      limit: _pageSize,
      cursor: current.nextCursor,
    );
    return result.match(
      (failure) {
        final s = state.value ?? current;
        state = AsyncData(s.copyWith(isLoadingMore: false));
        return failure;
      },
      (page) {
        final s = state.value ?? current;
        state = AsyncData(
          s.copyWith(
            isLoadingMore: false,
            items: [...s.items, ...page.items],
            nextCursor: page.nextCursor,
            hasMore: page.hasMore,
          ),
        );
        return null;
      },
    );
  }

  void markLocalRead(String id) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(
        items: [
          for (final item in current.items)
            if (item.id == id)
              InboxNotification(
                id: item.id,
                type: item.type,
                title: item.title,
                body: item.body,
                targetKind: item.targetKind,
                targetId: item.targetId,
                createdAt: item.createdAt,
                readAt: DateTime.now().toUtc().toIso8601String(),
                actionKind: item.actionKind,
                actionValue: item.actionValue,
              )
            else
              item,
        ],
      ),
    );
  }

  void revertLocalUnread(String id) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(
        items: [
          for (final item in current.items)
            if (item.id == id)
              InboxNotification(
                id: item.id,
                type: item.type,
                title: item.title,
                body: item.body,
                bodyType: item.bodyType,
                targetKind: item.targetKind,
                targetId: item.targetId,
                createdAt: item.createdAt,
                readAt: null,
                actionKind: item.actionKind,
                actionValue: item.actionValue,
                imageUrl: item.imageUrl,
              )
            else
              item,
        ],
      ),
    );
  }

  void markAllLocalRead() {
    final current = state.value;
    if (current == null) return;
    final now = DateTime.now().toUtc().toIso8601String();
    state = AsyncData(
      current.copyWith(
        items: [
          for (final item in current.items)
            if (item.isUnread)
              InboxNotification(
                id: item.id,
                type: item.type,
                title: item.title,
                body: item.body,
                targetKind: item.targetKind,
                targetId: item.targetId,
                createdAt: item.createdAt,
                readAt: now,
                actionKind: item.actionKind,
                actionValue: item.actionValue,
              )
            else
              item,
        ],
      ),
    );
  }
}

@Riverpod(keepAlive: true)
class UnreadNotificationCountController extends _$UnreadNotificationCountController {
  @override
  Future<int> build() async {
    final auth = ref.watch(authStatusProvider).value;
    if (!(auth?.isAuth ?? false)) return 0;

    final result = await ref.watch(getUnreadNotificationCountUseCaseProvider)();
    return result.match((_) => 0, (count) => count);
  }

  void decrement() {
    final current = state.value ?? 0;
    if (current <= 0) return;
    state = AsyncData(current - 1);
  }

  void clear() {
    state = const AsyncData(0);
  }

  void setCount(int count) {
    state = AsyncData(clampAppIconBadgeCount(count));
  }
}
