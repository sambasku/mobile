import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/router/route_definer.dart';
import 'presentation/pages/word_complete_page.dart';
import 'presentation/pages/word_detail_page.dart';
import 'presentation/pages/word_list_page.dart';
import 'presentation/providers/letter_words_providers.dart';
import '../suggest_edit/domain/suggest_category.dart';
import '../suggest_edit/presentation/pages/suggest_edit_page.dart';
import '../suggest_edit/presentation/pages/word_change_history_page.dart';

class DictionaryRouter {
  DictionaryRouter._();

  /// Daftar semua kata A-Z (18-api-list-words.md). '/words' exact hanya
  /// match list - tidak bentrok '/words/:id' (go_router).
  static const list = RouteDefiner(
    path: '/words',
    name: 'DictionaryRouter.list',
  );

  /// Direktori per huruf (setara web `/huruf/:letter`).
  static const letter = RouteDefiner(
    path: '/huruf/:letter',
    name: 'DictionaryRouter.letter',
  );

  /// Pemilih kata untuk entri "Lengkapi kata" dari Area Verifikator.
  static const complete = RouteDefiner(
    path: '/words/complete',
    name: 'DictionaryRouter.complete',
  );

  static const detail = RouteDefiner(
    path: '/words/:id',
    name: 'DictionaryRouter.detail',
  );

  static const changeHistory = RouteDefiner(
    path: '/words/:id/history',
    name: 'DictionaryRouter.changeHistory',
  );

  static const suggestEdit = RouteDefiner(
    path: '/suggest-edit/:wordId',
    name: 'DictionaryRouter.suggestEdit',
  );

  static final List<GoRoute> routes = [
    GoRoute(
      path: list.path,
      name: list.name,
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      builder: (context, state) {
        final query = state.uri.queryParameters;
        final rawLetter = query['letter'];
        final initialLetter = rawLetter == null || rawLetter.isEmpty
            ? null
            : normalizeLetterParam(rawLetter);
        return WordListPage(
          autofocus: query['focus'] == '1',
          initialLetter: initialLetter,
          initialSearchIn: parseWordListSearchIn(query['search_in']),
        );
      },
    ),
    GoRoute(
      path: letter.path,
      name: letter.name,
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      redirect: (context, state) {
        final raw = state.pathParameters['letter'] ?? '';
        final normalized = normalizeLetterParam(raw) ?? 'a';
        return Uri(
          path: list.path,
          queryParameters: {'letter': normalized},
        ).toString();
      },
    ),
    // Spesifik dulu supaya '/words/:id/history' tidak tertelan detail.
    GoRoute(
      path: changeHistory.path,
      name: changeHistory.name,
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      builder: (context, state) => WordChangeHistoryPage(
        wordId: state.pathParameters['id']!,
      ),
    ),
    // Spesifik dulu. '/words/complete' harus di atas '/words/:id' supaya
    // tidak tertelan sebagai wordId - pola yang sama seperti changeHistory
    // di atas ini.
    GoRoute(
      path: complete.path,
      name: complete.name,
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      builder: (context, state) => const WordCompletePage(),
    ),
    GoRoute(
      path: detail.path,
      name: detail.name,
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      builder: (context, state) {
        final q = state.uri.queryParameters;
        final raw = (q['include_unverified'] ?? '').toLowerCase();
        final includeUnverified =
            raw == '1' || raw == 'true' || raw == 'yes';
        return WordDetailPage(
          wordId: state.pathParameters['id']!,
          initialMeaningId: q['meaning'],
          includeUnverified: includeUnverified,
        );
      },
    ),
    GoRoute(
      path: suggestEdit.path,
      name: suggestEdit.name,
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      builder: (context, state) => SuggestEditPage(
        wordId: state.pathParameters['wordId']!,
        initialCategory: parseSuggestCategory(
          state.uri.queryParameters['category'],
        ),
        initialMeaningId: state.uri.queryParameters['meaning'],
        initialPronunciationId: state.uri.queryParameters['pronunciation'],
        autoPickPhoto: state.uri.queryParameters['autoPick'] == '1',
        reviewSuggestionId: state.uri.queryParameters['review'],
      ),
    ),
  ];
}

/// `?category=` dibaca dari URL, bukan lewat `extra`, supaya tautannya bisa
/// dibuka ulang / di-bookmark dan tidak perlu casting di sisi router.
/// Nilai tak dikenal diabaikan - SuggestEditPage jatuh ke daftar kategori.
SuggestCategory? parseSuggestCategory(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  for (final category in SuggestCategory.values) {
    if (category.code == raw) return category;
  }
  return null;
}

/// `search_in` untuk daftar kata: `lemma` (Sambas→ID) atau `translation` (ID→Sambas).
String? parseWordListSearchIn(String? raw) {
  if (raw == 'lemma' || raw == 'translation') return raw;
  return null;
}

/// Path daftar/cari kamus (`GET /words` + pencarian).
String wordListPath({
  bool focus = false,
  String? letter,
  String? searchIn,
}) {
  final params = <String, String>{
    if (focus) 'focus': '1',
    if (letter != null && letter.trim().isNotEmpty) 'letter': letter.trim(),
    if (parseWordListSearchIn(searchIn) case final s?) 'search_in': s,
  };
  if (params.isEmpty) return DictionaryRouter.list.path;
  return Uri(path: DictionaryRouter.list.path, queryParameters: params).toString();
}

/// Path detail kata + query komunitas (feed usulan / Periksa Kata).
String wordDetailPath(
  String wordId, {
  String? meaningId,
  bool includeUnverified = false,
}) {
  final params = <String, String>{
    if (meaningId != null && meaningId.trim().isNotEmpty)
      'meaning': meaningId.trim(),
    if (includeUnverified) 'include_unverified': '1',
  };
  final base = DictionaryRouter.detail.path.replaceFirst(':id', wordId);
  if (params.isEmpty) return base;
  return '$base?${Uri(queryParameters: params).query}';
}
