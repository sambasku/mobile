import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/models/auth_status_state.dart';
import '../../auth/presentation/providers/auth_status_providers.dart';
import '../../chat/data/chat_providers.dart';
import '../domain/online_presence.dart';

/// User login yang app-nya di foreground. Tamu dan Supabase mati = set kosong.
final onlinePresenceProvider =
    NotifierProvider<OnlinePresenceController, OnlinePresenceSnapshot>(
      OnlinePresenceController.new,
    );

class OnlinePresenceController extends Notifier<OnlinePresenceSnapshot>
    with WidgetsBindingObserver {
  var _foreground = true;
  AuthStatusState? _auth;
  late final String _guestKey = 'guest-${identityHashCode(this)}';

  @override
  OnlinePresenceSnapshot build() {
    WidgetsBinding.instance.addObserver(this);
    final rt = ref.read(chatRealtimeProvider);
    ref.onDispose(() {
      WidgetsBinding.instance.removeObserver(this);
      unawaited(rt?.stopAppPresence() ?? Future<void>.value());
    });
    ref.listen(authStatusProvider, (_, next) {
      _auth = next.value;
      _scheduleSync();
    });
    _auth = ref.read(authStatusProvider).value;
    _scheduleSync();
    return const OnlinePresenceSnapshot();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (presenceSignalFor(state)) {
      case OnlinePresenceSignal.track:
        _foreground = true;
        _scheduleSync();
      case OnlinePresenceSignal.untrack:
        _foreground = false;
        _scheduleSync();
      case OnlinePresenceSignal.ignore:
        break;
    }
  }

  void _scheduleSync() {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!ref.mounted) return;
      _sync();
    });
  }

  void _sync() {
    if (!ref.mounted) return;
    final rt = ref.read(chatRealtimeProvider);
    if (rt == null) return;
    if (!_foreground) {
      unawaited(rt.untrackAppPresence());
      return;
    }
    final auth = _auth;
    final userId = auth?.userId?.trim() ?? '';
    final canTrack = auth != null && auth.isAuth && userId.isNotEmpty;
    if (!canTrack) {
      rt.startAppPresence(presenceKey: _guestKey, onChange: _onPayloads);
      return;
    }
    final username = auth.username?.trim() ?? '';
    final display = auth.displayName?.trim() ?? '';
    final name = display.isNotEmpty ? display : username;
    rt.startAppPresence(
      presenceKey: userId,
      meta: {
        'user_id': userId,
        if (username.isNotEmpty) 'username': username,
        if (name.isNotEmpty) 'name': name,
      },
      onChange: _onPayloads,
    );
  }

  void _onPayloads(List<Map<String, dynamic>> payloads) {
    _set(snapshotFromPayloads(payloads));
  }

  void _set(OnlinePresenceSnapshot next) {
    if (!ref.mounted || state == next) return;
    void apply() {
      if (!ref.mounted || state == next) return;
      state = next;
    }

    final phase = SchedulerBinding.instance.schedulerPhase;
    if (phase == SchedulerPhase.idle ||
        phase == SchedulerPhase.postFrameCallbacks) {
      apply();
    } else {
      SchedulerBinding.instance.addPostFrameCallback((_) => apply());
    }
  }
}
