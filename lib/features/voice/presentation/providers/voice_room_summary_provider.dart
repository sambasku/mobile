import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/voice_repository.dart';
import '../providers/voice_room_provider.dart';

class VoiceRoomSummaryState {
  const VoiceRoomSummaryState({
    this.participantCount = 0,
    this.voiceRoomEnabled = false,
    this.loading = false,
    this.participants = const [],
    this.joinHighlightIds = const {},
  });

  final int participantCount;
  final bool voiceRoomEnabled;
  final bool loading;
  final List<VoiceRoomSummaryParticipant> participants;
  final Set<String> joinHighlightIds;

  VoiceRoomSummaryState copyWith({
    int? participantCount,
    bool? voiceRoomEnabled,
    bool? loading,
    List<VoiceRoomSummaryParticipant>? participants,
    Set<String>? joinHighlightIds,
  }) {
    return VoiceRoomSummaryState(
      participantCount: participantCount ?? this.participantCount,
      voiceRoomEnabled: voiceRoomEnabled ?? this.voiceRoomEnabled,
      loading: loading ?? this.loading,
      participants: participants ?? this.participants,
      joinHighlightIds: joinHighlightIds ?? this.joinHighlightIds,
    );
  }
}

/// Jumlah peserta voice room untuk pengamat chat (poll API).
final voiceRoomSummaryProvider =
    NotifierProvider<VoiceRoomSummaryController, VoiceRoomSummaryState>(
  VoiceRoomSummaryController.new,
);

class VoiceRoomSummaryController extends Notifier<VoiceRoomSummaryState> {
  static const _pollInterval = Duration(seconds: 20);
  static const _joinHighlightDuration = Duration(seconds: 2);

  Timer? _timer;
  Timer? _joinHighlightTimer;
  var _activeWatchers = 0;
  Set<String> _knownSummaryIds = {};

  @override
  VoiceRoomSummaryState build() {
    ref.onDispose(() {
      _stopPolling();
      _joinHighlightTimer?.cancel();
    });
    return const VoiceRoomSummaryState();
  }

  void watch() {
    _activeWatchers++;
    if (_activeWatchers == 1) {
      unawaited(refresh());
      _timer ??= Timer.periodic(_pollInterval, (_) {
        unawaited(refresh());
      });
    }
  }

  void unwatch() {
    if (_activeWatchers > 0) _activeWatchers--;
    if (_activeWatchers == 0) {
      _stopPolling();
      _knownSummaryIds = {};
    }
  }

  void _stopPolling() {
    _timer?.cancel();
    _timer = null;
  }

  void _flashJoinHighlights(Set<String> ids) {
    if (ids.isEmpty) return;
    final merged = {...state.joinHighlightIds, ...ids};
    state = state.copyWith(joinHighlightIds: merged);
    _joinHighlightTimer?.cancel();
    _joinHighlightTimer = Timer(_joinHighlightDuration, () {
      if (!ref.mounted) return;
      state = state.copyWith(joinHighlightIds: {});
    });
  }

  Future<void> refresh() async {
    if (!ref.mounted) return;
    final inSession = ref.read(voiceRoomProvider).isInSession;
    if (inSession) return;
    state = state.copyWith(loading: true);
    try {
      final summary = await ref.read(voiceRepositoryProvider).fetchRoomSummary();
      if (!ref.mounted) return;
      final ids = summary.participants.map((p) => p.userId).toSet();
      final joined = ids.difference(_knownSummaryIds);
      _knownSummaryIds = ids;
      state = VoiceRoomSummaryState(
        participantCount: summary.participantCount,
        voiceRoomEnabled: summary.voiceRoomEnabled,
        loading: false,
        participants: summary.participants,
        joinHighlightIds: state.joinHighlightIds,
      );
      if (joined.isNotEmpty) _flashJoinHighlights(joined);
    } catch (e, st) {
      debugPrint('VoiceRoomSummary refresh failed: $e\n$st');
      if (ref.mounted) {
        state = state.copyWith(loading: false);
      }
    }
  }
}