import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/https_url.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/state/form_draft_attachments.dart';
import '../../../../shared/state/local_form_draft_store.dart';
import '../../../../shared/models/content_related_link.dart';
import '../../../../shared/utils/content_related_nav.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../../shared/utils/form_draft_reset_sheet.dart';
import '../../../../shared/widgets/content_related_picker_sheet.dart';
import '../../../../shared/widgets/attachment_images_field.dart';
import '../../../../shared/widgets/markdown/app_markdown_field.dart';
import '../../../../shared/widgets/option_picker_sheet.dart';
import '../../../../shared/widgets/optional_form_section.dart';
import '../../../../shared/widgets/pasteable_url_field.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../data/karya_api.dart';
import '../../domain/karya.dart';
import '../../karya_router.dart';
import '../karya_providers.dart';
import '../widgets/album_picker_sheet.dart';
import '../widgets/karya_cover_upload_field.dart';
import '../widgets/kreator_search_picker_sheet.dart';

class _CreditDraft {
  _CreditDraft({String? id})
    : id = id ?? UniqueKey().toString(),
      name = TextEditingController(),
      role = 'vocal';

  final String id;
  final TextEditingController name;
  String role;
  String? kreatorId;
  String? kreatorSlug;

  void dispose() => name.dispose();
}

class _SambasDraft {
  _SambasDraft() : note = TextEditingController(), type = 'theme';

  final TextEditingController note;
  String type;

  void dispose() => note.dispose();
}

class _AccessDraft {
  _AccessDraft()
    : label = TextEditingController(),
      url = TextEditingController(),
      kind = 'official';

  final TextEditingController label;
  final TextEditingController url;
  String kind;

  void dispose() {
    label.dispose();
    url.dispose();
  }
}

class KaryaContributePage extends ConsumerStatefulWidget {
  const KaryaContributePage({
    super.key,
    this.karyaId,
    this.slug,
    this.prefillCreditName,
    this.prefillKind,
    this.coverOnly = false,
  });

  final String? karyaId;
  final String? slug;

  /// Prefill dari profil kreator (usul karya baru).
  final String? prefillCreditName;
  final String? prefillKind;

  /// Halaman khusus sampul: body cover + footer Kirim usulan saja.
  final bool coverOnly;

  @override
  ConsumerState<KaryaContributePage> createState() =>
      _KaryaContributePageState();
}

