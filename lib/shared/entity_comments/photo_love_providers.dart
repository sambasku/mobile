import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/network_providers.dart';
import 'photo_love_api.dart';

final photoLoveApiProvider = Provider<PhotoLoveApi>(
  (ref) => PhotoLoveApi(ref.watch(dioProvider)),
);

final photoLoveCacheProvider =
    NotifierProvider<PhotoLoveCache, Map<String, PhotoLoveState>>(
  PhotoLoveCache.new,
);

class PhotoLoveCache extends Notifier<Map<String, PhotoLoveState>> {
  @override
  Map<String, PhotoLoveState> build() => const {};

  void setLocal(String photoKey, PhotoLoveState value) {
    state = {...state, photoKey: value};
  }

  Future<void> prefetch(List<String?> photoKeys) async {
    final keys = [
      for (final k in photoKeys)
        if (k != null && k.trim().isNotEmpty) k.trim(),
    ];
    if (keys.isEmpty) return;
    try {
      final map = await ref.read(photoLoveApiProvider).loveCounts(keys);
      state = {...state, ...map};
    } catch (_) {
      // Gagal batch: tombol akan fallback GET per foto.
    }
  }

  Future<PhotoLoveState> ensureLoaded(String photoKey) async {
    final cached = state[photoKey];
    if (cached != null) return cached;
    final fresh = await ref.read(photoLoveApiProvider).getLove(photoKey);
    setLocal(photoKey, fresh);
    return fresh;
  }

  Future<PhotoLoveState> toggle(
    String photoKey, {
    required bool currentlyLoved,
  }) async {
    final api = ref.read(photoLoveApiProvider);
    final next = currentlyLoved
        ? await api.deleteLove(photoKey)
        : await api.putLove(photoKey);
    setLocal(photoKey, next);
    return next;
  }
}
