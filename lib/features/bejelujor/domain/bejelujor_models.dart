/// Domain model Bejelujor (local graph, pola GEDCOM).
library;

import 'bejelujor_event_date.dart';
import 'bejelujor_person_name.dart';
import 'bejelujor_storage_mode.dart';

export 'bejelujor_event_date.dart';
export 'bejelujor_person_name.dart';

/// Nama placeholder ortu saat tambah saudara tanpa ortu (mobile#467).
/// Selaras [bejelujorPersonUnknown] di ARB.
const bejelujorUnknownPersonName = 'Tidak diketahui';

enum BejelujorSex { male, female, unknown }

extension BejelujorSexWire on BejelujorSex {
  String get wire => switch (this) {
    BejelujorSex.male => 'M',
    BejelujorSex.female => 'F',
    BejelujorSex.unknown => 'U',
  };

  static BejelujorSex parse(String? raw) => switch (raw) {
    'M' => BejelujorSex.male,
    'F' => BejelujorSex.female,
    _ => BejelujorSex.unknown,
  };
}

enum BejelujorPedigree { birth, adopted, step }

extension BejelujorPedigreeWire on BejelujorPedigree {
  String get wire => switch (this) {
    BejelujorPedigree.birth => 'birth',
    BejelujorPedigree.adopted => 'adopted',
    BejelujorPedigree.step => 'step',
  };

  static BejelujorPedigree parse(String? raw) => switch (raw) {
    'adopted' => BejelujorPedigree.adopted,
    'step' => BejelujorPedigree.step,
    _ => BejelujorPedigree.birth,
  };
}

enum BejelujorContactKind {
  phone,
  email,
  whatsapp,
  instagram,
  facebook,
  tiktok,
  youtube,
  website,
  other,
}

extension BejelujorContactKindWire on BejelujorContactKind {
  String get wire => name;

  /// Tag GEDCOM 5.5.1. Sosmed non-standar tidak diekspor.
  String? get gedcomTag => switch (this) {
    BejelujorContactKind.phone || BejelujorContactKind.whatsapp => 'PHON',
    BejelujorContactKind.email => 'EMAIL',
    BejelujorContactKind.website => 'WWW',
    _ => null,
  };

  static BejelujorContactKind parse(String? raw) => switch (raw) {
    'email' => BejelujorContactKind.email,
    'whatsapp' => BejelujorContactKind.whatsapp,
    'instagram' => BejelujorContactKind.instagram,
    'facebook' => BejelujorContactKind.facebook,
    'tiktok' => BejelujorContactKind.tiktok,
    'youtube' => BejelujorContactKind.youtube,
    'website' => BejelujorContactKind.website,
    'other' => BejelujorContactKind.other,
    _ => BejelujorContactKind.phone,
  };
}

class BejelujorContact {
  const BejelujorContact({
    required this.id,
    required this.treeId,
    required this.personId,
    required this.kind,
    required this.value,
    this.label,
    required this.sortOrder,
    required this.updatedAt,
  });

  final String id;
  final String treeId;
  final String personId;
  final BejelujorContactKind kind;
  final String value;
  final String? label;
  final int sortOrder;
  final String updatedAt;
}

/// Petuturan panggilan kekerabatan Sambas per orang (Paklong, Maklong, dsb).
/// Berbeda dari nickname: ini sapaan sopan konteks adat, dan satu orang
/// boleh punya banyak. Hanya tampil di detail orang, tidak di kartu kanvas.
class BejelujorAppellation {
  const BejelujorAppellation({
    required this.id,
    required this.treeId,
    required this.personId,
    required this.value,
    required this.sortOrder,
    required this.updatedAt,
  });

  final String id;
  final String treeId;
  final String personId;
  final String value;
  final int sortOrder;
  final String updatedAt;
}

/// Cara orang memperoleh marga (Phase 6D). Wire = nama enum.
enum BejelujorClanAcquiredKind { birth, marriage, adoption }

extension BejelujorClanAcquiredKindWire on BejelujorClanAcquiredKind {
  String get wire => name;

  static BejelujorClanAcquiredKind parse(String? raw) => switch (raw) {
    'marriage' => BejelujorClanAcquiredKind.marriage,
    'adoption' => BejelujorClanAcquiredKind.adoption,
    _ => BejelujorClanAcquiredKind.birth,
  };
}

/// Katalog marga / suku flat per silsilah (Phase 6D). Tanpa hierarki.
class BejelujorClan {
  const BejelujorClan({
    required this.id,
    required this.treeId,
    required this.name,
    required this.updatedAt,
  });

  final String id;
  final String treeId;
  final String name;
  final String updatedAt;
}

