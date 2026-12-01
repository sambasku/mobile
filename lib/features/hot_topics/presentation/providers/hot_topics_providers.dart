import 'dart:async';

import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../core/network/network_providers.dart';
import '../../data/hot_topics_prefs.dart';
import '../../data/hot_topics_repository.dart';
import '../../domain/hot_topics.dart';

final hotTopicsRepositoryProvider = Provider<HotTopicsRepository>((ref) {
  return HotTopicsRepository(ref.watch(dioProvider));
});

class HotTopicsPrefsState {
  const HotTopicsPrefsState({
    required this.windowDays,
    required this.limit,
    required this.lastTab,
  });

  final int windowDays;
  final int limit;
  final int lastTab;
}

class HotTopicsPrefsNotifier extends Notifier<HotTopicsPrefsState> {
  @override
  HotTopicsPrefsState build() {
    return HotTopicsPrefsState(
      windowDays: HotTopicsPrefs.windowDays,
      limit: HotTopicsPrefs.limit,
      lastTab: HotTopicsPrefs.lastTab,
    );
  }

  Future<void> apply({
    int? windowDays,
    int? limit,
    int? lastTab,
  }) async {
    await HotTopicsPrefs.set(
      windowDays: windowDays,
      limit: limit,
      lastTab: lastTab,
    );
    if (!ref.mounted) return;
    state = HotTopicsPrefsState(
      windowDays: HotTopicsPrefs.windowDays,
      limit: HotTopicsPrefs.limit,
      lastTab: HotTopicsPrefs.lastTab,
    );
    ref.invalidate(hotTopicsProvider);
  }
}

final hotTopicsPrefsProvider =
    NotifierProvider<HotTopicsPrefsNotifier, HotTopicsPrefsState>(
  HotTopicsPrefsNotifier.new,
);

/// TTL soft 90 dtk: invalidate dari pull-to-refresh Home tetap paksa refresh.
final hotTopicsProvider = FutureProvider.autoDispose<HotTopicsBundle>((
  ref,
) async {
  final prefs = ref.watch(hotTopicsPrefsProvider);
  final link = ref.keepAlive();
  final timer = Timer(const Duration(seconds: 90), link.close);
  ref.onDispose(timer.cancel);
  return ref.watch(hotTopicsRepositoryProvider).fetch(
        limit: prefs.limit,
        windowDays: prefs.windowDays,
      );
});