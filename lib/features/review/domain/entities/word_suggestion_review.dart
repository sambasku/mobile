/// Domain ringkas untuk antrean admin word-suggestions (mobile review).
class WordSuggestionSummary {
  const WordSuggestionSummary({
    required this.id,
    required this.wordId,
    required this.wordLemma,
    required this.contributorId,
    this.contributorUsername,
    this.contributorDisplayName,
    required this.reason,
    required this.reasonCode,
    required this.status,
    required this.createdAt,
    this.summaryLemma,
    this.summaryNotes,
    this.meaningsCount = 0,
    this.examplesCount = 0,
    this.imagesCount = 0,
  });

  final String id;
  final String wordId;
  final String wordLemma;
  final String contributorId;
  final String? contributorUsername;
  final String? contributorDisplayName;
  final String reason;
  final String reasonCode;
  final String status;
  final String createdAt;
  final String? summaryLemma;
  final String? summaryNotes;
  final int meaningsCount;
  final int examplesCount;
  final int imagesCount;

  String? get contributorLabel =>
      contributorDisplayName?.trim().isNotEmpty == true
          ? contributorDisplayName!.trim()
          : (contributorUsername?.trim().isNotEmpty == true
                ? contributorUsername!.trim()
                : null);

}

class WordSuggestionListPage {
  const WordSuggestionListPage({
    required this.items,
    this.nextCursor,
    this.hasMore = false,
  });

  final List<WordSuggestionSummary> items;
  final String? nextCursor;
  final bool hasMore;
}

/// Jenis field yang berubah; label tampilan dipetakan di UI (ARB).
enum WordSuggestionDiffKind {
  wordClass,
  definition,
  translation,
  example,
  exampleTranslation,
  pronunciation,
  other,
}

class WordSuggestionFieldDiff {
  const WordSuggestionFieldDiff({
    this.current,
    this.proposed,
    required this.changed,
    this.kind = WordSuggestionDiffKind.other,
  });

  final String? current;
  final String? proposed;
  final bool changed;
  final WordSuggestionDiffKind kind;
}

/// Perubahan satu item (makna, contoh, pelafalan). `isNew` = makna baru.
class WordSuggestionItemDiff {
  const WordSuggestionItemDiff({
    this.itemId,
    this.isNew = false,
    this.changes = const [],
  });

  final String? itemId;
  final bool isNew;
  final List<WordSuggestionFieldDiff> changes;
}

/// Daftar nilai yang ditambah / dihapus (relasi, variasi, label, kelompok).
class WordSuggestionListDiff {
  const WordSuggestionListDiff({
    this.added = const [],
    this.removed = const [],
  });

  final List<String> added;
  final List<String> removed;

  bool get isEmpty => added.isEmpty && removed.isEmpty;
}

class WordSuggestionDetail {
  const WordSuggestionDetail({
    required this.id,
    required this.wordId,
    required this.wordLemma,
    required this.contributorId,
    this.contributorUsername,
    this.contributorDisplayName,
    required this.reason,
    required this.reasonCode,
    required this.status,
    required this.createdAt,
    required this.lemmaDiff,
    required this.notesDiff,
    required this.wordTypeDiff,
    this.meanings = const [],
    this.examples = const [],
    this.pronunciations = const [],
    this.categoriesAdded = 0,
    this.categoriesRemoved = 0,
    this.relations = const WordSuggestionListDiff(),
    this.variants = const WordSuggestionListDiff(),
    this.usageLabels = const WordSuggestionListDiff(),
    this.groups = const WordSuggestionListDiff(),
    this.imagesAdded = 0,
    this.imagesRemoved = 0,
    this.proposedChanges = const {},
  });

  final String id;
  final String wordId;
  final String wordLemma;
  final String contributorId;
  final String? contributorUsername;
  final String? contributorDisplayName;
  final String reason;
  final String reasonCode;
  final String status;
  final String createdAt;
  /// `suggestion.proposed_changes` apa adanya (bentuk domain API, camelCase).
  final Map<String, dynamic> proposedChanges;
  final WordSuggestionFieldDiff lemmaDiff;
  final WordSuggestionFieldDiff notesDiff;
  final WordSuggestionFieldDiff wordTypeDiff;
  final List<WordSuggestionItemDiff> meanings;
  final List<WordSuggestionItemDiff> examples;
  final List<WordSuggestionItemDiff> pronunciations;
  final int categoriesAdded;
  final int categoriesRemoved;
  final WordSuggestionListDiff relations;
  final WordSuggestionListDiff variants;
  final WordSuggestionListDiff usageLabels;
  final WordSuggestionListDiff groups;
  final int imagesAdded;
  final int imagesRemoved;

  String? get contributorLabel =>
      contributorDisplayName?.trim().isNotEmpty == true
          ? contributorDisplayName!.trim()
          : (contributorUsername?.trim().isNotEmpty == true
                ? contributorUsername!.trim()
                : null);

  bool get isPending => status == 'pending';

  bool get hasAnyDiff =>
      lemmaDiff.changed ||
      notesDiff.changed ||
      wordTypeDiff.changed ||
      meanings.isNotEmpty ||
      examples.isNotEmpty ||
      pronunciations.isNotEmpty ||
      categoriesAdded > 0 ||
      categoriesRemoved > 0 ||
      !relations.isEmpty ||
      !variants.isEmpty ||
      !usageLabels.isEmpty ||
      !groups.isEmpty ||
      imagesAdded > 0 ||
      imagesRemoved > 0;
}
