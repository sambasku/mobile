import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/network_providers.dart';
import '../domain/latest_release.dart';

class AppUpdateApi {
  const AppUpdateApi(this._dio);

  final Dio _dio;

  /// Rilis terbaru untuk [platform] (`ios` / `android`). Null = belum ada.
  Future<LatestRelease?> latest(String platform) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/api/v1/mobile-release/latest',
      queryParameters: {'platform': platform},
    );
    final data = res.data?['data'];
    return data is Map<String, dynamic> ? LatestRelease.fromJson(data) : null;
  }
}

final appUpdateApiProvider = Provider<AppUpdateApi>(
  (ref) => AppUpdateApi(ref.watch(dioProvider)),
);
