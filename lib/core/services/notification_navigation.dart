import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/models/external_link.dart';
import '../../features/my_contributions/my_contributions_router.dart';
import '../../features/notification/domain/entities/inbox_notification.dart';
import '../../features/notification/notification_router.dart';
import '../../features/discussion/discussion_router.dart';
import '../../features/entertainment/entertainment_router.dart';
import '../../features/explore/explore_router.dart';
import '../../features/event/event_router.dart';
import '../../features/encyclopedia/encyclopedia_router.dart';
import '../../features/activity/activity_router.dart';
import '../../features/bekesah/bekesah_router.dart';
import '../../features/jinye/jinye_router.dart';
import '../../features/tujuman/tujuman_router.dart';
import '../../features/usaha/usaha_router.dart';
import '../../features/baleho/baleho_router.dart';
import '../../features/bejelujor/bejelujor_router.dart';
import '../../features/user_profile/user_profile_router.dart';
import '../../features/review/review_router.dart';
import '../../features/verifier_application/verifier_application_router.dart';
import '../../shared/splash/splash_router.dart';
import '../../shared/utils/error_bottom_sheet.dart';
import '../router/app_router.dart';
import '../i18n/l10n.dart';

/// Map payload FCM / banner lokal / inbox tile → rute atau URL eksternal.
///
/// `router` untuk test (inject router dummy); default router app.
Future<void> navigateFromNotificationPayload(
  Map<String, String?> data, {
  BuildContext? context,
  GoRouter? router,
}) async {
  final target = router ?? AppRouter.router;
  final type = data['type']?.trim() ?? '';
  final actionKind =
      data['action_kind']?.trim() ?? data['deep_link_kind']?.trim();
  final actionValue =
      data['action_value']?.trim() ??
      data['deep_link_value']?.trim() ??
      data['url']?.trim();

  if (actionKind == 'url' && actionValue != null && actionValue.isNotEmpty) {
    await _openNotificationUrl(context, actionValue, target);
    return;
  }

  if (actionKind == 'word' && actionValue != null && actionValue.isNotEmpty) {
    _go(target, '/words/$actionValue?focus=activity');
    return;
  }

  if (actionKind == 'article' &&
      actionValue != null &&
      actionValue.isNotEmpty) {
    _go(target, EncyclopediaRouter.detailPath(actionValue));
    return;
  }

  if ((actionKind == 'contribution' || actionKind == 'suggestion') &&
      actionValue != null &&
      actionValue.isNotEmpty) {
    _go(
      target,
      MyContributionsRouter.detailPath(kind: actionKind!, id: actionValue),
    );
    return;
  }
  if (actionKind == 'place_contribution' ||
      type.startsWith('place_contribution')) {
    _go(target, ExploreRouter.placeProposals.path);
    return;
  }

  if (actionKind == 'event_contribution' ||
      type.startsWith('event_contribution')) {
    _go(target, EventRouter.proposals.path);
    return;
  }

  if (actionKind == 'usaha_contribution' ||
      type.startsWith('usaha_contribution')) {
    _go(target, UsahaRouter.proposals.path);
    return;
  }

  if (actionKind == 'usaha_claim' || type.startsWith('usaha_claim')) {
    _go(target, UsahaRouter.saya.path);
    return;
  }

  if (actionKind == 'baleho_placement' || type.startsWith('baleho_placement')) {
    _go(target, BalehoRouter.history.path);
    return;
  }

  if (actionKind == 'bejelujor_tree' || type.startsWith('bejelujor_')) {
    if (actionValue != null &&
        actionValue.isNotEmpty &&
        actionValue.startsWith('/bejelujor/')) {
      _go(target, actionValue);
      return;
    }
    _go(target, BejelujorRouter.hub.path);
    return;
  }

  if (actionKind == 'usaha' && actionValue != null && actionValue.isNotEmpty) {
    _go(target, UsahaRouter.detailPath(actionValue));
    return;
  }

  // Komentar foto (#387): action_value = `<kind>:<hostKey>:<photoRef>` -> buka halaman host.
  if (actionKind == 'photo' && actionValue != null && actionValue.isNotEmpty) {
    final path = _photoHostPath(actionValue);
    _go(target, path ?? NotificationRouter.list.path);
    return;
  }

  if (actionKind == 'pantun' && actionValue != null && actionValue.isNotEmpty) {
    _go(target, EntertainmentRouter.pantunDetailPath(actionValue));
    return;
  }

  if ((actionKind == 'jinye' || type == 'jinye_mention') &&
      actionValue != null &&
      actionValue.isNotEmpty) {
    _go(target, JinyeRouter.detailPath(actionValue));
    return;
  }

  if ((actionKind == 'bekesah' || type == 'bekesah_created') &&
      actionValue != null &&
      actionValue.isNotEmpty) {
    _go(target, BekesahRouter.detailPath(actionValue));
    return;
  }

  if ((actionKind == 'user' || type == 'user_followed') &&
      actionValue != null &&
      actionValue.isNotEmpty) {
    _go(
      target,
      UserProfileRouter.profile.path.replaceFirst(
        ':username',
        Uri.encodeComponent(actionValue),
      ),
    );
    return;
  }

  if ((actionKind == 'welcome' || type == 'welcome_comment') &&
      actionValue != null &&
      actionValue.isNotEmpty) {
    _go(target, ActivityRouter.welcomeDetailPath(actionValue));
    return;
  }

  // Mention di chat (#360): buka ruang chat.
  if (actionKind == 'chat' || type == 'chat_mention') {
    _go(target, DiscussionRouter.chat.path);
    return;
  }

  if (actionKind == 'discussion' &&
      actionValue != null &&
      actionValue.isNotEmpty) {
    if (type == 'discussion_pending_review') {
      _go(target, ReviewRouter.discussionDetailPath(actionValue));
    } else {
      _go(target, DiscussionRouter.detailPath(actionValue));
    }
    return;
  }

  // Campaign tanpa CTA / fallback inbox.
  if (type == 'campaign' || data['target_kind']?.trim() == 'campaign') {
    final deepLinkKind = data['deep_link_kind']?.trim();
    final deepLinkValue = data['deep_link_value']?.trim();
    if (deepLinkKind == 'word' &&
        deepLinkValue != null &&
        deepLinkValue.isNotEmpty) {
      _go(target, '/words/$deepLinkValue?focus=activity');
      return;
    }
    if ((deepLinkKind == 'contribution' || deepLinkKind == 'suggestion') &&
        deepLinkValue != null &&
        deepLinkValue.isNotEmpty) {
      _go(
        target,
        MyContributionsRouter.detailPath(
          kind: deepLinkKind!,
          id: deepLinkValue,
        ),
      );
      return;
    }
    if (deepLinkKind == 'url' &&
        deepLinkValue != null &&
        deepLinkValue.isNotEmpty) {
      await _openNotificationUrl(context, deepLinkValue, target);
      return;
    }
    _go(target, NotificationRouter.list.path);
    return;
  }

  final targetKind = data['target_kind']?.trim();
  final targetId =
      data['target_id']?.trim() ??
      data['contribution_id']?.trim() ??
      data['application_id']?.trim();

  if (targetKind == 'word' && targetId != null && targetId.isNotEmpty) {
    _go(target, '/words/$targetId?focus=activity');
    return;
  }

  if ((targetKind == 'article' || type == 'article_clap') &&
      targetId != null &&
      targetId.isNotEmpty) {
    // Prefer slug dari action_value; fallback target_id bila payload lama.
    final slug = data['action_value']?.trim();
    if (slug != null && slug.isNotEmpty) {
      _go(target, EncyclopediaRouter.detailPath(slug));
    } else {
      _go(target, EncyclopediaRouter.list.path);
    }
    return;
  }

  if (targetKind == 'pantun' || type.startsWith('pantun')) {
    if (targetId != null && targetId.isNotEmpty) {
      _go(target, EntertainmentRouter.pantunDetailPath(targetId));
      return;
    }
  }

  if (targetKind == 'discussion' || type.startsWith('discussion')) {
    if (targetId != null && targetId.isNotEmpty) {
      if (type == 'discussion_pending_review') {
        _go(target, ReviewRouter.discussionDetailPath(targetId));
      } else {
        _go(target, DiscussionRouter.detailPath(targetId));
      }
    } else {
      _go(target, DiscussionRouter.mine.path);
    }
    return;
  }

  if (targetKind == 'verifier_application' ||
      type.startsWith('verifier_application')) {
    _go(target, VerifierApplicationRouter.apply.path);
    return;
  }

  if (targetKind == 'baleho_placement' || type.startsWith('baleho_placement')) {
    _go(target, BalehoRouter.history.path);
    return;
  }

  if (targetKind == 'bejelujor_tree' || type.startsWith('bejelujor_')) {
    final invitePath = data['action_value']?.trim();
    if (invitePath != null &&
        invitePath.isNotEmpty &&
        invitePath.startsWith('/bejelujor/')) {
      _go(target, invitePath);
      return;
    }
    _go(target, BejelujorRouter.hub.path);
    return;
  }

  if (targetKind != null &&
      targetKind.isNotEmpty &&
      targetId != null &&
      targetId.isNotEmpty) {
    _go(
      target,
      MyContributionsRouter.detailPath(kind: targetKind, id: targetId),
    );
    return;
  }

  final contributionId = data['contribution_id']?.trim();
  if (contributionId != null && contributionId.isNotEmpty) {
    _go(
      target,
      MyContributionsRouter.detailPath(
        kind: 'contribution',
        id: contributionId,
      ),
    );
    return;
  }

  if (type.isNotEmpty) {
    _go(target, NotificationRouter.list.path);
  }
}

