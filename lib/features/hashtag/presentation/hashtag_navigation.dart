import '../../discussion/discussion_router.dart';
import '../../entertainment/entertainment_router.dart';
import '../../jinye/jinye_router.dart';

/// Path deep-link untuk item timeline hashtag. Null = tidak bisa dibuka.
String? hashtagSourcePath({required String kind, required String id}) {
  if (id.isEmpty) return null;
  switch (kind) {
    case 'jinye':
      return JinyeRouter.detailPath(id);
    case 'pantun':
      return EntertainmentRouter.pantunDetailPath(id);
    case 'discussion':
      return DiscussionRouter.detailPath(id);
    default:
      // chat / comment / reply: belum ada deep link id-only yang stabil.
      return null;
  }
}
