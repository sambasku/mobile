import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/karya/data/karya_api.dart';
import 'package:sambasku_mobile/features/karya/domain/karya.dart';
import 'package:sambasku_mobile/features/karya/presentation/karya_providers.dart';
import 'package:sambasku_mobile/features/karya/presentation/widgets/album_picker_sheet.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

class _FakeKaryaApi extends KaryaApi {
  _FakeKaryaApi() : super(Dio());

  KreatorKaryaSummary song(String album) => KreatorKaryaSummary(
    id: album,
    slug: album,
    title: 'Lagu',
    kind: 'music',
    role: 'vocal',
    musicAlbumTitle: album,
  );

  @override
  Future<KreatorProfile?> kreatorBySlug(String slug) async => KreatorProfile(
    id: slug,
    slug: slug,
    displayName: slug == 'a' ? 'Kreator A' : 'Kreator B',
    kind: 'person',
    karyas: slug == 'a'
        ? [song('Album Satu'), song('album satu')]
        : [song('Album Dua')],
  );
}

void main() {
  Future<AlbumPick?> run(
    WidgetTester tester,
    Future<void> Function() interact, {
    List<String> slugs = const ['a', 'b'],
    String? current,
  }) async {
    AlbumPick? result;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [karyaApiProvider.overrideWithValue(_FakeKaryaApi())],
        child: MaterialApp(
          theme: foruiPalettes['zinc']!.light.touch.toApproximateMaterialTheme(),
          localizationsDelegates: [
            ...AppLocalizations.localizationsDelegates,
            ...FLocalizations.localizationsDelegates,
          ],
          supportedLocales: const [Locale('id')],
          locale: const Locale('id'),
          builder: (context, child) =>
              FTheme(data: foruiPalettes['zinc']!.light.touch, child: child!),
          home: Builder(
            builder: (context) => Scaffold(
              body: FButton(
                onPress: () async {
                  result = await showAlbumPickerSheet(
                    context,
                    kreatorSlugs: slugs,
                    current: current,
                  );
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await interact();
    return result;
  }

  testWidgets('saran gabungan semua kreator, unik, tampil nama kreator', (
    tester,
  ) async {
    await run(tester, () async {
      expect(find.text('Album Satu'), findsOneWidget);
      expect(find.text('Album Dua'), findsOneWidget);
      expect(find.text('Kreator A'), findsOneWidget);
      expect(find.text('Kreator B'), findsOneWidget);
    });
  });

  testWidgets('tap saran mengembalikan AlbumPickExisting', (tester) async {
    final result = await run(tester, () async {
      await tester.tap(find.text('Album Dua'));
      await tester.pumpAndSettle();
    });
    expect(result, isA<AlbumPickExisting>());
    expect((result! as AlbumPickExisting).title, 'Album Dua');
  });

  testWidgets('judul belum ada menampilkan CTA buat baru', (tester) async {
    final result = await run(tester, () async {
      await tester.enterText(find.byType(EditableText), 'Album Tiga');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Buat album "Album Tiga"'));
      await tester.pumpAndSettle();
    });
    expect(result, isA<AlbumPickNew>());
    expect((result! as AlbumPickNew).title, 'Album Tiga');
  });

  testWidgets('tanpa kreator tertaut tetap bisa ketik baru', (tester) async {
    final result = await run(
      tester,
      () async {
        await tester.enterText(find.byType(EditableText), 'Solo');
        await tester.pumpAndSettle();
        await tester.tap(find.text('Buat album "Solo"'));
        await tester.pumpAndSettle();
      },
      slugs: const [],
    );
    expect(result, isA<AlbumPickNew>());
  });

  testWidgets('hapus album saat sudah terisi', (tester) async {
    final result = await run(tester, () async {
      await tester.tap(find.text('Hapus album'));
      await tester.pumpAndSettle();
    }, current: 'Album Satu');
    expect(result, isA<AlbumPickClear>());
  });
}
