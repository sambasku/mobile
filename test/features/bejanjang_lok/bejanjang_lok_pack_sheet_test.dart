import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/bejanjang_lok/bejanjang_lok_pack.dart';
import 'package:sambasku_mobile/features/bejanjang_lok/bejanjang_lok_pack_sheet.dart';

import '../../helpers/l10n_delegates.dart';

final _info = BejanjangLokPackInfo(
  id: 'sambas',
  url: Uri.parse('https://github.com/sambasku/asset-3d/maps.pck'),
  size: 7181316,
  sha256: 'a' * 64,
  format: 3,
);

void main() {
  late _FakeStore store;
  late Future<String?> result;

  setUp(() => store = _FakeStore());

  Future<void> open(
    WidgetTester tester, {
    String? installed,
    BejanjangLokPackInfo? update,
  }) async {
    final theme = foruiPalettes['zinc']!.light.touch;
    await tester.pumpWidget(
      MaterialApp(
        theme: theme.toApproximateMaterialTheme(),
        localizationsDelegates: appLocalizationDelegates,
        supportedLocales: appTestSupportedLocales,
        locale: appTestLocale,
        builder: (_, child) => FTheme(data: theme, child: child!),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => result = showBejanjangLokPackSheet(
              context,
              store: store,
              installed: installed,
              update: update,
            ),
            child: const Text('buka'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('buka'));
    // Spinner tombol berputar terus, jadi pumpAndSettle tidak dipakai di sini.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('unduh pertama: ukuran, progres, lalu kembali dengan path', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('Unduh peta dulu, ya'), findsOneWidget);
    expect(find.text('Unduh'), findsOneWidget);
    await tester.tap(find.text('Unduh'));
    expect(store.downloads, isEmpty, reason: 'ukuran belum diketahui');

    store.latest.complete(_info);
    await tester.pumpAndSettle();
    expect(find.text('Unduh 7,2 MB'), findsOneWidget);

    await tester.tap(find.text('Unduh 7,2 MB'));
    await tester.pump();
    expect(find.text('Mengunduh peta'), findsOneWidget);
    expect(find.text('0,0 dari 7,2 MB'), findsOneWidget);

    store.downloads.single.onProgress(3590658);
    await tester.pump();
    expect(find.text('3,6 dari 7,2 MB'), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
    // Batang menyusul angkanya, tidak tertinggal animasi bawaan 1 detik.
    await tester.pump(const Duration(milliseconds: 250));
    final bar = find.descendant(
      of: find.byType(FDeterminateProgress),
      matching: find.byType(FractionallySizedBox),
    );
    expect(
      tester.widget<FractionallySizedBox>(bar).widthFactor,
      moreOrLessEquals(0.5, epsilon: 0.01),
    );

    store.downloads.single.onProgress(7181316);
    await tester.pump();
    expect(find.text('Memeriksa peta...'), findsOneWidget);

    store.downloads.single.done.complete('/peta.pck');
    await tester.pumpAndSettle();
    expect(await result, '/peta.pck');
    expect(find.byType(BejanjangLokPackSheet), findsNothing);
  });

  testWidgets('Nanti menutup sheet tanpa mengunduh', (tester) async {
    store.latest.complete(_info);
    await open(tester);
    await tester.tap(find.text('Nanti'));
    await tester.pumpAndSettle();
    expect(await result, isNull);
    expect(store.downloads, isEmpty);
  });

  testWidgets('Batal menghentikan unduhan dan hanya menutup sheet', (
    tester,
  ) async {
    store.latest.complete(_info);
    await open(tester);
    await tester.tap(find.text('Unduh 7,2 MB'));
    await tester.pump();
    await tester.tap(find.text('Batal'));
    await tester.pump();
    final download = store.downloads.single;
    expect(download.cancelToken!.isCancelled, isTrue);

    // Selesai tepat setelah Batal: halaman di bawah sheet tidak ikut tertutup.
    download.done.complete('/peta.pck');
    download.onProgress(10);
    await tester.pumpAndSettle();
    expect(await result, isNull);
    expect(find.text('buka'), findsOneWidget);
  });

  testWidgets('tombol kembali saat mengunduh juga membatalkan', (tester) async {
    store.latest.complete(_info);
    await open(tester);
    await tester.tap(find.text('Unduh 7,2 MB'));
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pump();
    store.downloads.single.done.completeError(
      const BejanjangLokPackException(BejanjangLokPackError.cancelled),
    );
    await tester.pump();
    expect(find.text('Peta belum terunduh'), findsNothing);
    await tester.pumpAndSettle();
    expect(await result, isNull);
  });

  testWidgets('gagal di tengah: alasan jelas, Coba lagi mengunduh ulang', (
    tester,
  ) async {
    store.latest.complete(_info);
    await open(tester);
    await tester.tap(find.text('Unduh 7,2 MB'));
    await tester.pump();
    store.downloads.single.done.completeError(
      const BejanjangLokPackException(BejanjangLokPackError.storage),
    );
    await tester.pumpAndSettle();
    expect(find.text('Peta belum terunduh'), findsOneWidget);
    expect(find.textContaining('Ruang penyimpanan'), findsOneWidget);

    await tester.tap(find.text('Coba lagi'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(store.downloads, hasLength(2));
    expect(find.text('Mengunduh peta'), findsOneWidget);
  });

  testWidgets('gagal ambil info: Coba lagi menanyakan ukuran dulu', (
    tester,
  ) async {
    await open(tester);
    store.latest.completeError(
      const BejanjangLokPackException(BejanjangLokPackError.offline),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Cek jaringan'), findsOneWidget);

    store.latest = Completer()..complete(_info);
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Unduh 7,2 MB'), findsOneWidget);
    expect(store.downloads, isEmpty);
  });

  testWidgets('sheet sudah ditutup saat info datang: tidak ada error', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('Nanti'));
    await tester.pumpAndSettle();
    store.latest.complete(_info);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  for (final (reason, text, canRetry) in [
    (BejanjangLokPackError.corrupt, 'rusak', true),
    (BejanjangLokPackError.unavailable, 'belum tersedia', true),
    (BejanjangLokPackError.appOutdated, 'Perbarui aplikasi', false),
  ]) {
    testWidgets('pesan untuk ${reason.name}', (tester) async {
      await open(tester);
      store.latest.completeError(BejanjangLokPackException(reason));
      await tester.pumpAndSettle();
      expect(find.textContaining(text), findsOneWidget);
      expect(find.text('Coba lagi'), canRetry ? findsOneWidget : findsNothing);
      await tester.tap(find.text('Tutup'));
      await tester.pumpAndSettle();
      expect(await result, isNull);
    });
  }

  testWidgets('peta baru: bisa main dulu dengan peta lama', (tester) async {
    await open(tester, installed: '/lama.pck', update: _info);
    expect(find.text('Peta baru sudah siap'), findsOneWidget);
    expect(find.text('Unduh 7,2 MB'), findsOneWidget);
    await tester.tap(find.text('Main dulu'));
    await tester.pumpAndSettle();
    expect(await result, '/lama.pck');
  });

  testWidgets('layar sempit dan teks besar tidak meluap', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await open(tester, installed: '/lama.pck', update: _info);
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Unduh 7,2 MB'));
    await tester.pump();
    await tester.tap(find.text('Unduh 7,2 MB'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Mengunduh peta'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

typedef _Download = ({
  void Function(int) onProgress,
  CancelToken? cancelToken,
  Completer<String> done,
});

class _FakeStore extends BejanjangLokPackStore {
  // Lazy: harus lahir di dalam zona waktu palsu testWidgets, bukan di setUp.
  late var latest = Completer<BejanjangLokPackInfo>();
  final downloads = <_Download>[];

  @override
  Future<BejanjangLokPackInfo> fetchLatest({
    Duration timeout = const Duration(seconds: 10),
  }) => latest.future;

  @override
  Future<String> download(
    BejanjangLokPackInfo info, {
    required void Function(int received) onProgress,
    CancelToken? cancelToken,
  }) {
    final done = Completer<String>();
    downloads.add((
      onProgress: onProgress,
      cancelToken: cancelToken,
      done: done,
    ));
    return done.future;
  }
}
