import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:sambasku_mobile/core/haptics/game_sfx.dart';
import 'package:sambasku_mobile/features/merangkai/data/merangkai_api.dart';
import 'package:sambasku_mobile/features/merangkai/data/merangkai_providers.dart';
import 'package:sambasku_mobile/features/merangkai/domain/hex_grid.dart';
import 'package:sambasku_mobile/features/merangkai/domain/merangkai_models.dart';
import 'package:sambasku_mobile/features/merangkai/presentation/providers/merangkai_session_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _path = [HexCoord(0, 0), HexCoord(0, 1), HexCoord(0, 2)];

MerangkaiSession _session({
  int found = 0,
  String fill = 'A',
  String status = 'in_progress',
  List<MerangkaiFoundWord> words = const [],
}) =>
    MerangkaiSession(
      sessionId: 's1',
      mode: MerangkaiPlayMode.free,
      grid: List.filled(36, fill),
      foundCount: found,
      status: status,
      found: words,
    );

class _FakeApi extends MerangkaiApi {
  _FakeApi() : super(Dio());

  Object? submitError;
  MerangkaiSession? refreshed;
  Completer<MerangkaiSession>? pendingFetch;
  String submitStatus = 'in_progress';

  @override
  Future<MerangkaiSession> startSession(MerangkaiPlayMode mode) async =>
      _session();

  @override
  Future<MerangkaiSession> fetchSession(String sessionId) async =>
      await pendingFetch?.future ??
      refreshed ?? (throw MerangkaiApiException('MERANGKAI_REQUEST_FAILED'));

  @override
  Future<MerangkaiSubmitResult> submit({
    required String sessionId,
    required String submitId,
    required List<HexCoord> path,
  }) async {
    final error = submitError;
    if (error != null) throw error;
    return MerangkaiSubmitResult.ok(
      wordLength: 3,
      foundCount: 1,
      replacements: const [MerangkaiReplacement(r: 0, c: 0, letter: 'B')],
      status: submitStatus,
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FakeApi api;
  late ProviderContainer container;
  final played = <String>[];
  final provider = merangkaiSessionProvider(MerangkaiPlayMode.free);

  setUp(() async {
    // SFX tidak punya implementasi native di test.
    for (final name in [
      'com.ryanheise.just_audio.methods',
      'com.ryanheise.audio_session',
    ]) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            MethodChannel(name),
            (_) async => <String, dynamic>{},
          );
    }
    played.clear();
    GameSfx.debugOnPlay = (a) => played.add(a.split('/').last);
    addTearDown(() => GameSfx.debugOnPlay = null);
    SharedPreferences.setMockInitialValues({});
    api = _FakeApi();
    container = ProviderContainer(
      overrides: [merangkaiApiProvider.overrideWithValue(api)],
    );
    addTearDown(container.dispose);
    container.listen(provider, (_, _) {});
    for (var i = 0; i < 50 && container.read(provider).loading; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 2));
    }
    expect(container.read(provider).session, isNotNull);
  });

  test('kata diterima tapi refresh gagal: tetap sukses tanpa error', () async {
    final result = await container.read(provider.notifier).submitPath(_path);

    final state = container.read(provider);
    expect(result?.ok, isTrue);
    expect(state.apiErrorCode, isNull);
    expect(state.submitting, isFalse);
    expect(state.session!.grid.first, 'B');
    expect(state.session!.foundCount, 1);
    expect(state.session!.found.single.lemma, 'aaa');
  });

  test('jawaban hilang tapi server menyimpan: papan disamakan', () async {
    api
      ..submitError = MerangkaiApiException('MERANGKAI_REQUEST_FAILED')
      ..refreshed = _session(found: 1, fill: 'C');

    await container.read(provider.notifier).submitPath(_path);

    final state = container.read(provider);
    expect(state.apiErrorCode, isNull);
    expect(state.session!.foundCount, 1);
    expect(state.session!.grid.first, 'C');
  });

  test('gagal total: error tampil dan pemain bisa mencoba lagi', () async {
    api.submitError = StateError('respons rusak');

    await container.read(provider.notifier).submitPath(_path);

    final state = container.read(provider);
    expect(state.apiErrorCode, 'MERANGKAI_REQUEST_FAILED');
    expect(state.submitting, isFalse);
    expect(state.session!.grid.first, 'A');
  });

  test('papan terbuka sebelum sesi lengkap datang, lalu disamakan', () async {
    api.pendingFetch = Completer();

    await container.read(provider.notifier).submitPath(_path);
    expect(container.read(provider).submitting, isFalse);
    expect(container.read(provider).session!.grid.first, 'B');

    api.pendingFetch!.complete(
      _session(
        found: 1,
        fill: 'C',
        words: const [
          MerangkaiFoundWord(normalized: 'aaa', wordId: 'w', lemma: "a'aa"),
        ],
      ),
    );
    await pumpEventQueue();
    final session = container.read(provider).session!;
    expect(session.found.single.lemma, "a'aa");
    expect(session.grid.first, 'C');
  });

  test('sesi lengkap yang sudah basi tidak menimpa papan', () async {
    api.pendingFetch = Completer();
    await container.read(provider.notifier).submitPath(_path);

    api.pendingFetch!.complete(_session(fill: 'Z'));
    await pumpEventQueue();
    expect(container.read(provider).session!.grid.first, 'B');
  });

  test('menang: hanya suara menang, tidak ditimpa suara kata benar', () async {
    api.submitStatus = 'won';
    await container.read(provider.notifier).submitPath(_path);
    await pumpEventQueue();

    expect(container.read(provider).session!.status, 'won');
    expect(played, ['merangkai_win.wav']);
  });

  test('waktu habis: suara kalah sekali saja', () async {
    api.refreshed = _session(status: 'lost');
    final notifier = container.read(provider.notifier);
    await notifier.syncFromServer();
    await notifier.syncFromServer();

    expect(container.read(provider).session!.status, 'lost');
    expect(played, ['merangkai_lose.wav']);
  });
}
