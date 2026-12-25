import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Pengganti server: menjawab request aplikasi dengan data contoh di bawah.
/// Semua nama orang fiktif. Bentuk JSON mengikuti respons API asli.
class SampleApiAdapter implements HttpClientAdapter {
  /// Endpoint yang diminta layar tetapi belum punya data contoh.
  final missing = <String>{};

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final data = options.method == 'GET' ? sampleData(options.uri) : null;
    // Selain GET (statistik, tanda dilihat) dan cek versi tidak tampil di layar.
    if (data == null &&
        options.method == 'GET' &&
        !options.uri.path.contains('/mobile-release/')) {
      missing.add(options.uri.path);
    }
    return ResponseBody.fromString(
      jsonEncode(
        data == null
            ? {'success': false, 'error_code': 'NOT_FOUND'}
            : {
                'success': true,
                'data': data,
                'meta': {'limit': 20, 'next_cursor': null, 'has_more': false},
              },
      ),
      data == null ? 404 : 200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }
}

/// Isi `data` untuk satu endpoint GET, atau null kalau belum disediakan.
Object? sampleData(Uri uri) {
  final path = uri.path.replaceFirst('/api/v1', '');
  final q = (uri.queryParameters['q'] ?? '').toLowerCase();
  switch (path) {
    case '/words':
    case '/words/search':
    case '/words/latest':
      return [
        for (final w in _words)
          if (w.lemma.contains(q)) _summary(w),
      ];
    case '/words/today':
      return {..._detail(_words.first), 'date': _ago(const Duration())};
    case '/categories':
      return [
        {'id': 'c-tubuh', 'name': 'Tubuh'},
        {'id': 'c-kuliner', 'name': 'Kuliner'},
      ];
    case '/activity':
      return _activity;
    case '/pantuns':
      return _pantuns;
    case '/tutur-adat/entries':
      return {'items': _tuturAdat, 'next_cursor': null, 'has_more': false};
    case '/tutur-adat/categories':
      return {'items': _tuturAdatCategories};
    case '/events':
      return {'items': _events, 'next_cursor': null};
    case '/events/categories':
      return {'items': _eventCategories};
    case '/votes/check-deck':
    case '/votes/deck':
      return [for (final w in _words.skip(1)) _deckCard(w)];
    case '/votes/counts':
      final targets = (uri.queryParameters['targets'] ?? '').split(',');
      return [
        for (final (i, target) in targets.indexed)
          if (target.split(':') case [final type, final id])
            {
              'target_type': type,
              'target_id': id,
              'upvotes': 14 - i * 3,
              'downvotes': i,
            },
      ];
    case '/tujuman/today':
      return _tujuman;
    case '/me/achievements':
      final type = uri.queryParameters['reward_type'];
      return {
        'items': [
          for (final a in _achievements)
            if (type == null || a['reward_type'] == type) a,
        ],
        'next_cursor': null,
      };
    case '/users/me':
      return {
        'username': _me,
        'display_name': _people[_me],
        'bio': 'Belajar dan merawat bahasa Sambas.',
        'has_read_contribution_guide': true,
      };
    case '/users/$_me':
      return _myProfile;
    case '/hot-topics':
      return _hotTopics;
    case '/jinye/circles':
      return {'me': null, 'items': <Object>[]};
    case '/auth/providers':
      return <String, Object?>{};
    case '/notifications/unread-count':
      return {'count': 0, 'unread_count': 0};
    case '/announcements/pinned':
    case '/users/me/blocks':
    case '/chat/messages':
    case '/dialects':
    case '/hashtags/trending':
    case '/bookmarks/my':
    case '/votes/my':
    case '/search-misses':
      return <Object>[];
  }
  for (final w in _words) {
    if (path == '/words/${w.id}' ||
        path == '/words/lemma/${w.id}' ||
        path == '/words/lemma/${Uri.encodeComponent(w.lemma)}') {
      return _detail(w);
    }
    if (path == '/words/${w.id}/comments') return <Object>[];
  }
  return null;
}

String _ago(Duration d) =>
    DateTime.now().subtract(d).toUtc().toIso8601String();

String _ahead(int days, int hour) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day + days, hour)
      .toUtc()
      .toIso8601String();
}

const _me = 'dayang.sari';
const _people = {
  _me: 'Dayang Sari',
  'awang.rizal': 'Awang Rizal',
  'nur.aini': 'Nur Aini',
};

Map<String, Object?> _person(String username) => {
  'username': username,
  'display_name': _people[username],
  'role': 'user',
  'is_verifier': username == 'awang.rizal',
};

typedef _Word = ({
  String id,
  String lemma,
  String translation,
  String definition,
  String classCode,
  String className,
});

