import 'bejelujor_graph_rules.dart';
import 'bejelujor_models.dart';
import 'bejelujor_person_lifespan.dart';

/// Nomor Modified Register: fokus = 1, keturunan BFS = 2, 3, …
class BejelujorRegisterNumber {
  const BejelujorRegisterNumber(this.arabic);

  final int arabic;

  /// Romawi kecil untuk daftar anak di bawah orang tua (i, ii, iii…).
  static String romanLower(int index1Based) {
    const digits = [
      'i',
      'ii',
      'iii',
      'iv',
      'v',
      'vi',
      'vii',
      'viii',
      'ix',
      'x',
      'xi',
      'xii',
      'xiii',
      'xiv',
      'xv',
      'xvi',
      'xvii',
      'xviii',
      'xix',
      'xx',
    ];
    if (index1Based < 1) return '?';
    if (index1Based <= digits.length) return digits[index1Based - 1];
    return index1Based.toString();
  }
}

/// Generator buku keturunan → markdown (PDF menyusul).
class BejelujorDescendantBook {
  BejelujorDescendantBook._();

  /// Markdown Modified Register dari [focusId] ke bawah.
  static String toMarkdown({
    required String focusId,
    required BejelujorGraphSnapshot graph,
    String unknownLabel = 'Tidak diketahui',
  }) {
    final focus = graph.personById(focusId);
    if (focus == null) return '';

    final parentToChildren = bejelujorParentToChildren(
      graph.families,
      graph.children,
    );
    final order = <String>[focusId];
    final seen = <String>{focusId};
    final queue = <String>[focusId];
    while (queue.isNotEmpty) {
      final id = queue.removeAt(0);
      for (final child in parentToChildren[id] ?? const <String>[]) {
        if (!seen.add(child)) continue;
        order.add(child);
        queue.add(child);
      }
    }

    final numberById = <String, int>{
      for (var i = 0; i < order.length; i++) order[i]: i + 1,
    };

    final buf = StringBuffer();
    buf.writeln('# Keturunan ${focus.displayLabel(unknownLabel)}');
    buf.writeln();

    for (final id in order) {
      final person = graph.personById(id);
      if (person == null) continue;
      final n = numberById[id]!;
      final kids = parentToChildren[id] ?? const <String>[];
      // Sketch penuh: fokus atau punya anak. Daun hanya di daftar ortu.
      if (id != focusId && kids.isEmpty) continue;

      final birth = graph.personEvent(id, BejelujorEventType.birth);
      final death = graph.personEvent(id, BejelujorEventType.death);
      final years = _lifespanYears(birth, death);
      final title = years == null
          ? '## $n. ${person.displayLabel(unknownLabel)}'
          : '## $n. ${person.displayLabel(unknownLabel)} ($years)';
      buf.writeln(title);
      buf.writeln();

      final spouses = graph.spousesOf(id);
      for (final s in spouses) {
        final marriage = graph.marriagesOf(id)[s.person.id];
        final spouseYears = _lifespanYears(
          graph.personEvent(s.person.id, BejelujorEventType.birth),
          graph.personEvent(s.person.id, BejelujorEventType.death),
        );
        final spouseName = s.person.displayLabel(unknownLabel);
        final spouseBit = spouseYears == null
            ? spouseName
            : '$spouseName ($spouseYears)';
        final place = marriage?.place?.trim();
        final when = marriage?.structuredDate.formatWire().trim();
        final divorced = s.divorced ? ' (bercerai)' : '';
        if ((when != null && when.isNotEmpty) ||
            (place != null && place.isNotEmpty)) {
          final parts = <String>[
            if (when != null && when.isNotEmpty) when,
            if (place != null && place.isNotEmpty) 'di $place',
          ];
          buf.writeln(
            'Menikah dengan $spouseBit${parts.isEmpty ? '' : ' ${parts.join(' ')}'}$divorced.',
          );
        } else {
          buf.writeln('Menikah dengan $spouseBit$divorced.');
        }
        buf.writeln();
      }

      if (kids.isNotEmpty) {
        buf.writeln('Anak:');
        for (final childId in kids) {
          final child = graph.personById(childId);
          if (child == null) continue;
          final childN = numberById[childId];
          if (childN == null) continue;
          final childYears = _lifespanYears(
            graph.personEvent(childId, BejelujorEventType.birth),
            graph.personEvent(childId, BejelujorEventType.death),
          );
          final name = child.displayLabel(unknownLabel);
          final yearBit = childYears == null ? '' : ' ($childYears)';
          buf.writeln('- $childN. $name$yearBit');
        }
        buf.writeln();
      }
    }

    return '${buf.toString().trimRight()}\n';
  }

  static String? _lifespanYears(BejelujorEvent? birth, BejelujorEvent? death) {
    final by =
        bejelujorExtractYear(
          birth?.structuredDate.primaryIso() ?? birth?.dateText,
        );
    final dy =
        bejelujorExtractYear(
          death?.structuredDate.primaryIso() ?? death?.dateText,
        );
    if (by == null && dy == null) return null;
    if (by != null && dy != null) return '$by-$dy';
    if (by != null) return '$by-';
    return '-$dy';
  }
}