/// Payload url notifikasi: hanya host whitelist. Selain itu fallback
/// inbox - payload rusak bukan salah user, jangan error sheet.
Future<void> _openNotificationUrl(
  BuildContext? context,
  String raw,
  GoRouter router,
) async {
  final uri = Uri.tryParse(raw.trim());
  if (uri != null && isAllowedNotificationHost(uri)) {
    await _openExternalUrl(context, raw);
    return;
  }
  debugPrint('notification url rejected (host not allowed): $raw');
  _go(router, NotificationRouter.list.path);
}

/// Host yang boleh dibuka dari payload notifikasi. Exact match, bukan
/// suffix - `sambasku.com.evil.io` / `evilsambasku.com` tetap ditolak.
/// Sinkron dengan api: campaign.validator.ts - ALLOWED_DEEP_LINK_HOSTS.
const Set<String> kAllowedNotificationHosts = {
  'sambasku.com',
  'sambasku-web-staging.ibnuul.workers.dev',
  // Host lama (DNS sudah hilang); tetap diizinkan untuk deep link tersimpan.
  'sambasku-web-staging.iamutaki.com',
  'play.google.com',
};

bool isAllowedNotificationHost(Uri uri) =>
    kAllowedNotificationHosts.contains(uri.host.toLowerCase());

