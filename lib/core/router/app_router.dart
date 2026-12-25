import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';

import '../../shared/widgets/interaction_motion.dart';
import '../haptics/app_haptics.dart';
import '../widgets/shell_orientation.dart';
import 'shell_sidebar.dart';
import '../../features/about/about_router.dart';
import '../../features/achievement/achievement_router.dart';
import '../../features/activity/presentation/pages/activity_page.dart';
import '../../features/baleho/baleho_router.dart';
import '../../features/baleho/presentation/pages/baleho_page.dart';
import '../../features/admin_analytics/admin_analytics_router.dart';
import '../../features/auth/auth_router.dart';
import '../../features/auth/presentation/providers/auth_status_providers.dart';
import '../../features/auth/presentation/widgets/legal_consent_sheet.dart';
import '../../features/bookmark/bookmark_router.dart';
import '../../features/my_comments/my_comments_router.dart';
import '../../features/my_votes/my_votes_router.dart';
import '../../features/change_password/change_password_router.dart';
import '../../features/set_password/set_password_router.dart';
import '../../features/delete_account/delete_account_router.dart';
import '../../features/edit_profile/edit_profile_router.dart';
import '../../features/linked_accounts/linked_accounts_router.dart';
import '../../features/contribution/contribution_router.dart';
import '../../features/encyclopedia/encyclopedia_router.dart';
import '../../features/tutur_adat/tutur_adat_router.dart';
import '../../features/dictionary/dictionary_router.dart';
import '../../features/hot_topics/hot_topics_router.dart';
import '../../features/share/domain/public_web_link.dart';
import '../../features/my_contributions/my_contributions_router.dart';
import '../../features/notification/notification_router.dart';
import '../../features/explore/explore_router.dart';
import '../../features/explore/presentation/pages/explore_page.dart';
import '../../features/event/event_router.dart';
import '../../features/layanan/layanan_router.dart';
import '../../features/karya/karya_router.dart';
import '../../features/usaha/usaha_router.dart';
import '../../features/dictionary/presentation/pages/home_search_page.dart';
import '../../features/dictionary/presentation/providers/latest_words_providers.dart';
import '../../features/onboarding/data/onboarding_prefs.dart';
import '../../features/onboarding/onboarding_router.dart';
import '../../features/settings/settings_router.dart';
import '../../l10n/app_localizations.dart';
import '../../core/feature_flags.dart';
import '../../core/i18n/locale_prefs.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/report_bug/report_bug_router.dart';
import '../../features/review/presentation/providers/review_suggestions_providers.dart';
import '../../features/review/review_router.dart';
import '../../features/search_miss/search_miss_router.dart';
import '../../features/vote/periksa_kata_router.dart';
import '../../features/activity/activity_router.dart';
import '../../features/discussion/discussion_router.dart';
import '../../features/jinye/jinye_router.dart';
import '../../features/bekesah/bekesah_router.dart';
import '../../features/hashtag/hashtag_router.dart';
import '../../features/search_hub/search_hub_router.dart';
import '../../features/entertainment/entertainment_router.dart';
import '../../features/tujuman/tujuman_router.dart';
import '../../features/merangkai/merangkai_router.dart';
import '../../features/bejelujor/bejelujor_router.dart';
import '../../features/user_profile/user_profile_router.dart';
import '../../features/voice/presentation/providers/voice_room_provider.dart';
import '../../features/voice/presentation/widgets/voice_room_mini_bar.dart';
import '../../features/verifier_application/verifier_application_router.dart';
import '../../shared/splash/splash_router.dart';
import '../network/auth_token_storage.dart';
import '../services/analytics_route_observer.dart';
import '../utils/tabfreeze_log.dart';
import 'router_keyboard_guard.dart';

/// Router utama (pola jnn_mobile):
/// - redirect onboarding first-install + auth
/// - StatefulShellRoute = 4 tab: Home, Eksplorasi, Kontribusi, Profil
/// - cold start: onboarding jika belum selesai, selain itu HOME
class AppRouter {
  AppRouter._();

