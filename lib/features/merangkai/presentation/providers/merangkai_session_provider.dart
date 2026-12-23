import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/services/analytics_service.dart';
import '../merangkai_sfx.dart';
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
        // Kata sudah diterima server. Gagal menarik sesi terbaru bukan
        // kegagalan submit, jadi pakai hasil submit sebagai cadangan.
        final refreshed = await _fetchSessionOrNull(session.sessionId);
        if (!ref.mounted) return result;
        state = state.copyWith(
          session: refreshed ?? _applyResult(session, path, result),
          submitting: false,
          clearChecking: true,
        );
        _pulsePath(path, MerangkaiPathFlashKind.success);
        unawaited(MerangkaiSfx.wordSuccess());
        AppHaptics.success();
        unawaited(
          AnalyticsService.instance.logMerangkaiWordFound(
            length: result.wordLength ?? 0,
          ),
        );
        if (result.status == 'won') {
          unawaited(MerangkaiSfx.challengeWon());
          unawaited(AppHaptics.celebrate());
          unawaited(AnalyticsService.instance.logMerangkaiChallengeWin());
          unawaited(clearSavedSession());
        } else if (result.status == 'lost') {
          AppHaptics.medium();
          unawaited(AnalyticsService.instance.logMerangkaiChallengeLose());
          unawaited(clearSavedSession());
        }
      } else {
        _pulsePath(path, MerangkaiPathFlashKind.error);
        state = state.copyWith(submitting: false, clearChecking: true);
        unawaited(MerangkaiSfx.wordMiss());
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
            : e is MerangkaiApiException
            ? e.errorCode
            : 'MERANGKAI_REQUEST_FAILED',
      );
      return null;
    }
  }

  Future<MerangkaiSession?> _fetchSessionOrNull(String sessionId) async {
    try {
      return await _api.fetchSession(sessionId);
    } catch (_) {
      return null;
    }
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
    return session.copyWith(
      grid: grid,
      foundCount: result.foundCount,
      status: result.status,
      secondsRemaining: result.secondsRemaining,
      found: [
        ...session.found,
        MerangkaiFoundWord(
          normalized: word,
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
    } on MerangkaiApiException catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(loading: false, apiErrorCode: e.errorCode);
    }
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
    } on MerangkaiApiException catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(loading: false, apiErrorCode: e.errorCode);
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
      state = state.copyWith(session: refreshed);
      if (refreshed.isFinished) {
        unawaited(clearSavedSession());
        if (refreshed.status == 'lost') {
          unawaited(AnalyticsService.instance.logMerangkaiChallengeLose());
        } else if (refreshed.status == 'won') {
          unawaited(AnalyticsService.instance.logMerangkaiChallengeWin());
        }
      }
    } on MerangkaiApiException catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(apiErrorCode: e.errorCode);
    } finally {
      _syncingExpiry = false;
    }
  }
}