import 'bejelujor_models.dart';
import 'bejelujor_person_lifespan.dart';

enum BejelujorTimelineKind { birth, death, marriage, lifeEvent, photo }

class BejelujorTimelineItem {
  const BejelujorTimelineItem({
    required this.kind,
    required this.sortKey,
    this.dateLabel,
    this.placeLabel,
    this.caption,
    this.relatedPersonId,
    this.mediaId,
    this.ageAtEventYears,
  });

  final BejelujorTimelineKind kind;

  /// ISO partial / teks untuk sort. Kosong = tanpa tanggal (ke belakang).
  final String sortKey;
  final String? dateLabel;
  final String? placeLabel;
  final String? caption;
  final String? relatedPersonId;
  final String? mediaId;
  final int? ageAtEventYears;
}

/// Timeline satu orang: event lahir/wafat/nikah + foto ber-tanggal ambil.
List<BejelujorTimelineItem> bejelujorPersonTimeline({
  required String personId,
  required BejelujorGraphSnapshot graph,
  required List<BejelujorMedia> media,
}) {
  final birth = graph.personEvent(personId, BejelujorEventType.birth);
  final death = graph.personEvent(personId, BejelujorEventType.death);
  final birthDate = bejelujorParseIsoDate(
    birth?.structuredDate.primaryIso() ??
        (birth?.dateText?.trim().length == 10 ? birth!.dateText : null),
  );

  final out = <BejelujorTimelineItem>[];

  void addEvent(BejelujorEvent? e, BejelujorTimelineKind kind) {
    if (e == null) return;
    final iso = e.structuredDate.primaryIso()?.trim();
    final legacy = e.dateText?.trim();
    final sort = (iso != null && iso.isNotEmpty)
        ? iso
        : (legacy ?? '');
    final label = e.structuredDate.formatWire().trim().isNotEmpty
        ? e.structuredDate.formatWire().trim()
        : legacy;
    final on = bejelujorParseIsoDate(iso);
    out.add(
      BejelujorTimelineItem(
        kind: kind,
        sortKey: sort,
        dateLabel: (label == null || label.isEmpty) ? null : label,
        placeLabel: e.place?.trim().isEmpty ?? true ? null : e.place!.trim(),
        ageAtEventYears: kind == BejelujorTimelineKind.birth
            ? null
            : (birthDate != null && on != null)
            ? bejelujorCompletedAge(birthDate, on)
            : null,
      ),
    );
  }

  addEvent(birth, BejelujorTimelineKind.birth);
  addEvent(death, BejelujorTimelineKind.death);

  for (final e in graph.lifeEventsOf(personId)) {
    final iso = e.structuredDate.primaryIso()?.trim();
    final legacy = e.dateText?.trim();
    final sort = (iso != null && iso.isNotEmpty) ? iso : (legacy ?? '');
    final label = e.structuredDate.formatWire().trim().isNotEmpty
        ? e.structuredDate.formatWire().trim()
        : legacy;
    final on = bejelujorParseIsoDate(iso);
    final caption = switch (e.type) {
      BejelujorEventType.graduation => 'grad',
      BejelujorEventType.occupation => 'occu',
      BejelujorEventType.even => (e.title?.trim().isNotEmpty ?? false)
          ? e.title!.trim()
          : 'even',
      _ => e.type.wire,
    };
    out.add(
      BejelujorTimelineItem(
        kind: BejelujorTimelineKind.lifeEvent,
        sortKey: sort,
        dateLabel: (label == null || label.isEmpty) ? null : label,
        placeLabel: e.place?.trim().isEmpty ?? true ? null : e.place!.trim(),
        caption: caption,
        ageAtEventYears: (birthDate != null && on != null)
            ? bejelujorCompletedAge(birthDate, on)
            : null,
      ),
    );
  }

  for (final s in graph.spousesOf(personId)) {
    final marriage = graph.marriagesOf(personId)[s.person.id];
    if (marriage == null) {
      out.add(
        BejelujorTimelineItem(
          kind: BejelujorTimelineKind.marriage,
          sortKey: '',
          relatedPersonId: s.person.id,
        ),
      );
      continue;
    }
    final iso = marriage.structuredDate.primaryIso()?.trim();
    final legacy = marriage.dateText?.trim();
    final sort = (iso != null && iso.isNotEmpty) ? iso : (legacy ?? '');
    final label = marriage.structuredDate.formatWire().trim().isNotEmpty
        ? marriage.structuredDate.formatWire().trim()
        : legacy;
    final on = bejelujorParseIsoDate(iso);
    out.add(
      BejelujorTimelineItem(
        kind: BejelujorTimelineKind.marriage,
        sortKey: sort,
        dateLabel: (label == null || label.isEmpty) ? null : label,
        placeLabel: marriage.place?.trim().isEmpty ?? true
            ? null
            : marriage.place!.trim(),
        relatedPersonId: s.person.id,
        ageAtEventYears: (birthDate != null && on != null)
            ? bejelujorCompletedAge(birthDate, on)
            : null,
      ),
    );
  }

  for (final m in media) {
    if (m.personId != null && m.personId != personId) continue;
    final iso = m.takenAt?.trim() ?? '';
    final on = bejelujorParseIsoDate(iso.length >= 10 ? iso.substring(0, 10) : iso);
    out.add(
      BejelujorTimelineItem(
        kind: BejelujorTimelineKind.photo,
        sortKey: iso,
        dateLabel: iso.isEmpty ? null : iso,
        placeLabel: m.placeText?.trim().isEmpty ?? true
            ? null
            : m.placeText!.trim(),
        caption: m.caption?.trim().isEmpty ?? true ? null : m.caption!.trim(),
        mediaId: m.id,
        ageAtEventYears: (birthDate != null && on != null)
            ? bejelujorCompletedAge(birthDate, on)
            : null,
      ),
    );
  }

  out.sort((a, b) {
    final aEmpty = a.sortKey.isEmpty;
    final bEmpty = b.sortKey.isEmpty;
    if (aEmpty && bEmpty) return a.kind.index.compareTo(b.kind.index);
    if (aEmpty) return 1;
    if (bEmpty) return -1;
    final c = a.sortKey.compareTo(b.sortKey);
    if (c != 0) return c;
    return a.kind.index.compareTo(b.kind.index);
  });
  return out;
}
