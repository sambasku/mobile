import '../../domain/jinye_models.dart';
import '../pages/jinye_circle_viewer_page.dart';

bool jinyeCircleRingSeen(List<JinyeCircleSlide> slides, Set<String> localSeen) {
  if (slides.isEmpty) return false;
  return slides.every(
    (slide) => slide.seen || localSeen.contains(slide.jinyeId),
  );
}

int jinyeCircleOpenIndex(List<JinyeCircleViewerEntry> playlist, String userId) {
  final unseen = playlist.indexWhere(
    (entry) => entry.userId == userId && !entry.seen,
  );
  if (unseen >= 0) return unseen;
  final start = playlist.indexWhere((entry) => entry.userId == userId);
  return start < 0 ? 0 : start;
}

List<JinyeCircleViewerEntry> buildJinyeCirclePlaylist({
  required JinyeCircleMe? own,
  required List<JinyeCircleItem> others,
  required String ownFallbackName,
  required Set<String> localSeen,
}) {
  Iterable<JinyeCircleViewerEntry> expand({
    required String userId,
    required String? displayName,
    required String? avatarUrl,
    required String? username,
    required List<JinyeCircleSlide> slides,
    required String fallbackId,
  }) {
    final source = slides.isEmpty
        ? [
            JinyeCircleSlide(
              jinyeId: fallbackId,
              createdAt: DateTime.now(),
              seen: false,
            ),
          ]
        : slides;
    return [
      for (final slide in source)
        JinyeCircleViewerEntry(
          userId: userId,
          displayName: displayName,
          avatarUrl: avatarUrl,
          jinyeId: slide.jinyeId,
          username: username,
          seen: slide.seen || localSeen.contains(slide.jinyeId),
        ),
    ];
  }

  return [
    if (own?.jinyeId != null)
      ...expand(
        userId: own!.userId,
        displayName: own.displayName ?? own.username ?? ownFallbackName,
        avatarUrl: own.avatarUrl,
        username: own.username,
        slides: own.slides,
        fallbackId: own.jinyeId!,
      ),
    for (final item in others)
      ...expand(
        userId: item.userId,
        displayName: item.displayName ?? item.username,
        avatarUrl: item.avatarUrl,
        username: item.username,
        slides: item.slides,
        fallbackId: item.jinyeId,
      ),
  ];
}
