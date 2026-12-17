import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/network/network_providers.dart';
import 'package:sambasku_mobile/core/utils/format_datetime.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';
import 'package:sambasku_mobile/shared/change_history/change_history_models.dart';
import 'package:sambasku_mobile/shared/change_history/change_history_timeline.dart';

/// Adapter stub: halaman 1 tanpa cursor, halaman 2 dengan cursor.
class _PagedAdapter implements HttpClientAdapter {
  _PagedAdapter(this.firstPage, this.secondPage, {this.status = 200});

  final Map<String, dynamic> firstPage;
  final Map<String, dynamic>? secondPage;
  final int status;
  final requests = <RequestOptions>[];

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final hasCursor = options.queryParameters.containsKey('cursor');
    final body = hasCursor ? secondPage : firstPage;
    return ResponseBody.fromString(
      jsonEncode(body ?? {}),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }
}

Map<String, dynamic> _entry(
  String id, {
  String actionLabel = 'Data diperbarui',
  String action = 'update',
  List<Map<String, dynamic>> changes = const [],
  Map<String, dynamic>? source,
  String type = '',
  DateTime? at,
}) => {
  'id': id,
  'timestamp': (at ?? DateTime.now().subtract(const Duration(hours: 2)))
      .toUtc()
      .toIso8601String(),
  'actor': {'user_id': 'u1', 'username': 'budiaja', 'display_name': 'Budi'},
  'action': action,
  'action_label': actionLabel,
  'entity': 'place',
  'type': ?(type.isEmpty ? null : type),
  'changes': changes,
  'source': source,
};

Map<String, dynamic> _page(
  List<Map<String, dynamic>> items, {
  bool hasMore = false,
  String? next,
}) => {
  'success': true,
  'data': items,
  'meta': {'limit': 20, 'next_cursor': next, 'has_more': hasMore},
};

Widget _app(ProviderContainer container) => UncontrolledProviderScope(
  container: container,
  child: MaterialApp(
    localizationsDelegates: [
      ...AppLocalizations.localizationsDelegates,
      ...FLocalizations.localizationsDelegates,
    ],
    supportedLocales: const [Locale('id')],
    locale: const Locale('id'),
    builder: (context, child) =>
        FTheme(data: foruiPalettes[defaultPalette]!.light.touch, child: child!),
    home: const Scaffold(
      body: SingleChildScrollView(
        child: ChangeHistoryTimeline(
          path: '/api/v1/places/pantai/change-history',
          notFoundTitle: 'Data tidak ditemukan',
          emptyHint: 'Belum ada perubahan.',
        ),
      ),
    ),
  ),
);

ProviderContainer _container(_PagedAdapter adapter) => ProviderContainer(
  overrides: [
    dioProvider.overrideWithValue(Dio()..httpClientAdapter = adapter),
  ],
);

String _dateLabel(DateTime value) {
  final parts = formatDateTime(value).split(' ');
  return '${parts[0]} ${parts[1]} ${parts[2]}';
}

