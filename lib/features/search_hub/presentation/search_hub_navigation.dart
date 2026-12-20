import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../bekesah/bekesah_router.dart';
import '../../dictionary/dictionary_router.dart';
import '../../entertainment/entertainment_router.dart';
import '../../event/event_router.dart';
import '../../explore/explore_router.dart';
import '../../hashtag/hashtag_router.dart';
import '../../hashtag/presentation/hashtag_navigation.dart';
import '../../layanan/layanan_router.dart';
import '../../tutur_adat/tutur_adat_router.dart';
import '../../usaha/usaha_router.dart';
import '../../user_profile/user_profile_router.dart';
import '../domain/search_hub_models.dart';

/// Buka detail hasil hub. False = belum ada deep link stabil.
bool openHubSearchItem(BuildContext context, HubSearchItem item) {
  switch (item) {
    case HubSearchHashtag(:final tag):
      context.push(HashtagRouter.timelinePath(tag));
      return true;
    case HubSearchUser(:final username):
      if (username.isEmpty) return false;
      UserProfileRouter.open(context, username);
      return true;
    case HubSearchWord(:final id):
      context.push(wordDetailPath(id));
      return true;
    case HubSearchContent(:final sourceKind, :final id):
      final path = hashtagSourcePath(kind: sourceKind, id: id);
      if (path == null) return false;
      context.push(path);
      return true;
    case HubSearchExplore(:final sourceKind, :final id, :final slug):
      final path = exploreSourcePath(
        sourceKind: sourceKind,
        id: id,
        slug: slug,
      );
      if (path == null) return false;
      context.push(path);
      return true;
  }
}

/// Path detail domain chip Eksplorasi. Null = belum bisa dibuka.
String? exploreSourcePath({
  required String sourceKind,
  required String id,
  String? slug,
}) {
  final key = slug?.trim().isNotEmpty == true ? slug!.trim() : id;
  if (key.isEmpty) return null;
  return switch (sourceKind) {
    'komunitas' => ExploreRouter.communityDetail.path.replaceFirst(
      ':orgId',
      Uri.encodeComponent(key),
    ),
    'acara' => EventRouter.detailPath(key),
    'kuliner' => ExploreRouter.cuisineDetailPath(key),
    'usaha' => UsahaRouter.detailPath(key),
    'layanan' => LayananRouter.detailPath(key),
    'pantun' => EntertainmentRouter.pantunDetailPath(id),
    'tutur_adat' => TuturAdatRouter.detailPath(key),
    'bekesah' => BekesahRouter.detailPath(id),
    _ => null,
  };
}

void openTrendingHashtag(BuildContext context, String tag) {
  context.push(HashtagRouter.timelinePath(tag));
}
