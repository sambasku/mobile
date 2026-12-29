import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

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

  static bool get isSupported => Platform.isAndroid || Platform.isIOS;

  /// Menu hub. Flavor prod disembunyikan sampai rilis game.
  static bool get listedInHub => F.isStaging && isSupported;

  /// `false` = paket peta belum ada atau layar game gagal dibuka.
  static Future<bool> open() async {
    if (!F.isStaging) return false;
    if (_opening) return true;
    _opening = true;
    try {
      // Sementara: paket ditaruh manual lewat kabel di folder file aplikasi.
      // Diganti hasil unduhan pack saat fitur unduh dipasang lagi.
      final dir = Platform.isIOS
          ? await getApplicationDocumentsDirectory()
          : await getExternalStorageDirectory();
      if (dir == null) return false;
      final host = apiUrl();
      final session = await _ticket(host);
      try {
        await _channel.invokeMethod<void>('open', {
          'packPath': '${dir.path}/kota.pck',
          'apiUrl': host,
          'relayUrl': session.relayUrl == Env.relayUrl
              ? session.relayUrl
              : Env.relayUrl,
          'ticket': session.ticket,
        });
        if (session.ticket.isNotEmpty) {
          unawaited(AnalyticsService.instance.logBejanjangLokOnline());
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