/// Navigasi dari tile inbox (satu helper dengan FCM).
Future<void> navigateFromInboxNotification(
  BuildContext context,
  InboxNotification item, {
  GoRouter? router,
}) {
  return navigateFromNotificationPayload({
    'type': item.type,
    'target_kind': item.targetKind,
    'target_id': item.targetId,
    'action_kind': item.actionKind,
    'action_value': item.actionValue,
  }, context: context, router: router);
}

Future<void> _openExternalUrl(BuildContext? context, String raw) async {
  // Tap dari shade: ColorOS membatalkan startActivity saat animasi tutup
  // (log: handleResized abandoned, lalu MainActivity langsung resume).
  if (context == null) await _waitForShadeToClose();
  final failure = await openHttpsUrl(raw);
  if (failure != null) debugPrint('openHttpsUrl failed: $failure');
  if (failure == null || context == null || !context.mounted) return;
  await showAppErrorSheet(
    context,
    title: l10n.notificationOpenLinkFailed,
    message: failure,
  );
}

/// `https://play.google.com/store/apps/details?id=pkg` → `market://details?id=pkg`.
/// Selain listing Play Store, null (tetap dibuka sebagai https).
Uri? playStoreMarketUri(Uri uri) {
  if (uri.scheme.toLowerCase() != 'https') return null;
  if (uri.host.toLowerCase() != 'play.google.com') return null;
  final path = uri.path.endsWith('/') && uri.path.length > 1
      ? uri.path.substring(0, uri.path.length - 1)
      : uri.path;
  if (path != '/store/apps/details') return null;
  final id = uri.queryParameters['id']?.trim();
  if (id == null || id.isEmpty) return null;
  return Uri(scheme: 'market', host: 'details', queryParameters: {'id': id});
}

