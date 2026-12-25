import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../core/i18n/l10n.dart';
import '../../../../core/network/network_providers.dart';
import '../../../../shared/models/content_related_link.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../../event/presentation/providers/event_browse_providers.dart';
import '../../../event/presentation/providers/event_proposals_provider.dart';
import '../../../event/presentation/providers/event_providers.dart';
import '../../../explore/presentation/providers/cuisine_providers.dart';
import '../../../explore/presentation/providers/places_browse_providers.dart';
import '../../../explore/presentation/providers/places_providers.dart';
import '../../../explore/presentation/providers/regions_providers.dart';
import '../../../layanan/presentation/layanan_providers.dart';
import '../../../usaha/domain/entities/usaha.dart';
import '../../../usaha/presentation/providers/usaha_browse_providers.dart';
import '../../../usaha/presentation/providers/usaha_providers.dart';
import '../../data/repositories/exploration_review_repository_impl.dart';
import '../../domain/entities/exploration_proposal.dart';
import '../../domain/failures/review_failure.dart';
import '../../domain/repositories/exploration_review_repository.dart';
import '../../domain/review_access.dart';

final explorationReviewRepositoryProvider =
    Provider<ExplorationReviewRepository>(
  (ref) => ExplorationReviewRepositoryImpl(ref.watch(dioProvider)),
);

/// Argumen list usulan (domain + filter periksa/riwayat + q).
class ExplorationListArgs {
  const ExplorationListArgs({
    required this.domain,
    this.decided = false,
    this.q = '',
  });

  final ExplorationReviewDomain domain;
  final bool decided;
  final String q;

  @override
  bool operator ==(Object other) =>
      other is ExplorationListArgs &&
      other.domain == domain &&
      other.decided == decided &&
      other.q == q;

  @override
  int get hashCode => Object.hash(domain, decided, q);
}

/// List admin per domain (+ filter acara).
final explorationListProvider = FutureProvider.autoDispose
    .family<List<ExplorationProposal>, ExplorationListArgs>((ref, args) async {
  final auth = ref.watch(authStatusProvider).value;
  if (!canReviewQueue(auth?.role)) return const [];
  final result = await ref.watch(explorationReviewRepositoryProvider).listPending(
        args.domain,
        query: ExplorationListQuery(decided: args.decided, q: args.q),
      );
  return result.match((failure) => throw failure, (items) => items);
});

/// List pending default (hub badge + domain non-acara).
final explorationPendingListProvider = FutureProvider.autoDispose
    .family<List<ExplorationProposal>, ExplorationReviewDomain>((
  ref,
  domain,
) async {
  return ref.watch(
    explorationListProvider(
      ExplorationListArgs(domain: domain),
    ).future,
  );
});

final explorationHasPendingProvider =
    FutureProvider.autoDispose.family<bool, ExplorationReviewDomain>((
  ref,
  domain,
) async {
  final auth = ref.watch(authStatusProvider).value;
  if (!canReviewQueue(auth?.role)) return false;
  final items = await ref.watch(explorationPendingListProvider(domain).future);
  return items.isNotEmpty;
});

/// Detail = item dari cache list pending (tidak ada GET-by-id admin).
final explorationDetailProvider = FutureProvider.autoDispose
    .family<ExplorationProposal, (ExplorationReviewDomain, String)>((
  ref,
  args,
) async {
  final (domain, id) = args;
  final items = await ref.watch(explorationPendingListProvider(domain).future);
  final match = items.where((item) => item.id == id);
  if (match.isEmpty) throw ReviewFailure(l10n.reviewExploreNotFound);
  return match.first;
});

/// Data yang sedang tayang untuk dibandingkan dengan usulan perbaikan.
/// Null = usulan baru, data tidak ditemukan, atau API tidak memberi slug.
final explorationCurrentDataProvider = FutureProvider.autoDispose
    .family<Map<String, Object?>?, ExplorationProposal>((ref, item) async {
  final slug = item.targetSlug;
  if (slug == null) return null;
  switch (item.domain) {
    case ExplorationReviewDomain.usaha:
      final usaha = await ref.watch(usahaBySlugProvider(slug).future);
      if (usaha == null) return null;
      if (item.itemId case final itemId?) {
        final match = usaha.items.where((e) => e.id == itemId);
        if (match.isEmpty) return null;
        return {
          'name': match.first.name,
          'description': match.first.description,
          'price_text': match.first.priceText,
          'image_url': match.first.imageUrl,
        };
      }
      return _usahaData(usaha);
    case ExplorationReviewDomain.place:
      final place = await ref.watch(placeBySlugProvider(slug).future);
      if (place == null) return null;
      final contact = place.contact;
      return {
        'name': place.name,
        'category': place.category.name,
        'type': place.type?.name,
        'short_description': place.shortDescription,
        'hours': place.hours,
        'contact': [?contact?.phone, ?contact?.email, ?contact?.note].join(', '),
        'region_id': place.regionId,
        'lat': place.lat,
        'lng': place.lng,
        'maps_url': place.mapsUrl,
        'images': [for (final image in place.images) image.url],
        'related': _relatedSlugs(place.contentRelated),
      };
    case ExplorationReviewDomain.culinary:
      if (item.kind?.startsWith('usaha_') ?? false) {
        final usaha = await ref.watch(usahaBySlugProvider(slug).future);
        return usaha == null ? null : _usahaData(usaha);
      }
      if (item.kind != 'cuisine_edit') return null;
      final cuisine = await ref.watch(cuisineBySlugProvider(slug).future);
      if (cuisine == null) return null;
      return {
        'name': cuisine.name,
        'description': cuisine.description,
        'origin_region': cuisine.region,
        'ingredients': cuisine.ingredients,
        'serving_suggestion': cuisine.servingSuggestion,
        'tags': cuisine.tags,
        'sources': [
          for (final source in cuisine.sources)
            {'name': source.name, 'address': source.address},
        ],
        'images': [for (final image in cuisine.images) image.url],
        'related': _relatedSlugs(cuisine.related),
      };
    case ExplorationReviewDomain.event || ExplorationReviewDomain.layanan:
      return null;
  }
});

