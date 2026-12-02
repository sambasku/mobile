import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/jinye_providers.dart';
import '../../domain/jinye_models.dart';

class JinyeCreateQuotaUiState {
  const JinyeCreateQuotaUiState({
    this.loading = true,
    this.availableAt,
    this.cooldownSeconds = 300,
    this.remaining = Duration.zero,
    this.refreshFailed = false,
  });

  final bool loading;
  final String? availableAt;
  final int cooldownSeconds;
  final Duration remaining;
  final bool refreshFailed;

  bool get isReady => !loading && remaining <= Duration.zero;

  JinyeCreateQuotaUiState copyWith({
    bool? loading,
    String? availableAt,
    int? cooldownSeconds,
    Duration? remaining,
    bool? refreshFailed,
    bool clearAvailableAt = false,
  }) {
    return JinyeCreateQuotaUiState(
      loading: loading ?? this.loading,
      availableAt: clearAvailableAt ? null : (availableAt ?? this.availableAt),
      cooldownSeconds: cooldownSeconds ?? this.cooldownSeconds,
      remaining: remaining ?? this.remaining,
      refreshFailed: refreshFailed ?? this.refreshFailed,
    );
  }
}

final jinyeCreateQuotaProvider =
    NotifierProvider<JinyeCreateQuotaController, JinyeCreateQuotaUiState>(
      JinyeCreateQuotaController.new,
    );

class JinyeCreateQuotaController extends Notifier<JinyeCreateQuotaUiState> {
  Timer? _ticker;

  @override
  JinyeCreateQuotaUiState build() {
    ref.onDispose(() {
      _ticker?.cancel();
    });
    return const JinyeCreateQuotaUiState();
  }

  Future<void> refresh() async {
    state = state.copyWith(loading: true, refreshFailed: false);
    try {
      final status =
          await ref.read(jinyeRepositoryProvider).getCreateQuotaStatus();
      if (!ref.mounted) return;
      _applyStatus(status);
    } catch (_) {
      if (!ref.mounted) return;
      state = state.copyWith(loading: false, refreshFailed: true);
    }
  }

  void applyAfterSuccessfulCreate() {
    final seconds = state.cooldownSeconds <= 0 ? 300 : state.cooldownSeconds;
    final available = DateTime.now().toUtc().add(Duration(seconds: seconds));
    _applyStatus(
      JinyeCreateQuotaStatus(
        availableAt: available.toIso8601String(),
        cooldownSeconds: seconds,
      ),
    );
  }

  void applyFromRetryAfterSeconds(int seconds) {
    if (seconds <= 0) return;
    final available = DateTime.now().toUtc().add(Duration(seconds: seconds));
    _applyStatus(
      JinyeCreateQuotaStatus(
        availableAt: available.toIso8601String(),
        cooldownSeconds: state.cooldownSeconds,
      ),
    );
  }

  void _applyStatus(JinyeCreateQuotaStatus status) {
    state = state.copyWith(
      loading: false,
      availableAt: status.availableAt,
      cooldownSeconds: status.cooldownSeconds,
      remaining: status.remaining,
      clearAvailableAt: status.availableAt == null,
      refreshFailed: false,
    );
    _restartTicker();
  }

  void _restartTicker() {
    _ticker?.cancel();
    if (state.availableAt == null || state.remaining <= Duration.zero) {
      return;
    }
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      final at = state.availableAt == null
          ? null
          : DateTime.tryParse(state.availableAt!);
      if (at == null) {
        _ticker?.cancel();
        state = state.copyWith(
          remaining: Duration.zero,
          clearAvailableAt: true,
          loading: false,
        );
        return;
      }
      final diff = at.toUtc().difference(DateTime.now().toUtc());
      if (diff.isNegative || diff == Duration.zero) {
        _ticker?.cancel();
        state = state.copyWith(
          remaining: Duration.zero,
          clearAvailableAt: true,
          loading: false,
        );
        return;
      }
      state = state.copyWith(remaining: diff, loading: false);
    });
  }
}