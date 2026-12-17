import 'package:sambasku_mobile/features/activity/data/activity_feed_repository.dart';
import 'package:sambasku_mobile/features/activity/presentation/providers/activity_feed_providers.dart';
import 'package:sambasku_mobile/features/activity/presentation/providers/announcement_detail_provider.dart';
import 'package:sambasku_mobile/features/hot_topics/domain/hot_topics.dart';
import 'package:sambasku_mobile/features/hot_topics/presentation/providers/hot_topics_providers.dart';
import 'package:sambasku_mobile/features/chat/domain/chat_unread.dart';
import 'package:sambasku_mobile/features/chat/presentation/providers/chat_unread_provider.dart';
import 'package:sambasku_mobile/features/jinye/data/jinye_providers.dart';
import 'package:sambasku_mobile/features/jinye/domain/jinye_models.dart';

class _StubChatUnreadController extends ChatUnreadController {
  @override
  ChatUnreadState build() => const ChatUnreadState();
}

const _emptyHotTopicTab = HotTopicTab(
  items: [],
  meta: HotTopicTabMeta(
    inWindow: 0,
    backfilled: 0,
    backfillUsed: false,
    windowDays: 1,
  ),
);

/// Beranda kosong tanpa keepAlive 90 dtk dari [hotTopicsProvider].
const kTestEmptyHotTopics = HotTopicsBundle(
  verified: _emptyHotTopicTab,
  commented: _emptyHotTopicTab,
  searched: _emptyHotTopicTab,
  proposed: _emptyHotTopicTab,
  viewed: _emptyHotTopicTab,
  check: _emptyHotTopicTab,
);

class _EmptyActivityFeedRepository implements ActivityFeedRepository {
  const _EmptyActivityFeedRepository();

  @override
  Future<ActivityFeedPage> list({
    int limit = 20,
    String? cursor,
    bool forceRefresh = false,
    bool excludeSelf = false,
    String? viewerKey,
    FeedCategory category = FeedCategory.all,
  }) async =>
      const ActivityFeedPage(items: []);
}

/// Override feed beranda supaya teardown `App()` tidak meninggalkan Timer
/// keepAlive / request HTTP yang belum selesai di fake-async.
final testHomeTabProviderOverrides = [
  hotTopicsProvider.overrideWith((ref) async => kTestEmptyHotTopics),
  pinnedAnnouncementsProvider.overrideWith((ref, _) async => []),
  jinyeCirclesProvider.overrideWith(
    (ref) async => const JinyeCirclePage(me: null, items: []),
  ),
  activityFeedRepositoryProvider.overrideWithValue(
    const _EmptyActivityFeedRepository(),
  ),
  chatUnreadProvider.overrideWith(_StubChatUnreadController.new),
];