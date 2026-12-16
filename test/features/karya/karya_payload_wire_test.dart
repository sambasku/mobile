import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/karya/data/karya_api.dart';
import 'package:sambasku_mobile/features/karya/domain/karya.dart';
import 'package:sambasku_mobile/shared/models/content_related_link.dart';

void main() {
  test('karyaPayloadWire menyertakan cover_url bila diisi', () {
    final wire = karyaPayloadWire(
      title: 'Lagu Tes',
      kind: 'music',
      credits: const [
        {'role': 'vocal', 'name_text': 'Penyanyi'},
      ],
      coverUrl: 'https://cdn.example.com/assets/karyas/abc.jpg',
    );
    expect(wire['cover_url'], 'https://cdn.example.com/assets/karyas/abc.jpg');
  });

  test('karyaPayloadWire omit related bila null', () {
    final wire = karyaPayloadWire(
      title: 'Lagu Tes',
      kind: 'music',
      credits: const [
        {'role': 'vocal', 'name_text': 'Penyanyi'},
      ],
      related: null,
    );
    expect(wire.containsKey('related'), isFalse);
  });

  test('karyaPayloadWire menyertakan related bila list diberikan', () {
    final wire = karyaPayloadWire(
      title: 'Lagu Tes',
      kind: 'music',
      credits: const [
        {'role': 'vocal', 'name_text': 'Penyanyi'},
      ],
      related: const [
        ContentRelatedLink(
          kind: 'place',
          id: '01',
          title: 'X',
          slug: 'x',
        ),
      ],
    );
    expect(wire['related'], isA<List<dynamic>>());
    final related = wire['related'] as List<dynamic>;
    expect(related, hasLength(1));
    expect(related.first, {'kind': 'place', 'id': '01', 'slug': 'x'});
  });

  test('karyaPayloadWire menyertakan related kosong bila array kosong', () {
    final wire = karyaPayloadWire(
      title: 'Lagu Tes',
      kind: 'music',
      credits: const [
        {'role': 'vocal', 'name_text': 'Penyanyi'},
      ],
      related: const [],
    );
    expect(wire['related'], isEmpty);
  });

  test('karyaPayloadWire menghilangkan cover_url kosong', () {
    final wire = karyaPayloadWire(
      title: 'Film Tes',
      kind: 'film',
      credits: const [
        {'role': 'other', 'name_text': 'Studio'},
      ],
      coverUrl: '',
    );
    expect(wire.containsKey('cover_url'), isFalse);
  });

  test('karyaPayloadWire menyertakan access_links trailer', () {
    final wire = karyaPayloadWire(
      title: 'Film Tes',
      kind: 'film',
      credits: const [
        {'role': 'other', 'name_text': 'Studio'},
      ],
      accessLinks: const [
        {
          'kind': 'trailer',
          'label': 'Trailer',
          'url': 'https://youtube.com/watch?v=abc',
          'is_primary': false,
        },
      ],
    );
    final links = wire['access_links'] as List<dynamic>;
    expect(links, hasLength(1));
    expect(links.first['kind'], 'trailer');
  });

  test('quickKaryaAccessLinks musik listen primary', () {
    final links = quickKaryaAccessLinks(
      kind: 'music',
      primaryUrl: 'https://open.spotify.com/track/abc',
      listenLabel: 'Dengarkan',
      watchLabel: 'Tonton',
      readLabel: 'Baca',
      buyLabel: 'Beli',
    );
    expect(links, hasLength(1));
    expect(links!.first['kind'], 'listen');
    expect(links.first['is_primary'], isTrue);
    expect(links.first['label'], 'Dengarkan');
  });

  test('quickKaryaAccessLinks kosong bila URL kosong', () {
    final links = quickKaryaAccessLinks(
      kind: 'music',
      primaryUrl: '   ',
      listenLabel: 'Dengarkan',
      watchLabel: 'Tonton',
      readLabel: 'Baca',
      buyLabel: 'Beli',
      trailerUrl: 'https://youtube.com/watch?v=nope',
    );
    expect(links, isEmpty);
    final wire = karyaPayloadWire(
      title: 'Lagu Tes',
      kind: 'music',
      credits: const [
        {'role': 'vocal', 'name_text': 'Penyanyi'},
      ],
      accessLinks: links!,
    );
    expect(wire.containsKey('access_links'), isFalse);
  });

  test('quickKaryaAccessLinks film tonton dan trailer', () {
    final links = quickKaryaAccessLinks(
      kind: 'film',
      primaryUrl: 'https://www.netflix.com/title/1',
      listenLabel: 'Dengarkan',
      watchLabel: 'Tonton',
      readLabel: 'Baca',
      buyLabel: 'Beli',
      trailerUrl: 'https://youtube.com/watch?v=abc',
    );
    expect(links, hasLength(2));
    expect(links!.first['kind'], 'watch');
    expect(links.first['is_primary'], isTrue);
    expect(links.last['kind'], 'trailer');
    expect(links.last['is_primary'], isFalse);
  });

  test('quickKaryaAccessLinks film hanya trailer', () {
    final links = quickKaryaAccessLinks(
      kind: 'film',
      primaryUrl: '',
      listenLabel: 'Dengarkan',
      watchLabel: 'Tonton',
      readLabel: 'Baca',
      buyLabel: 'Beli',
      trailerUrl: 'https://youtube.com/watch?v=abc',
    );
    expect(links, hasLength(1));
    expect(links!.single['kind'], 'trailer');
  });

  test('quickKaryaAccessLinks buku read primary', () {
    final links = quickKaryaAccessLinks(
      kind: 'book',
      primaryUrl: 'https://example.com/baca',
      listenLabel: 'Dengarkan',
      watchLabel: 'Tonton',
      readLabel: 'Baca',
      buyLabel: 'Beli',
    );
    expect(links, hasLength(1));
    expect(links!.first['kind'], 'read');
    expect(links.first['is_primary'], isTrue);
    expect(links.first['label'], 'Baca');
  });

  test('quickKaryaAccessLinks buku buy primary', () {
    final links = quickKaryaAccessLinks(
      kind: 'book',
      primaryUrl: 'https://toko.example.com/buku',
      listenLabel: 'Dengarkan',
      watchLabel: 'Tonton',
      readLabel: 'Baca',
      buyLabel: 'Beli',
      bookAccessKind: 'buy',
    );
    expect(links, hasLength(1));
    expect(links!.first['kind'], 'buy');
    expect(links.first['is_primary'], isTrue);
    expect(links.first['label'], 'Beli');
  });

  test('quickKaryaAccessLinks null bila URL tidak valid', () {
    expect(
      quickKaryaAccessLinks(
        kind: 'music',
        primaryUrl: 'bukan-url',
        listenLabel: 'Dengarkan',
        watchLabel: 'Tonton',
        readLabel: 'Baca',
        buyLabel: 'Beli',
      ),
      isNull,
    );
  });

  test('quickKaryaAccessLinks normalisasi bare host dan http', () {
    final bare = quickKaryaAccessLinks(
      kind: 'music',
      primaryUrl: 'spotify.com/track/1',
      listenLabel: 'Dengarkan',
      watchLabel: 'Tonton',
      readLabel: 'Baca',
      buyLabel: 'Beli',
    );
    expect(bare, hasLength(1));
    expect(bare!.single['url'], 'https://spotify.com/track/1');

    final httpUpgraded = quickKaryaAccessLinks(
      kind: 'film',
      primaryUrl: '',
      listenLabel: 'Dengarkan',
      watchLabel: 'Tonton',
      readLabel: 'Baca',
      buyLabel: 'Beli',
      trailerUrl: 'http://example.com/trailer',
    );
    expect(httpUpgraded, hasLength(1));
    expect(httpUpgraded!.single['url'], 'https://example.com/trailer');
  });

  test('karyaPayloadWire album musik: isi, kosong=null, bukan musik=omit', () {
    const credits = [
      {'role': 'vocal', 'name_text': 'Penyanyi'},
    ];
    final filled = karyaPayloadWire(
      title: 'Lagu',
      kind: 'music',
      credits: credits,
      musicAlbumTitle: '  Album Satu ',
    );
    expect(filled['music_album_title'], 'Album Satu');
    final cleared = karyaPayloadWire(
      title: 'Lagu',
      kind: 'music',
      credits: credits,
      musicAlbumTitle: '  ',
    );
    expect(cleared.containsKey('music_album_title'), isTrue);
    expect(cleared['music_album_title'], isNull);
    final film = karyaPayloadWire(
      title: 'Film',
      kind: 'film',
      credits: const [
        {'role': 'other', 'name_text': 'Studio'},
      ],
      musicAlbumTitle: 'Album',
    );
    expect(film.containsKey('music_album_title'), isFalse);
  });

  test('distinctAlbumTitles: unik tanpa beda huruf/spasi, musik saja', () {
    KreatorKaryaSummary k(String kind, String? album) => KreatorKaryaSummary(
      id: 'i',
      slug: 's',
      title: 't',
      kind: kind,
      role: 'vocal',
      musicAlbumTitle: album,
    );
    final titles = distinctAlbumTitles([
      k('music', 'Album  Sambas'),
      k('music', 'album sambas'),
      k('music', 'Bunga'),
      k('music', null),
      k('music', '  '),
      k('film', 'Bukan Album'),
    ]);
    expect(titles, ['Album  Sambas', 'Bunga']);
  });
}
