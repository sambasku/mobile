import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/review/data/repositories/exploration_review_repository_impl.dart';
import 'package:sambasku_mobile/features/review/domain/entities/exploration_proposal.dart';
import 'package:sambasku_mobile/features/review/presentation/utils/exploration_proposal_fields.dart';
import 'package:sambasku_mobile/l10n/app_localizations_id.dart';

const _regionId = '01HZX3J5T7V9W1Y3Z5A7B9C1D3';
final _l10n = AppLocalizationsId();

void main() {
  test('setujui mengirim body {} (Content-Type json tanpa isi = 400)', () async {
    final adapter = _Adapter({'success': true, 'data': null});
    final result = await ExplorationReviewRepositoryImpl(
      _dio(adapter),
    ).approve(ExplorationReviewDomain.culinary, 'c1');
    expect(result.isRight(), isTrue);
    expect(adapter.body, '{}');
  });

  test('usaha baru: label terbaca, id jadi nama, kunci teknis hilang', () async {
    final item = await _parse(ExplorationReviewDomain.usaha, {
      'kind': 'new',
      'payload': {
        'name': 'Kedai Uji',
        'regionId': _regionId,
        'villageId': '01HZX3J5T7V9W1Y3Z5A7B9C1D4',
        'kind': 'service',
        'lat': 1.36,
        'lng': 109.3,
        'phone': '0812',
        'whatsapp': '0812',
        'website': null,
        'coverUrl': 'https://x.test/a.jpg',
        'items': [
          {'name': 'Kopi', 'priceText': 'Rp5.000', 'imageUrl': null},
        ],
      },
    });
    final rows = {
      for (final f in explorationProposalFields(
        item,
        _l10n,
        names: {_regionId: 'Sambas'},
      ))
        f.label: f.value,
    };
    expect(rows, {
      'Nama': 'Kedai Uji',
      'Jenis': _l10n.usahaKindService,
      'Kecamatan': 'Sambas',
      'Desa': 'Tidak dikenali',
      'Titik peta': '1.36000, 109.30000',
      'Telepon': '0812',
      'Item katalog': 'Kopi (Rp5.000)',
    });
    expect(explorationImageUrls(item.payload), ['https://x.test/a.jpg']);
    expect(explorationMapUri(item.payload)?.queryParameters['query'], '1.36,109.3');
  });

  test('perbaikan wisata: hanya yang beda dari data tayang', () async {
    final item = await _parse(ExplorationReviewDomain.place, {
      'place_id': 'p1',
      'payload': {
        'slug': 'pantai-uji',
        'name': 'Pantai Uji',
        'hours': null,
        'short_description': 'Baru',
      },
    });
    expect(item.kind, 'edit');
    expect(item.targetSlug, 'pantai-uji');
    final fields = explorationProposalFields(
      item,
      _l10n,
      current: {
        'name': 'Pantai Uji',
        'hours': '08:00-17:00',
        'short_description': 'Lama',
      },
    );
    expect(
      fields.map((f) => (f.label, f.current, f.value)),
      [('Deskripsi', 'Lama', 'Baru'), ('Jam buka', '08:00-17:00', null)],
    );
  });

  test('hapus item usaha menampilkan item yang dihapus', () async {
    final item = await _parse(ExplorationReviewDomain.usaha, {
      'kind': 'item_delete',
      'usaha_name': 'Kedai Uji',
      'usaha_slug': 'kedai-uji',
      'item_id': 'i1',
      'payload': {'itemId': 'i1'},
    });
    final fields = explorationProposalFields(
      item,
      _l10n,
      current: {'name': 'Kopi', 'price_text': 'Rp5.000'},
    );
    expect(fields.map((f) => f.value), ['Kopi', 'Rp5.000']);
  });

  test('usulan kuliner soal usaha memakai nama usaha, bukan "-"', () async {
    final item = await _parse(ExplorationReviewDomain.culinary, {
      'kind': 'usaha_operational',
      'usaha_name': 'Kedai Uji',
      'payload': {'operationalStatus': 'temporarily_closed'},
    });
    expect(item.title, 'Kedai Uji');
    expect(
      explorationProposalFields(item, _l10n).single.value,
      _l10n.usahaOperationalTemporarilyClosed,
    );
  });
}

Dio _dio(_Adapter adapter) => Dio(
  BaseOptions(headers: {'Content-Type': 'application/json'}),
)..httpClientAdapter = adapter;

Future<ExplorationProposal> _parse(
  ExplorationReviewDomain domain,
  Map<String, dynamic> json,
) async {
  final result = await ExplorationReviewRepositoryImpl(
    _dio(
      _Adapter({
        'data': {
          'items': [
            {'id': 'x', 'status': 'pending', ...json},
          ],
        },
      }),
    ),
  ).listPending(domain);
  return result.getOrElse((f) => throw f).single;
}

class _Adapter implements HttpClientAdapter {
  _Adapter(this.response);

  final Map<String, dynamic> response;
  String? body;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (requestStream != null) {
      body = utf8.decode([await for (final chunk in requestStream) ...chunk]);
    }
    return ResponseBody.fromString(
      jsonEncode(response),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