const _words = <_Word>[
  (
    id: 'w-misai',
    lemma: 'misai',
    translation: 'kumis',
    definition: 'Rambut yang tumbuh di atas bibir.',
    classCode: 'n',
    className: 'Nomina',
  ),
  (
    id: 'w-makatn',
    lemma: 'makatn',
    translation: 'makan',
    definition: 'Memasukkan makanan ke mulut, lalu mengunyah dan menelannya.',
    classCode: 'v',
    className: 'Verba',
  ),
  (
    id: 'w-apam',
    lemma: 'apam',
    translation: 'kue apam',
    definition: 'Kue tradisional dari tepung beras.',
    classCode: 'n',
    className: 'Nomina',
  ),
  (
    id: 'w-bubbor-paddas',
    lemma: 'bubbor paddas',
    translation: 'bubur pedas',
    definition: 'Bubur khas Sambas dari beras sangrai dan aneka sayuran.',
    classCode: 'n',
    className: 'Nomina',
  ),
];

Map<String, Object?> _wordClass(_Word w) => {
  'id': 'wc-${w.classCode}',
  'code': w.classCode,
  'name': w.className,
  'alias': w.classCode == 'v' ? 'Kata Kerja' : 'Kata Benda',
};

Map<String, Object?> _summary(_Word w) => {
  'id': w.id,
  'lemma': w.lemma,
  'language_id': 'lang-sbs',
  'language_code': 'SBS',
  'word_type': 'word',
  'status': 'published',
  'is_verified': true,
  'sense': w.translation,
  'approved_at': _ago(const Duration(days: 1)),
};

Map<String, Object?> _detail(_Word w) => {
  'id': w.id,
  'lemma': w.lemma,
  'language_id': 'lang-sbs',
  'word_type': 'word',
  'status': 'published',
  'is_verified': true,
  'verified_at': _ago(const Duration(days: 3)),
  'verified_by': _person('awang.rizal'),
  'created_by': _person(_me),
  'meanings': [
    {
      'id': 'm-${w.id}',
      'word_class': _wordClass(w),
      'definition': w.definition,
      'order_index': 1,
      'verified_at': _ago(const Duration(days: 3)),
      'verified_by': _person('awang.rizal'),
      'created_by': _person(_me),
      'translations': [
        {
          'language_id': 'lang-idn',
          'translation_text': w.translation,
          'translation_type': 'equivalent',
        },
      ],
    },
  ],
};

Map<String, Object?> _deckCard(_Word w) => {
  'id': 'm-${w.id}',
  'word_id': w.id,
  'lemma': w.lemma,
  'language_id': 'lang-sbs',
  'language_code': 'SBS',
  'word_type': 'word',
  'status': 'published',
  'is_verified': false,
  'approved_at': _ago(const Duration(days: 2)),
  'definition': w.definition,
  'translation': w.translation,
  'order_index': 1,
  'meaning_count': 1,
  'word_class': _wordClass(w),
  'contributor_username': _me,
  'contributor_display_name': _people[_me],
  'upvotes': 8,
  'downvotes': 1,
};

List<Map<String, Object?>> get _activity => [
  {
    'id': 'a1',
    'kind': 'word',
    'created_at': _ago(const Duration(minutes: 12)),
    'body': 'apam',
    'subtitle': 'kue apam',
    'actor': _person('nur.aini'),
    'target': {'type': 'word', 'id': 'w-apam'},
  },
  {
    'id': 'a2',
    'kind': 'pantun',
    'created_at': _ago(const Duration(hours: 1)),
    'body': (_pantuns.first['lines']! as List).join('\n'),
    'actor': _person('awang.rizal'),
    'target': {'type': 'pantun', 'id': 'p1'},
  },
  {
    'id': 'a3',
    'kind': 'verification',
    'created_at': _ago(const Duration(hours: 3)),
    'body': 'misai',
    'subtitle': 'kumis',
    'actor': _person('awang.rizal'),
    'target': {'type': 'word', 'id': 'w-misai'},
  },
  {
    'id': 'a4',
    'kind': 'comment',
    'created_at': _ago(const Duration(hours: 5)),
    'body': 'Kata ini masih sering dipakai di rumah kami.',
    'subtitle': 'makatn',
    'actor': _person('nur.aini'),
    'target': {'type': 'word', 'id': 'w-makatn'},
  },
];

/// Pantun Melayu lama (anonim, domain publik).
List<Map<String, Object?>> get _pantuns => [
  _pantun('p1', 'awang.rizal', 2, [
    'Pulau Pandan jauh di tengah',
    'Di balik Pulau Angsa Dua',
    'Hancur badan dikandung tanah',
    'Budi baik dikenang jua',
  ]),
  _pantun('p2', 'nur.aini', 6, [
    'Kalau ada sumur di ladang',
    'Boleh kita menumpang mandi',
    'Kalau ada umur yang panjang',
    'Boleh kita berjumpa lagi',
  ]),
];

