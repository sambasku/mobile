import 'package:dio/dio.dart';

import 'failover/infra_failure.dart';

/// Jeda sebelum percobaan ulang ke-1 dan ke-2.
const _retryDelays = [
  Duration(milliseconds: 400),
  Duration(milliseconds: 1200),
];

/// Lewat batas ini tidak ada percobaan baru, supaya timeout beruntun tidak
/// menahan pemain terlalu lama.
const _retryBudget = Duration(seconds: 20);

/// Ulangi POST yang gagal karena infrastruktur (koneksi putus, timeout, 5xx
/// non-JSON).
///
/// `FailoverInterceptor` sengaja tidak mengulang POST karena bisa membuat data
/// ganda. Pakai ini HANYA untuk endpoint yang punya kunci idempotensi
/// (`guess_id`, `submit_id`), dan [send] wajib mengirim kunci yang sama di
/// setiap percobaan.
Future<T> retryIdempotent<T>(
  Future<T> Function() send, {
  List<Duration> delays = _retryDelays,
}) async {
  final elapsed = Stopwatch()..start();
  for (var attempt = 0; ; attempt++) {
    try {
      return await send();
    } on DioException catch (e) {
      if (attempt >= delays.length ||
          !isInfraFailure(e) ||
          elapsed.elapsed >= _retryBudget) {
        rethrow;
      }
      await Future<void>.delayed(delays[attempt]);
    }
  }
}
