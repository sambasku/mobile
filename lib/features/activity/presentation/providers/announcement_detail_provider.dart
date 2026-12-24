import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../data/announcement_api.dart';
import '../../domain/entities/feed_activity_item.dart';

/// Detail pengumuman by id (#102 deep link): dipakai saat `state.extra`
/// tidak ada (deep link / restore state). Feed tetap sumber utama (payload
/// beku); fetch ini hanya fallback.
final announcementDetailProvider = FutureProvider.autoDispose
    .family<FeedAnnouncement?, String>((ref, id) async {
      return ref.watch(announcementApiProvider).byId(id);
    });

/// Pinned announcements list (mobile carousel / halaman pinned).
/// GET /api/v1/announcements/pinned - publik, tidak butuh auth.
/// Tanpa autoDispose: banner di beranda bisa off-screen saat scroll;
/// autoDispose membuang datanya lalu skeleton muncul saat scroll balik.
final pinnedAnnouncementsProvider =
    FutureProvider.family<List<FeedAnnouncement>, void>((ref, _) async {
      return ref.watch(announcementApiProvider).pinned();
    });
