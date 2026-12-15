import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/explore/domain/explore_category.dart';

void main() {
  test('kategori aktif: wisata + kuliner selalu ada', () {
    final active = ExploreCategory.all.where((c) => !c.comingSoon);
    expect(active.map((c) => c.id), containsAll(['wisata', 'kuliner']));
  });

  test('comingSoon: Data & Statistik dan Bekesah, kategori lain tetap aktif', () {
    final active = ExploreCategory.all.where((c) => !c.comingSoon).toList();
    final coming = ExploreCategory.all.where((c) => c.comingSoon).toList();
    expect(coming.map((c) => c.id), ['statistik', 'bekesah']);
    expect(active.map((c) => c.id), isNot(contains('statistik')));
    expect(active.map((c) => c.id), isNot(contains('bekesah')));
    expect(active.map((c) => c.id), contains('komunitas'));
  });

  test('posisi kartu aktif tetap konsisten', () {
    final active = ExploreCategory.all.where((c) => !c.comingSoon).toList();
    expect(active, isNotEmpty);
    // Anchor urutan = komunitas sebelum bejelujor (bejelujor kartu terakhir).
    expect(ExploreCategory.byId('bejelujor'), active.last);
    expect(
      ExploreCategory.all.indexWhere((c) => c.id == 'karya') <
          ExploreCategory.all.indexWhere((c) => c.id == 'komunitas'),
      isTrue,
    );
    expect(
      ExploreCategory.all.indexWhere((c) => c.id == 'komunitas') <
          ExploreCategory.all.indexWhere((c) => c.id == 'bejelujor'),
      isTrue,
    );
    expect(
      ExploreCategory.all.indexWhere((c) => c.id == 'acara') <
          ExploreCategory.all.indexWhere((c) => c.id == 'hiburan'),
      isTrue,
    );
    expect(
      ExploreCategory.all.indexWhere((c) => c.id == 'hiburan') <
          ExploreCategory.all.indexWhere((c) => c.id == 'ensiklopedia'),
      isTrue,
    );
    expect(
      ExploreCategory.all.indexWhere((c) => c.id == 'ensiklopedia') <
          ExploreCategory.all.indexWhere((c) => c.id == 'layanan'),
      isTrue,
    );
    expect(
      ExploreCategory.all.indexWhere((c) => c.id == 'layanan') <
          ExploreCategory.all.indexWhere((c) => c.id == 'karya'),
      isTrue,
    );
  });

  test('kategori lama digabung/dihapus: hanya id baru yang boleh ada', () {
    final ids = ExploreCategory.all.map((c) => c.id).toSet();
    // Dihapus: sejarah, kisah, tradisi, permainan, pendidikan.
    expect(
      ids.containsAll([
        'sejarah',
        'kisah',
        'tradisi',
        'permainan',
        'pendidikan',
      ]),
      isFalse,
    );
    // Pengganti: ensiklopedia + hiburan; karya = musik/film; komunitas = direktori.
    expect(
      ids.containsAll([
        'ensiklopedia',
        'hiburan',
        'karya',
        'komunitas',
        'bejelujor',
      ]),
      isTrue,
    );
  });

  test('icon karya ada di assets explore_icons', () {
    final karya = ExploreCategory.byId('karya');
    expect(karya, isNotNull);
    expect(karya!.iconAsset, 'assets/images/explore_icons/karya.svg');
    expect(karya.comingSoon, isFalse);
  });

  test('icon statistik ada di assets explore_icons dan segera hadir', () {
    final statistik = ExploreCategory.byId('statistik');
    expect(statistik, isNotNull);
    expect(statistik!.iconAsset, 'assets/images/explore_icons/statistik.svg');
    expect(statistik.comingSoon, isTrue);
  });

  test('icon bekesah ada di assets explore_icons dan segera hadir', () {
    final bekesah = ExploreCategory.byId('bekesah');
    expect(bekesah, isNotNull);
    expect(bekesah!.iconAsset, 'assets/images/explore_icons/bekesah.svg');
    expect(bekesah.comingSoon, isTrue);
  });
}