  /// Root navigator key - dipakai DevToolOverlay untuk push di atas GoRouter.
  static final rootNavigatorKey = GlobalKey<NavigatorState>();

  static final AuthTokenStorage _tokenStorage = AuthTokenStorage.instance;

  static final GoRouter router = GoRouter(
    navigatorKey: rootNavigatorKey,
    // Cold start: splash branded dulu; SplashPage lalu go('/') + redirect biasa.
    initialLocation: SplashRouter.splash.path,
    observers: analyticsNavigatorObservers(),
    routes: [
      ...SplashRouter.routes,
      ...OnboardingRouter.routes,
      ...AuthRouter.routes,
      ...ChangePasswordRouter.routes,
      ...SetPasswordRouter.routes,
      ...DeleteAccountRouter.routes,
      ...EditProfileRouter.routes,
      ...LinkedAccountsRouter.routes,
      ...AboutRouter.routes,
      ...DictionaryRouter.routes,
      ...HotTopicsRouter.routes,
        ...EncyclopediaRouter.routes,
      ...TuturAdatRouter.routes,
      ...ContributionRouter.routes,
      ...MyContributionsRouter.routes,
      ...NotificationRouter.routes,
      ...BookmarkRouter.routes,
      ...MyVotesRouter.routes,
      ...MyCommentsRouter.routes,
      ...UserProfileRouter.routes,
      ...VerifierApplicationRouter.routes,
      ...ReportBugRouter.routes,
      ...DiscussionRouter.routes,
      ...JinyeRouter.routes,
      ...BekesahRouter.routes,
      ...HashtagRouter.routes,
      ...SearchHubRouter.routes,
      ...EntertainmentRouter.routes,
      ...TujumanRouter.routes,
      ...MerangkaiRouter.routes,
      ...BejelujorRouter.routes,
      ...ReviewRouter.routes,
      ...AdminAnalyticsRouter.routes,
      ...SearchMissRouter.routes,
      ...PeriksaKataRouter.routes,
      ...ExploreRouter.routes,
      ...EventRouter.routes,
      ...UsahaRouter.routes,
      ...BalehoRouter.routes,
      ...LayananRouter.routes,
      ...KaryaRouter.routes,
      ...ActivityRouter.routes,
      ...AchievementRouter.routes,
  ...SettingsRouter.routes,
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            _HomeShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                name: 'HomeRouter.search',
                builder: (context, state) => const HomeSearchPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: ExploreRouter.hub.path,
                name: ExploreRouter.hub.name,
                // Tanpa padding luar: hero full-bleed. Header + grid di-pad
                // di dalam ExplorePage.
                builder: (context, state) => const ExplorePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/baleho',
                name: 'BalehoRouter.hub',
                builder: (context, state) {
                  final slide = int.tryParse(
                        state.uri.queryParameters['slide'] ?? '',
                      ) ??
                      1;
                  final refName = state.uri.queryParameters['ref'];
                  return BalehoPage(
                    initialSlide: slide == 2 ? 1 : 0,
                    referralUsername: refName,
                  );
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/action',
                name: 'ActionRouter.activity',
                // Tanpa gutter: ActionChipsRow full-bleed seperti Home
                // (gutter dipasang di dalam halaman).
                builder: (context, state) => const ActivityPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                name: 'ProfileRouter.profile',
                // Tanpa gutter: cover profil full-bleed (gutter dipasang
                // di dalam halaman, bukan di shell).
                builder: (context, state) => const ProfilePage(),
              ),
            ],
          ),
        ],
      ),
    ],
    redirect: _redirect,
    errorBuilder: (context, state) => FScaffold(
      childPad: true,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Text(
            AppLocalizations.of(context).routerNotFound(state.uri.path),
          ),
        ),
      ),
    ),
  );

  // Side-effect: pasang listener keyboard sekali saat router dibuat.
  // ignore: unused_field
  static final bool _keyboardGuardAttached = _attachKeyboardGuard();

  static bool _attachKeyboardGuard() {
    attachRouterKeyboardGuard(router);
    return true;
  }

  /// Tamu BOLEH pakai app (pencarian publik). Redirect:
  /// - onboarding belum selesai → /onboarding (kecuali deep link publik / auth)
  /// - onboarding selesai tapi masih di /onboarding → HOME
  /// - user sudah login tapi masih di /login → HOME
  /// - tamu di /profile → /login (hindari layout guest yang membingungkan)
  /// Register, verify-email, forgot/reset tidak di-redirect: daftar akun
  /// baru boleh terjadi meski sesi lama ada, dan tautan reset dari email
  /// harus tetap bisa dibuka.
  /// Deadline global: await apa pun di redirect yang macet (storage,
  /// jaringan) tidak boleh mengunci GoRouter selamanya - semua navigasi
  /// berikutnya diabaikan selama redirect pending. Fail-open (null) =
  /// navigasi tetap jalan.
  static Future<String?> _redirect(BuildContext context, GoRouterState state) {
    return _redirectInner(context, state).timeout(
      const Duration(seconds: 5),
      onTimeout: () {
        tfLog('redirect timeout ${state.uri.path} -> null (dilanjutkan)');
        return null;
      },
    );
  }

  static Future<String?> _redirectInner(
    BuildContext context,
    GoRouterState state,
  ) async {
    final loc = state.matchedLocation;
    final path = state.uri.path;
    // Biarkan splash tampil penuh; navigasi keluar dari SplashPage sendiri.
    if (loc == SplashRouter.splash.path || path == SplashRouter.splash.path) {
      return null;
    }
    // HTTPS / custom scheme: /hapus-akun → rute native hapus akun.
    // Query tak dipakai halaman delete-account - jangan diteruskan (#70).
    if (path == '/hapus-akun' || loc == '/hapus-akun') {
      return '/delete-account';
    }

    // URL web publik undangan = /bejelujur/invite/:token → rute app bejelujor.
    // Cover custom scheme / path-only (tanpa http) yang tidak masuk mapper HTTPS.
    if (path.startsWith('/bejelujur/invite/')) {
      final token = path.substring('/bejelujur/invite/'.length);
      if (token.isNotEmpty) return '/bejelujor/invite/$token';
    }

    // HTTPS share web (kata, wisata, kuliner, usaha, acara, profil, undangan).
    final publicWebLink = nativeAppPathFromPublicWebUri(state.uri);
    if (publicWebLink != null) return publicWebLink;

    final onboardingDone = OnboardingPrefs.done;
    final localeChosen = LocalePrefs.chosen;
    final isOnboarding = loc == OnboardingRouter.onboarding.path;
    final isLanguage = loc == OnboardingRouter.language.path;
    final isSettingsLanguage = loc == SettingsRouter.language.path;
    final isDeepLinkFriendly = _isDeepLinkFriendlyPath(path);
    final multiLang = FeatureFlags.multiLanguageEnabled;

    // Multi-bahasa off: jangan tampilkan picker; lanjutkan onboarding biasa.
    if (!multiLang && (isLanguage || isSettingsLanguage)) {
      return onboardingDone
          ? '/'
          : OnboardingRouter.onboarding.path;
    }

    // Slide 0 bahasa (MOBILE-I18N §7): wajib sebelum pengalaman kamus.
    // Prioritas di atas onboarding: user existing yang sudah menyelesaikan
    // onboarding lama tapi belum pernah memilih bahasa (upgrade) tetap
    // diarahkan ke sana dulu. Skip bila flag multi-bahasa mati.
    if (multiLang && !localeChosen && !isLanguage) {
      return OnboardingRouter.language.path;
    }
    if (!onboardingDone && !isOnboarding && !isLanguage && !isDeepLinkFriendly) {
      return OnboardingRouter.onboarding.path;
    }
    if (onboardingDone && isOnboarding) {
      return '/';
    }

    // Jangan await getIsAuth (prefs + Keychain) di setiap pop/push.
    // Hanya perlu saat gate login/profil - selain itu delay-nya terasa
    // sebagai lag back dari search-miss / ruang diskusi.
    final needsAuthGate =
        loc == AuthRouter.login.path || loc == '/profile' || path == '/profile';
    if (needsAuthGate) {
      final isAuth = await _tokenStorage.getIsAuthForGate();
      if (isAuth && loc == AuthRouter.login.path) {
        tfLog('redirect $loc -> / auth=true');
        return '/';
      }
      if (!isAuth && (loc == '/profile' || path == '/profile')) {
        tfLog('redirect $loc -> ${AuthRouter.login.path} auth=false');
        return AuthRouter.login.path;
      }
    }

    // Halaman Pencapaian butuh sesi; tamu diarahkan ke login seperti profil.
    if (loc == AchievementRouter.list.path) {
      final isAuth = await _tokenStorage.getIsAuthForGate();
      if (!isAuth) {
        tfLog('redirect $loc -> ${AuthRouter.login.path} auth=false');
        return AuthRouter.login.path;
      }
    }

    // Buat Jinye: wajib login (strip bisa sisa CTA stale setelah logout).
    if (loc == JinyeRouter.create.path || path == JinyeRouter.create.path) {
      final isAuth = await _tokenStorage.getIsAuthForGate();
      if (!isAuth) {
        tfLog('redirect $loc -> ${AuthRouter.login.path} auth=false');
        return AuthRouter.login.path;
      }
    }

    // Feed dan tulis Bekesah butuh sesi. Detail tetap bisa dibuka tamu.
    if (loc == BekesahRouter.feed.path ||
        path == BekesahRouter.feed.path ||
        loc == BekesahRouter.compose.path ||
        path == BekesahRouter.compose.path) {
      final isAuth = await _tokenStorage.getIsAuthForGate();
      if (!isAuth) {
        tfLog('redirect $loc -> ${AuthRouter.login.path} auth=false');
        return AuthRouter.login.path;
      }
    }

    return null;
  }

  /// Path yang boleh dibuka dari deep link sebelum onboarding selesai.
  static bool _isDeepLinkFriendlyPath(String path) {
    if (path == AuthRouter.resetPassword.path ||
        path == AuthRouter.forgotPassword.path ||
        path == AuthRouter.verifyEmail.path ||
        path == AuthRouter.register.path ||
        path == AuthRouter.termsWebView.path ||
        path == AuthRouter.githubOauthCallback.path ||
        path == DeleteAccountRouter.deleteAccount.path ||
        path == '/hapus-akun') {
      return true;
    }
    if (nativeAppPathFromPublicWebUri(Uri(path: path)) != null) return true;
    if (path.startsWith('/huruf/')) return true;
    if (path.startsWith('/explore/place/')) return true;
    if (path.startsWith('/explore/cuisine/')) return true;
    if (path.startsWith('/acara')) return true;
    if (path.startsWith('/usaha/')) return true;
    if (path.startsWith('/discussions')) return true;
    if (path.startsWith('/jinye')) return true;
    if (path.startsWith('/bekesah')) return true;
    if (path.startsWith('/entertainment')) return true;
    if (path.startsWith('/bejelujor/invite/') ||
        path.startsWith('/bejelujur/invite/')) {
      return true;
    }
    return false;
  }
}