void main() {
  group('ChangeHistoryEntry.fromJson', () {
    test('bentuk kata: type, source usulan, label field kosong', () {
      final e = ChangeHistoryEntry.fromJson({
        'id': 'a',
        'timestamp': '2026-11-27T10:00:00.000Z',
        'actor': {'user_id': 'u', 'username': 'budiaja', 'display_name': ' '},
        'type': 'suggest_edit',
        'entity': 'meaning',
        'action': 'create',
        'action_label': 'Arti ditambahkan',
        'changes': [
          {
            'entity': 'meaning',
            'field': 'definition',
            'display_old': '-',
            'display_new': 'makan',
          },
        ],
        'source': {
          'suggested_by': {'username': 'sariaja', 'display_name': 'Sari'},
          'reason': 'Perbaikan',
          'review_comment': null,
        },
      });
      expect(e.actorLabel, 'budiaja'); // display_name kosong -> username
      expect(e.fromSuggestion, isTrue);
      expect(e.suggestedByLabel, 'Sari');
      expect(e.reason, 'Perbaikan');
      expect(e.reviewComment, isNull);
      expect(e.fields.single.label, isNull);
    });

    test('bentuk eksplorasi: source contribution_id, label dari server', () {
      final e = ChangeHistoryEntry.fromJson(
        _entry(
          'b',
          source: {'contribution_id': 'c1'},
          changes: [
            {
              'field': 'name',
              'label': 'Nama',
              'display_old': 'A',
              'display_new': 'B',
            },
          ],
        ),
      );
      expect(e.fromSuggestion, isTrue);
      expect(e.suggestedByLabel, isNull);
      expect(e.fields.single.label, 'Nama');
    });
  });

  testWidgets('tampil judul aksi, pelaku, dan diff Sebelum/Sesudah', (
    tester,
  ) async {
    final adapter = _PagedAdapter(
      _page([
        _entry(
          'e1',
          actionLabel: 'Data diperbarui',
          changes: [
            {
              'field': 'name',
              'label': 'Nama',
              'display_old': 'Pantai Lama',
              'display_new': 'Pantai Baru',
            },
          ],
        ),
        _entry('e2', actionLabel: 'Wisata ditambahkan', action: 'create'),
      ]),
      null,
    );
    final container = _container(adapter);
    addTearDown(container.dispose);
    await tester.pumpWidget(_app(container));
    await tester.pumpAndSettle();

    final when = DateTime.now().subtract(const Duration(hours: 2));

    expect(find.text('Data diperbarui'), findsOneWidget);
    expect(find.text('Wisata ditambahkan'), findsOneWidget);
    // #514: meta 1 baris `tanggal · Oleh actor` (bukan tanggal terpisah).
    expect(find.text('${_dateLabel(when)} · Oleh Budi'), findsNWidgets(2));
    expect(find.text('Nama'), findsOneWidget);
    expect(find.text('Sebelum'), findsOneWidget);
    expect(find.text('Pantai Lama'), findsOneWidget);
    expect(find.text('Sesudah'), findsOneWidget);
    expect(find.text('Pantai Baru'), findsOneWidget);
    expect(find.text('Muat lebih banyak'), findsNothing);
  });

  testWidgets('data baru (old "-") tampil nilai saja + ikon Ditambahkan', (
    tester,
  ) async {
    final adapter = _PagedAdapter(
      _page([
        _entry(
          'e1',
          source: {'contribution_id': 'c1'},
          changes: [
            {
              'field': 'hours',
              'label': 'Jam buka',
              'display_old': '-',
              'display_new': '08.00-17.00',
            },
          ],
        ),
      ]),
      null,
    );
    final container = _container(adapter);
    addTearDown(container.dispose);
    await tester.pumpWidget(_app(container));
    await tester.pumpAndSettle();

    expect(find.text('08.00-17.00'), findsOneWidget);
    // #514: status field = ikon + semanticLabel, bukan teks lencana.
    expect(find.byIcon(FLucideIcons.plus), findsOneWidget);
    expect(find.bySemanticsLabel('Ditambahkan'), findsOneWidget);
    expect(find.text('Sebelum'), findsNothing);
    expect(find.text('Dari usulan'), findsOneWidget);
  });

  testWidgets('data dihapus (new "-") tampil ikon Dihapus tanpa Sesudah', (
    tester,
  ) async {
    final adapter = _PagedAdapter(
      _page([
        _entry(
          'e1',
          changes: [
            {
              'field': 'hours',
              'label': 'Jam buka',
              'change_kind': 'removed',
              'display_old': '08.00-17.00',
              'display_new': '-',
            },
          ],
        ),
      ]),
      null,
    );
    final container = _container(adapter);
    addTearDown(container.dispose);
    await tester.pumpWidget(_app(container));
    await tester.pumpAndSettle();

    expect(find.byIcon(FLucideIcons.minus), findsOneWidget);
    expect(find.bySemanticsLabel('Dihapus'), findsOneWidget);
    expect(find.text('08.00-17.00'), findsOneWidget);
    expect(find.text('Sesudah'), findsNothing);
  });

  testWidgets(
    'konteks konten dan media_updated tampil jelas tanpa Sebelum/Sesudah',
    (tester) async {
      final adapter = _PagedAdapter(
        _page([
          _entry(
            'e1',
            changes: [
              {
                'field': 'word_class',
                'context': 'Arti: makan bersama',
                'display_old': 'Nomina',
                'display_new': 'Verba',
              },
              {
                'field': 'logo',
                'label': 'Logo',
                'change_kind': 'media_updated',
                'display_old': '-',
                'display_new': 'Logo diperbarui',
              },
            ],
          ),
        ]),
        null,
      );
      final container = _container(adapter);
      addTearDown(container.dispose);
      await tester.pumpWidget(_app(container));
      await tester.pumpAndSettle();

      expect(find.text('Arti: makan bersama'), findsOneWidget);
      expect(find.text('Logo diperbarui'), findsOneWidget);
    },
  );

  testWidgets('alasan kategori disembunyikan kalau diff kelas kata ada', (
    tester,
  ) async {
    final adapter = _PagedAdapter(
      _page([
        _entry(
          'e1',
          source: {'contribution_id': 'c1', 'reason': 'Ubah kelas kata'},
          changes: [
            {
              'field': 'word_class',
              'display_old': 'Nomina',
              'display_new': 'Verba',
            },
          ],
        ),
      ]),
      null,
    );
    final container = _container(adapter);
    addTearDown(container.dispose);
    await tester.pumpWidget(_app(container));
    await tester.pumpAndSettle();

    expect(find.text('Kelas kata'), findsOneWidget);
    expect(find.text('Nomina'), findsOneWidget);
    expect(find.text('Verba'), findsOneWidget);
    expect(find.textContaining('Alasan'), findsNothing);
  });

  testWidgets('tiap kejadian menampilkan tanggal di meta baris', (
    tester,
  ) async {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final yesterday = start.subtract(const Duration(hours: 3));
    final older = start.subtract(const Duration(days: 3, hours: 2));
    final adapter = _PagedAdapter(
      _page([
        _entry('e1', at: yesterday, actionLabel: 'Data diperbarui'),
        _entry(
          'e2',
          at: older,
          actionLabel: 'Wisata ditambahkan',
          action: 'create',
        ),
      ]),
      null,
    );
    final container = _container(adapter);
    addTearDown(container.dispose);
    await tester.pumpWidget(_app(container));
    await tester.pumpAndSettle();

    // #514: tanggal digabung meta `tanggal · Oleh actor`, bukan kolom kiri.
    expect(find.text('${_dateLabel(yesterday)} · Oleh Budi'), findsOneWidget);
    expect(find.text('${_dateLabel(older)} · Oleh Budi'), findsOneWidget);
  });

  testWidgets('lebih dari 3 field: ringkas, bisa dibuka', (tester) async {
    List<Map<String, dynamic>> fields = [
      for (var i = 1; i <= 5; i++)
        {
          'field': 'f$i',
          'label': 'Field $i',
          'display_old': 'lama $i',
          'display_new': 'baru $i',
        },
    ];
    final adapter = _PagedAdapter(_page([_entry('e1', changes: fields)]), null);
    final container = _container(adapter);
    addTearDown(container.dispose);
    await tester.pumpWidget(_app(container));
    await tester.pumpAndSettle();

    expect(find.text('Field 3'), findsOneWidget);
    expect(find.text('Field 4'), findsNothing);
    await tester.tap(find.text('Lihat 2 perubahan lain'));
    await tester.pumpAndSettle();
    expect(find.text('Field 5'), findsOneWidget);
    expect(find.text('Tampilkan lebih sedikit'), findsOneWidget);
  });

  testWidgets('Selengkapnya tidak muncul kalau teks tidak terpotong (#501)', (
    tester,
  ) async {
    // Total > 200 karakter tapi tiap blok muat di 5 baris.
    final adapter = _PagedAdapter(
      _page([
        _entry(
          'e1',
          changes: [
            {
              'field': 'description',
              'label': 'Deskripsi',
              'display_old': List.filled(30, 'lama').join(' '),
              'display_new': List.filled(30, 'baru').join(' '),
            },
          ],
        ),
      ]),
      null,
    );
    final container = _container(adapter);
    addTearDown(container.dispose);
    await tester.pumpWidget(_app(container));
    await tester.pumpAndSettle();

    expect(find.text('Sebelum'), findsOneWidget);
    expect(find.text('Selengkapnya'), findsNothing);
  });

  testWidgets('Selengkapnya/Ringkas mengubah tinggi teks yang terpotong', (
    tester,
  ) async {
    final longText = List.generate(80, (i) => 'kata$i').join(' ');
    final adapter = _PagedAdapter(
      _page([
        _entry(
          'e1',
          changes: [
            {
              'field': 'description',
              'label': 'Deskripsi',
              'display_old': 'singkat',
              'display_new': longText,
            },
          ],
        ),
      ]),
      null,
    );
    final container = _container(adapter);
    addTearDown(container.dispose);
    await tester.pumpWidget(_app(container));
    await tester.pumpAndSettle();

    final textFinder = find.byWidgetPredicate(
      (w) => w is RichText && w.text.toPlainText().contains('kata79'),
    );
    final collapsed = tester.getSize(textFinder).height;
    expect(find.text('Ringkas'), findsNothing);

    await tester.tap(find.text('Selengkapnya'));
    await tester.pumpAndSettle();
    expect(tester.getSize(textFinder).height, greaterThan(collapsed));
    expect(find.text('Ringkas'), findsOneWidget);

    await tester.tap(find.text('Ringkas'));
    await tester.pumpAndSettle();
    expect(tester.getSize(textFinder).height, collapsed);
    expect(find.text('Selengkapnya'), findsOneWidget);
  });

  testWidgets('muat lebih: kirim cursor dan tambahkan baris', (tester) async {
    final adapter = _PagedAdapter(
      _page([_entry('e1', actionLabel: 'Satu')], hasMore: true, next: 'CUR1'),
      _page([_entry('e2', actionLabel: 'Dua')]),
    );
    final container = _container(adapter);
    addTearDown(container.dispose);
    await tester.pumpWidget(_app(container));
    await tester.pumpAndSettle();

    expect(find.text('Satu'), findsOneWidget);
    expect(find.text('Dua'), findsNothing);
    await tester.tap(find.text('Muat lebih banyak'));
    await tester.pumpAndSettle();

    expect(find.text('Satu'), findsOneWidget);
    expect(find.text('Dua'), findsOneWidget);
    expect(find.text('Muat lebih banyak'), findsNothing);
    expect(adapter.requests.last.queryParameters['cursor'], 'CUR1');
  });

  testWidgets('kosong: pesan + petunjuk dari pemanggil', (tester) async {
    final container = _container(_PagedAdapter(_page(const []), null));
    addTearDown(container.dispose);
    await tester.pumpWidget(_app(container));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada riwayat'), findsOneWidget);
    expect(find.text('Belum ada perubahan.'), findsOneWidget);
  });

  testWidgets('404: tampil judul tidak ditemukan', (tester) async {
    final container = _container(
      _PagedAdapter({'success': false}, null, status: 404),
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(_app(container));
    await tester.pumpAndSettle();

    expect(find.text('Data tidak ditemukan'), findsOneWidget);
  });
}
