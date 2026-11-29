import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/analytics_service.dart';
import '../../data/petakate_api.dart';
import '../../data/petakate_providers.dart';
import '../../data/petakate_streak_prefs.dart';
import '../../domain/petakate_guess_id.dart';
import '../../domain/petakate_models.dart';

class PetakateSessionState {
  const PetakateSessionState({
    required this.mode,
    this.puzzle,
    this.streak = 0,
    this.loading = false,
    this.submitting = false,
    this.errorCode,
    this.errorMessage,
    this.shakeInput = false,
  });

  final PetakateMode mode;
  final PetakatePuzzle? puzzle;
  final int streak;
  final bool loading;
  final bool submitting;
  final String? errorCode;
  final String? errorMessage;
  final bool shakeInput;

  PetakateSessionState copyWith({
    PetakateMode? mode,
    PetakatePuzzle? puzzle,
    int? streak,
    bool? loading,
    bool? submitting,
    String? errorCode,
    String? errorMessage,
    bool clearError = false,
    bool? shakeInput,
  }) {
    return PetakateSessionState(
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

final petakateSessionProvider =
    NotifierProvider.autoDispose<PetakateSessionNotifier, PetakateSessionState>(
  PetakateSessionNotifier.new,
);

class PetakateSessionNotifier extends Notifier<PetakateSessionState> {
  late final PetakateApi _api = ref.read(petakateApiProvider);

  @override
  PetakateSessionState build() =>
      const PetakateSessionState(mode: PetakateMode.daily);

  void bind(PetakateMode mode) {
    if (state.mode == mode && state.loading) return;
    if (state.mode == mode && state.puzzle != null) return;
    state = PetakateSessionState(mode: mode, loading: true);
    unawaited(_load());
  }

  Future<void> reload() => _load();

  Future<void> _load() async {
    final mode = state.mode;
    state = state.copyWith(loading: true, clearError: true, shakeInput: false);
    try {
      var streak = state.streak;
      if (mode == PetakateMode.daily) {
        streak = await PetakateStreakPrefs.syncOpenDaily();
      }
      final puzzle = mode == PetakateMode.daily
          ? await _api.fetchToday()
          : await _api.fetchPractice();
      if (!ref.mounted) return;
      state = state.copyWith(
        puzzle: puzzle,
        streak: streak,
        loading: false,
      );
      if (puzzle != null) {
        unawaited(
          AnalyticsService.instance.log(
            AnalyticsEvents.petakateStart,
            params: {
              'mode': mode == PetakateMode.daily ? 'daily' : 'practice',
            },
          ),
        );
      }
    } on PetakateApiException catch (e) {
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

  Future<PetakateGuessResult?> submitGuess(String rawGuess) async {
    final mode = state.mode;
    final puzzle = state.puzzle;
    if (puzzle == null || puzzle.play.finished) return null;
    final guess = rawGuess.trim();
    if (guess.isEmpty) return null;

    state = state.copyWith(submitting: true, clearError: true);
    final guessId = newPetakateGuessId();
    try {
      final result = await _api.submitGuess(
        puzzleId: puzzle.puzzleId,
        guess: guess,
        guessId: guessId,
      );
      if (!ref.mounted) return null;

      unawaited(
        AnalyticsService.instance.log(
          AnalyticsEvents.petakateGuess,
          params: {
            'mode': mode == PetakateMode.daily ? 'daily' : 'practice',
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
        PetakateGuess(guess: guess.toUpperCase(), tiles: result.tiles ?? []),
      ];
      final play = puzzle.play.copyWith(
        status: result.playStatus,
        remaining: result.remaining,
        guesses: nextGuesses,
        solution: result.solution ?? puzzle.play.solution,
      );

      var streak = state.streak;
      if (mode == PetakateMode.daily) {
        if (result.playStatus == PetakatePlayStatus.won) {
          streak = await PetakateStreakPrefs.recordDailyWin();
          if (!ref.mounted) return null;
          unawaited(
            AnalyticsService.instance.log(
              AnalyticsEvents.petakateWin,
              params: {'mode': 'daily'},
            ),
          );
        } else if (result.playStatus == PetakatePlayStatus.lost) {
          streak = await PetakateStreakPrefs.recordDailyLose();
          if (!ref.mounted) return null;
          unawaited(
            AnalyticsService.instance.log(
              AnalyticsEvents.petakateLose,
              params: {'mode': 'daily'},
            ),
          );
        }
      } else {
        if (result.playStatus == PetakatePlayStatus.won) {
          unawaited(
            AnalyticsService.instance.log(
              AnalyticsEvents.petakateWin,
              params: {'mode': 'practice'},
            ),
          );
        } else if (result.playStatus == PetakatePlayStatus.lost) {
          unawaited(
            AnalyticsService.instance.log(
              AnalyticsEvents.petakateLose,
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
    } on PetakateApiException catch (e) {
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