/// Link orang ke marga dengan jenis perolehan (Phase 6D).
class BejelujorPersonClan {
  const BejelujorPersonClan({
    required this.id,
    required this.treeId,
    required this.personId,
    required this.clanId,
    required this.acquiredKind,
    required this.sortOrder,
    required this.updatedAt,
  });

  final String id;
  final String treeId;
  final String personId;
  final String clanId;
  final BejelujorClanAcquiredKind acquiredKind;
  final int sortOrder;
  final String updatedAt;
}

/// Gelar adat per orang (Phase 6C). Multi-baris; beda dari appellation
/// (petuturan panggilan) dan dari `events.title` life-event.
class BejelujorPersonTitle {
  const BejelujorPersonTitle({
    required this.id,
    required this.treeId,
    required this.personId,
    required this.title,
    this.grantedBy,
    this.note,
    required this.sortOrder,
    this.dateText,
    this.dateKind,
    this.dateFrom,
    this.dateTo,
    required this.updatedAt,
  });

  final String id;
  final String treeId;
  final String personId;
  final String title;
  final String? grantedBy;
  final String? note;
  final int sortOrder;
  final String? dateText;
  final BejelujorDateKind? dateKind;
  final String? dateFrom;
  final String? dateTo;
  final String updatedAt;

  BejelujorEventDate get structuredDate => BejelujorEventDate(
    kind: dateKind,
    from: dateFrom,
    to: dateTo,
    dateText: dateText,
  );
}

/// Jenis event GEDCOM 5.5.1 (wire lowercase).
///
/// Life events multi-baris: [graduation] (`GRAD`), [occupation] (`OCCU`),
/// [even] (`EVEN` + TYPE di [BejelujorEvent.title]).
enum BejelujorEventType {
  birth,
  death,
  marriage,
  graduation,
  occupation,
  even,
}

extension BejelujorEventTypeWire on BejelujorEventType {
  String get wire => switch (this) {
    BejelujorEventType.birth => 'birt',
    BejelujorEventType.death => 'deat',
    BejelujorEventType.marriage => 'marr',
    BejelujorEventType.graduation => 'grad',
    BejelujorEventType.occupation => 'occu',
    BejelujorEventType.even => 'even',
  };

  /// True untuk peristiwa hidup multi-baris (bukan lahir/wafat/nikah singleton).
  bool get isLifeEvent => switch (this) {
    BejelujorEventType.graduation ||
    BejelujorEventType.occupation ||
    BejelujorEventType.even => true,
    _ => false,
  };

  static BejelujorEventType parse(String raw) => switch (raw) {
    'deat' => BejelujorEventType.death,
    'marr' => BejelujorEventType.marriage,
    'grad' => BejelujorEventType.graduation,
    'occu' => BejelujorEventType.occupation,
    'even' => BejelujorEventType.even,
    _ => BejelujorEventType.birth,
  };
}

/// Peran relatif terhadap orang sumber (form tambah relasi).
enum BejelujorRelationRole {
  spouse,
  husband,
  wife,
  son,
  daughter,
  child,
  brother,
  sister,
  father,
  mother,
  parent,
}

class BejelujorTree {
  const BejelujorTree({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    this.syncOptIn = false,
    this.viewportScale,
    this.viewportDx,
    this.viewportDy,
    this.focalPersonId,
    this.ownerUserId,
    this.storageMode = BejelujorStorageMode.local,
    this.myRole,
  });

  final String id;
  final String title;
  final String createdAt;
  final String updatedAt;
  final bool syncOptIn;
  final BejelujorStorageMode storageMode;
  final double? viewportScale;
  final double? viewportDx;
  final double? viewportDy;
  final String? focalPersonId;

  /// Akun pemilik. Null = dibuat saat belum login, hanya terlihat saat tamu.
  final String? ownerUserId;

  /// Peran sync lokal: `owner` | `editor` | `viewer`. Null kalau belum online.
  final String? myRole;
}

/// Satu baris daftar silsilah: pohon plus jumlah orang di dalamnya.
class BejelujorTreeSummary {
  const BejelujorTreeSummary({required this.tree, required this.personCount});

  final BejelujorTree tree;
  final int personCount;
}

class BejelujorPerson {
  const BejelujorPerson({
    required this.id,
    required this.treeId,
    this.name,
    this.given,
    this.surname,
    this.prefix,
    this.suffix,
    this.nickname,
    required this.sex,
    this.isLiving,
    this.notes,
    this.linkedUserId,
    this.layoutDx,
    this.layoutDy,
    required this.updatedAt,
  });

