import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/analytics_service.dart';
import '../../data/tujuman_api.dart';
import '../../data/tujuman_providers.dart';
import '../../data/tujuman_streak_prefs.dart';
import '../../domain/tujuman_guess_id.dart';
import '../../domain/tujuman_models.dart';

class TujumanSessionState {
  const TujumanSessionState({
    required this.mode,
    this.puzzle,
    this.streak = 0,
    this.loading = false,
    this.submitting = false,
    this.errorCode,
    this.errorMessage,
    this.shakeInput = false,
  });

  final TujumanMode mode;
  final TujumanPuzzle? puzzle;
  final int streak;
  final bool loading;
  final bool submitting;
  final String? errorCode;
  final String? errorMessage;
  final bool shakeInput;

  TujumanSessionState copyWith({
    TujumanMode? mode,
    TujumanPuzzle? puzzle,
    int? streak,
    bool? loading,
    bool? submitting,
    String? errorCode,
    String? errorMessage,
    bool clearError = false,
    bool? shakeInput,
  }) {
    return TujumanSessionState(
      mode: mode ?? this.mode,
      puzzle: puzzle ?? this.puzzle,
      streak: streak ?? this.streak,
      loading: loading ?? this.loading,
      submitting: submitting ?? this.submitting,
      errorCode: clearError ? null : errorCode ?? this.errorCode,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      shakeInput: shakeInput ?? this.shakeInput,
    );
  }
}

final tujumanSessionProvider = NotifierProvider.autoDispose
    .family<TujumanSessionNotifier, TujumanSessionState, TujumanMode>(
  TujumanSessionNotifier.new,
);

class TujumanSessionNotifier extends Notifier<TujumanSessionState> {
  TujumanSessionNotifier(this.mode);

  final TujumanMode mode;
  late final TujumanApi _api = ref.read(tujumanApiProvider);

  @override
  TujumanSessionState build() {
    // Load setelah build - jangan mutate provider dari widget lifecycle.
    Future.microtask(() {
      if (!ref.mounted) return;
      unawaited(_load());
    });
    return TujumanSessionState(mode: mode, loading: true);
  }

  Future<void> reload() => _load();

  Future<void> _load() async {
    if (!ref.mounted) return;
    state = state.copyWith(loading: true, clearError: true, shakeInput: false);
    try {
      var streak = state.streak;
      if (mode == TujumanMode.daily) {
        streak = await TujumanStreakPrefs.syncOpenDaily();
      }
      final puzzle = mode == TujumanMode.daily
          ? await _api.fetchToday()
          : await _api.fetchPractice();
      if (!ref.mounted) return;
      state = state.copyWith(
        puzzle: puzzle,
        streak: streak,
        loading: false,
      );
      if (puzzle != null) {
        final logStart = mode == TujumanMode.daily || !puzzle.resumed;
        if (logStart) {
          unawaited(
            AnalyticsService.instance.log(
              AnalyticsEvents.tujumanStart,
              params: {
                'mode': mode == TujumanMode.daily ? 'daily' : 'practice',
              },
            ),
          );
        }
      }
    } on TujumanApiException catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(
        loading: false,
        errorCode: e.code,
        errorMessage: e.message,
      );
    } catch (_) {
      if (!ref.mounted) return;
      state = state.copyWith(
        loading: false,
        errorCode: 'NETWORK_ERROR',
        errorMessage: null,
      );
    }
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  void clearShake() {
    if (!state.shakeInput) return;
    state = state.copyWith(shakeInput: false);
  }

  Future<TujumanGuessResult?> submitGuess(String rawGuess) async {
    final puzzle = state.puzzle;
    if (puzzle == null || puzzle.play.finished) return null;
    final guess = rawGuess.trim();
    if (guess.isEmpty) return null;

    state = state.copyWith(submitting: true, clearError: true);
    final guessId = newTujumanGuessId();
    try {
      final result = await _api.submitGuess(
        puzzleId: puzzle.puzzleId,
        guess: guess,
        guessId: guessId,
      );
      if (!ref.mounted) return null;

      unawaited(
        AnalyticsService.instance.log(
          AnalyticsEvents.tujumanGuess,
          params: {
            'mode': mode == TujumanMode.daily ? 'daily' : 'practice',
          },
        ),
      );

      if (!result.isOk) {
        state = state.copyWith(
          submitting: false,
          shakeInput: result.reason == 'WRONG_LENGTH',
        );
        return result;
      }

      final nextGuesses = [
        ...puzzle.play.guesses,
        TujumanGuess(guess: guess.toUpperCase(), tiles: result.tiles ?? []),
      ];
      final play = puzzle.play.copyWith(
        status: result.playStatus,
        remaining: result.remaining,
        guesses: nextGuesses,
        solution: result.solution ?? puzzle.play.solution,
      );

      var streak = state.streak;
      if (mode == TujumanMode.daily) {
        if (result.playStatus == TujumanPlayStatus.won) {
          streak = await TujumanStreakPrefs.recordDailyWin();
          if (!ref.mounted) return null;
          unawaited(
            AnalyticsService.instance.log(
              AnalyticsEvents.tujumanWin,
              params: {'mode': 'daily'},
            ),
          );
        } else if (result.playStatus == TujumanPlayStatus.lost) {
          streak = await TujumanStreakPrefs.recordDailyLose();
          if (!ref.mounted) return null;
          unawaited(
            AnalyticsService.instance.log(
              AnalyticsEvents.tujumanLose,
              params: {'mode': 'daily'},
            ),
          );
        }
      } else {
        if (result.playStatus == TujumanPlayStatus.won) {
          unawaited(
            AnalyticsService.instance.log(
              AnalyticsEvents.tujumanWin,
              params: {'mode': 'practice'},
            ),
          );
        } else if (result.playStatus == TujumanPlayStatus.lost) {
          unawaited(
            AnalyticsService.instance.log(
              AnalyticsEvents.tujumanLose,
              params: {'mode': 'practice'},
            ),
          );
        }
      }

      state = state.copyWith(
        puzzle: puzzle.copyWith(play: play),
        streak: streak,
        submitting: false,
        shakeInput: false,
      );
      return result;
    } on TujumanApiException catch (e) {
      if (!ref.mounted) return null;
      if (e.code == 'ALREADY_FINISHED') {
        await _load();
        return null;
      }
      state = state.copyWith(
        submitting: false,
        errorCode: e.code,
        errorMessage: e.message,
      );
      return null;
    } catch (_) {
      if (!ref.mounted) return null;
      state = state.copyWith(
        submitting: false,
        errorCode: 'NETWORK_ERROR',
        errorMessage: null,
      );
      return null;
    }
  }
}