/// `null` bila tautan terbuka. Selain itu pesan gagal.
Future<String?> openHttpsUrl(String raw) async {
  final trimmed = raw.trim();
  Uri? uri;
  try {
    uri = Uri.parse(trimmed);
  } catch (_) {
    return 'Tautan tidak valid.';
  }
  if (uri.scheme.toLowerCase() != 'https') {
    return 'Tautan harus https.';
  }
  if (uri.host.isEmpty) return 'Tautan tidak valid.';
  if (uri.hasAbsolutePath && uri.path.contains('..')) {
    return 'Tautan tidak valid.';
  }
  final market = playStoreMarketUri(uri);
  if (market != null) {
    try {
      final opened = await launchUrl(
        market,
        mode: LaunchMode.externalApplication,
      );
      if (opened) return null;
      debugPrint('openHttpsUrl market failed, fallback https: $market');
    } catch (e, st) {
      debugPrint('openHttpsUrl market failed: $e\n$st');
    }
  }
  // launchExternalUrl menelan semua error sendiri (return false), jadi
  // tidak ada yang bisa sampai ke sini.
  final opened = await launchExternalUrl(uri);
  if (!opened) return 'Tidak ada aplikasi yang bisa membuka tautan ini.';
  return null;
}

/// ponytail: 400ms menutup animasi shade ColorOS. Upgrade: callback animasi shade.
Future<void> _waitForShadeToClose() async {
  final binding = WidgetsBinding.instance;
  if (binding.lifecycleState != AppLifecycleState.resumed) {
    final done = Completer<void>();
    late final AppLifecycleListener listener;
    listener = AppLifecycleListener(
      onResume: () {
        if (!done.isCompleted) done.complete();
      },
    );
    try {
      await done.future.timeout(const Duration(seconds: 2));
    } on TimeoutException {
      // Activity tidak resume; tetap coba buka.
    }
    listener.dispose();
  }
  await Future<void>.delayed(const Duration(milliseconds: 400));
}

/// Saat app baru dibuka, SplashPage memanggil `go('/')` dan membuang halaman
/// yang sudah dibuka di atasnya. Tunggu splash selesai dulu, baru buka tujuan
/// di atas beranda.
void _go(GoRouter router, String location) {
  if (!_onSplash(router)) {
    _push(router, location);
    return;
  }
  final delegate = router.routerDelegate;
  late final VoidCallback listener;
  listener = () {
    if (_onSplash(router)) return;
    delegate.removeListener(listener);
    // Tunggu notifikasi delegate selesai sebelum mengubah rute lagi.
    scheduleMicrotask(() => _push(router, location));
  };
  delegate.addListener(listener);
}

/// Jangan pakai `router.state`: melempar error saat belum ada rute termuat.
bool _onSplash(GoRouter router) {
  final config = router.routerDelegate.currentConfiguration;
  return config.isEmpty || config.uri.path == SplashRouter.splash.path;
}

void _push(GoRouter router, String location) {
  try {
    final targetPath = Uri.parse(location).path;
    // Sudah di halaman yang sama (mis. fallback inbox saat user di
    // /notifications) → jangan push lagi; stack jadi dobel tolol.
    if (router.state.uri.path == targetPath) {
      return;
    }
    router.push(location);
  } catch (e, st) {
    debugPrint('Notification navigation failed ($location): $e\n$st');
  }
}

/// `<kind>:<hostKey>:<photoRef>` -> rute host foto. Null bila format/kind tak dikenal.
String? _photoHostPath(String actionValue) {
  final parts = actionValue.split(':');
  if (parts.length < 2 || parts[1].isEmpty) return null;
  final host = parts[1];
  return switch (parts[0]) {
    'word' => '/words/$host?focus=activity',
    'place' => ExploreRouter.place.path.replaceFirst(':slug', host),
    'cuisine' => ExploreRouter.cuisineDetailPath(host),
    'usaha' => UsahaRouter.detailPath(host),
    'event' => EventRouter.detailPath(host),
    'tujuman' => TujumanRouter.shareDetailPath(host),
    _ => null,
  };
}
