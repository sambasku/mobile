import 'package:flutter/foundation.dart';

@immutable
class StatisticDetailQuery {
  const StatisticDetailQuery({
    required this.slug,
    this.enumFilters = const {},
  });

  final String slug;
  final Map<String, String> enumFilters;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is StatisticDetailQuery &&
        other.slug == slug &&
        mapEquals(other.enumFilters, enumFilters);
  }

  @override
  int get hashCode {
    final entries = enumFilters.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    return Object.hash(slug, Object.hashAll(entries));
  }
}