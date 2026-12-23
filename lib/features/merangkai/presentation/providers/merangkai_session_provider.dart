import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/haptics/game_sfx.dart';
import '../../../../core/services/analytics_service.dart';
import '../../data/merangkai_api.dart';
import '../../data/merangkai_providers.dart';
import '../../data/merangkai_session_prefs.dart';
import '../../domain/hex_grid.dart';
import '../../domain/merangkai_models.dart';
import '../../domain/merangkai_path_flash.dart';
import '../../domain/merangkai_submit_id.dart';

class MerangkaiSessionState {
  const MerangkaiSessionState({
    required this.mode,
    this.session,
    this.loading = false,
    this.submitting = false,
    this.apiErrorCode,
    this.activePath = const [],
    this.flashPath = const [],
    this.pathFlashKind,
    this.checkingPath = const [],
  });

  final MerangkaiPlayMode mode;
  final MerangkaiSession? session;
  final bool loading;
  final bool submitting;
  final String? apiErrorCode;
  final List<HexCoord> activePath;
  final List<HexCoord> flashPath;
  final MerangkaiPathFlashKind? pathFlashKind;
  final List<HexCoord> checkingPath;

  MerangkaiSessionState copyWith({
    MerangkaiSession? session,
    bool? loading,
    bool? submitting,
    String? apiErrorCode,
    bool clearError = false,
    List<HexCoord>? activePath,
    List<HexCoord>? flashPath,
    MerangkaiPathFlashKind? pathFlashKind,
    List<HexCoord>? checkingPath,
    bool clearChecking = false,
    bool clearFlash = false,
  }) {
    return MerangkaiSessionState(
      mode: mode,
      session: session ?? this.session,
      loading: loading ?? this.loading,
      submitting: submitting ?? this.submitting,
      apiErrorCode: clearError ? null : apiErrorCode ?? this.apiErrorCode,
      activePath: activePath ?? this.activePath,
      flashPath: clearFlash ? const [] : flashPath ?? this.flashPath,
      pathFlashKind: clearFlash ? null : pathFlashKind ?? this.pathFlashKind,
      checkingPath: clearChecking ? const [] : checkingPath ?? this.checkingPath,
    );
  }
}

final merangkaiSessionProvider = NotifierProvider.autoDispose
    .family<MerangkaiSessionNotifier, MerangkaiSessionState, MerangkaiPlayMode>(
  MerangkaiSessionNotifier.new,
);

class MerangkaiSessionNotifier extends Notifier<MerangkaiSessionState> {
  MerangkaiSessionNotifier(this.mode);

  final MerangkaiPlayMode mode;
  late final MerangkaiApi _api = ref.read(merangkaiApiProvider);
  bool _syncingExpiry = false;

  @override
  MerangkaiSessionState build() {
    Future.microtask(() {
      if (!ref.mounted) return;
      unawaited(_start());
    });
    return MerangkaiSessionState(mode: mode, loading: true);
  }

  void setActivePath(List<HexCoord> path) {
    state = state.copyWith(
      activePath: path,
      clearFlash: path.isNotEmpty && state.flashPath.isNotEmpty,
    );
  }

  void clearApiError() {
    state = state.copyWith(clearError: true);
  }

  void flashPathError(List<HexCoord> path) {
    if (path.isEmpty) return;
    _pulsePath(path, MerangkaiPathFlashKind.error);
  }

  void _pulsePath(List<HexCoord> path, MerangkaiPathFlashKind kind) {
    state = state.copyWith(
      activePath: const [],
      flashPath: path,
      pathFlashKind: kind,
    );
    if (kind == MerangkaiPathFlashKind.success) {
      Timer(const Duration(milliseconds: 360), () {
        if (!ref.mounted) return;
        state = state.copyWith(clearFlash: true);
      });
    }
  }

  Future<MerangkaiSubmitResult?> submitPath(List<HexCoord> path) async {
    final session = state.session;
    if (session == null || state.submitting || session.isFinished) {
      return null;
    }
    state = state.copyWith(
      submitting: true,
      clearError: true,
      checkingPath: path,
      activePath: const [],
      clearFlash: true,
    );
    try {
      final result = await _api.submit(
        sessionId: session.sessionId,
        submitId: newMerangkaiSubmitId(),
        path: path,
      );
      if (!ref.mounted) return result;
      if (result.ok) {
        // Papan dibuka dari hasil submit; sesi lengkap menyusul di belakang
        // supaya waktu tantangan tidak habis menunggu jaringan.
        final next = _applyResult(state.session ?? session, path, result);
        state = state.copyWith(
          session: next,
          submitting: false,
          clearChecking: true,
        );
        _pulsePath(path, MerangkaiPathFlashKind.success);
        unawaited(
          AnalyticsService.instance.logMerangkaiWordFound(
            length: result.wordLength ?? 0,
          ),
        );
        if (next.isFinished) {
          _onFinished(next);
        } else {
          unawaited(GameSfx.success());
          AppHaptics.success();
        }
        unawaited(_reconcile(session.sessionId));
      } else {
        _pulsePath(path, MerangkaiPathFlashKind.error);
        state = state.copyWith(submitting: false, clearChecking: true);
        unawaited(GameSfx.miss());
        AppHaptics.light();
        if (result.code == 'NOT_IN_DICT') {
          unawaited(
            AnalyticsService.instance.logMerangkaiNotInDict(
              length: path.length,
            ),
          );
        }
      }
      return result;
    } catch (e) {
      // Jawaban bisa hilang setelah server menyimpan kata: samakan papan dulu
      // supaya jalur berikutnya tidak dibaca dari huruf yang sudah berubah.
      final refreshed = await _fetchSessionOrNull(session.sessionId);
      if (!ref.mounted) return null;
      final accepted =
          refreshed != null && refreshed.foundCount > session.foundCount;
      _pulsePath(
        path,
        accepted
            ? MerangkaiPathFlashKind.success
            : MerangkaiPathFlashKind.error,
      );
      state = state.copyWith(
        session: refreshed,
        submitting: false,
        clearChecking: true,
        apiErrorCode: accepted
            ? null
            : _errorCodeOf(e),
      );
      return null;
    }
  }