Map<String, Object?> _pantun(
  String id,
  String username,
  int hoursAgo,
  List<String> lines,
) => {
  'id': id,
  'user_id': 'u-$username',
  ..._person(username),
  'language': 'id',
  'rhyme_scheme': 'ABAB',
  'lines': lines,
  'created_at': _ago(Duration(hours: hoursAgo)),
};

const _tuturAdatCategories = [
  {'id': 'ta-lisan', 'name': 'Tradisi lisan'},
  {'id': 'ta-makan', 'name': 'Adat makan'},
];

List<Map<String, Object?>> get _tuturAdat => [
  for (final (i, title) in const [
    'Saprahan, makan bersama dalam satu hamparan',
    'Berbalas pantun dalam acara keluarga',
    'Sapaan untuk orang yang lebih tua',
  ].indexed)
    {
      'id': 'ta$i',
      'slug': 'ta$i',
      'title': title,
      'category': _tuturAdatCategories[i == 0 ? 1 : 0],
      'tags': <String>[],
      'author': {'user_id': 'u$i', ..._person('awang.rizal')},
      'status': 'published',
      'published_at': _ago(Duration(days: i + 1)),
    },
];

const _eventCategories = [
  {'id': 'ec-budaya', 'name': 'Budaya'},
  {'id': 'ec-kuliner', 'name': 'Kuliner'},
];

List<Map<String, Object?>> get _events => [
  for (final (i, name) in const [
    'Pentas Seni Budaya',
    'Pasar Kuliner Kampung',
    'Lomba Berbalas Pantun',
  ].indexed)
    {
      'id': 'e$i',
      'slug': 'e$i',
      'name': name,
      'description': 'Acara contoh untuk pratinjau.',
      'category_id': _eventCategories[i.isOdd ? 1 : 0]['id'],
      'category': _eventCategories[i.isOdd ? 1 : 0],
      'starts_at': _ahead(3 + i * 7, 19),
      'ends_at': _ahead(3 + i * 7, 22),
      'occurrence_status': 'upcoming',
      'location_text': 'Sambas',
      'status': 'published',
      'going_count': 24 - i * 5,
    },
];

/// Jawaban "misai": baris pertama "sayak", baris kedua "malai".
const _tujuman = {
  'mode': 'daily',
  'puzzle_id': 'contoh',
  'letter_count': 5,
  'clue': 'kumis',
  'clue_kind': 'translation',
  'play': {
    'status': 'in_progress',
    'remaining': 4,
    'guesses': [
      {
        'guess': 'sayak',
        'tiles': ['present', 'absent', 'absent', 'correct', 'absent'],
      },
      {
        'guess': 'malai',
        'tiles': ['correct', 'absent', 'absent', 'correct', 'correct'],
      },
    ],
  },
};

List<Map<String, Object?>> get _achievements => [
  for (final (i, a) in const [
    ('Kata Pertama', 'Menambahkan kata pertama ke kamus.', 1, 1),
    ('Penjaga Kata', 'Menambahkan 10 kata yang disetujui.', 10, 10),
    ('Mata Jeli', 'Memeriksa 25 makna.', 25, 25),
    ('Rajin Setiap Hari', 'Berkontribusi 30 hari berturut-turut.', 12, 30),
  ].indexed)
    {
      'id': 'ac$i',
      'code': 'contoh-$i',
      'title': a.$1,
      'description': a.$2,
      'category': 'contribution',
      'reward_type': 'badge',
      if (a.$3 >= a.$4) ...{
        'user_achievement_id': 'ua$i',
        'awarded_at': DateTime.now().millisecondsSinceEpoch - i * 86400000,
      },
      'progress': {'current': a.$3, 'target': a.$4},
    },
];

Map<String, Object?> get _myProfile => {
  'user_id': 'u-$_me',
  ..._person(_me),
  'bio': 'Belajar dan merawat bahasa Sambas.',
  'joined_at': _ago(const Duration(days: 120)),
  'followers_count': 48,
  'following_count': 31,
  'stats': {
    'contributions_approved': 27,
    'words_approved': 14,
    'corrections_approved': 13,
    'comments_published': 9,
  },
  'leveling': {
    'points': 2250,
    'level': 6,
    'next_level_points': 2800,
    'title_code': 'penjaga-jejak',
    'exploration': 150,
    'accuracy': 42,
    'depth': 20,
    'streak_days': 12,
    'streak_active_today': true,
  },
};

Map<String, Object?> get _hotTopics => {
  'viewed': {
    'items': [
      for (final (i, w) in _words.indexed)
        {
          'word_id': w.id,
          'lemma': w.lemma,
          'view_count': 40 - i * 9,
          'last_viewed_day': _ago(const Duration()).substring(0, 10),
          'in_window': true,
        },
    ],
  },
};
