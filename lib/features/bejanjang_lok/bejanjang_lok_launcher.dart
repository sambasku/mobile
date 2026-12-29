import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../core/constants/env.dart';
import '../../core/network/auth_token_storage.dart';
import '../../core/network/failover/api_host_resolver.dart';
import '../../core/services/analytics_service.dart';
import '../../flavors.dart';
import 'bejanjang_lok_ticket.dart';

/// Buka game Bejanjang Lok (Godot) sebagai layar native terpisah.
abstract final class BejanjangLokLauncher {
  static const _channel = MethodChannel('sambasku/bejanjang_lok');
  static bool _opening = false;
  static bool _engineRunning = false;

  static bool get isSupported =>
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;

  /// Menu hub. Mesin game ikut di semua flavor, jadi ini satu-satunya yang
  /// menyembunyikan game dari publik sampai rilis.
  static bool get listedInHub => F.isStaging && isSupported;

  /// Di iOS mesin game hidup di proses aplikasi sampai aplikasi ditutup dan
  /// terus membaca paket yang pertama dibuka. Paketnya tidak boleh diganti.
  static bool get engineRunning => _engineRunning;

  /// `false` = paket peta tidak ada atau layar game gagal dibuka.
  static Future<bool> open(String packPath, {required String city}) async {
    if (!F.isStaging) return false;
    if (_opening) return true;
    _opening = true;
    try {
      final host = apiUrl();
      final session = await _ticket(host);
      try {
        await _channel.invokeMethod<void>('open', {
          'city': city,
          'packPath': packPath,
          'apiUrl': host,
          'relayUrl': session.relayUrl == Env.relayUrl
              ? session.relayUrl
              : Env.relayUrl,
          'ticket': session.ticket,
        });
        _engineRunning = Platform.isIOS;
        if (session.ticket.isNotEmpty) {
          unawaited(
            AnalyticsService.instance.logBejanjangLokOnline(city: city),
          );
        }
        return true;
      } on PlatformException {
        return false;
      }
    } finally {
      _opening = false;
    }
  }

  /// Host API yang sedang dipakai aplikasi. Kalau resolver belum siap, pakai host flavor.
  static String apiUrl() {
    try {
      return ApiHostResolver.instance.activeHost;
    } on StateError {
      return Env.apiHost;
    }
  }

  static Future<({String ticket, String relayUrl})> _ticket(String host) async {
    if (host.isEmpty || Env.relayUrl.isEmpty) {
      return (ticket: '', relayUrl: '');
    }
    final dio = Dio(
      BaseOptions(
        baseUrl: host,
        connectTimeout: const Duration(seconds: 3),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );
    final token = await AuthTokenStorage.instance.getAccessToken();
    return BejanjangLokTicket.fetch(dio: dio, accessToken: token);
  }
}
