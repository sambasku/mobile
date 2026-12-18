import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../dictionary/dictionary_router.dart';
import '../../hashtag/hashtag_router.dart';
import '../../hashtag/presentation/hashtag_navigation.dart';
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
  }
}

void openTrendingHashtag(BuildContext context, String tag) {
  context.push(HashtagRouter.timelinePath(tag));
}