  final String id;
  final String treeId;

  /// Cache tampilan (`name_display`). Diisi dari format struct atau teks bebas.
  final String? name;
  final String? given;
  final String? surname;
  final String? prefix;
  final String? suffix;

  /// Julukan tunggal sehari-hari. Beda dari petuturan `Panggilan` (Phase 0).
  final String? nickname;
  final BejelujorSex sex;
  final bool? isLiving;
  final String? notes;

  /// Profil SambasKu anggota pohon yang dikaitkan (server-managed; online).
  final String? linkedUserId;
  final double? layoutDx;
  final double? layoutDy;
  final String updatedAt;

  BejelujorPersonName get structuredName => BejelujorPersonName(
    given: given,
    surname: surname,
    prefix: prefix,
    suffix: suffix,
    nickname: nickname,
    displayFallback: name,
  );

  String displayLabel(String unknownLabel) =>
      structuredName.formatDisplay(unknown: unknownLabel);
}

/// Cara perkawinan (GEDCOM-ish cultural; Phase 6B). Beda dari [BejelujorFamily.relationStatus] cerai.
enum BejelujorMarriageKind {
  resmi,
  adat,
  siri,
  kawinLari,
  tidakTercatat,
}

extension BejelujorMarriageKindWire on BejelujorMarriageKind {
  String get wire => switch (this) {
    BejelujorMarriageKind.resmi => 'resmi',
    BejelujorMarriageKind.adat => 'adat',
    BejelujorMarriageKind.siri => 'siri',
    BejelujorMarriageKind.kawinLari => 'kawin_lari',
    BejelujorMarriageKind.tidakTercatat => 'tidak_tercatat',
  };

  static BejelujorMarriageKind? tryParse(String? raw) {
    final v = raw?.trim();
    if (v == null || v.isEmpty) return null;
    return switch (v) {
      'resmi' => BejelujorMarriageKind.resmi,
      'adat' => BejelujorMarriageKind.adat,
      'siri' => BejelujorMarriageKind.siri,
      'kawin_lari' => BejelujorMarriageKind.kawinLari,
      'tidak_tercatat' => BejelujorMarriageKind.tidakTercatat,
      _ => null,
    };
  }
}

class BejelujorFamily {
  const BejelujorFamily({
    required this.id,
    required this.treeId,
    this.partner1Id,
    this.partner2Id,
    this.relationStatus,
    this.marriageKind,
    required this.updatedAt,
  });

  final String id;
  final String treeId;
  final String? partner1Id;
  final String? partner2Id;
  final String? relationStatus;

  /// Cara kawin (`resmi`/`adat`/…). Null = belum diisi.
  final BejelujorMarriageKind? marriageKind;
  final String updatedAt;

  /// Pasangan sudah bercerai (`relation_status` = divorced).
  bool get divorced => relationStatus == 'divorced';
}

class BejelujorFamilyChild {
  const BejelujorFamilyChild({
    required this.familyId,
    required this.personId,
    required this.pedigree,
    required this.sortOrder,
  });

  final String familyId;
  final String personId;
  final BejelujorPedigree pedigree;
  final int sortOrder;
}

/// Jenis file di galeri Bejelujur (Phase 2).
enum BejelujorMediaKind {
  image,
  pdf,
  audio,
  video;

  String get wire => name;

  static BejelujorMediaKind parse(String? raw) {
    final text = raw?.trim();
    for (final k in BejelujorMediaKind.values) {
      if (k.wire == text) return k;
    }
    return BejelujorMediaKind.image;
  }
}

/// Status unggah ke CDN (lokal dulu; R2 menyusul).
enum BejelujorMediaUploadState {
  local,
  uploading,
  uploaded,
  failed;

  String get wire => name;

  static BejelujorMediaUploadState parse(String? raw) {
    final text = raw?.trim();
    for (final s in BejelujorMediaUploadState.values) {
      if (s.wire == text) return s;
    }
    return BejelujorMediaUploadState.local;
  }
}

