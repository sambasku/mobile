import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/analytics_service.dart';
import '../../data/merangkai_api.dart';
import '../../data/merangkai_providers.dart';
import '../../data/merangkai_session_prefs.dart';
import '../../domain/hex_grid.dart';
import '../../domain/merangkai_models.dart';
import '../../domain/merangkai_submit_id.dart';

class MerangkaiSessionState {
  const MerangkaiSessionState({
    required this.mode,
    this.session,
    this.loading = false,
    this.submitting = false,
    this.errorMessage,
    this.activePath = const [],
    this.flashPath = const [],
  });

  final MerangkaiPlayMode mode;
  final MerangkaiSession? session;
  final bool loading;
  final bool submitting;
  final String? errorMessage;
  final List<HexCoord> activePath;
  final List<HexCoord> flashPath;

  MerangkaiSessionState copyWith({
    MerangkaiSession? session,
    bool? loading,
    bool? submitting,
    String? errorMessage,
    bool clearError = false,
    List<HexCoord>? activePath,
    List<HexCoord>? flashPath,
    bool clearFlash = false,
  }) {
    return MerangkaiSessionState(
      mode: mode,
      session: session ?? this.session,
      loading: loading ?? this.loading,
      submitting: submitting ?? this.submitting,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      activePath: activePath ?? this.activePath,
      flashPath: clearFlash ? const [] : flashPath ?? this.flashPath,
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
    state = state.copyWith(activePath: path);
  }

  Future<MerangkaiSubmitResult?> submitPath(List<HexCoord> path) async {
    final session = state.session;
    if (session == null || state.submitting || session.isFinished) {
      return null;
    }
    state = state.copyWith(submitting: true, clearError: true, activePath: []);
    try {
      final result = await _api.submit(
        sessionId: session.sessionId,
        submitId: newMerangkaiSubmitId(),
        path: path,
      );
      if (!ref.mounted) return result;
      if (result.ok) {
        var grid = [...session.grid];
        for (final rep in result.replacements ?? const []) {
          grid[cellIndex(rep.r, rep.c)] = rep.letter;
        }
        final refreshed = await _api.fetchSession(session.sessionId);
        if (!ref.mounted) return result;
        state = state.copyWith(
          session: refreshed.copyWith(grid: grid),
          submitting: false,
          flashPath: path,
        );
        Timer(const Duration(milliseconds: 320), () {
          if (!ref.mounted) return;
          state = state.copyWith(clearFlash: true);
        });
        unawaited(
          AnalyticsService.instance.logMerangkaiWordFound(
            length: result.wordLength ?? 0,
          ),
        );
        if (result.status == 'won') {
          unawaited(AnalyticsService.instance.logMerangkaiChallengeWin());
          unawaited(clearSavedSession());
        } else if (result.status == 'lost') {
          unawaited(AnalyticsService.instance.logMerangkaiChallengeLose());
          unawaited(clearSavedSession());
        }
      } else {
        state = state.copyWith(submitting: false);
        if (result.code == 'NOT_IN_DICT') {
          unawaited(
            AnalyticsService.instance.logMerangkaiNotInDict(
              length: path.length,
            ),
          );
        }
      }
      return result;
    } on MerangkaiApiException catch (e) {
      if (!ref.mounted) return null;
      state = state.copyWith(submitting: false, errorMessage: e.message);
      return null;
    }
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
          mode: mode == MerangkaiPlayMode.challenge ? 'tantangan' : 'bebas',
        ),
      );
    } on MerangkaiApiException catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(loading: false, errorMessage: e.message);
    }
  }

  Future<void> clearSavedSession() =>
      MerangkaiSessionPrefs.clear(mode);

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
      state = state.copyWith(errorMessage: e.message);
    } finally {
      _syncingExpiry = false;
    }
  }
}