/// Buka tab Profil: tunggu hydrate auth bila masih loading, lalu gate
/// storage (sama seperti redirect). Jangan treat AsyncLoading sebagai tamu.
Future<void> _openProfileBranch(
  BuildContext context,
  WidgetRef ref,
  StatefulNavigationShell navigationShell,
) async {
  final async = ref.read(authStatusProvider);
  if (async.isLoading) {
    try {
      final status = await ref
          .read(authStatusProvider.future)
          .timeout(const Duration(seconds: 5));
      if (!context.mounted) return;
      if (status.isAuth) {
        navigationShell.goBranch(4);
        return;
      }
    } on TimeoutException {
      tfLog('profile authStatus timeout');
    } catch (_) {
      // Fall through ke gate storage.
    }
  } else if (async.value?.isAuth == true) {
    navigationShell.goBranch(4);
    return;
  }

  final ok = await AppRouter._tokenStorage.getIsAuthForGate();
  if (!context.mounted) return;
  if (!ok) {
    context.push(AuthRouter.login.path);
    return;
  }
  navigationShell.goBranch(4);
}

/// Shell 5 tab bottom navigation (Forui) - Baleho di posisi ke-3.
class _HomeShell extends ConsumerWidget {
  const _HomeShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final pendingReview = ref.watch(reviewHubHasPendingProvider).value ?? false;
    final voiceConnected = ref.watch(
      voiceRoomProvider.select((s) => s.isInSession),
    );

