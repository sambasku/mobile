import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/contribution/data/kbbi_lookup_api.dart';
import 'package:sambasku_mobile/features/suggest_edit/data/suggest_edit_api.dart';
import 'package:sambasku_mobile/shared/data/content_related_api.dart';

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this.body);

  final Object body;
  late RequestOptions last;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    last = options;
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

(Dio, _StubAdapter) _stub(Object body) {
  final adapter = _StubAdapter(body);
  return (Dio()..httpClientAdapter = adapter, adapter);
}

void main() {
  group('ContentRelatedApi', () {
    test('jenis dengan cursor meneruskan cursor server', () async {
      final (dio, adapter) = _stub({
        'data': {
          'items': [
            {'id': 'a', 'name': 'Pantai'},
            {'id': 'b', 'name': 'Sudah dipilih'},
          ],
          'next_cursor': 'n2',
        },
      });
      final page = await ContentRelatedApi(dio)
          .search(kind: 'place', query: 'pan', exclude: {'b'}, cursor: 'n1');
      expect(page.items.single.title, 'Pantai');
      expect(page.nextCursor, 'n2');
      expect(adapter.last.path, '/api/v1/places');
      expect(adapter.last.queryParameters, {
        'q': 'pan',
        'limit': 12,
        'before': 'n1',
      });
    });

    test(
      'jenis tanpa cursor dipotong per halaman tanpa mengirim limit',
      () async {
        final (dio, adapter) = _stub({
          'data': [
            for (var i = 0; i < 15; i++) {'id': '$i', 'title': 'Karya $i'},
          ],
        });
        final api = ContentRelatedApi(dio);
        final first = await api.search(kind: 'karya', query: '', exclude: {});
        expect(first.items, hasLength(12));
        expect(first.nextCursor, '12');
        expect(adapter.last.queryParameters, isEmpty);

        final second = await api.search(
          kind: 'karya',
          query: '',
          exclude: {},
          cursor: first.nextCursor,
        );
        expect(second.items, hasLength(3));
        expect(second.nextCursor, isNull);
      },
    );
  });

  group('KbbiLookupApi', () {
    test('definisi kosong dibuang', () async {
      final (dio, _) = _stub({
        'success': true,
        'data': {
          'suggestions': [
            {'id': '1', 'lemma': 'makan', 'definition': ' memasukkan '},
            {'id': '2', 'definition': ' '},
          ],
        },
      });
      final hit = (await KbbiLookupApi(dio).lookup('makan')).single;
      expect((hit.lemma, hit.definition), ('makan', 'memasukkan'));
    });

    test('success false meneruskan pesan server', () async {
      final (dio, _) = _stub({'success': false, 'message': 'Sedang penuh'});
      await expectLater(
        KbbiLookupApi(dio).lookup('x'),
        throwsA(
          isA<KbbiLookupException>().having(
            (e) => e.serverMessage,
            'serverMessage',
            'Sedang penuh',
          ),
        ),
      );
    });
  });

  test('SuggestEditApi.submit tidak mengirim alasan kosong', () async {
    final (dio, adapter) = _stub({
      'data': {'status': 'approved'},
    });
    await SuggestEditApi(dio).submit(
      wordId: 'w1',
      proposedChanges: {'lemma': 'baru'},
      reasonCode: 'change_word_class',
      reasonText: '',
    );
    expect(adapter.last.path, '/api/v1/words/w1/suggest-edit');
    expect(adapter.last.data, {
      'proposed_changes': {'lemma': 'baru'},
      'reason_code': 'change_word_class',
    });
  });
}
