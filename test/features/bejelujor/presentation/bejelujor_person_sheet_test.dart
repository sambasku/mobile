import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_database.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_providers.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_repository.dart';
import 'package:sambasku_mobile/features/bejelujor/data/bejelujor_sync_api.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_models.dart';
import 'package:sambasku_mobile/features/bejelujor/domain/bejelujor_storage_mode.dart';
import 'package:sambasku_mobile/features/bejelujor/presentation/widgets/bejelujor_person_photo.dart';
import 'package:sambasku_mobile/features/bejelujor/presentation/widgets/bejelujor_person_sheet.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../helpers/l10n_delegates.dart';

void main() {
  late BejelujorDatabase db;
  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    db = await BejelujorDatabase.openInMemoryForTest();
  });
  late _FakeRepo repo;
  late String treeId;
  late BejelujorGraphSnapshot graph;
  late BejelujorPerson person;
  var changedCount = 0;

  setUp(() {
    changedCount = 0;
    repo = _FakeRepo(db);
    treeId = 't1';
    person = BejelujorPerson(
      id: 'p1',
      treeId: treeId,
      name: 'Pak A',
      sex: BejelujorSex.male,
      isLiving: true,
      updatedAt: '2026-01-01T00:00:00Z',
    );
    graph = BejelujorGraphSnapshot(
      tree: const BejelujorTree(
        id: 't1',
        title: 'Silsilah Uji',
        createdAt: '2026-01-01T00:00:00Z',
        updatedAt: '2026-01-01T00:00:00Z',
      ),
      persons: [person],
      families: const [],
      children: const [],
      events: const [],
    );
  });

  /// Isi field teks lewat hint FTextField-nya.
  Future<void> fillHint(
    WidgetTester tester,
    String hint,
    String text,
  ) async {
    final field = find
        .ancestor(of: find.text(hint), matching: find.byType(FTextField))
        .first;
    await tester.enterText(field, text);
    await tester.pump();
  }

  /// Dorong frame sampai animasi sheet modal (buka/tutup) selesai.
  Future<void> flush(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  /// Simpan: jalankan di zona async nyata supaya await sheet / pop mudah,
  /// lalu pump.
  Future<void> tapSave(WidgetTester tester) async {
    await tester.tap(find.text('Simpan'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
  }

  Future<void> pumpSheet(WidgetTester tester, {BejelujorSyncApi? syncApi}) async {
    tester.view.physicalSize = const Size(400, 5000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: [
        bejelujorRepositoryProvider.overrideWith((ref) async => repo),
        if (syncApi != null)
          bejelujorSyncApiProvider.overrideWithValue(syncApi),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: appTestLocale,
          localizationsDelegates: appLocalizationDelegates,
          supportedLocales: appTestSupportedLocales,
          builder: (context, routed) => FTheme(
            data: foruiPalettes['zinc']!.light.touch,
            child: FToaster(child: routed!),
          ),
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: FButton(
                  onPress: () => showModalBottomSheet<void>(
                    context: context,
                    useRootNavigator: true,
                    isScrollControlled: true,
                    enableDrag: false,
                    builder: (ctx) => DraggableScrollableSheet(
                      expand: false,
                      initialChildSize: 0.95,
                      minChildSize: 0.35,
                      maxChildSize: 0.95,
                      builder: (sheetCtx, scrollController) =>
                          BejelujorPersonSheet(
                        treeId: treeId,
                        person: person,
                        graph: graph,
                        allPersons: graph.persons,
                        primaryPhotoPath:
                            graph.primaryPhotoByPersonId[person.id],
                        birthEvent: graph.personEvent(
                          person.id,
                          BejelujorEventType.birth,
                        ),
                        deathEvent: graph.personEvent(
                          person.id,
                          BejelujorEventType.death,
                        ),
                        spouses: graph.spousesOf(person.id),
                        marriages: graph.marriagesOf(person.id),
                        contacts: graph.contactsOf(person.id),
                        appellations: graph.appellationsOf(person.id),
                        personTitles: graph.personTitlesOf(person.id),
                        personClans: graph.personClansOf(person.id),
                        onChanged: () {
                          changedCount++;
                        },
                        scrollController: scrollController,
                      ),
                    ),
                  ),
                  child: const Text('Buka'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Buka'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('render: nama orang + tombol simpan terlihat', (tester) async {
    await pumpSheet(tester);
    expect(find.text('Pak A'), findsOneWidget);
    expect(find.text('Simpan'), findsOneWidget);
  });

  testWidgets('bagian nama tersembunyi: toggle tampil/sembunyi', (tester) async {
    await pumpSheet(tester);
    expect(find.text('Nama depan / given'), findsNothing);

    await tester.tap(find.text('Lihat bagian nama'));
    await tester.pump();
    expect(find.text('Nama depan / given'), findsOneWidget);
    expect(find.text('Nama belakang / marga'), findsOneWidget);
    expect(find.text('Awalan (Pak Haji, Datuk)'), findsOneWidget);
    expect(find.text('Akhiran (Jr., III)'), findsOneWidget);
    expect(find.text('Nama panggilan / julukan'), findsOneWidget);

    await tester.tap(find.text('Sembunyikan bagian nama'));
    await tester.pump();
    expect(find.text('Nama depan / given'), findsNothing);
  });

  testWidgets('simpan: nama bebas tersimpan dan sheet tertutup', (tester) async {
    await pumpSheet(tester);
    await fillHint(tester, 'Nama (opsional)', 'Pak A Bin B');
    await tapSave(tester);
    final saved = repo.savedPersons[person.id];
    expect(saved, isNotNull);
    expect(saved!.name, 'Pak A Bin B');
    expect(changedCount, 1);
  });

  testWidgets('simpan: jenis kelamin tersimpan', (tester) async {
    await pumpSheet(tester);
    await tester.tap(find.text('Perempuan'));
    await tester.pump();
    await tapSave(tester);
    final saved = repo.savedPersons[person.id]!;
    expect(saved.sex, BejelujorSex.female);
    expect(saved.isLiving, isTrue);
  });

  testWidgets('simpan: nama terstruktur tersimpan di field masing-masing', (
    tester,
  ) async {
    await pumpSheet(tester);
    await tester.tap(find.text('Lihat bagian nama'));
    await tester.pump();
    await fillHint(tester, 'Nama depan / given', 'Ahmad');
    await fillHint(tester, 'Nama belakang / marga', 'Suhaidi');
    await fillHint(tester, 'Nama panggilan / julukan', 'Cek Ah');

    await tapSave(tester);
    final saved = repo.savedPersons[person.id]!;
    final entry = repo.savedPersonEntries[person.id]!;
    expect(entry.given, 'Ahmad');
    expect(entry.surname, 'Suhaidi');
    expect(entry.nickname, 'Cek Ah');
    expect(saved.name, contains('Ahmad'));
    expect(saved.name, contains('Suhaidi'));
    expect(saved.nickname, 'Cek Ah');
  });


  testWidgets('kontak: tambah baris + isi + ganti jenis WhatsApp', (tester) async {
    await pumpSheet(tester);
    expect(find.text('Tambah kontak'), findsOneWidget);
    await tester.tap(find.text('Tambah kontak'));
    await tester.pump();

    await fillHint(tester, 'Nomor, email, atau tautan', '+62 812 3456 7890');
    await tester.tap(find.text('Telepon'));
    await flush(tester);
    await flush(tester);
    await flush(tester);
    await tester.tap(find.text('WhatsApp'));
    await flush(tester);
    await flush(tester);
    await flush(tester);

    await tapSave(tester);
    final contacts = repo.savedContacts[person.id]!;
    expect(contacts, hasLength(1));
    expect(contacts.first.kind, BejelujorContactKind.whatsapp);
    expect(contacts.first.value, '+62 812 3456 7890');
  });

  testWidgets('panggilan: tambah satu baris dan tersimpan', (tester) async {
    await pumpSheet(tester);
    await tester.tap(find.text('Tambah panggilan'));
    await tester.pump();
    await fillHint(tester, 'Panggilan (mis. Paklong)', 'Paklong');

    await tapSave(tester);
    expect(repo.savedAppellations[person.id], contains('Paklong'));
  });

  testWidgets('gelar adat: tambah judul, pemberi, catatan', (tester) async {
    await pumpSheet(tester);
    await tester.tap(find.text('Tambah gelar'));
    await tester.pump();
    await fillHint(tester, 'Nama gelar', 'Datuk Raja');
    await fillHint(tester, 'Diberikan oleh (opsional)', 'Kampung Sebawi');
    await fillHint(tester, 'Catatan (opsional)', 'Gelar tahun 2010');

    await tapSave(tester);
    final titles = repo.savedTitles[person.id]!;
    expect(titles, hasLength(1));
    expect(titles.first.title, 'Datuk Raja');
    expect(titles.first.grantedBy, 'Kampung Sebawi');
    expect(titles.first.note, 'Gelar tahun 2010');
  });

  testWidgets('marga: buat marga baru dari sheet pilihan', (tester) async {
    await pumpSheet(tester);
    await tester.tap(find.text('Tambah marga'));
    await flush(tester);
    expect(find.text('Pilih marga'), findsOneWidget);

    await tester.tap(find.text('Buat marga baru'));
    await flush(tester);
    await fillHint(tester, 'Nama marga', 'Suhaidi');
    // 'Simpan' terakhir = tombol di sheet buat marga (paling atas).
    await tester.tap(find.text('Simpan').last);
    await flush(tester);
    expect(find.text('Cara memperoleh'), findsOneWidget);
    await tester.tap(find.text('Dari lahir'));
    await flush(tester);
    expect(find.text('Suhaidi'), findsWidgets);

    await tapSave(tester);
    final links = repo.savedClans[person.id]!;
    expect(links, hasLength(1));
    expect(links.first.clanId, 'c-Suhaidi');
  });

  testWidgets('peristiwa: tambah pekerjaan dan tersimpan', (tester) async {
    await pumpSheet(tester);
    await tester.tap(find.text('Tambah peristiwa'));
    await flush(tester);
    expect(find.text('Pilih jenis peristiwa'), findsOneWidget);

    await tester.tap(find.text('Mulai kerja'));
    await flush(tester);
    await fillHint(tester, 'Nama pekerjaan (opsional)', 'Nelayan');

    await tapSave(tester);
    final items = repo.savedLifeEvents[person.id]!;
    expect(items, hasLength(1));
    expect(items.first.type, BejelujorEventType.occupation);
    expect(items.first.title, 'Nelayan');
  });

  testWidgets('peristiwa tanpa judul: muncul error, sheet tidak tertutup', (
    tester,
  ) async {
    await pumpSheet(tester);
    await tester.tap(find.text('Tambah peristiwa'));
    await flush(tester);
    await tester.tap(find.text('Lainnya'));
    await flush(tester);

    await tester.tap(find.text('Simpan'));
    await tester.pump();
    await flush(tester);
    await flush(tester);
    expect(find.text('Isi judul peristiwa dulu.'), findsOneWidget);
    expect(find.text('Tambah peristiwa'), findsOneWidget);
    expect(repo.savedLifeEvents[person.id], isNull);

    // Tutup sheet error: _activeAppErrorSheet global; kalau dibiarkan terbuka,
    // panggilan showAppErrorSheet di test lain jadi no-op.
    await tester.tap(find.text('Mengerti'));
    await flush(tester);
  });

  testWidgets('tanggal lahir: catatan mentah + tempat + jenis sekitar', (
    tester,
  ) async {
    await pumpSheet(tester);
    await tester.tap(find.text('Catatan tanggal mentah'));
    await tester.pump();
    await fillHint(tester, 'Mis. sebelum perang Jepang', 'sekitar 1945');
    await fillHint(tester, 'Tempat (opsional)', 'Sambas');
    await tester.tap(find.text('Sekitar'));
    await tester.pump();

    await tapSave(tester);
    final birth = repo.savedEvents.firstWhere(
      (e) => e.type == BejelujorEventType.birth,
    );
    expect(birth.dateText, 'sekitar 1945');
    expect(birth.place, 'Sambas');
    expect(birth.dateKind, isNotNull);
  });

  testWidgets('tanggal jenis antara: field dari-sampai tampil', (tester) async {
    await pumpSheet(tester);
    await tester.scrollUntilVisible(
      find.text('Antara'),
      200,
      scrollable: find
          .ancestor(of: find.text('Tepat'), matching: find.byType(Scrollable))
          .first,
    );
    await tester.pump();
    await tester.tap(find.text('Antara'));
    await tester.pump();
    expect(find.text('Dari tanggal'), findsOneWidget);
    expect(find.text('Sampai tanggal'), findsOneWidget);

    await tapSave(tester);
    final birth = repo.savedEvents.firstWhere(
      (e) => e.type == BejelujorEventType.birth,
    );
    expect(birth.dateKind, isNotNull);
  });

  testWidgets('masih hidup dimatikan: catatan meninggal tersimpan', (
    tester,
  ) async {
    await pumpSheet(tester);
    await tester.tap(find.text('Masih hidup'));
    await tester.pump();
    expect(find.text('Meninggal'), findsOneWidget);

    // Toggle catatan kedua = bagian meninggal.
    await tester.tap(find.text('Catatan tanggal mentah').last);
    await tester.pump();
    await fillHint(tester, 'Mis. sebelum perang Jepang', 'awal 2020');
    await tapSave(tester);

    final death = repo.savedEvents.firstWhere(
      (e) => e.type == BejelujorEventType.death,
    );
    expect(death.dateText, 'awal 2020');
    final saved = repo.savedPersons[person.id]!;
    expect(saved.isLiving, isFalse);
  });

  testWidgets('pasangan: render, ubah status bercerai dan cara kawin', (
    tester,
  ) async {
    final spouse = BejelujorPerson(
      id: 'p2',
      treeId: treeId,
      name: 'Bu B',
      sex: BejelujorSex.female,
      isLiving: true,
      updatedAt: '2026-01-01T00:00:00Z',
    );
    graph = BejelujorGraphSnapshot(
      tree: const BejelujorTree(
        id: 't1',
        title: 'Silsilah Uji',
        createdAt: '2026-01-01T00:00:00Z',
        updatedAt: '2026-01-01T00:00:00Z',
      ),
      persons: [person, spouse],
      families: [
        BejelujorFamily(
          id: 'f1',
          treeId: treeId,
          partner1Id: person.id,
          partner2Id: spouse.id,
          marriageKind: BejelujorMarriageKind.resmi,
          updatedAt: '2026-01-01T00:00:00Z',
        ),
      ],
      children: const [],
      events: [
        BejelujorEvent(
          id: 'm1',
          treeId: treeId,
          familyId: 'f1',
          type: BejelujorEventType.marriage,
          dateText: '1990',
          updatedAt: '2026-01-01T00:00:00Z',
        ),
      ],
    );
    await pumpSheet(tester);
    expect(find.text('Bu B'), findsOneWidget);
    expect(find.text('Menikah'), findsWidgets);
    expect(find.text('Resmi'), findsWidgets);
    expect(find.text('1990'), findsWidgets);

    await tester.tap(find.text('Status perkawinan'));
    await flush(tester);
    await tester.tap(find.text('Bercerai'));
    await flush(tester);
    expect(find.text('Bercerai'), findsOneWidget);

    await tester.tap(find.text('Cara kawin'));
    await flush(tester);
    await tester.tap(find.text('Adat'));
    await flush(tester);

    await tapSave(tester);
    expect(repo.savedDivorced, hasLength(1));
    expect(repo.savedMarriageKinds, hasLength(1));
    expect(repo.savedMarriageKinds.first.kind, BejelujorMarriageKind.adat);
  });

  testWidgets('album: aksi jadikan foto utama lewat sheet aksi', (
    tester,
  ) async {
    repo.mediaList.addAll([
      const BejelujorMedia(
        id: 'med1',
        treeId: 't1',
        localPath: '/tmp/uji-a.jpg',
        isPrimary: true,
        createdAt: '2026-01-01T00:00:00Z',
        updatedAt: '2026-01-01T00:00:00Z',
      ),
      const BejelujorMedia(
        id: 'med2',
        treeId: 't1',
        localPath: '/tmp/uji-b.jpg',
        isPrimary: false,
        createdAt: '2026-01-02T00:00:00Z',
        updatedAt: '2026-01-02T00:00:00Z',
      ),
    ]);
    await pumpSheet(tester);
    expect(find.text('Album foto'), findsOneWidget);
    // Foto header (120) + 2 baris album (48) = 3 foto; baris kedua = med2.
    await tester.tap(find.byType(BejelujorPersonPhoto).at(2));
    await flush(tester);
    expect(find.text('Jadikan foto utama'), findsOneWidget);

    await tester.tap(find.text('Jadikan foto utama'));
    await flush(tester);
    expect(repo.primaryCalls, ['med2']);
  });

  testWidgets('album: edit info foto (keterangan, sumber, tempat)', (
    tester,
  ) async {
    repo.mediaList.addAll([
      const BejelujorMedia(
        id: 'med2',
        treeId: 't1',
        localPath: '/tmp/uji-b.jpg',
        isPrimary: false,
        createdAt: '2026-01-02T00:00:00Z',
        updatedAt: '2026-01-02T00:00:00Z',
      ),
    ]);
    await pumpSheet(tester);
    await tester.tap(find.byType(BejelujorPersonPhoto).at(1));
    await flush(tester);
    await tester.tap(find.text('Edit info foto'));
    await flush(tester);
    expect(find.text('Info foto'), findsOneWidget);

    await fillHint(tester, 'Misal: resepsi di rumah nenek', 'Resepsi 1990');
    await fillHint(tester, 'Misal: koleksi keluarga, studio Udin', 'Koleksi');
    await fillHint(tester, 'Kota atau desa (teks bebas)', 'Sebawi');
    await tester.tap(find.text('Simpan info'));
    await flush(tester);

    expect(repo.metaCalls, hasLength(1));
    expect(repo.metaCalls.single.mediaId, 'med2');
    expect(repo.metaCalls.single.caption, 'Resepsi 1990');
    expect(repo.metaCalls.single.source, 'Koleksi');
    expect(repo.metaCalls.single.placeText, 'Sebawi');
  });

  testWidgets('album: tag orang di foto tersimpan', (tester) async {
    repo.mediaList.addAll([
      const BejelujorMedia(
        id: 'med2',
        treeId: 't1',
        localPath: '/tmp/uji-b.jpg',
        isPrimary: false,
        createdAt: '2026-01-02T00:00:00Z',
        updatedAt: '2026-01-02T00:00:00Z',
      ),
    ]);
    await pumpSheet(tester);
    await tester.tap(find.byType(BejelujorPersonPhoto).at(1));
    await flush(tester);
    await tester.tap(find.text('Tag orang di foto'));
    await flush(tester);
    expect(find.text('Siapa di foto ini?'), findsOneWidget);
    // 'Pak A' 2: field nama di sheet utama + baris orang di picker.
    expect(find.text('Pak A'), findsWidgets);

    await tester.tap(find.text('Pak A').last);
    await tester.pump();
    await tester.tap(find.text('Simpan tag'));
    await flush(tester);

    expect(repo.tagsCalls, hasLength(1));
    expect(repo.tagsCalls.single.mediaId, 'med2');
    expect(repo.tagsCalls.single.personIds, ['p1']);
  });

  testWidgets('album: hapus foto utama via ikon sampah + konfirmasi', (
    tester,
  ) async {
    repo.mediaList.addAll([
      const BejelujorMedia(
        id: 'med1',
        treeId: 't1',
        localPath: '/tmp/uji-a.jpg',
        isPrimary: true,
        createdAt: '2026-01-01T00:00:00Z',
        updatedAt: '2026-01-01T00:00:00Z',
      ),
    ]);
    graph = BejelujorGraphSnapshot(
      tree: const BejelujorTree(
        id: 't1',
        title: 'Silsilah Uji',
        createdAt: '2026-01-01T00:00:00Z',
        updatedAt: '2026-01-01T00:00:00Z',
      ),
      persons: [person],
      families: const [],
      children: const [],
      events: const [],
      primaryPhotoByPersonId: {person.id: '/tmp/uji-a.jpg'},
    );
    await pumpSheet(tester);
    await tester.tap(find.byIcon(FLucideIcons.trash2));
    await flush(tester);
    expect(find.text('Hapus foto ini?'), findsOneWidget);

    await tester.tap(find.text('Hapus'));
    await flush(tester);
    expect(repo.deleteCalls, ['med1']);
  });

  testWidgets('kaitan profil: kaitkan lalu lepas kaitan anggota online', (
    tester,
  ) async {
    graph = BejelujorGraphSnapshot(
      tree: const BejelujorTree(
        id: 't1',
        title: 'Silsilah Uji',
        storageMode: BejelujorStorageMode.online,
        myRole: 'owner',
        createdAt: '2026-01-01T00:00:00Z',
        updatedAt: '2026-01-01T00:00:00Z',
      ),
      persons: [person],
      families: const [],
      children: const [],
      events: const [],
    );
    final api = _FakeSyncApi(
      members: [
        BejelujorTreeMember(
          userId: 'u2',
          role: 'contributor',
          joinedAt: '2026-01-05T00:00:00Z',
          username: 'budii',
          displayName: 'Budi',
        ),
      ],
    );
    await pumpSheet(tester, syncApi: api);
    await flush(tester);
    expect(find.text('Profil SambasKu'), findsOneWidget);

    await tester.tap(find.text('Kaitkan ke anggota'));
    await flush(tester);
    expect(find.text('Pilih anggota'), findsOneWidget);
    await tester.tap(find.text('Budi'));
    await flush(tester);
    expect(api.linkCalls, [(personId: 'p1', userId: 'u2')]);
    expect(repo.savedLinkedUsers['p1'], 'u2');
    expect(repo.savedRemoteRev, 7);
    expect(find.text('Profil sudah dikaitkan'), findsOneWidget);
    expect(find.text('@budii'), findsOneWidget);

    await tester.tap(find.text('Lepas kaitan'));
    await flush(tester);
    expect(api.unlinkCalls, ['p1']);
    expect(repo.savedLinkedUsers['p1'], isNull);
    expect(find.text('Kaitan profil dilepas'), findsOneWidget);
  });

  testWidgets('kaitan profil: daftar anggota kosong', (tester) async {
    graph = BejelujorGraphSnapshot(
      tree: const BejelujorTree(
        id: 't1',
        title: 'Silsilah Uji',
        storageMode: BejelujorStorageMode.online,
        myRole: 'owner',
        createdAt: '2026-01-01T00:00:00Z',
        updatedAt: '2026-01-01T00:00:00Z',
      ),
      persons: [person],
      families: const [],
      children: const [],
      events: const [],
    );
    await pumpSheet(tester, syncApi: _FakeSyncApi(members: []));
    await flush(tester);

    await tester.tap(find.text('Kaitkan ke anggota'));
    await flush(tester);
    expect(
      find.text('Belum ada anggota lain yang bisa dikaitkan.'),
      findsOneWidget,
    );
  });

  testWidgets('kaitan profil: gagal kaitkan, error sheet tampil', (
    tester,
  ) async {
    graph = BejelujorGraphSnapshot(
      tree: const BejelujorTree(
        id: 't1',
        title: 'Silsilah Uji',
        storageMode: BejelujorStorageMode.online,
        myRole: 'owner',
        createdAt: '2026-01-01T00:00:00Z',
        updatedAt: '2026-01-01T00:00:00Z',
      ),
      persons: [person],
      families: const [],
      children: const [],
      events: const [],
    );
    final api = _FakeSyncApi(
      members: [
        BejelujorTreeMember(
          userId: 'u2',
          role: 'contributor',
          joinedAt: '2026-01-05T00:00:00Z',
          username: 'budii',
          displayName: 'Budi',
        ),
      ],
      linkError: Exception('boom'),
    );
    await pumpSheet(tester, syncApi: api);
    await flush(tester);

    await tester.tap(find.text('Kaitkan ke anggota'));
    await flush(tester);
    expect(find.text('Pilih anggota'), findsOneWidget);
    await tester.tap(find.text('Budi'));
    await flush(tester);
    expect(api.linkCalls, isEmpty);
    expect(repo.savedLinkedUsers['p1'], isNull);
    expect(
      find.text('Gagal mengkaitkan profil. Coba lagi nanti ya.'),
      findsOneWidget,
    );
  });
}

class _FakeRepo extends BejelujorRepository {
  _FakeRepo(super.db);

  final savedPersons = <String, BejelujorPerson>{};
  final savedPersonEntries = <String, ({String? name, String? given, String? surname, String? prefix, String? suffix, String? nickname, BejelujorSex sex, bool? isLiving, String? notes})>{};
  final savedEvents = <({String personId, BejelujorEventType type, String? dateText, String? dateKind, String? dateFrom, String? dateTo, String? place, String? placeId})>[];

  final savedContacts = <String, List<({BejelujorContactKind kind, String value})>>{};
  final savedAppellations = <String, List<String>>{};
  final savedTitles = <String, List<({String? id, String title, String? grantedBy, String? note, String? dateText, String? dateKind, String? dateFrom, String? dateTo})>>{};
  final savedClans = <String, List<({String? id, String clanId, BejelujorClanAcquiredKind acquiredKind})>>{};
  final savedLifeEvents = <String, List<({String? id, BejelujorEventType type, String? title, String? dateText, String? dateKind, String? dateFrom, String? dateTo, String? place, String? placeId})>>{};

  final savedDivorced = <(String personA, String personB)>[];
  final savedMarriageKinds = <({String personA, String personB, BejelujorMarriageKind? kind})>[];
  final savedMarriages = <({String personA, String personB, ({String? dateText, String? dateKind, String? dateFrom, String? dateTo, String? place, String? placeId}) marriage})>[];

  final savedLinkedUsers = <String, String?>{};
  int savedRemoteRev = -1;

  final mediaList = <BejelujorMedia>[];
  final primaryCalls = <String>[];
  final deleteCalls = <String>[];
  final metaCalls = <({String mediaId, String? caption, String? source, String? placeText})>[];
  final tagsCalls = <({String mediaId, List<String> personIds})>[];
  final initialTags = <String, List<String>>{};
  Object? primaryError;

  @override
  Future<BejelujorPerson> upsertPerson(BejelujorPerson p) async {
    savedPersons[p.id] = p;
    savedPersonEntries[p.id] = (
      name: p.name,
      given: p.given,
      surname: p.surname,
      prefix: p.prefix,
      suffix: p.suffix,
      nickname: p.nickname,
      sex: p.sex,
      isLiving: p.isLiving,
      notes: p.notes,
    );
    return p;
  }

  @override
  Future<void> upsertPersonEvent({
    required String treeId,
    required String personId,
    required BejelujorEventType type,
    String? dateText,
    String? dateKind,
    String? dateFrom,
    String? dateTo,
    String? place,
    String? placeId,
  }) async {
    savedEvents.add((
      personId: personId,
      type: type,
      dateText: dateText,
      dateKind: dateKind,
      dateFrom: dateFrom,
      dateTo: dateTo,
      place: place,
      placeId: placeId,
    ));
    return;
  }

  @override
  Future<void> setCoupleDivorced({
    required String treeId,
    required String personA,
    required String personB,
    required bool divorced,
  }) async {
    savedDivorced.add((personA, personB));
  }

  @override
  Future<void> setCoupleMarriageKind({
    required String treeId,
    required String personA,
    required String personB,
    required BejelujorMarriageKind? kind,
  }) async {
    savedMarriageKinds.add((personA: personA, personB: personB, kind: kind));
  }

  @override
  Future<void> setCoupleMarriage({
    required String treeId,
    required String personA,
    required String personB,
    String? dateText,
    String? dateKind,
    String? dateFrom,
    String? dateTo,
    String? place,
    String? placeId,
  }) async {
    savedMarriages.add((
      personA: personA,
      personB: personB,
      marriage: (
        dateText: dateText,
        dateKind: dateKind,
        dateFrom: dateFrom,
        dateTo: dateTo,
        place: place,
        placeId: placeId,
      ),
    ));
  }

  @override
  Future<void> replacePersonContacts({
    required String treeId,
    required String personId,
    required List<({BejelujorContactKind kind, String value})> contacts,
  }) async {
    savedContacts[personId] = contacts;
  }

  @override
  Future<void> replacePersonAppellations({
    required String treeId,
    required String personId,
    required List<String> values,
  }) async {
    savedAppellations[personId] = values;
  }

  @override
  Future<void> replacePersonTitles({
    required String treeId,
    required String personId,
    required List<({String? id, String title, String? grantedBy, String? note, String? dateText, String? dateKind, String? dateFrom, String? dateTo})> titles,
  }) async {
    savedTitles[personId] = titles;
  }

  @override
  Future<void> replacePersonClans({
    required String treeId,
    required String personId,
    required List<({String? id, String clanId, BejelujorClanAcquiredKind acquiredKind})> links,
  }) async {
    savedClans[personId] = links;
  }

  @override
  Future<void> replacePersonLifeEvents({
    required String treeId,
    required String personId,
    required List<({String? id, BejelujorEventType type, String? title, String? dateText, String? dateKind, String? dateFrom, String? dateTo, String? place, String? placeId})> items,
  }) async {
    savedLifeEvents[personId] = items;
  }

  @override
  Future<List<BejelujorMedia>> listPersonMedia({
    required String treeId,
    required String personId,
  }) async => mediaList;

  @override
  Future<void> setPersonLinkedUserId({
    required String treeId,
    required String personId,
    required String? linkedUserId,
  }) async => savedLinkedUsers[personId] = linkedUserId;

  @override
  Future<void> setRemoteRev(String treeId, int rev) async => savedRemoteRev = rev;

  @override
  Future<BejelujorClan> createClan({
    required String treeId,
    required String name,
  }) async {
    return BejelujorClan(
      id: 'c-$name',
      treeId: treeId,
      name: name,
      updatedAt: '2026-01-01T00:00:00Z',
    );
  }

  @override
  Future<void> setPersonPhotoPrimary({
    required String treeId,
    required String personId,
    required String mediaId,
  }) async {
    if (primaryError != null) throw primaryError!;
    primaryCalls.add(mediaId);
  }

  @override
  Future<void> deletePersonPhoto({
    required String treeId,
    required String personId,
    required String mediaId,
  }) async {
    deleteCalls.add(mediaId);
  }

  @override
  Future<void> updateMediaMeta({
    required String treeId,
    required String mediaId,
    String? caption,
    String? takenAt,
    BejelujorDateKind? takenKind,
    String? placeText,
    String? source,
  }) async {
    metaCalls.add((
      mediaId: mediaId,
      caption: caption,
      source: source,
      placeText: placeText,
    ));
  }

  @override
  Future<List<BejelujorMediaTag>> listMediaTags({
    required String treeId,
    required String mediaId,
  }) async => [
    for (final (i, pid) in (initialTags[mediaId] ?? const []).indexed)
      BejelujorMediaTag(
        id: 'tag-$mediaId-$i',
        treeId: treeId,
        mediaId: mediaId,
        personId: pid,
        sortOrder: i,
        updatedAt: '2026-01-01T00:00:00Z',
      ),
  ];

  @override
  Future<void> replaceMediaTags({
    required String treeId,
    required String mediaId,
    required List<String> personIds,
  }) async {
    tagsCalls.add((mediaId: mediaId, personIds: personIds));
  }
}

/// API sinkron palsu untuk bagian kaitan profil (online tree).
class _FakeSyncApi implements BejelujorSyncApi {
  _FakeSyncApi({this.members = const [], this.linkError});

  final List<BejelujorTreeMember> members;
  Object? linkError;

  final linkCalls = <({String personId, String userId})>[];
  final unlinkCalls = <String>[];

  @override
  Future<List<BejelujorTreeMember>> listMembers(String treeId) async => members;

  @override
  Future<int> linkPersonUser({
    required String treeId,
    required String personId,
    required String userId,
  }) async {
    if (linkError != null) throw linkError!;
    linkCalls.add((personId: personId, userId: userId));
    return 7;
  }

  @override
  Future<int> unlinkPersonUser({
    required String treeId,
    required String personId,
  }) async {
    unlinkCalls.add(personId);
    return 8;
  }

  @override
  Future<int> createTree(BejelujorSyncSnapshot snapshot) =>
      throw UnimplementedError();

  @override
  Future<List<BejelujorRemoteTreeSummary>> listMyTrees() =>
      throw UnimplementedError();

  @override
  Future<BejelujorPullResult> pull(String treeId, {required int since}) =>
      throw UnimplementedError();

  @override
  Future<int> fetchRev(String treeId) => throw UnimplementedError();

  @override
  Future<BejelujorPushResult> push(String treeId, List<BejelujorSyncOp> ops) =>
      throw UnimplementedError();

  @override
  Future<void> deleteTree(String treeId) => throw UnimplementedError();

  @override
  Future<({String id, int rev})> forkTree(String treeId) =>
      throw UnimplementedError();

  @override
  Future<List<Map<String, dynamic>>> listHistory(
    String treeId, {
    String? entity,
    String? entityId,
    int limit = 50,
  }) => throw UnimplementedError();

  @override
  Future<BejelujorTreeInvite> createInvite({
    required String treeId,
    required String role,
    String? username,
  }) => throw UnimplementedError();

  @override
  Future<List<BejelujorPendingInvite>> listPendingInvites() =>
      throw UnimplementedError();

  @override
  Future<({String treeId, String role})> acceptInvite(String token) =>
      throw UnimplementedError();

  @override
  Future<void> declineInvite(String token) => throw UnimplementedError();

  @override
  Future<void> revokeMember({
    required String treeId,
    required String userId,
  }) => throw UnimplementedError();

  @override
  Future<({String slug, String url, bool includeLiving})> createPublicShare({
    required String treeId,
    bool includeLiving = false,
  }) => throw UnimplementedError();

  @override
  Future<({String newOwnerUserId, String myRole})> transferOwnership({
    required String treeId,
    required String newOwnerUserId,
    String? password,
    String? appleAuthorizationCode,
  }) => throw UnimplementedError();
}
