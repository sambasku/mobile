import '../../bekesah/bekesah_router.dart';
import '../../discussion/discussion_router.dart';
import '../../entertainment/entertainment_router.dart';
import '../../jinye/jinye_router.dart';

/// Path deep-link untuk item timeline hashtag / hub content. Null = tidak bisa dibuka.
String? hashtagSourcePath({required String kind, required String id}) {
  if (id.isEmpty) return null;
  switch (kind) {
    case 'jinye':
      return JinyeRouter.detailPath(id);
    case 'pantun':
      return EntertainmentRouter.pantunDetailPath(id);
    case 'discussion':
      return DiscussionRouter.detailPath(id);
    case 'chat':
      return DiscussionRouter.chatMessagePath(id);
    case 'bekesah':
      return BekesahRouter.detailPath(id);
    default:
      // comment / pantun_reply / discussion_reply: belum ada deep link id-only.
      return null;
  }
}
