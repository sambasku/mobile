import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/tujuman/data/tujuman_api.dart';
import 'package:sambasku_mobile/features/tujuman/domain/tujuman_models.dart';
import 'package:sambasku_mobile/features/tujuman/presentation/tujuman_error_messages.dart';
import 'package:sambasku_mobile/l10n/app_localizations_id.dart';

class _DropFirstAdapter implements HttpClientAdapter {
  final guessIds = <String>[];

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    guessIds.add((options.data as Map)['guess_id'] as String);
    if (guessIds.length == 1) {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
      );
    }
    return ResponseBody.fromString(
      jsonEncode({
        'success': true,
        'data': {
          'status': 'ok',
          'tiles': ['correct', 'correct', 'correct', 'correct'],
          'remaining': 6,
          'play_status': 'won',
          'solution': 'buku',
        },
      }),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }
}

void main() {
  test('tebakan yang putus di jalan dikirim ulang dengan guess_id sama', () async {
    final adapter = _DropFirstAdapter();
    final api = TujumanApi(
      Dio(BaseOptions(baseUrl: 'https://t1.test'))..httpClientAdapter = adapter,
    );

    final result = await api.submitGuess(
      puzzleId: 'p1',
      guess: 'BUKU',
      guessId: 'guess-1',
    );

    expect(result.playStatus, TujumanPlayStatus.won);
    expect(adapter.guessIds, ['guess-1', 'guess-1']);
  });

  test('kode mentah tidak pernah tampil, pesan server tetap dipakai', () {
    final l10n = AppLocalizationsId();
    expect(
      tujumanErrorMessage(l10n, message: 'TUJUMAN_REQUEST_FAILED'),
      l10n.tujumanErrorConnection,
    );
    expect(
      tujumanErrorMessage(l10n, code: 'NETWORK_ERROR'),
      l10n.tujumanErrorConnection,
    );
    expect(
      tujumanErrorMessage(
        l10n,
        code: 'PUZZLE_GONE',
        message: 'Puzzle harian ini sudah lewat',
      ),
      'Puzzle harian ini sudah lewat',
    );
  });
}
