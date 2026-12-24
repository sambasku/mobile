import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../data/app_update_api.dart';
import '../domain/latest_release.dart';

/// Hasil cek versi: null = sudah terbaru / skip, selain itu = tampilkan banner.
class AppUpdateState {
  const AppUpdateState({required this.release});

  final LatestRelease release;
}

final appUpdateProvider = FutureProvider.autoDispose<AppUpdateState?>((
  ref,
) async {
  final api = ref.watch(appUpdateApiProvider);
  final info = await PackageInfo.fromPlatform();
  final platform = Platform.isIOS ? 'ios' : 'android';

  final release = await api.latest(platform);
  // store_url kosong (mis. iOS belum listing): tidak ada tujuan CTA, skip.
  if (release == null || release.storeUrl == null) return null;
  if (!isNewerRelease(release.version, info.version)) return null;

  return AppUpdateState(release: release);
});