class BejelujorMedia {
  const BejelujorMedia({
    required this.id,
    required this.treeId,
    this.personId,
    required this.localPath,
    this.mime,
    required this.isPrimary,
    this.kind = BejelujorMediaKind.image,
    this.caption,
    this.takenAt,
    this.takenKind,
    this.placeText,
    this.source,
    this.uploadState = BejelujorMediaUploadState.local,
    this.remoteUrl,
    this.sizeBytes,
    this.width,
    this.height,
    this.durationMs,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String treeId;

  /// Subjek utama opsional. Siapa di foto = [BejelujorMediaTag].
  final String? personId;
  final String localPath;
  final String? mime;
  final bool isPrimary;
  final BejelujorMediaKind kind;
  final String? caption;
  final String? takenAt;
  final BejelujorDateKind? takenKind;
  final String? placeText;
  final String? source;
  final BejelujorMediaUploadState uploadState;
  final String? remoteUrl;
  final int? sizeBytes;
  final int? width;
  final int? height;
  final int? durationMs;
  final String createdAt;
  final String updatedAt;

  BejelujorEventDate get takenDate => BejelujorEventDate(
    kind: takenKind,
    from: takenAt,
    dateText: null,
  );
}

/// Siapa yang ada di satu media (opsional bbox relatif 0..1).
class BejelujorMediaTag {
  const BejelujorMediaTag({
    required this.id,
    required this.treeId,
    required this.mediaId,
    required this.personId,
    this.bboxX,
    this.bboxY,
    this.bboxW,
    this.bboxH,
    this.note,
    required this.sortOrder,
    required this.updatedAt,
  });

  final String id;
  final String treeId;
  final String mediaId;
  final String personId;
  final double? bboxX;
  final double? bboxY;
  final double? bboxW;
  final double? bboxH;
  final String? note;
  final int sortOrder;
  final String updatedAt;

  bool get hasBbox =>
      bboxX != null && bboxY != null && bboxW != null && bboxH != null;
}

/// Tempat terstruktur hasil Nominatim / pin manual (Phase 3).
class BejelujorPlace {
  const BejelujorPlace({
    required this.id,
    required this.treeId,
    required this.displayName,
    required this.shortLabel,
    required this.lat,
    required this.lng,
    this.countryCode,
    this.admin1,
    this.admin2,
    this.osmType,
    this.osmId,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String treeId;
  final String displayName;
  final String shortLabel;
  final double lat;
  final double lng;
  final String? countryCode;
  final String? admin1;
  final String? admin2;
  final String? osmType;
  final String? osmId;
  final String createdAt;
  final String updatedAt;
}

class BejelujorEvent {
  const BejelujorEvent({
    required this.id,
    required this.treeId,
    this.personId,
    this.familyId,
    required this.type,
    this.title,
    this.dateText,
    this.dateKind,
    this.dateFrom,
    this.dateTo,
    this.place,
    this.placeId,
    required this.updatedAt,
  });

  final String id;
  final String treeId;
  final String? personId;
  final String? familyId;
  final BejelujorEventType type;

  /// GEDCOM: TYPE untuk `EVEN`; nama sekolah/`OCCU` value untuk grad/occu.
  final String? title;

  /// Catatan mentah / legacy. Struct di [dateKind]/[dateFrom]/[dateTo].
  final String? dateText;
  final BejelujorDateKind? dateKind;
  final String? dateFrom;
  final String? dateTo;

  /// Teks bebas / fallback. Prefer [placeId] bila ada.
  final String? place;
  final String? placeId;
  final String updatedAt;

  BejelujorEventDate get structuredDate => BejelujorEventDate(
    kind: dateKind,
    from: dateFrom,
    to: dateTo,
    dateText: dateText,
  );
}

/// Snapshot tree untuk kanvas + export (satu muatan per tree_id).
class BejelujorGraphSnapshot {
  const BejelujorGraphSnapshot({
    required this.tree,
    required this.persons,
    required this.families,
    required this.children,
    required this.events,
    this.primaryPhotoByPersonId = const {},
    this.contacts = const [],
    this.appellations = const [],
    this.personTitles = const [],
    this.clans = const [],
    this.personClans = const [],
  });

  final BejelujorTree tree;
  final List<BejelujorPerson> persons;
  final List<BejelujorFamily> families;
  final List<BejelujorFamilyChild> children;
  final List<BejelujorEvent> events;

  /// Path absolut foto utama per [BejelujorPerson.id].
  final Map<String, String> primaryPhotoByPersonId;

  /// Kontak yang diketik manual. Bukan buku telepon perangkat.
  final List<BejelujorContact> contacts;

  /// Petuturan panggilan kekerabatan (free text, multi-baris per orang).
  final List<BejelujorAppellation> appellations;

  /// Gelar adat (Phase 6C). Multi-baris per orang; tanpa chip kartu.
  final List<BejelujorPersonTitle> personTitles;

  /// Katalog marga flat per silsilah (Phase 6D).
  final List<BejelujorClan> clans;

  /// Link orang ke marga (Phase 6D).
  final List<BejelujorPersonClan> personClans;

  List<BejelujorContact> contactsOf(String personId) => [
    for (final contact in contacts)
      if (contact.personId == personId) contact,
  ];

  List<BejelujorAppellation> appellationsOf(String personId) => [
    for (final a in appellations)
      if (a.personId == personId) a,
  ];

  List<BejelujorPersonTitle> personTitlesOf(String personId) => [
    for (final t in personTitles)
      if (t.personId == personId) t,
  ];

  List<BejelujorClan> clansOf(String personId) {
    final ids = {
      for (final link in personClansOf(personId)) link.clanId,
    };
    return [for (final c in clans) if (ids.contains(c.id)) c];
  }

  List<BejelujorPersonClan> personClansOf(String personId) => [
    for (final link in personClans)
      if (link.personId == personId) link,
  ];

  BejelujorPerson? personById(String id) {
    for (final p in persons) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// Anak kandung dari [personId] lewat family yang dia jadi pasangan.
  List<BejelujorPerson> childrenOf(String personId) {
    final familyIds = {
      for (final f in families)
        if (f.partner1Id == personId || f.partner2Id == personId) f.id,
    };
    if (familyIds.isEmpty) return const [];
    final out = <BejelujorPerson>[];
    final seen = <String>{};
    final links = [...children]
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    for (final link in links) {
      if (!familyIds.contains(link.familyId)) continue;
      if (!seen.add(link.personId)) continue;
      final child = personById(link.personId);
      if (child != null) out.add(child);
    }
    return out;
  }

  /// Orang tua [personId] dari family tempat dia tercatat sebagai anak.
  List<BejelujorPerson> parentsOf(String personId) {
    final out = <BejelujorPerson>[];
    final seen = <String>{};
    for (final link in children) {
      if (link.personId != personId) continue;
      for (final f in families) {
        if (f.id != link.familyId) continue;
        for (final pid in [f.partner1Id, f.partner2Id]) {
          if (pid == null || !seen.add(pid)) continue;
          final parent = personById(pid);
          if (parent != null) out.add(parent);
        }
      }
    }
    return out;
  }

  /// Family pasangan antara [personA] dan [personB], jika ada.
  BejelujorFamily? coupleFamilyOf(String personA, String personB) {
    for (final f in families) {
      final a = f.partner1Id;
      final b = f.partner2Id;
      if (a == null || b == null) continue;
      if ((a == personA && b == personB) || (a == personB && b == personA)) {
        return f;
      }
    }
    return null;
  }

  /// Pasangan dari [personId] beserta status cerai + cara kawin family mereka.
  List<
    ({
      BejelujorPerson person,
      bool divorced,
      BejelujorMarriageKind? marriageKind,
    })
  >
  spousesOf(String personId) {
    final out =
        <
          ({
            BejelujorPerson person,
            bool divorced,
            BejelujorMarriageKind? marriageKind,
          })
        >[];
    for (final f in families) {
      final String? other;
      if (f.partner1Id == personId) {
        other = f.partner2Id;
      } else if (f.partner2Id == personId) {
        other = f.partner1Id;
      } else {
        other = null;
      }
      if (other == null) continue;
      final spouse = personById(other);
      if (spouse == null) continue;
      out.add((
        person: spouse,
        divorced: f.divorced,
        marriageKind: f.marriageKind,
      ));
    }
    return out;
  }

  /// Peristiwa hidup multi-baris (`grad` / `occu` / `even`) untuk [personId].
  List<BejelujorEvent> lifeEventsOf(String personId) {
    final out = [
      for (final e in events)
        if (e.personId == personId && e.type.isLifeEvent) e,
    ];
    out.sort((a, b) => a.updatedAt.compareTo(b.updatedAt));
    return out;
  }

  BejelujorEvent? personEvent(String personId, BejelujorEventType type) {
    for (final e in events) {
      if (e.personId == personId && e.type == type) return e;
    }
    return null;
  }

  /// Event nikah per pasangan [personId]. Kunci = id pasangan.
  Map<String, BejelujorEvent> marriagesOf(String personId) {
    final out = <String, BejelujorEvent>{};
    for (final s in spousesOf(personId)) {
      final event = marriageEventOf(personId, s.person.id);
      if (event != null) out[s.person.id] = event;
    }
    return out;
  }

  /// Event nikah milik family yang memuat pasangan [personA] dan [personB].
  BejelujorEvent? marriageEventOf(String personA, String personB) {
    for (final f in families) {
      final isPair =
          (f.partner1Id == personA && f.partner2Id == personB) ||
          (f.partner1Id == personB && f.partner2Id == personA);
      if (!isPair) continue;
      for (final e in events) {
        if (e.familyId == f.id && e.type == BejelujorEventType.marriage) {
          return e;
        }
      }
    }
    return null;
  }
}
