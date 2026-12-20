import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../search_hub/domain/search_hub_models.dart';
import '../../../search_hub/presentation/providers/search_hub_providers.dart';

/// Snapshot hashtag trending untuk chip Trending di beranda.
final homeHashtagTrendingProvider =
    AsyncNotifierProvider.autoDispose<
      HomeHashtagTrendingNotifier,
      List<TrendingHashtag>
    >(HomeHashtagTrendingNotifier.new);

class HomeHashtagTrendingNotifier
    extends AsyncNotifier<List<TrendingHashtag>> {
  @override
  Future<List<TrendingHashtag>> build() => _fetch();

  Future<List<TrendingHashtag>> reload() async {
    state = const AsyncLoading();
    final next = await AsyncValue.guard(_fetch);
    if (!ref.mounted) return const [];
    state = next;
    return next.asData?.value ?? const [];
  }

  Future<List<TrendingHashtag>> _fetch() {
    return ref.read(searchHubRepositoryProvider).fetchTrending(limit: 10);
  }
}
