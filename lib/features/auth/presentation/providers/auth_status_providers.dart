import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/models/speaker_status.dart';
import '../../../../core/network/network_providers.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/app_icon_badge.dart';
import '../../../../core/services/device_registration_holder.dart';
import '../../../../shared/state/local_form_draft_store.dart';
import '../../../edit_profile/domain/providers/edit_profile_domain_providers.dart';
import '../../../onboarding/data/speaker_status_prefs.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/providers/auth_domain_providers.dart';
import '../models/auth_status_state.dart';

part 'auth_status_providers.g.dart';

/// Status auth global (reaktif) dari AuthTokenStorage. Logout lewat sini
/// supaya Profile + router otomatis tahu user sudah jadi tamu.
///
/// keepAlive: sesi tidak boleh autoDispose saat pindah /login → / (gap
/// antar listener sempat cancel rebuild + sisakan cache isAuth:false).
@Riverpod(keepAlive: true)
class AuthStatusNotifier extends _$AuthStatusNotifier {
  @override
  Future<AuthStatusState> build() async {
    final storage = ref.watch(authTokenStorageProvider);
    final isAuth = await storage.getIsAuth();
    final user = await storage.getSessionUser();
    var state = AuthStatusState(
      isAuth: isAuth,
      username: user.username,
      displayName: user.displayName,
      role: user.role,
      userId: user.userId,
      avatarUrl: user.avatarUrl,
    );

    // #127: sesi bisa mati di luar notifier ini (mis. AuthInterceptor
    // _clearSession saat refresh terminal). Subscribe stream storage -
    // setIsAuth(false) dari jalur manapun harus langsung tercermin di UI,
    // bukan menunggu restart app.
    final sub = storage.authStateChanges.listen((isAuthNow) {
      if (isAuthNow) return; // login selalu lewat markLoggedIn (ada session).
      final current = this.state.value;
      if (current == null || !current.isAuth) return;
      this.state = AsyncData(current.copyWith(isAuth: false));
      unawaited(AnalyticsService.instance.setAnalyticsUserId(null));
    });
    ref.onDispose(sub.cancel);

    // Setelah migrate username→handle, prefs bisa masih simpan nama lama.
    // Sync dari GET /users/me supaya navigasi profil tidak 404.
    if (isAuth) {
      state = await _syncIdentityFromServer(state) ?? state;
      unawaited(AnalyticsService.instance.setAnalyticsUserId(state.userId));
    }
    return state;
  }

  /// Dipanggil langsung setelah login sukses (token sudah di storage).
  /// Hindari invalidate auth: reload async masih bawa previous isAuth:false
  /// → form KBBI/gambar sempat mengira user masih tamu.
  void markLoggedIn(AuthSession session) {
    state = AsyncData(
      AuthStatusState(
        isAuth: true,
        username: session.username,
        displayName: session.displayName,
        role: session.role,
        userId: session.userId,
        avatarUrl: session.avatarUrl,
        requiresLegalConsent: session.requiresConsent,
      ),
    );
    unawaited(AnalyticsService.instance.setAnalyticsUserId(session.userId));
    // Sama seperti logout: list keepAlive watch authStatus, cukup rebuild.
  }

  /// Timpa username/display_name/avatar dari server (atau JWT) ke prefs + state.
  /// No-op jika sama dengan sesi sekarang - hindari rebuild shell saat back
  /// dari halaman profil publik.
  Future<void> applySessionIdentity({
    required String username,
    String? displayName,
    String? avatarUrl,
  }) async {
    final trimmed = username.trim();
    if (trimmed.isEmpty) return;

    final current = state.value ?? const AuthStatusState();
    final storage = ref.read(authTokenStorageProvider);
    final user = await storage.getSessionUser();
    final nextDisplay = (displayName != null && displayName.trim().isNotEmpty)
        ? displayName.trim()
        : user.displayName;
    final nextAvatar = avatarUrl != null
        ? (avatarUrl.isNotEmpty ? avatarUrl : null)
        : user.avatarUrl;

    final sameUsername =
        (current.username?.trim() ?? user.username)?.toLowerCase() ==
        trimmed.toLowerCase();
    final sameDisplay =
        (current.displayName ?? user.displayName) == nextDisplay;
    final sameAvatar = (current.avatarUrl ?? user.avatarUrl) == nextAvatar;
    if (sameUsername && sameDisplay && sameAvatar) return;

    await storage.saveSessionUser(
      username: trimmed,
      displayName: nextDisplay,
      role: user.role ?? current.role,
      userId: user.userId ?? current.userId,
      avatarUrl: nextAvatar,
    );

    state = AsyncData(
      current.copyWith(
        isAuth: true,
        username: trimmed,
        displayName: nextDisplay,
        clearDisplayName: nextDisplay == null,
        avatarUrl: nextAvatar,
        clearAvatarUrl: nextAvatar == null,
      ),
    );
  }

  /// Update display name setelah edit profil tanpa reload storage penuh.
  Future<void> setDisplayName(String? displayName) async {
    final current = state.value ?? const AuthStatusState();
    final storage = ref.read(authTokenStorageProvider);
    final user = await storage.getSessionUser();
    final next = (displayName != null && displayName.trim().isNotEmpty)
        ? displayName.trim()
        : null;
    final username = (user.username ?? current.username)?.trim();
    if (username != null && username.isNotEmpty) {
      await storage.saveSessionUser(
        username: username,
        displayName: next,
        role: user.role,
        userId: user.userId,
        avatarUrl: user.avatarUrl,
      );
    }
    state = AsyncData(
      current.copyWith(clearDisplayName: true).copyWith(displayName: next),
    );
  }