  String _errorCodeOf(Object e) =>
      e is MerangkaiApiException ? e.errorCode : 'MERANGKAI_REQUEST_FAILED';

  Future<MerangkaiSession?> _fetchSessionOrNull(String sessionId) async {
    try {
      return await _api.fetchSession(sessionId);
    } catch (_) {
      return null;
    }
  }

  /// Lemma asli dan huruf papan versi server menggantikan perkiraan lokal.
  /// Dilewati bila kata berikutnya sudah masuk; kata itu menyamakan sendiri.
  Future<void> _reconcile(String sessionId) async {
    final refreshed = await _fetchSessionOrNull(sessionId);
    if (!ref.mounted || refreshed == null) return;
    final current = state.session;
    if (current == null ||
        current.sessionId != refreshed.sessionId ||
        current.foundCount != refreshed.foundCount) {
      return;
    }
    if (current.isFinished) {
      // Sisa waktu saat menang jangan ikut berkurang.
      state = state.copyWith(session: current.copyWith(found: refreshed.found));
      return;
    }
    state = state.copyWith(session: refreshed);
    if (refreshed.isFinished) _onFinished(refreshed);
  }

  void _onFinished(MerangkaiSession session) {
    if (session.status == 'won') {
      unawaited(GameSfx.win());
      unawaited(AppHaptics.celebrate());
      unawaited(AnalyticsService.instance.logMerangkaiChallengeWin());
    } else {
      unawaited(GameSfx.lose());
      AppHaptics.medium();
      unawaited(AnalyticsService.instance.logMerangkaiChallengeLose());
    }
    unawaited(clearSavedSession());
  }

  MerangkaiSession _applyResult(
    MerangkaiSession session,
    List<HexCoord> path,
    MerangkaiSubmitResult result,
  ) {
    final word = path.map((c) => session.grid[cellIndex(c.r, c.c)]).join();
    final grid = [...session.grid];
    for (final rep in result.replacements ?? const <MerangkaiReplacement>[]) {
      grid[cellIndex(rep.r, rep.c)] = rep.letter;
    }
    final bonus = result.comboBonusSeconds ?? 0;
    return session.copyWith(
      grid: grid,
      endsAt: session.endsAt?.add(Duration(seconds: bonus)),
      foundCount: result.foundCount,
      status: result.status,
      secondsRemaining: result.secondsRemaining,
      found: [
        ...session.found,
        MerangkaiFoundWord(
          normalized: word.toLowerCase(),
          wordId: '',
          lemma: word.toLowerCase(),
        ),
      ],
    );
  }

  Future<void> _start() async {
    if (!ref.mounted) return;
    state = state.copyWith(loading: true, clearError: true);
    try {
      MerangkaiSession session;
      final saved = await MerangkaiSessionPrefs.readSessionId(mode);
      if (saved != null && saved.isNotEmpty) {
        try {
          session = await _api.fetchSession(saved);
        } on MerangkaiApiException {
          session = await _api.startSession(mode);
          await MerangkaiSessionPrefs.writeSessionId(mode, session.sessionId);
        }
      } else {
        session = await _api.startSession(mode);
        await MerangkaiSessionPrefs.writeSessionId(mode, session.sessionId);
      }
      if (!ref.mounted) return;
      state = state.copyWith(session: session, loading: false);
      unawaited(
        AnalyticsService.instance.logMerangkaiOpen(
          mode: merangkaiAnalyticsMode(mode),
        ),
      );
    } catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(loading: false, apiErrorCode: _errorCodeOf(e));
    }
  }

  /// Tombol coba lagi saat sesi gagal dibuka.
  Future<void> retryStart() async {
    if (state.loading) return;
    await _start();
  }

  Future<void> clearSavedSession() =>
      MerangkaiSessionPrefs.clear(mode);

  /// Sesi tantangan selesai: board baru, prefs diganti.
  Future<void> restartSession() async {
    if (state.loading) return;
    state = MerangkaiSessionState(mode: mode, loading: true);
    try {
      await MerangkaiSessionPrefs.clear(mode);
      final session = await _api.startSession(mode);
      await MerangkaiSessionPrefs.writeSessionId(mode, session.sessionId);
      if (!ref.mounted) return;
      state = state.copyWith(session: session, loading: false);
      unawaited(
        AnalyticsService.instance.logMerangkaiOpen(
          mode: merangkaiAnalyticsMode(mode),
        ),
      );
    } catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(loading: false, apiErrorCode: _errorCodeOf(e));
    }
  }

  /// Client timer habis: tarik status `lost` dari server.
  Future<void> syncFromServer() async {
    final session = state.session;
    if (session == null || _syncingExpiry) return;
    _syncingExpiry = true;
    try {
      final refreshed = await _api.fetchSession(session.sessionId);
      if (!ref.mounted) return;
      final wasFinished = state.session?.isFinished ?? false;
      state = state.copyWith(session: refreshed);
      if (refreshed.isFinished && !wasFinished) _onFinished(refreshed);
    } on MerangkaiApiException catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(apiErrorCode: e.errorCode);
    } finally {
      _syncingExpiry = false;
    }
  }
}