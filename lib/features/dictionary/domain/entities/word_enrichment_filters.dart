/// Filter kelengkapan + multi kategori untuk list/search kata publik.
class WordEnrichmentFilters {
  const WordEnrichmentFilters({
    this.categories = const [],
    this.hasAudio = false,
    this.hasImage = false,
    this.hasExample = false,
    this.hasPronunciation = false,
  });

  final List<String> categories;
  final bool hasAudio;
  final bool hasImage;
  final bool hasExample;
  final bool hasPronunciation;

  static const empty = WordEnrichmentFilters();

  bool get isActive =>
      categories.isNotEmpty ||
      hasAudio ||
      hasImage ||
      hasExample ||
      hasPronunciation;

  /// Query map untuk Retrofit `@Queries`.
  Map<String, dynamic> toQueryParams() {
    return {
      if (categories.isNotEmpty) 'categories': categories.join(','),
      if (hasAudio) 'has_audio': '1',
      if (hasImage) 'has_image': '1',
      if (hasExample) 'has_example': '1',
      if (hasPronunciation) 'has_pronunciation': '1',
    };
  }

  WordEnrichmentFilters copyWith({
    List<String>? categories,
    bool? hasAudio,
    bool? hasImage,
    bool? hasExample,
    bool? hasPronunciation,
  }) {
    return WordEnrichmentFilters(
      categories: categories ?? this.categories,
      hasAudio: hasAudio ?? this.hasAudio,
      hasImage: hasImage ?? this.hasImage,
      hasExample: hasExample ?? this.hasExample,
      hasPronunciation: hasPronunciation ?? this.hasPronunciation,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WordEnrichmentFilters &&
        _listEq(categories, other.categories) &&
        hasAudio == other.hasAudio &&
        hasImage == other.hasImage &&
        hasExample == other.hasExample &&
        hasPronunciation == other.hasPronunciation;
  }

  @override
  int get hashCode => Object.hash(
    Object.hashAll(categories),
    hasAudio,
    hasImage,
    hasExample,
    hasPronunciation,
  );
}

bool _listEq(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
