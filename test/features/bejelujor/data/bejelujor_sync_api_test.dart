import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_sync_api.dart';

typedef _Reply = ({int status, Object? body});

/// Adapter palsu: mencatat request dan membalas dengan [respond].
class _FakeSyncAdapter implements HttpClientAdapter {
  _FakeSyncAdapter(this.respond);

  final _Reply Function(RequestOptions options) respond;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final reply = respond(options);
    return ResponseBody.fromString(
      jsonEncode(reply.body),
      reply.status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Dio _dio(_FakeSyncAdapter adapter) =>
    Dio(BaseOptions(baseUrl: 'https://sync.test'))..httpClientAdapter = adapter;

const _snapshot = BejelujorSyncSnapshot(
  tree: {'id': 'T1', 'title': 'Keluarga Uji'},
  persons: [
    {
      'id': 'P1',
      'name': 'Pak A',
      'sex': 'M',
      'updated_at': '2026-12-03T00:00:00Z',
    },
  ],
  families: [],
  familyChildren: [],
  events: [],
);

void main() {
  group('createTree', () {
    test('POST snapshot ke /trees dan mengembalikan rev', () async {
      final adapter = _FakeSyncAdapter(
        (_) => (
          status: 201,
          body: {
            'success': true,
            'data': {'id': 'T1', 'rev': 1},
          },
        ),
      );
      final rev = await BejelujorSyncApi(_dio(adapter)).createTree(_snapshot);

      expect(rev, 1);
      final req = adapter.requests.single;
      expect(req.method, 'POST');
      expect(req.uri.path, '/api/v1/bejelujor/trees');
      final body = req.data as Map<String, Object?>;
      expect(body['tree'], {'id': 'T1', 'title': 'Keluarga Uji'});
      expect(body['persons'], hasLength(1));
      expect(body.keys, containsAll(['families', 'family_children', 'events']));
    });

    test(
      '409 TREE_EXISTS jadi BejelujorSyncException dengan kode yang sama',
      () async {
        final adapter = _FakeSyncAdapter(
          (_) => (
            status: 409,
            body: {
              'success': false,
              'error_code': 'TREE_EXISTS',
              'message': 'x',
            },
          ),
        );

        await expectLater(
          BejelujorSyncApi(_dio(adapter)).createTree(_snapshot),
          throwsA(
            isA<BejelujorSyncException>().having(
              (e) => e.code,
              'code',
              'TREE_EXISTS',
            ),
          ),
        );
      },
    );
  });

  group('fetchRev', () {
    test('GET rev mengembalikan angka', () async {
      final adapter = _FakeSyncAdapter(
        (_) => (
          status: 200,
          body: {
            'success': true,
            'data': {'rev': 12},
          },
        ),
      );
      final rev = await BejelujorSyncApi(_dio(adapter)).fetchRev('T1');
      expect(adapter.requests.single.uri.path, '/api/v1/bejelujor/trees/T1/rev');
      expect(rev, 12);
    });
  });

  group('pull', () {
    test('GET changes dengan since dan memetakan semua tabel', () async {
      final adapter = _FakeSyncAdapter(
        (_) => (
          status: 200,
          body: {
            'success': true,
            'data': {
              'rev': 7,
              'my_role': 'owner',
              'has_more': true,
              'next_since': 6,
              'persons': [
                {'id': 'P1', 'name': 'Pak A', 'rev': 7, 'deleted_at': null},
              ],
              'families': [],
              'family_children': [
                {
                  'family_id': 'F1',
                  'person_id': 'P1',
                  'pedigree': 'birth',
                  'sort_order': 0,
                },
              ],
              'events': [],
            },
          },
        ),
      );
      final result = await BejelujorSyncApi(_dio(adapter)).pull('T1', since: 5);

      final req = adapter.requests.single;
      expect(req.method, 'GET');
      expect(req.uri.path, '/api/v1/bejelujor/trees/T1/changes');
      expect(req.queryParameters['since'], 5);
      expect(result.rev, 7);
      expect(result.myRole, 'owner');
      expect(result.hasMore, isTrue);
      expect(result.nextSince, 6);
      expect(result.rows['persons'], hasLength(1));
      expect(result.rows['persons']!.single['name'], 'Pak A');
      expect(result.rows['family_children']!.single['family_id'], 'F1');
      expect(result.rows['events'], isEmpty);
    });

    test('404 tanpa error_code jadi TREE_NOT_FOUND', () async {
      final adapter = _FakeSyncAdapter(
        (_) => (status: 404, body: {'success': false}),
      );

      await expectLater(
        BejelujorSyncApi(_dio(adapter)).pull('T1', since: 0),
        throwsA(
          isA<BejelujorSyncException>().having(
            (e) => e.code,
            'code',
            'TREE_NOT_FOUND',
          ),
        ),
      );
    });
  });

  group('push', () {
    test(
      'POST ops dengan bentuk wire dan membaca applied serta rejected',
      () async {
        final adapter = _FakeSyncAdapter(
          (_) => (
            status: 200,
            body: {
              'success': true,
              'data': {
                'rev': 8,
                'applied': ['01OP1'],
                'rejected': [
                  {'op_id': '01OP2', 'code': 'ENTITY_DELETED'},
                ],
              },
            },
          ),
        );
        final result = await BejelujorSyncApi(_dio(adapter)).push('T1', const [
          BejelujorSyncOp(
            opId: '01OP1',
            entity: 'person',
            action: 'upsert',
            id: 'P1',
            baseRev: 7,
            fields: {'name': 'Pak B'},
          ),
          BejelujorSyncOp(
            opId: '01OP2',
            entity: 'family_child',
            action: 'delete',
            familyId: 'F1',
            personId: 'P1',
            baseRev: 7,
          ),
        ]);

        final req = adapter.requests.single;
        expect(req.uri.path, '/api/v1/bejelujor/trees/T1/ops');
        final ops = (req.data as Map)['ops'] as List;
        expect(ops.first, {
          'op_id': '01OP1',
          'entity': 'person',
          'action': 'upsert',
          'id': 'P1',
          'base_rev': 7,
          'fields': {'name': 'Pak B'},
        });
        expect(ops.last, containsPair('family_id', 'F1'));
        expect(ops.last, containsPair('person_id', 'P1'));
        expect(ops.last, isNot(contains('id')));
        expect(ops.last, isNot(contains('fields')));

        expect(result.rev, 8);
        expect(result.applied, ['01OP1']);
        expect(result.rejected.single.opId, '01OP2');
        expect(result.rejected.single.code, 'ENTITY_DELETED');
      },
    );
  });

  test('deleteTree mengirim DELETE ke /trees/:id', () async {
    final adapter = _FakeSyncAdapter(
      (_) => (
        status: 200,
        body: {
          'success': true,
          'data': {'id': 'T1'},
        },
      ),
    );
    await BejelujorSyncApi(_dio(adapter)).deleteTree('T1');

    final req = adapter.requests.single;
    expect(req.method, 'DELETE');
    expect(req.uri.path, '/api/v1/bejelujor/trees/T1');
  });

  test('forkTree POST /trees/:id/fork dan mengembalikan id+rev', () async {
    final adapter = _FakeSyncAdapter(
      (_) => (
        status: 201,
        body: {
          'success': true,
          'data': {'id': 'T2', 'rev': 1},
        },
      ),
    );
    final result = await BejelujorSyncApi(_dio(adapter)).forkTree('T1');
    expect(result.id, 'T2');
    expect(result.rev, 1);
    final req = adapter.requests.single;
    expect(req.method, 'POST');
    expect(req.uri.path, '/api/v1/bejelujor/trees/T1/fork');
  });
}