class _KaryaContributePageState extends ConsumerState<KaryaContributePage>
    with LocalDraftKeeper<_KaryaDraft> {
  final _title = TextEditingController();
  final _year = TextEditingController();
  final _description = TextEditingController();
  final _trailerUrl = TextEditingController();
  final _primaryAccessUrl = TextEditingController();
  String? _kind;
  String? _filmType;
  String? _bookType;

  /// Judul album (musik), teks bebas opsional (#496).
  String? _album;

  /// Buku form cepat: `read` atau `buy` untuk tautan primer.
  String _bookAccessKind = 'read';
  final _credits = <_CreditDraft>[_CreditDraft()];
  final _sambas = <_SambasDraft>[_SambasDraft()];
  final _access = <_AccessDraft>[];
  var _busy = false;
  var _prefilled = false;
  List<AttachmentImageSlot> _cover = const [];
  List<ContentRelatedLink> _related = const [];
  bool _relatedTouched = false;

  bool get _isEdit => widget.karyaId != null && widget.karyaId!.isNotEmpty;

  bool get _coverOnly => widget.coverOnly && _isEdit;

  static String _resolveKind(String? raw) => switch (raw) {
        'film' => 'film',
        'book' => 'book',
        _ => 'music',
      };

  static String _defaultQuickCreditRole(String kind) => switch (kind) {
        'film' => 'other',
        'book' => 'author',
        _ => 'vocal',
      };

  static String _defaultExtraCreditRole(String kind) => switch (kind) {
        'film' => 'director',
        'book' => 'translator',
        _ => 'vocal',
      };

  @override
  String get draftKey => _coverOnly
      ? 'karya:cover:${widget.karyaId ?? widget.slug}'
      : 'karya:${widget.karyaId ?? widget.slug ?? 'new'}';

  @override
  bool get draftHasContent => captureDraft().hasContent;

  @override
  String get draftToken => [
    _title.text,
    _year.text,
    _description.text,
    _trailerUrl.text,
    _primaryAccessUrl.text,
    _kind,
    _filmType,
    _bookType,
    _album,
    _bookAccessKind,
    for (final c in _credits)
      '${c.name.text}|${c.role}|${c.kreatorId}|${c.kreatorSlug}',
    for (final s in _sambas) '${s.note.text}|${s.type}',
    for (final a in _access) '${a.label.text}|${a.url.text}|${a.kind}',
    for (final image in _cover)
      '${image.id}|${image.localPath}|${image.uploaded?.url}',
    if (_relatedTouched)
      for (final r in _related) '${r.kind}|${r.id}|${r.title}',
  ].join('\u0001');

  @override
  _KaryaDraft captureDraft() => _KaryaDraft(
    title: _title.text,
    year: _year.text,
    description: _description.text,
    trailerUrl: _trailerUrl.text,
    primaryAccessUrl: _primaryAccessUrl.text,
    kind: _kind,
    filmType: _filmType,
    bookType: _bookType,
    albumTitle: _album,
    bookAccessKind: _bookAccessKind,
    credits: [
      for (final c in _credits)
        _KaryaCreditRowDraft(
          name: c.name.text,
          role: c.role,
          kreatorId: c.kreatorId,
          kreatorSlug: c.kreatorSlug,
        ),
    ],
    sambas: [
      for (final s in _sambas)
        _KaryaSambasRowDraft(note: s.note.text, type: s.type),
    ],
    access: [
      for (final a in _access)
        _KaryaAccessRowDraft(
          label: a.label.text,
          url: a.url.text,
          kind: a.kind,
        ),
    ],
    cover: draftAttachmentSlots(_cover),
    related: List<ContentRelatedLink>.from(_related),
    relatedTouched: _relatedTouched,
  );

  void _disposeDynamicRows() {
    for (final row in _credits) {
      row.dispose();
    }
    for (final row in _sambas) {
      row.dispose();
    }
    for (final row in _access) {
      row.dispose();
    }
    _credits.clear();
    _sambas.clear();
    _access.clear();
  }

  @override
  void restoreDraft(_KaryaDraft draft) {
    _title.text = draft.title;
    _year.text = draft.year;
    _description.text = draft.description;
    _trailerUrl.text = draft.trailerUrl;
    _primaryAccessUrl.text = draft.primaryAccessUrl;
    _kind = draft.kind;
    _filmType = draft.filmType;
    _bookType = draft.bookType;
    _album = draft.albumTitle;
    _bookAccessKind =
        draft.bookAccessKind == 'buy' ? 'buy' : 'read';
    _unwatchDynamicRows();
    _disposeDynamicRows();
    _credits.addAll(
      draft.credits.map((c) {
        final d = _CreditDraft()
          ..role = c.role
          ..kreatorId = c.kreatorId
          ..kreatorSlug = c.kreatorSlug;
        d.name.text = c.name;
        return d;
      }),
    );
    if (_credits.isEmpty) {
      _credits.add(_CreditDraft());
    }
    _sambas.addAll(
      draft.sambas.map((s) {
        final d = _SambasDraft()..type = s.type;
        d.note.text = s.note;
        return d;
      }),
    );
    if (_sambas.isEmpty) {
      _sambas.add(_SambasDraft());
    }
    _access.addAll(
      draft.access.map((a) {
        final d = _AccessDraft()
          ..kind = a.kind
          ..label.text = a.label
          ..url.text = a.url;
        return d;
      }),
    );
    _cover = draft.cover;
    _related = List<ContentRelatedLink>.from(draft.related);
    _relatedTouched = draft.relatedTouched;
    _watchDynamicRows();
    // Draft ada = jangan biarkan prefill server/route menimpa.
    if (draft.hasContent) {
      _prefilled = true;
    }
  }

  @override
  void onLocalDraftRestored() {
    if (mounted) setState(() {});
  }

  void _watchDynamicRows() {
    for (final row in _credits) {
      watchDraftControllers([row.name]);
    }
    for (final row in _sambas) {
      watchDraftControllers([row.note]);
    }
    for (final row in _access) {
      watchDraftControllers([row.label, row.url]);
    }
  }

  void _unwatchDynamicRows() {
    for (final row in _credits) {
      unwatchDraftControllers([row.name]);
    }
    for (final row in _sambas) {
      unwatchDraftControllers([row.note]);
    }
    for (final row in _access) {
      unwatchDraftControllers([row.label, row.url]);
    }
  }

  @override
  Map<String, dynamic> encodeDraft(_KaryaDraft draft) => {
    'title': draft.title,
    'year': draft.year,
    'description': draft.description,
    'trailerUrl': draft.trailerUrl,
    'primaryAccessUrl': draft.primaryAccessUrl,
    'kind': draft.kind,
    'filmType': draft.filmType,
    'bookType': draft.bookType,
    'albumTitle': draft.albumTitle,
    'bookAccessKind': draft.bookAccessKind,
    'credits': [
      for (final c in draft.credits)
        {
          'name': c.name,
          'role': c.role,
          'kreatorId': c.kreatorId,
          'kreatorSlug': c.kreatorSlug,
        },
    ],
    'sambas': [
      for (final s in draft.sambas) {'note': s.note, 'type': s.type},
    ],
    'access': [
      for (final a in draft.access)
        {'label': a.label, 'url': a.url, 'kind': a.kind},
    ],
    'cover': encodeAttachmentSlotsForDraft(draft.cover),
    'related': [
      for (final r in draft.related)
        {
          'kind': r.kind,
          'id': r.id,
          'title': r.title,
          if (r.slug != null && r.slug!.isNotEmpty) 'slug': r.slug,
          if (r.coverUrl != null && r.coverUrl!.isNotEmpty)
            'cover_url': r.coverUrl,
        },
    ],
    if (draft.relatedTouched) 'relatedTouched': true,
  };

  @override
  _KaryaDraft? decodeDraft(Map<String, dynamic> map) {
    final credits = <_KaryaCreditRowDraft>[];
    final creditsRaw = map['credits'];
    if (creditsRaw is List) {
      for (final item in creditsRaw) {
        if (item is! Map) continue;
        credits.add(
          _KaryaCreditRowDraft(
            name: item['name']?.toString() ?? '',
            role: item['role']?.toString() ?? 'vocal',
            kreatorId: item['kreatorId']?.toString(),
            kreatorSlug: item['kreatorSlug']?.toString(),
          ),
        );
      }
    }
    final sambas = <_KaryaSambasRowDraft>[];
    final sambasRaw = map['sambas'];
    if (sambasRaw is List) {
      for (final item in sambasRaw) {
        if (item is! Map) continue;
        sambas.add(
          _KaryaSambasRowDraft(
            note: item['note']?.toString() ?? '',
            type: item['type']?.toString() ?? '',
          ),
        );
      }
    }
    final access = <_KaryaAccessRowDraft>[];
    final accessRaw = map['access'];
    if (accessRaw is List) {
      for (final item in accessRaw) {
        if (item is! Map) continue;
        access.add(
          _KaryaAccessRowDraft(
            label: item['label']?.toString() ?? '',
            url: item['url']?.toString() ?? '',
            kind: item['kind']?.toString() ?? '',
          ),
        );
      }
    }
    final filmTypeRaw = map['filmType']?.toString().trim();
    final bookTypeRaw = map['bookType']?.toString().trim();
    final bookAccessRaw = map['bookAccessKind']?.toString().trim();
    final albumRaw = map['albumTitle']?.toString().trim();
    return _KaryaDraft(
      title: map['title']?.toString() ?? '',
      year: map['year']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      trailerUrl: map['trailerUrl']?.toString() ?? '',
      primaryAccessUrl: map['primaryAccessUrl']?.toString() ?? '',
      kind: map['kind']?.toString(),
      filmType: (filmTypeRaw == null || filmTypeRaw.isEmpty) ? null : filmTypeRaw,
      bookType: (bookTypeRaw == null || bookTypeRaw.isEmpty) ? null : bookTypeRaw,
      albumTitle: (albumRaw == null || albumRaw.isEmpty) ? null : albumRaw,
      bookAccessKind: bookAccessRaw == 'buy' ? 'buy' : 'read',
      credits: credits,
      sambas: sambas,
      access: access,
      cover: decodeAttachmentSlotsFromDraft(map['cover']),
      related: ContentRelatedLink.listFromJson(map['related']),
      relatedTouched: map['relatedTouched'] == true,
    );
  }

  void _resetToCreateDefaults() {
    _title.clear();
    _year.clear();
    _description.clear();
    _trailerUrl.clear();
    _primaryAccessUrl.clear();
    _unwatchDynamicRows();
    _disposeDynamicRows();
    _kind = _resolveKind(widget.prefillKind);
    _filmType = null;
    _bookType = null;
    _album = null;
    _bookAccessKind = 'read';
    final credit = _CreditDraft()..role = _defaultQuickCreditRole(_kind!);
    final prefillName = (widget.prefillCreditName ?? '').trim();
    if (prefillName.isNotEmpty) {
      credit.name.text = prefillName;
    }
    _credits.add(credit);
    _sambas.add(_SambasDraft());
    _cover = const [];
    _related = const [];
    _relatedTouched = false;
    _prefilled = false;
    _watchDynamicRows();
  }

  Future<void> _resetForm() async {
    if (!draftHasContent) return;
    final l10n = AppLocalizations.of(context);
    final ok = await confirmFormDraftReset(context, l10n);
    if (!ok || !mounted) return;

    if (_isEdit) {
      _unwatchDynamicRows();
      _disposeDynamicRows();
      _credits.add(_CreditDraft());
      _sambas.add(_SambasDraft());
      _title.clear();
      _year.clear();
      _description.clear();
      _trailerUrl.clear();
      _primaryAccessUrl.clear();
      _kind = null;
      _cover = const [];
      _prefilled = false;
      _watchDynamicRows();
      final slug = widget.slug;
      if (slug != null && slug.isNotEmpty) {
        final entry = ref.read(karyaBySlugProvider(slug)).value;
        if (entry != null) {
          setState(() => _prefillFrom(entry));
        }
      }
    } else {
      _resetToCreateDefaults();
    }

    await abandonLocalDraft();
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _kind = _resolveKind(widget.prefillKind);
    final credit = _credits.first;
    // Film: `other` (channel/rumah produksi). Buku: `author`. Musik: `vocal`.
    credit.role = _defaultQuickCreditRole(_kind!);
    final prefillName = (widget.prefillCreditName ?? '').trim();
    if (prefillName.isNotEmpty) {
      credit.name.text = prefillName;
    }
    watchDraftControllers([
      _title,
      _year,
      _description,
      _trailerUrl,
      _primaryAccessUrl,
    ]);
    _watchDynamicRows();
    unawaited(loadLocalDraft());
    Future<void>.microtask(() {
      if (!mounted) return;
      unawaited(
        AnalyticsService.instance.logKaryaContributeOpen(
          mode: _coverOnly ? 'cover' : 'full',
          kind: _kind,
        ),
      );
    });
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final authed = ref.read(authStatusProvider).value?.isAuth ?? false;
      if (authed) return;
      await context.push('/login');
      if (!mounted) return;
      if (!(ref.read(authStatusProvider).value?.isAuth ?? false)) {
        context.pop();
      }
    });
  }

  @override
  void dispose() {
    disposeLocalDraftBindings();
    _title.dispose();
    _trailerUrl.dispose();
    _primaryAccessUrl.dispose();
    _year.dispose();
    _description.dispose();
    for (final row in _credits) {
      row.dispose();
    }
    for (final row in _sambas) {
      row.dispose();
    }
    for (final row in _access) {
      row.dispose();
    }
    super.dispose();
  }

  Future<void> _openKreatorPicker(int index) async {
    if (_busy || index < 0 || index >= _credits.length) return;
    final credit = _credits[index];
    final l10n = AppLocalizations.of(context);
    final picked = await showKreatorSearchPickerSheet(
      context,
      title: _isEdit ? l10n.karyaFormCreditName : l10n.karyaKreatorSheetTitle,
      initialQuery: credit.name.text.trim(),
    );
    if (!mounted || picked == null) return;
    switch (picked) {
      case KreatorPickExisting(:final id, :final displayName, :final slug):
        credit.name.text = displayName;
        credit.kreatorId = id;
        credit.kreatorSlug = slug;
      case KreatorPickNewName(:final displayName):
        credit.name.text = displayName;
        credit.kreatorId = null;
        credit.kreatorSlug = null;
    }
    setState(() {});
    scheduleLocalDraftPersist();
  }

  void _prefillFrom(KaryaEntry entry) {
    if (_prefilled) return;
    _prefilled = true;
    _title.text = entry.title;
    _year.text = entry.year?.toString() ?? '';
    _kind = entry.kind;
    _album = (entry.musicAlbumTitle ?? '').trim().isEmpty
        ? null
        : entry.musicAlbumTitle!.trim();
    _filmType = (entry.filmType ?? '').trim().isEmpty
        ? null
        : entry.filmType!.trim();
    _bookType = (entry.bookType ?? '').trim().isEmpty
        ? null
        : entry.bookType!.trim();
    final bookStage = entry.bookStageAccess;
    _bookAccessKind = bookStage?.kind == 'buy' ? 'buy' : 'read';
    if ((entry.description ?? '').isNotEmpty) {
      _description.text = entry.description!;
    }
    _unwatchDynamicRows();
    for (final row in _credits) {
      row.dispose();
    }
    for (final row in _sambas) {
      row.dispose();
    }
    for (final row in _access) {
      row.dispose();
    }
    _credits
      ..clear()
      ..addAll(
        entry.credits.map((c) {
          final d = _CreditDraft()
            ..role = c.role
            ..kreatorId = c.kreatorId
            ..kreatorSlug = c.kreatorSlug;
          d.name.text = c.nameText;
          return d;
        }),
      );
    if (_credits.isEmpty) _credits.add(_CreditDraft());
    _sambas
      ..clear()
      ..addAll(
        entry.sambasConnections.map((s) {
          final d = _SambasDraft()..type = s.type;
          d.note.text = s.note;
          return d;
        }),
      );
    if (_sambas.isEmpty) _sambas.add(_SambasDraft());
    final trailer = entry.accessLinks
        .where((l) => l.kind == 'trailer')
        .toList();
    _trailerUrl.text = trailer.isNotEmpty ? trailer.first.url : '';
    _access
      ..clear()
      ..addAll(
        entry.accessLinks.where((l) => l.kind != 'trailer').map((l) {
          final d = _AccessDraft()
            ..kind = l.kind
            ..label.text = l.label
            ..url.text = l.url;
          return d;
        }),
      );
    final existingCover = (entry.coverUrl ?? '').trim();
    _cover = existingCover.isEmpty
        ? const []
        : [
            AttachmentImageSlot(
              id: 'cover-existing',
              localPath: '',
              uploaded: AttachmentUploadedImage(
                url: existingCover,
                providerFileId: existingCover,
                isPrimary: true,
              ),
            ),
          ];
    _related = List<ContentRelatedLink>.from(entry.related);
    _relatedTouched = false;
    _watchDynamicRows();
    sealDraftBaseline();
  }

  Future<void> _addRelated() async {
    if (_busy) return;
    final picked = await showContentRelatedPickerSheet(
      context,
      selected: _related,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _related = [..._related, picked];
      _relatedTouched = true;
    });
    noteDraftChanged();
  }

  void _removeRelated(ContentRelatedLink row) {
    if (_busy) return;
    setState(() {
      _related = _related.where((e) => e.id != row.id).toList();
      _relatedTouched = true;
    });
    noteDraftChanged();
  }

  List<Widget> _relatedFields(AppLocalizations l10n) {
    return [
      const Gap(12),
      Text(
        l10n.contentRelatedSection,
        style: context.theme.typography.body.sm.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      const Gap(4),
      Text(
        l10n.contentRelatedFormHint,
        style: context.theme.typography.body.sm.copyWith(
          color: context.theme.colors.mutedForeground,
          fontSize: 12,
        ),
      ),
      const Gap(6),
      if (_related.isNotEmpty)
        FTileGroup(
          children: [
            for (final row in _related)
              FTile(
                title: Text(row.title),
                subtitle: Text(contentRelatedKindLabel(l10n, row.kind)),
                suffix: FButton.icon(
                  onPress: _busy ? null : () => _removeRelated(row),
                  child: Icon(
                    FLucideIcons.x,
                    size: 16,
                    semanticLabel: l10n.mdEditorLinkRemove,
                  ),
                ),
              ),
          ],
        ),
      const Gap(6),
      FButton(
        variant: FButtonVariant.outline,
        onPress: _busy || _related.length >= 12 ? null : _addRelated,
        child: Text(l10n.contentRelatedAdd),
      ),
    ];
  }

  void _addCredit() {
    final draft = _CreditDraft();
    draft.role = _defaultExtraCreditRole(_kind ?? 'music');
    watchDraftControllers([draft.name]);
    setState(() => _credits.add(draft));
    noteDraftChanged();
  }

  void _addSambas() {
    final row = _SambasDraft();
    watchDraftControllers([row.note]);
    setState(() => _sambas.add(row));
    noteDraftChanged();
  }

  void _removeSambas(int index) {
    if (index < 0 || index >= _sambas.length || _sambas.length <= 1) return;
    final row = _sambas[index];
    unwatchDraftControllers([row.note]);
    setState(() {
      _sambas.removeAt(index).dispose();
    });
    noteDraftChanged();
  }

  void _removeCredit(int index) {
    if (index < 0 || index >= _credits.length || _credits.length <= 1) return;
    final row = _credits[index];
    unwatchDraftControllers([row.name]);
    setState(() {
      _credits.removeAt(index).dispose();
    });
    noteDraftChanged();
  }

  void _addAccess() {
    final row = _AccessDraft();
    watchDraftControllers([row.label, row.url]);
    setState(() => _access.add(row));
    noteDraftChanged();
  }

  void _removeAccess(int index) {
    if (index < 0 || index >= _access.length) return;
    final row = _access[index];
    unwatchDraftControllers([row.label, row.url]);
    setState(() {
      _access.removeAt(index).dispose();
    });
    noteDraftChanged();
  }

  String? _clientValidateNew({
    required AppLocalizations l10n,
    required String? kind,
    required String title,
    required String creditName,
  }) {
    if (kind == null) return l10n.karyaFormKindRequired;
    if (title.length < 2) return l10n.karyaFormTitleRequired;
    if (creditName.length < 2) return l10n.karyaFormCreditNameRequired;
    return null;
  }

  String? _clientValidateEdit({
    required AppLocalizations l10n,
    required String? kind,
    required String title,
    required String yearRaw,
    required List<Map<String, String>> creditRows,
  }) {
    if (kind == null) return l10n.karyaFormKindRequired;
    if (title.length < 2) return l10n.karyaFormTitleRequired;
    if (yearRaw.isNotEmpty) {
      final year = int.tryParse(yearRaw);
      if (year == null || year < 1800 || year > 2100) {
        return l10n.karyaFormYearInvalid;
      }
    }
    if (creditRows.isEmpty) return l10n.karyaFormCreditRequired;
    final roles = creditRows.map((c) => c['role']).whereType<String>().toSet();
    if (kind == 'music' && !roles.contains('vocal')) {
      return l10n.karyaFormCreditVocalRequired;
    }
    // Film: cukup ≥1 kredit (role apa saja yang valid), termasuk other/producer.
    return null;
  }

  String? _readyCoverUrl() {
    if (_cover.isEmpty) return null;
    final slot = _cover.first;
    if (!slot.isReady) return null;
    return slot.uploaded?.url;
  }

  bool _coverBlocksSubmit(AppLocalizations l10n) {
    if (_cover.any((s) => s.uploading)) {
      showFToast(context: context, title: Text(l10n.karyaFormWaitUpload));
      return true;
    }
    if (_cover.any((s) => s.error)) {
      showFToast(
        context: context,
        title: Text(l10n.karyaFormRemoveFailedPhoto),
        variant: FToastVariant.destructive,
      );
      return true;
    }
    return false;
  }

  Future<Either<AttachmentUploadFailure, AttachmentUploadedImage>> _uploadCover(
    File file, {
    required bool isPrimary,
  }) async {
    try {
      final url = await ref.read(karyaApiProvider).uploadCover(file);
      return Either.right(
        AttachmentUploadedImage(url: url, providerFileId: url, isPrimary: true),
      );
    } on KaryaException catch (e) {
      return Either.left(AttachmentUploadFailure(e.message));
    }
  }

  Widget _coverField(AppLocalizations l10n) {
    final kind = _kind ?? 'music';
    final hint = switch (kind) {
      'film' => l10n.karyaFormCoverHintFilm,
      'book' => l10n.karyaFormCoverHintBook,
      _ => l10n.karyaFormCoverHintMusic,
    };
    return KaryaCoverUploadField(
      kind: kind,
      busy: _busy,
      images: _cover,
      hint: hint,
      onChanged: (next) => setState(() {
        _cover = next;
        noteDraftChanged();
      }),
      upload: _uploadCover,
    );
  }

  Map<String, dynamic>? _trailerAccessRow() {
    final raw = _trailerUrl.text.trim();
    if (raw.isEmpty) return null;
    final url = normalizeHttpsUrl(raw);
    if (url == null) return null;
    return {
      'kind': 'trailer',
      'label': 'Trailer',
      'url': url,
      'is_primary': false,
    };
  }

  /// Gabung trailer form cepat ke daftar akses edit; trailer dari field
  /// menggantikan entry kind trailer lama (satu trailer utama).
  List<Map<String, dynamic>> _accessRowsWithTrailer(
    List<Map<String, dynamic>> rows,
  ) {
    final trailer = _trailerAccessRow();
    // Field kosong: biarkan baris kind trailer dari daftar tautan.
    if (trailer == null) return rows;
    final withoutTrailer = [
      for (final row in rows)
        if (row['kind'] != 'trailer') row,
    ];
    // Field terisi: ganti semua trailer lama; jangan rebut primary tonton.
    return [...withoutTrailer, trailer];
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final kind = _kind;
    final title = _title.text.trim();

    if (!_isEdit) {
      final credit = _credits.first;
      final creditName = credit.name.text.trim();
      final clientError = _clientValidateNew(
        l10n: l10n,
        kind: kind,
        title: title,
        creditName: creditName,
      );
      if (clientError != null) {
        await showAppErrorSheet(context, message: clientError);
        return;
      }
      if (_coverBlocksSubmit(l10n)) return;
      final safeKind = kind!;
      final accessLinks = quickKaryaAccessLinks(
        kind: safeKind,
        primaryUrl: _primaryAccessUrl.text,
        listenLabel: l10n.karyaAccessKindListen,
        watchLabel: l10n.karyaAccessKindWatch,
        readLabel: l10n.karyaAccessKindRead,
        buyLabel: l10n.karyaAccessKindBuy,
        bookAccessKind: _bookAccessKind,
        trailerUrl: _trailerUrl.text,
      );
      if (accessLinks == null) {
        await showAppErrorSheet(
          context,
          message: l10n.karyaFormAccessUrlInvalid,
        );
        return;
      }
      setState(() => _busy = true);
      try {
        final payload = karyaPayloadWire(
          title: title,
          kind: safeKind,
          credits: [
            {
              'role': _defaultQuickCreditRole(safeKind),
              'name_text': creditName,
              if ((credit.kreatorId ?? '').isNotEmpty)
                'kreator_id': credit.kreatorId!,
            },
          ],
          coverUrl: _readyCoverUrl(),
          accessLinks: accessLinks,
          description: _description.text.trim(),
          filmType: safeKind == 'film' ? _filmType : null,
          bookType: safeKind == 'book' ? _bookType : null,
          musicAlbumTitle: safeKind == 'music' ? _album : null,
          related: _relatedTouched ? _related : null,
        );
        await ref.read(karyaApiProvider).submit({
          'kind': 'new',
          'payload': payload,
        });
        unawaited(
          AnalyticsService.instance.logKaryaContributeSubmit(
            mode: 'full',
            kind: safeKind,
            hasAlbum: safeKind == 'music' ? (_album ?? '').isNotEmpty : null,
          ),
        );
        await commitLocalDraft();
        if (!mounted) return;
        // Invalidate sebelum navigate supaya daftar usulan memuat item baru.
        ref.invalidate(karyaMineProvider);
        context.pushReplacement(KaryaRouter.proposals.path);
      } catch (error) {
        if (!mounted) return;
        final message = karyaErrorMessage(error);
        await showAppErrorSheet(
          context,
          message: message.isEmpty ? l10n.karyaLoadFailed : message,
        );
      } finally {
        if (mounted) setState(() => _busy = false);
      }
      return;
    }

    final yearRaw = _year.text.trim();
    final year = yearRaw.isEmpty ? null : int.tryParse(yearRaw);
    final sambasRows = <Map<String, String>>[];
    for (final row in _sambas) {
      final note = row.note.text.trim();
      if (note.isEmpty) continue;
      sambasRows.add({'type': row.type, 'note': note});
    }
    final creditRows = <Map<String, String>>[];
    for (final row in _credits) {
      final name = row.name.text.trim();
      if (name.isEmpty) continue;
      creditRows.add({
        'role': row.role,
        'name_text': name,
        if ((row.kreatorId ?? '').isNotEmpty) 'kreator_id': row.kreatorId!,
      });
    }
    final accessRows = <Map<String, dynamic>>[];
    for (final row in _access) {
      final label = row.label.text.trim();
      final urlRaw = row.url.text.trim();
      if (label.isEmpty || urlRaw.isEmpty) continue;
      final url = normalizeHttpsUrl(urlRaw);
      if (url == null) {
        await showAppErrorSheet(
          context,
          message: l10n.karyaFormAccessUrlInvalid,
        );
        return;
      }
      accessRows.add({
        'kind': row.kind,
        'label': label,
        'url': url,
        if (accessRows.isEmpty) 'is_primary': true,
      });
    }
    final clientError = _clientValidateEdit(
      l10n: l10n,
      kind: kind,
      title: title,
      yearRaw: yearRaw,
      creditRows: creditRows,
    );
    if (clientError != null) {
      await showAppErrorSheet(context, message: clientError);
      return;
    }
    if (_coverBlocksSubmit(l10n)) return;
    if (_coverOnly && _readyCoverUrl() == null) {
      await showAppErrorSheet(
        context,
        message: l10n.karyaCoverSubmitNeedImage,
      );
      return;
    }
    final trailerRaw = _trailerUrl.text.trim();
    if (kind == 'film' &&
        trailerRaw.isNotEmpty &&
        normalizeHttpsUrl(trailerRaw) == null) {
      await showAppErrorSheet(
        context,
        message: l10n.karyaFormAccessUrlInvalid,
      );
      return;
    }
    final safeKind = kind!;
    setState(() => _busy = true);
    try {
      final payload = karyaPayloadWire(
        title: title,
        year: year,
        kind: safeKind,
        sambasConnections: sambasRows,
        credits: creditRows,
        accessLinks: safeKind == 'film'
            ? _accessRowsWithTrailer(accessRows)
            : [
                for (final row in accessRows)
                  if (row['kind'] != 'trailer') row,
              ],
        description: _description.text.trim(),
        coverUrl: _readyCoverUrl(),
        filmType: safeKind == 'film' ? _filmType : null,
        bookType: safeKind == 'book' ? _bookType : null,
        musicAlbumTitle: safeKind == 'music' ? _album : null,
        related: _relatedTouched ? _related : null,
      );
      await ref.read(karyaApiProvider).submit({
        'kind': 'edit',
        'karya_id': widget.karyaId,
        'payload': payload,
      });
        unawaited(
          AnalyticsService.instance.logKaryaContributeSubmit(
            mode: _coverOnly ? 'cover' : 'full',
            kind: safeKind,
            hasAlbum: safeKind == 'music' ? (_album ?? '').isNotEmpty : null,
          ),
        );
      await commitLocalDraft();
      if (!mounted) return;
      ref.invalidate(karyaMineProvider);
      final coverSlug = widget.slug?.trim() ?? '';
      if (_coverOnly && coverSlug.isNotEmpty) {
        ref.invalidate(karyaBySlugProvider(coverSlug));
      }
      context.pop();
      showFToast(context: context, title: Text(l10n.karyaProposeSuccess));
    } catch (error) {
      if (!mounted) return;
      final message = karyaErrorMessage(error);
      await showAppErrorSheet(
        context,
        message: message.isEmpty ? l10n.karyaLoadFailed : message,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  List<OptionPickerItem<String>> _filmTypes(AppLocalizations l10n) => [
    OptionPickerItem(value: 'feature', label: l10n.karyaFilmTypeFeature),
    OptionPickerItem(value: 'short', label: l10n.karyaFilmTypeShort),
    OptionPickerItem(
      value: 'documentary',
      label: l10n.karyaFilmTypeDocumentary,
    ),
    OptionPickerItem(value: 'other', label: l10n.karyaFilmTypeOther),
  ];

  List<OptionPickerItem<String>> _bookTypes(AppLocalizations l10n) => [
    OptionPickerItem(value: 'novel', label: l10n.karyaBookTypeNovel),
    OptionPickerItem(value: 'poetry', label: l10n.karyaBookTypePoetry),
    OptionPickerItem(
      value: 'short_story',
      label: l10n.karyaBookTypeShortStory,
    ),
    OptionPickerItem(value: 'nonfiction', label: l10n.karyaBookTypeNonfiction),
    OptionPickerItem(value: 'other', label: l10n.karyaBookTypeOther),
  ];

  String _filmTypeLabel(AppLocalizations l10n, String? type) {
    if (type == null || type.isEmpty) return l10n.karyaFormFilmTypePick;
    for (final item in _filmTypes(l10n)) {
      if (item.value == type) return item.label;
    }
    return type;
  }

  String _bookTypeLabel(AppLocalizations l10n, String? type) {
    if (type == null || type.isEmpty) return l10n.karyaFormBookTypePick;
    for (final item in _bookTypes(l10n)) {
      if (item.value == type) return item.label;
    }
    return type;
  }

  Widget _filmTypePicker(AppLocalizations l10n) {
    return FTileGroup(
      children: [
        FTile(
          title: Text(_filmTypeLabel(l10n, _filmType)),
          subtitle: Text(l10n.karyaFormFilmType),
          suffix: Icon(
            FLucideIcons.chevronRight,
            size: 16,
            color: context.theme.colors.mutedForeground,
          ),
          onPress: _busy
              ? null
              : () async {
                  final picked = await showOptionPickerSheet<String>(
                    context,
                    title: l10n.karyaFormFilmType,
                    items: _filmTypes(l10n),
                  );
                  if (picked == null || !mounted) return;
                  setState(() => _filmType = picked);
                  noteDraftChanged();
                },
        ),
      ],
    );
  }

  Future<void> _openAlbumPicker() async {
    if (_busy) return;
    final slugs = <String>{
      for (final c in _credits)
        if ((c.kreatorSlug ?? '').isNotEmpty) c.kreatorSlug!,
    }.toList();
    final picked = await showAlbumPickerSheet(
      context,
      kreatorSlugs: slugs,
      current: _album,
    );
    if (picked == null || !mounted) return;
    final String? next;
    switch (picked) {
      case AlbumPickExisting(:final title):
        next = title;
        unawaited(
          AnalyticsService.instance.logKaryaAlbumPick(source: 'existing'),
        );
      case AlbumPickNew(:final title):
        next = title;
        unawaited(AnalyticsService.instance.logKaryaAlbumPick(source: 'new'));
      case AlbumPickClear():
        next = null;
    }
    setState(() => _album = next);
    noteDraftChanged();
  }

  Widget _albumPicker(AppLocalizations l10n) {
    final album = (_album ?? '').trim();
    return FTileGroup(
      children: [
        FTile(
          title: Text(album.isEmpty ? l10n.karyaFormAlbumPick : album),
          subtitle: Text(l10n.karyaFormAlbum),
          suffix: Icon(
            FLucideIcons.chevronRight,
            size: 16,
            color: context.theme.colors.mutedForeground,
          ),
          onPress: _busy ? null : () => unawaited(_openAlbumPicker()),
        ),
      ],
    );
  }

  Widget _bookTypePicker(AppLocalizations l10n) {
    return FTileGroup(
      children: [
        FTile(
          title: Text(_bookTypeLabel(l10n, _bookType)),
          subtitle: Text(l10n.karyaFormBookType),
          suffix: Icon(
            FLucideIcons.chevronRight,
            size: 16,
            color: context.theme.colors.mutedForeground,
          ),
          onPress: _busy
              ? null
              : () async {
                  final picked = await showOptionPickerSheet<String>(
                    context,
                    title: l10n.karyaFormBookType,
                    items: _bookTypes(l10n),
                  );
                  if (picked == null || !mounted) return;
                  setState(() => _bookType = picked);
                  noteDraftChanged();
                },
        ),
      ],
    );
  }

  List<OptionPickerItem<String>> _bookAccessKinds(AppLocalizations l10n) => [
    OptionPickerItem(value: 'read', label: l10n.karyaAccessKindRead),
    OptionPickerItem(value: 'buy', label: l10n.karyaAccessKindBuy),
  ];

  String _bookAccessKindLabel(AppLocalizations l10n) {
    for (final item in _bookAccessKinds(l10n)) {
      if (item.value == _bookAccessKind) return item.label;
    }
    return l10n.karyaAccessKindRead;
  }

  Widget _bookAccessKindPicker(AppLocalizations l10n) {
    return FTileGroup(
      children: [
        FTile(
          title: Text(_bookAccessKindLabel(l10n)),
          subtitle: Text(l10n.karyaFormBookAccessKind),
          suffix: Icon(
            FLucideIcons.chevronRight,
            size: 16,
            color: context.theme.colors.mutedForeground,
          ),
          onPress: _busy
              ? null
              : () async {
                  final picked = await showOptionPickerSheet<String>(
                    context,
                    title: l10n.karyaFormBookAccessKind,
                    items: _bookAccessKinds(l10n),
                  );
                  if (picked == null || !mounted) return;
                  setState(() => _bookAccessKind = picked);
                  noteDraftChanged();
                },
        ),
      ],
    );
  }

  List<OptionPickerItem<String>> _creditRoles(AppLocalizations l10n) {
    if (_kind == 'film') {
      return [
        OptionPickerItem(
          value: 'director',
          label: l10n.karyaCreditRoleDirector,
        ),
        OptionPickerItem(value: 'cast', label: l10n.karyaCreditRoleCast),
        OptionPickerItem(value: 'writer', label: l10n.karyaCreditRoleWriter),
        OptionPickerItem(
          value: 'producer',
          label: l10n.karyaCreditRoleProducer,
        ),
        OptionPickerItem(
          value: 'cinematographer',
          label: l10n.karyaCreditRoleCinematographer,
        ),
        OptionPickerItem(
          value: 'composer',
          label: l10n.karyaCreditRoleComposer,
        ),
        OptionPickerItem(value: 'other', label: l10n.karyaCreditRoleOther),
      ];
    }
    if (_kind == 'book') {
      return [
        OptionPickerItem(value: 'author', label: l10n.karyaCreditRoleAuthor),
        OptionPickerItem(
          value: 'translator',
          label: l10n.karyaCreditRoleTranslator,
        ),
        OptionPickerItem(value: 'editor', label: l10n.karyaCreditRoleEditor),
        OptionPickerItem(
          value: 'illustrator',
          label: l10n.karyaCreditRoleIllustrator,
        ),
        OptionPickerItem(
          value: 'publisher',
          label: l10n.karyaCreditRolePublisher,
        ),
        OptionPickerItem(value: 'other', label: l10n.karyaCreditRoleOther),
      ];
    }
    return [
      OptionPickerItem(value: 'vocal', label: l10n.karyaCreditRoleVocal),
      OptionPickerItem(value: 'feat', label: l10n.karyaCreditRoleFeat),
      OptionPickerItem(
        value: 'songwriter',
        label: l10n.karyaCreditRoleSongwriter,
      ),
      OptionPickerItem(value: 'composer', label: l10n.karyaCreditRoleComposer),
      OptionPickerItem(value: 'producer', label: l10n.karyaCreditRoleProducer),
      OptionPickerItem(value: 'arranger', label: l10n.karyaCreditRoleArranger),
      OptionPickerItem(
        value: 'band_member',
        label: l10n.karyaCreditRoleBandMember,
      ),
      OptionPickerItem(value: 'other', label: l10n.karyaCreditRoleOther),
    ];
  }

  List<OptionPickerItem<String>> _sambasTypes(AppLocalizations l10n) => [
    OptionPickerItem(
      value: 'creator_origin',
      label: l10n.karyaSambasTypeCreatorOrigin,
    ),
    OptionPickerItem(value: 'language', label: l10n.karyaSambasTypeLanguage),
    OptionPickerItem(value: 'location', label: l10n.karyaSambasTypeLocation),
    OptionPickerItem(value: 'theme', label: l10n.karyaSambasTypeTheme),
    OptionPickerItem(value: 'other', label: l10n.karyaSambasTypeOther),
  ];

  List<OptionPickerItem<String>> _accessKinds(AppLocalizations l10n) => [
    OptionPickerItem(value: 'listen', label: l10n.karyaAccessKindListen),
    OptionPickerItem(value: 'watch', label: l10n.karyaAccessKindWatch),
    if (_kind == 'film')
      OptionPickerItem(value: 'trailer', label: l10n.karyaAccessKindTrailer),
    OptionPickerItem(value: 'buy', label: l10n.karyaAccessKindBuy),
    OptionPickerItem(value: 'read', label: l10n.karyaAccessKindRead),
    OptionPickerItem(value: 'stream', label: l10n.karyaAccessKindStream),
    OptionPickerItem(value: 'official', label: l10n.karyaAccessKindOfficial),
    OptionPickerItem(value: 'other', label: l10n.karyaAccessKindOther),
  ];

  String _roleLabel(AppLocalizations l10n, String role) {
    for (final item in _creditRoles(l10n)) {
      if (item.value == role) return item.label;
    }
    return role;
  }

  String _sambasLabel(AppLocalizations l10n, String type) {
    for (final item in _sambasTypes(l10n)) {
      if (item.value == type) return item.label;
    }
    return type;
  }

  String _accessLabel(AppLocalizations l10n, String kind) {
    for (final item in _accessKinds(l10n)) {
      if (item.value == kind) return item.label;
    }
    return kind;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final slug = widget.slug;
    if (slug != null && slug.isNotEmpty && !_prefilled) {
      final entry = ref.watch(karyaBySlugProvider(slug)).asData?.value;
      if (entry != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || _prefilled) return;
          setState(() => _prefillFrom(entry));
        });
      }
    }

    final headerTitle = _coverOnly
        ? l10n.karyaCoverPageTitle
        : _isEdit
        ? l10n.karyaProposeEdit
        : switch (_kind) {
            'film' => l10n.karyaContributeFilm,
            'book' => l10n.karyaContributeBook,
            _ => l10n.karyaContributeMusic,
          };

    return FScaffold(
      childPad: true,
      header: FHeader.nested(
        title: Text(headerTitle),
        prefixes: [FHeaderAction.back(onPress: () => context.pop())],
        suffixes: [
          if (!_coverOnly && draftHasContent)
            Tooltip(
              message: l10n.contributeFormResetTooltip,
              child: FHeaderAction(
                icon: const Icon(FLucideIcons.trash),
                onPress: _resetForm,
              ),
            ),
        ],
      ),
      footer: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: FButton(
            onPress: _busy ? null : _submit,
            prefix: _busy ? const FCircularProgress() : null,
            child: Text(
              _busy ? l10n.karyaContributeBusy : l10n.karyaContributeSubmit,
            ),
          ),
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.only(bottom: 40),
        children: [
          if (_coverOnly)
            ..._coverOnlyFields(l10n)
          else if (_isEdit)
            ..._editFields(l10n)
          else
            ..._quickFields(l10n),
        ],
      ),
    );
  }

  List<Widget> _coverOnlyFields(AppLocalizations l10n) {
    return [
      Text(
        l10n.karyaCoverPageHint,
        style: context.theme.typography.body.sm.copyWith(
          color: context.theme.colors.mutedForeground,
        ),
      ),
      const Gap(16),
      _coverField(l10n),
    ];
  }

  List<Widget> _quickFields(AppLocalizations l10n) {
    final credit = _credits.first;
    final personLabel = switch (_kind) {
      'film' => l10n.karyaFormCreditNameFilm,
      'book' => l10n.karyaFormCreditNameBook,
      _ => l10n.karyaFormCreditNameMusic,
    };
    final titleHint = switch (_kind) {
      'film' => l10n.karyaFormTitleHintFilm,
      'book' => l10n.karyaFormTitleHintBook,
      _ => l10n.karyaFormTitleHintMusic,
    };
    final accessLabel = switch (_kind) {
      'film' => l10n.karyaFormWatchUrl,
      'book' => _bookAccessKind == 'buy'
          ? l10n.karyaFormBuyUrl
          : l10n.karyaFormReadUrl,
      _ => l10n.karyaFormListenUrl,
    };
    final accessHint = switch (_kind) {
      'film' => l10n.karyaFormWatchUrlHint,
      'book' => _bookAccessKind == 'buy'
          ? l10n.karyaFormBuyUrlHint
          : l10n.karyaFormReadUrlHint,
      _ => l10n.karyaFormListenUrlHint,
    };
    final creditName = credit.name.text.trim();
    return [
      Text(
        l10n.karyaFormQuickHint,
        style: context.theme.typography.body.sm.copyWith(
          color: context.theme.colors.mutedForeground,
        ),
      ),
      const Gap(12),
      FTextField(
        control: FTextFieldControl.managed(controller: _title),
        label: Text(l10n.karyaFormTitle),
        description: Text(titleHint),
      ),
      const Gap(8),
      FTileGroup(
        children: [
          FTile(
            title: Text(
              creditName.isEmpty ? l10n.karyaKreatorFieldPick : creditName,
            ),
            subtitle: Text(personLabel),
            suffix: Icon(
              FLucideIcons.chevronRight,
              size: 16,
              color: context.theme.colors.mutedForeground,
            ),
            onPress: _busy ? null : () => unawaited(_openKreatorPicker(0)),
          ),
        ],
      ),
      const Gap(8),
      PasteableUrlField(
        controller: _primaryAccessUrl,
        label: Text(accessLabel),
        description: Text(accessHint),
      ),
      const Gap(12),
      _coverField(l10n),
      OptionalFormSection(
        open:
            _filmType != null ||
            _bookType != null ||
            _bookAccessKind == 'buy' ||
            (_album?.trim().isNotEmpty ?? false) ||
            _trailerUrl.text.trim().isNotEmpty ||
            _description.text.trim().isNotEmpty ||
            _related.isNotEmpty,
        contents: [
          if (_kind == 'film') ...[
            l10n.karyaFormFilmType,
            l10n.karyaFormTrailerUrl,
          ] else if (_kind == 'book')
            l10n.karyaFormBookType
          else
            l10n.karyaFormAlbum,
          l10n.placeFormDescription,
          l10n.contentRelatedAdd,
        ],
        children: [
          if (_kind == 'film') ...[
            const Gap(8),
            _filmTypePicker(l10n),
          ],
          if (_kind == 'book') ...[
            const Gap(8),
            _bookTypePicker(l10n),
          ],
          if (_kind == 'music') ...[
            const Gap(8),
            _albumPicker(l10n),
          ],
          if (_kind == 'book') ...[
            const Gap(8),
            _bookAccessKindPicker(l10n),
          ],
          if (_kind == 'film') ...[
            const Gap(8),
            PasteableUrlField(
              controller: _trailerUrl,
              label: Text(l10n.karyaFormTrailerUrl),
              description: Text(l10n.karyaFormTrailerUrlHint),
            ),
          ],
          const Gap(8),
          AppMarkdownField(
            label: l10n.karyaFormDescription,
            value: _description.text,
            placeholder: l10n.karyaFormDescriptionHint,
            imagePurpose: 'karya',
            imageUploadPath: '/api/v1/karya/images',
            enabled: !_busy,
            onChanged: (next) {
              _description.text = next;
              setState(() {});
              noteDraftChanged();
            },
          ),
          ..._relatedFields(l10n),
        ],
      ),
    ];
  }

  List<Widget> _editFields(AppLocalizations l10n) {
    return [
      Text(
        l10n.karyaFormEditHint,
        style: context.theme.typography.body.sm.copyWith(
          color: context.theme.colors.mutedForeground,
        ),
      ),
      const Gap(12),
      _coverField(l10n),
      const Gap(12),
      FTextField(
        control: FTextFieldControl.managed(controller: _title),
        label: Text(l10n.karyaFormTitle),
        description: Text(l10n.karyaFormTitleHint),
      ),
      if (_kind == 'film') ...[
        const Gap(8),
        _filmTypePicker(l10n),
      ],
      if (_kind == 'book') ...[
        const Gap(8),
        _bookTypePicker(l10n),
      ],
      const Gap(8),
      FTextField(
        control: FTextFieldControl.managed(controller: _year),
        label: Text(l10n.karyaYear),
        description: Text(l10n.karyaFormYearHint),
        keyboardType: TextInputType.number,
      ),
      const Gap(12),
      Text(
        l10n.karyaCredits,
        style: context.theme.typography.body.sm.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      const Gap(4),
      Text(
        switch (_kind) {
          'film' => l10n.karyaFormCreditHintFilm,
          'book' => l10n.karyaFormCreditHintBook,
          _ => l10n.karyaFormCreditHintMusic,
        },
        style: context.theme.typography.body.sm.copyWith(
          color: context.theme.colors.mutedForeground,
          fontSize: 12,
        ),
      ),
      const Gap(8),
      for (var i = 0; i < _credits.length; i++) ...[
        if (i > 0) const Gap(8),
        FTileGroup(
          key: ValueKey(_credits[i].id),
          children: [
            FTile(
              title: Text(_roleLabel(l10n, _credits[i].role)),
              subtitle: Text(l10n.karyaFormCreditRole),
              suffix: _credits.length > 1
                  ? FButton.icon(
                      onPress: () => _removeCredit(i),
                      child: Icon(
                        FLucideIcons.trash,
                        semanticLabel: l10n.karyaFormRemoveCredit,
                      ),
                    )
                  : null,
              onPress: () async {
                final picked = await showOptionPickerSheet<String>(
                  context,
                  title: l10n.karyaFormCreditRole,
                  items: _creditRoles(l10n),
                );
                if (picked == null || !mounted) return;
                setState(() => _credits[i].role = picked);
              },
            ),
            FTile(
              title: Text(
                _credits[i].name.text.trim().isEmpty
                    ? l10n.karyaKreatorFieldPick
                    : _credits[i].name.text.trim(),
              ),
              subtitle: Text(l10n.karyaFormCreditName),
              suffix: Icon(
                FLucideIcons.chevronRight,
                size: 16,
                color: context.theme.colors.mutedForeground,
              ),
              onPress:
                  _busy ? null : () => unawaited(_openKreatorPicker(i)),
            ),
          ],
        ),
      ],
      const Gap(8),
      FTileGroup(
        children: [
          FTile(
            title: Text(l10n.karyaFormAddCredit),
            prefix: const Icon(FLucideIcons.plus, size: 18),
            onPress: _addCredit,
          ),
        ],
      ),
      if (_kind == 'music') ...[
        const Gap(8),
        _albumPicker(l10n),
      ],
      const Gap(12),
      Text(
        l10n.karyaAccess,
        style: context.theme.typography.body.sm.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      const Gap(4),
      Text(
        l10n.karyaFormAccessSectionHint,
        style: context.theme.typography.body.sm.copyWith(
          color: context.theme.colors.mutedForeground,
          fontSize: 12,
        ),
      ),
      const Gap(8),
      if (_kind == 'film') ...[
        PasteableUrlField(
          controller: _trailerUrl,
          label: Text(l10n.karyaFormTrailerUrl),
        ),
        const Gap(8),
      ],
      for (var i = 0; i < _access.length; i++) ...[
        if (i > 0) const Gap(8),
        FTileGroup(
          children: [
            FTile(
              title: Text(_accessLabel(l10n, _access[i].kind)),
              subtitle: Text(l10n.karyaFormAccessKind),
              suffix: FButton.icon(
                onPress: () => _removeAccess(i),
                child: Icon(
                  FLucideIcons.trash,
                  semanticLabel: l10n.karyaFormRemoveAccess,
                ),
              ),
              onPress: () async {
                final picked = await showOptionPickerSheet<String>(
                  context,
                  title: l10n.karyaFormAccessKind,
                  items: _accessKinds(l10n),
                );
                if (picked == null || !mounted) return;
                setState(() => _access[i].kind = picked);
              },
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: FTextField(
            control: FTextFieldControl.managed(controller: _access[i].label),
            label: Text(l10n.karyaFormAccessLabel),
          ),
        ),
        const Gap(8),
        PasteableUrlField(
          controller: _access[i].url,
          label: Text(l10n.karyaFormAccessUrl),
        ),
      ],
      const Gap(8),
      FTileGroup(
        children: [
          FTile(
            title: Text(l10n.karyaFormAddAccess),
            prefix: const Icon(FLucideIcons.plus, size: 18),
            onPress: _addAccess,
          ),
        ],
      ),
      const Gap(12),
      AppMarkdownField(
        label: l10n.karyaFormDescription,
        value: _description.text,
        placeholder: l10n.karyaFormDescriptionHint,
        imagePurpose: 'karya',
        imageUploadPath: '/api/v1/karya/images',
        enabled: !_busy,
        onChanged: (next) {
          _description.text = next;
          setState(() {});
          noteDraftChanged();
        },
      ),
      const Gap(12),
      Text(
        l10n.karyaSambasSectionOptional,
        style: context.theme.typography.body.sm.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      const Gap(4),
      Text(
        l10n.karyaFormSambasSectionHint,
        style: context.theme.typography.body.sm.copyWith(
          color: context.theme.colors.mutedForeground,
          fontSize: 12,
        ),
      ),
      const Gap(8),
      for (var i = 0; i < _sambas.length; i++) ...[
        if (i > 0) const Gap(8),
        FTileGroup(
          children: [
            FTile(
              title: Text(_sambasLabel(l10n, _sambas[i].type)),
              subtitle: Text(l10n.karyaSambasType),
              suffix: _sambas.length > 1
                  ? FButton.icon(
                      onPress: () => _removeSambas(i),
                      child: Icon(
                        FLucideIcons.trash,
                        semanticLabel: l10n.karyaFormRemoveSambas,
                      ),
                    )
                  : null,
              onPress: () async {
                final picked = await showOptionPickerSheet<String>(
                  context,
                  title: l10n.karyaSambasType,
                  items: _sambasTypes(l10n),
                );
                if (picked == null || !mounted) return;
                setState(() => _sambas[i].type = picked);
              },
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: FTextField(
            control: FTextFieldControl.managed(controller: _sambas[i].note),
            label: Text(l10n.karyaSambasNote),
            maxLines: 3,
          ),
        ),
      ],
      const Gap(8),
      FTileGroup(
        children: [
          FTile(
            title: Text(l10n.karyaFormAddSambas),
            prefix: const Icon(FLucideIcons.plus, size: 18),
            onPress: _addSambas,
          ),
        ],
      ),
      ..._relatedFields(l10n),
    ];
  }
}

class _KaryaCreditRowDraft {
  const _KaryaCreditRowDraft({
    required this.name,
    required this.role,
    this.kreatorId,
    this.kreatorSlug,
  });

  final String name;
  final String role;
  final String? kreatorId;
  final String? kreatorSlug;
}

class _KaryaSambasRowDraft {
  const _KaryaSambasRowDraft({required this.note, required this.type});

  final String note;
  final String type;
}

class _KaryaAccessRowDraft {
  const _KaryaAccessRowDraft({
    required this.label,
    required this.url,
    required this.kind,
  });

  final String label;
  final String url;
  final String kind;
}

class _KaryaDraft {
  const _KaryaDraft({
    required this.title,
    required this.year,
    required this.description,
    required this.trailerUrl,
    required this.primaryAccessUrl,
    required this.kind,
    required this.credits,
    required this.sambas,
    required this.access,
    this.filmType,
    this.bookType,
    this.albumTitle,
    this.bookAccessKind = 'read',
    this.cover = const [],
    this.related = const [],
    this.relatedTouched = false,
  });

  final String title;
  final String year;
  final String description;
  final String trailerUrl;
  final String primaryAccessUrl;
  final String? kind;
  final String? filmType;
  final String? bookType;
  final String? albumTitle;
  final String bookAccessKind;
  final List<_KaryaCreditRowDraft> credits;
  final List<_KaryaSambasRowDraft> sambas;
  final List<_KaryaAccessRowDraft> access;
  final List<AttachmentImageSlot> cover;
  final List<ContentRelatedLink> related;
  final bool relatedTouched;

  bool get hasContent {
    if (relatedTouched) return true;
    if (title.trim().isNotEmpty ||
        year.trim().isNotEmpty ||
        description.trim().isNotEmpty ||
        trailerUrl.trim().isNotEmpty ||
        primaryAccessUrl.trim().isNotEmpty ||
        (filmType ?? '').trim().isNotEmpty ||
        (bookType ?? '').trim().isNotEmpty ||
        (albumTitle ?? '').trim().isNotEmpty ||
        cover.isNotEmpty) {
      return true;
    }
    final creditFilled = credits.any((c) => c.name.trim().isNotEmpty);
    final sambasFilled = sambas.any((s) => s.note.trim().isNotEmpty);
    final accessFilled = access.any(
      (a) => a.label.trim().isNotEmpty || a.url.trim().isNotEmpty,
    );
    return creditFilled || sambasFilled || accessFilled;
  }
}