Map<String, Object?> _usahaData(Usaha usaha) => {
  'name': usaha.name,
  'description': usaha.description,
  'category_id': usaha.categoryId,
  'kind': usaha.kind.name,
  'operational_status': switch (usaha.operationalStatus) {
    UsahaOperationalStatus.temporarilyClosed => 'temporarily_closed',
    UsahaOperationalStatus.permanentlyClosed => 'permanently_closed',
    final status => status.name,
  },
  'region_id': usaha.regionId,
  'village_id': usaha.villageId,
  'address_text': usaha.addressText,
  'lat': usaha.lat,
  'lng': usaha.lng,
  'maps_url': usaha.mapsUrl,
  'phone': usaha.phone,
  'whatsapp': usaha.whatsapp,
  'website': usaha.website,
  'social_url': usaha.socialUrl,
  'cover_url': usaha.coverUrl,
  'related': _relatedSlugs(usaha.related),
};

List<Map<String, String?>> _relatedSlugs(List<ContentRelatedLink> links) => [
  for (final link in links) {'slug': link.slug},
];

/// Nama wilayah dan kategori untuk id di payload. Yang gagal dimuat dilewati:
/// halaman tetap bisa dipakai meninjau.
final explorationNamesProvider = FutureProvider.autoDispose
    .family<Map<String, String>, ExplorationReviewDomain>((ref, domain) async {
  Future<Map<String, String>> safe(
    Future<Map<String, String>> Function() load,
  ) async {
    try {
      return await load();
    } catch (_) {
      return const {};
    }
  }

  final parts = await Future.wait([
    safe(() async {
      final regions = await ref.watch(regionsProvider.future);
      return {for (final region in regions ?? const []) region.id: region.name};
    }),
    safe(() async => switch (domain) {
      ExplorationReviewDomain.usaha => {
        for (final c in await ref.watch(usahaCategoriesProvider.future))
          c.id: c.name,
      },
      ExplorationReviewDomain.event => {
        for (final c in await ref.watch(eventCategoriesProvider.future))
          c.id: c.name,
      },
      ExplorationReviewDomain.layanan => {
        for (final c in await ref.watch(layananCategoriesProvider.future))
          c.id: c.name,
      },
      _ => const <String, String>{},
    }),
  ]);
  return {for (final part in parts) ...part};
});

void invalidateExplorationReview(
  ProviderContainer ref,
  ExplorationReviewDomain domain,
) {
  ref.invalidate(explorationPendingListProvider(domain));
  ref.invalidate(explorationHasPendingProvider(domain));
  // Invalidate semua varian filter list (periksa/riwayat + q).
  ref.invalidate(explorationListProvider);
}

/// Invalidate daftar usulan milik user setelah approve/reject (status berubah).
/// Place usulan pakai state lokal di halaman - tidak ada Riverpod.
void invalidateExplorationMineProposals(
  ProviderContainer ref,
  ExplorationReviewDomain domain,
) {
  switch (domain) {
    case ExplorationReviewDomain.usaha:
      ref.invalidate(usahaProposalsControllerProvider);
    case ExplorationReviewDomain.event:
      ref.invalidate(eventProposalsControllerProvider);
    case ExplorationReviewDomain.culinary:
      ref.invalidate(culinaryProposalsProvider);
    case ExplorationReviewDomain.layanan:
      ref.invalidate(layananMineProvider);
    case ExplorationReviewDomain.place:
      break;
  }
}

/// Setelah usulan disetujui dan item terbit: hard-miss L1 (wisata/kuliner)
/// lalu invalidate katalog publik supaya item baru di atas tanpa tunggu TTL.
Future<void> invalidateExplorationPublishedCatalog(
  ProviderContainer ref,
  ExplorationReviewDomain domain,
) async {
  switch (domain) {
    case ExplorationReviewDomain.place:
      try {
        await ref.read(placesRefreshProvider.future);
      } catch (_) {}
      ref.invalidate(placesProvider);
      ref.invalidate(placesBrowseProvider);
    case ExplorationReviewDomain.culinary:
      ref.invalidate(cuisineProvider);
    case ExplorationReviewDomain.usaha:
      ref.invalidate(usahaBrowseProvider);
    case ExplorationReviewDomain.event:
      ref.invalidate(eventBrowseProvider);
    case ExplorationReviewDomain.layanan:
      ref.invalidate(layananBrowseProvider);
  }
}
