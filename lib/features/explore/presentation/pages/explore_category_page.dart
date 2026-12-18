import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/explore_category.dart';
import '../../../event/presentation/pages/event_list_page.dart';
import '../../../layanan/presentation/layanan_page.dart';
import '../../../karya/presentation/pages/karya_list_page.dart';
import '../../../usaha/presentation/pages/usaha_list_page.dart';
import '../pages/cuisine_list_page.dart';
import '../pages/place_list_page.dart';
import '../pages/wilayah_page.dart';
import '../../../entertainment/presentation/pages/pantun_feed_page.dart';
import '../../../entertainment/presentation/pages/permainan_list_page.dart';
import '../../../encyclopedia/presentation/pages/encyclopedia_article_list_page.dart';
import '../../../community/presentation/pages/community_list_page.dart';
import '../../../bejelujor/presentation/pages/bejelujor_hub_page.dart';
import '../../../bekesah/presentation/pages/bekesah_feed_page.dart';

/// Detail kategori. Wisata/Cuisine = daftar Place; lainnya segera hadir.
class ExploreCategoryPage extends StatelessWidget {
  const ExploreCategoryPage({super.key, required this.categoryId});

  final String categoryId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final category = ExploreCategory.byId(categoryId);
    final isWisata = categoryId == 'wisata';

    return isWisata
        ? const PlaceListPage(mode: PlacePageMode.wisata)
        : categoryId == 'kuliner'
        ? const CuisineListPage()
        : categoryId == 'wilayah'
        ? const WilayahPage()
        : categoryId == 'acara'
        ? const EventListPage()
 : categoryId == 'usaha'
 ? const UsahaListPage()
        : categoryId == 'layanan'
        ? const LayananPage()
        : categoryId == 'karya'
        ? const KaryaListPage()
        : categoryId == 'pantun'
        ? const PantunFeedPage()
        : categoryId == 'hiburan'
        ? const PermainanListPage()
        : categoryId == 'ensiklopedia'
        ? const EncyclopediaArticleListPage()
        : categoryId == 'komunitas'
        ? const CommunityListPage()
        : categoryId == 'bejelujor'
        ? const BejelujorHubPage()
        : categoryId == 'bekesah'
        ? const BekesahFeedPage()
        : FScaffold(
            childPad: false,
            header: FHeader.nested(
              title: Text(category?.titleOf(l10n) ?? l10n.exploreHubTitle),
              prefixes: [
                FHeaderAction.back(
                  onPress: () =>
                      context.canPop() ? context.pop() : context.go('/explore'),
                ),
              ],
            ),
            child: _ComingSoonBody(category: category),
          );
  }
}

class _ComingSoonBody extends StatelessWidget {
  const _ComingSoonBody({required this.category});

  final ExploreCategory? category;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              category?.icon ?? FLucideIcons.compass,
              size: 48,
              color: theme.colors.primary,
            ),
            const Gap(16),
            FBadge(
              variant: FBadgeVariant.outline,
              child: Text(l10n.exploreComingSoon),
            ),
            const Gap(12),
            Text(
              category?.titleOf(l10n) ?? l10n.exploreCategoryFallbackTitle,
              style: theme.typography.body.lg.copyWith(fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
            const Gap(8),
            Text(
              category?.subtitleOf(l10n) ?? l10n.exploreCategoryUnavailable,
              textAlign: TextAlign.center,
              style: theme.typography.body.sm.copyWith(
                color: theme.colors.mutedForeground,
              ),
            ),
            const Gap(12),
            Text(
              l10n.exploreCategoryUnavailableBody,
              textAlign: TextAlign.center,
              style: theme.typography.body.sm.copyWith(
                color: theme.colors.mutedForeground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