    // Consent legal: server (GET /users/me) yang jadi sumber kebenaran.
    // Sheet non-dismissible - user agree dulu atau keluar.
    //
    // Pakai post-frame di setiap build, BUKAN ref.listen: setelah login
    // sosial `markLoggedIn` menyetel requiresLegalConsent=true SEBELUM
    // shell ini mount, jadi listener tidak pernah melihat transisi
    // false->true dan user lolos tanpa sheet sampai restart. Guard
    // idempoten di showLegalConsentSheet mencegah sheet ganda.
    final needsConsent = ref.watch(
      authStatusProvider.select((s) => s.value?.requiresLegalConsent ?? false),
    );
    if (needsConsent) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        unawaited(showLegalConsentSheet(context, ref));
      });
    }
    void onSelect(int index) {
      if (index != navigationShell.currentIndex) {
        AppHaptics.selection();
      }
      // IndexedStack menyimpan fokus search → keyboard ikut "nempel"
      // saat ganti tab / setelah hot reload. Unfocus dulu.
      FocusManager.instance.primaryFocus?.unfocus();
      // Tamu ketuk Profil → login. AsyncLoading ≠ tamu: tunggu
      // hydrate / gate di _openProfileBranch (#301).
      if (index == 4) {
        final async = ref.read(authStatusProvider);
        if (async case AsyncData(:final value) when value.isAuth) {
          navigationShell.goBranch(4);
          return;
        }
        unawaited(_openProfileBranch(context, ref, navigationShell));
        return;
      }
      final openingHome = index == 0 && navigationShell.currentIndex != 0;
      navigationShell.goBranch(index);
      if (openingHome) {
        // keepAlive + IndexedStack tidak membangun ulang Home, jadi
        // kata yang baru disetujui tetap tersembunyi sampai di-refresh.
        // WOTD TIDAK di-invalidate: pilihan harian deterministik per
        // tanggal WIB + server kirim Cache-Control, invalidate cuma
        // membuang keepAlive tanpa hasil berbeda.
        ref.read(latestWordsProvider.notifier).load();
      }
    }

    final tabs = <({Widget icon, String label})>[
      (icon: const Icon(FLucideIcons.house), label: l10n.navHome),
      (icon: const Icon(FLucideIcons.compass), label: l10n.navExplore),
      (icon: const Icon(FLucideIcons.layoutGrid), label: l10n.navBaleho),
      (icon: const Icon(FLucideIcons.circlePlus), label: l10n.navContribute),
      (
        icon: pendingReview
            ? const _ProfileNavIcon(showDot: true)
            : const Icon(FLucideIcons.userRound),
        label: l10n.navProfile,
      ),
    ];
    // Landscape (tablet / HP miring): nav pindah ke sidebar kiri (#373).
    final isLandscape = isLandscapeOf(context);

    // resizeToAvoidBottomInset false: keyboard tidak dorong bottom nav
    // (nested scaffold + inset = overflow / "geser drawer")
    // footerDecoration dikosongkan - FBottomNavigationBar sudah punya top border
    //
    // Overlay root (search-miss, discussion, …): pause ticker shell.
    // ModalRoute.isCurrent sering tetap true di dalam StatefulShellRoute,
    // jadi sinyalnya rootNavigator.canPop.
    // Jangan flip TickerMode di build overlay: resume subscription Riverpod
    // di situ memanggil setState pada ProviderScope (markNeedsBuild).
    return _DeferredShellTicker(
      child: RepaintBoundary(
        child: FScaffold(
          // childPad false: tab Home butuh area full-bleed untuk carousel
          // pengumuman (pola word_detail_page). Tab lain dibungkus padding
          // manual di builder-nya masing-masing.
          childPad: false,
          resizeToAvoidBottomInset: false,
          scaffoldStyle: .delta(
            footerDecoration: .value(const BoxDecoration()),
          ),
          sidebar: isLandscape
              ? ShellSidebar(
                  currentIndex: navigationShell.currentIndex,
                  tabs: tabs,
                  onSelect: onSelect,
                )
              : null,
          footer: isLandscape
              ? null
              : FBottomNavigationBar(
                  index: navigationShell.currentIndex,
                  onChange: onSelect,
                  children: [
                    for (final (i, tab) in tabs.indexed)
                      FBottomNavigationBarItem(
                        icon: SelectionPop(
                          selected: navigationShell.currentIndex == i,
                          child: tab.icon,
                        ),
                        label: Text(tab.label),
                      ),
                  ],
                ),
          child: Builder(
            builder: (context) {
              final onChatTab =
                  GoRouterState.of(context).uri.path ==
                  DiscussionRouter.chat.path;
              return Stack(
                children: [
                  // Landscape: header halaman hilang (pindah ke sidebar), jadi
                  // konten sendiri yang jaga inset status bar / notch kanan /
                  // gesture bar.
                  TabContentTransition(
                    index: navigationShell.currentIndex,
                    child: isLandscape
                        ? SafeArea(left: false, child: navigationShell)
                        : navigationShell,
                  ),
                  if (voiceConnected && !onChatTab)
                    const Positioned(
                      left: 12,
                      right: 12,
                      bottom: 8,
                      child: VoiceRoomMiniBar(),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Ticker shell ikut route root, tapi perubahan `enabled` ditunda ke frame
/// berikut. `routerDelegate` memberitahu listener di tengah rebuild overlay;
/// flip sinkron di situ me-resume provider yang sedang di-pause dan
/// Riverpod 3 memanggil setState pada [UncontrolledProviderScope].
class _DeferredShellTicker extends StatefulWidget {
  const _DeferredShellTicker({required this.child});

  final Widget child;

  @override
  State<_DeferredShellTicker> createState() => _DeferredShellTickerState();
}

class _DeferredShellTickerState extends State<_DeferredShellTicker> {
  var _enabled = true;
  var _queued = false;

  @override
  void initState() {
    super.initState();
    AppRouter.router.routerDelegate.addListener(_onRouter);
    _onRouter();
  }

  @override
  void dispose() {
    AppRouter.router.routerDelegate.removeListener(_onRouter);
    super.dispose();
  }

  void _onRouter() {
    if (_queued) return;
    _queued = true;
    // addPostFrameCallback TIDAK menjadwalkan frame: notifikasi delegate
    // saat app idle bisa meninggalkan _enabled stale (shell ter-pause
    // permanen) sampai frame lain datang secara kebetulan.
    SchedulerBinding.instance.scheduleFrame();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _queued = false;
      if (!mounted) return;
      final obscured =
          AppRouter.rootNavigatorKey.currentState?.canPop() ?? false;
      final next = !obscured;
      if (next != _enabled) {
        final loc = AppRouter.router.routerDelegate.currentConfiguration.uri;
        tfLog('ticker enabled=$next canPop=$obscured loc=$loc');
        setState(() => _enabled = next);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return TickerMode(enabled: _enabled, child: widget.child);
  }
}

class _ProfileNavIcon extends StatelessWidget {
  const _ProfileNavIcon({required this.showDot});

  final bool showDot;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        const Icon(FLucideIcons.userRound),
        if (showDot)
          const Positioned(
            right: -2,
            top: -2,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Color(0xFFF59E0B),
                shape: BoxShape.circle,
              ),
              child: SizedBox(width: 8, height: 8),
            ),
          ),
      ],
    );
  }
}