  /// Update avatar setelah upload/hapus tanpa reload storage penuh.
  Future<void> setAvatarUrl(String? avatarUrl) async {
    final current = state.value ?? const AuthStatusState();
    final storage = ref.read(authTokenStorageProvider);
    final user = await storage.getSessionUser();
    final next = (avatarUrl != null && avatarUrl.isNotEmpty) ? avatarUrl : null;
    final username = (user.username ?? current.username)?.trim();
    if (username != null && username.isNotEmpty) {
      await storage.saveSessionUser(
        username: username,
        displayName: user.displayName,
        role: user.role,
        userId: user.userId,
        avatarUrl: next,
      );
    }
    state = AsyncData(
      current.copyWith(clearAvatarUrl: true).copyWith(avatarUrl: next),
    );
  }

  Future<AuthStatusState?> _syncIdentityFromServer(
    AuthStatusState current,
  ) async {
    try {
      final result = await ref.read(getMyProfileUseCaseProvider).call();
      return await result.match((_) async => null, (profile) async {
        // #258: sync speaker_status lokal ↔ server (server menang bila set).
        await _syncSpeakerStatus(profile.speakerStatus);
        final storage = ref.read(authTokenStorageProvider);
        final user = await storage.getSessionUser();
        final nextAvatar = profile.avatarUrl ?? user.avatarUrl;
        final sameUsername =
            current.username?.toLowerCase() == profile.username.toLowerCase();
        final sameDisplay = current.displayName == profile.displayName;
        final sameAvatar = current.avatarUrl == nextAvatar;
        // requires_consent harus ikut dievaluasi walau identitas sama -
        // naiknya versi legal tidak mengubah identitas tapi harus tetap
        // memunculkan sheet (sumber kebenaran /users/me, bukan flag login).
        final sameConsent =
            current.requiresLegalConsent == profile.requiresConsent;
        if (sameUsername && sameDisplay && sameAvatar && sameConsent) {
          // Sudah sinkron - jangan tulis prefs / emit state baru.
          return current;
        }
        await storage.saveSessionUser(
          username: profile.username,
          displayName: profile.displayName,
          role: user.role ?? current.role,
          userId: user.userId ?? current.userId,
          avatarUrl: nextAvatar,
        );
        return current.copyWith(
          username: profile.username,
          displayName: profile.displayName,
          avatarUrl: nextAvatar,
          requiresLegalConsent: profile.requiresConsent,
        );
      });
    } catch (_) {
      return null;
    }
  }

  /// Lokal → server hanya jika server masih null; server set → mirror lokal.
  Future<void> _syncSpeakerStatus(SpeakerStatus? serverStatus) async {
    try {
      if (serverStatus != null) {
        await SpeakerStatusPrefs.mirrorFromServer(serverStatus);
        return;
      }
      final local =
          SpeakerStatusPrefs.value ?? await SpeakerStatusPrefs.read();
      if (local == null) return;
      if (!ref.mounted) return;
      await ref.read(updateMyProfileUseCaseProvider).call(
            speakerStatus: local.wire,
          );
    } catch (_) {
      // Jangan gagalkan login/sync identitas karena speaker status.
    }
  }

  /// Paksa sync identitas dari server (dipakai sebelum buka profil publik).
  Future<String?> ensureUsernameForProfile() async {
    final current = state.value;
    if (current == null || !current.isAuth) return null;

    final synced = await _syncIdentityFromServer(current);
    if (synced == null) return current.username?.trim();

    // Hanya emit jika benar-benar berubah (hindari jank animasi back).
    final changed =
        synced.username != current.username ||
        synced.displayName != current.displayName ||
        synced.avatarUrl != current.avatarUrl ||
        synced.requiresLegalConsent != current.requiresLegalConsent;
    if (changed) {
      state = AsyncData(synced);
    }
    return synced.username?.trim();
  }

  Future<void> logout() async {
    final current = state.value ?? const AuthStatusState();
    state = AsyncData(current.copyWith(isLoggingOut: true));

    // Detach FCM dulu (butuh access token masih valid). Jika access sudah
    // expired, PATCH /device/revoke dapat 401 - AuthInterceptor skip refresh
    // untuk path itu supaya tidak infinite loop.
    await DeviceRegistrationHolder.instance?.revokeBestEffort();

    await ref.read(authLogoutUseCaseProvider).call();

    state = const AsyncData(AuthStatusState(isAuth: false));
    unawaited(syncAppIconBadge(0));
    AnalyticsService.instance.log(AnalyticsEvents.authLogout);
    unawaited(AnalyticsService.instance.setAnalyticsUserId(null));
    // Draft lokal (PII): hapus best-effort, jangan blokir navigasi logout
    // (path_provider bisa MissingPlugin/hang di test tanpa mock).
    unawaited(LocalFormDraftStore.instance.clearAll());
    // Jangan invalidate bookmark/kontribusi/notifikasi: mereka sudah
    // `watch` authStatus. Invalidate saat rebuild → circular Riverpod 3.
  }
}
