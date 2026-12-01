import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../flavors.dart';
import '../../features/app_engagement/data/datasources/app_engagement_remote_datasource.dart';
import 'app_engagement_session_queue.dart';

/// Mencatat sesi foreground (30 menit gap) dan POST ke API first-party.
class AppEngagementCoordinator with WidgetsBindingObserver {
  AppEngagementCoordinator({required AppEngagementRemoteDatasource datasource})
      : _datasource = datasource;

  final AppEngagementRemoteDatasource _datasource;

  static const _gap = Duration(minutes: 30);
  DateTime? _sessionStart;
  bool _inForeground = true;

  void attach() {
    WidgetsBinding.instance.addObserver(this);
    unawaited(_flushQueue());
    _sessionStart ??= DateTime.now();
  }

  void detach() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_closeSessionIfAny());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _onResume();
      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        _onPause();
    }
  }

  void _onResume() {
    if (_inForeground) return;
    _inForeground = true;
    final now = DateTime.now();
    if (_sessionStart == null) {
      _sessionStart = now;
      return;
    }
    if (now.difference(_sessionStart!) > _gap) {
      unawaited(_closeSessionIfAny(end: _sessionStart!.add(_gap)));
      _sessionStart = now;
    }
  }

  void _onPause() {
    if (!_inForeground) return;
    _inForeground = false;
    unawaited(_closeSessionIfAny());
  }

  Future<void> _closeSessionIfAny({DateTime? end}) async {
    final start = _sessionStart;
    if (start == null) return;
    final ended = end ?? DateTime.now();
    final durationSec = ended.difference(start).inSeconds;
    if (durationSec < 1) {
      _sessionStart = null;
      return;
    }
    _sessionStart = null;
    final body = await _buildBody(start, ended, durationSec);
    try {
      await _datasource.postSession(body);
    } catch (_) {
      await AppEngagementSessionQueue.enqueue(body);
    }
  }

  Future<void> _flushQueue() async {
    final pending = await AppEngagementSessionQueue.drain();
    for (final body in pending) {
      try {
        await _datasource.postSession(body);
      } catch (_) {
        await AppEngagementSessionQueue.enqueue(body);
        break;
      }
    }
  }

  Future<Map<String, dynamic>> _buildBody(
    DateTime start,
    DateTime end,
    int durationSec,
  ) async {
    final info = await PackageInfo.fromPlatform();
    return {
      'started_at': start.toUtc().toIso8601String(),
      'ended_at': end.toUtc().toIso8601String(),
      'duration_sec': durationSec,
      'platform': Platform.isIOS ? 'ios' : 'android',
      'app_version': info.version,
      'app_flavor': F.name,
    };
  }
}