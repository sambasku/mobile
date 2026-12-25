import 'dart:async';

import 'package:fpdart/fpdart.dart' hide State;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

import '../../../core/services/analytics_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/models/content_related_link.dart';
import '../../../shared/state/form_draft_attachments.dart';
import '../../../shared/state/local_form_draft_store.dart';
import '../../../shared/utils/content_related_nav.dart';
import '../../../shared/utils/error_bottom_sheet.dart';
import '../../../shared/utils/form_draft_reset_sheet.dart';
import '../../../shared/widgets/attachment_images_field.dart';
import '../../../shared/widgets/content_related_picker_sheet.dart';
import '../../../shared/widgets/image_crop_page.dart';
import '../../../shared/widgets/markdown/app_markdown_field.dart';
import '../../../shared/widgets/option_picker_sheet.dart';
import '../../../shared/widgets/optional_form_section.dart';
import '../../explore/domain/entities/region.dart';
import '../../explore/presentation/providers/regions_providers.dart';
import '../data/layanan_api.dart';
import '../domain/layanan.dart';
import '../layanan_router.dart';
import 'layanan_providers.dart';

class _PhoneDraft {
  _PhoneDraft()
      : phone = TextEditingController(),
        note = TextEditingController();

  final TextEditingController phone;
  final TextEditingController note;

  void dispose() {
    phone.dispose();
    note.dispose();
  }
}

class LayananContributePage extends ConsumerStatefulWidget {
  const LayananContributePage({
    super.key,
    this.regionId,
    this.layananId,
    this.category,
    this.layananSlug,
  });

  final String? regionId;
  final String? layananId;
  final String? category;

  /// Prefill `related` dari detail published saat usul perbaikan.
  final String? layananSlug;

  @override
  ConsumerState<LayananContributePage> createState() =>
      _LayananContributePageState();
}

class _LayananContributePageState extends ConsumerState<LayananContributePage>
    with LocalDraftKeeper<_LayananDraft> {
  static const _maxPhones = 5;

  final _name = TextEditingController();
  final _address = TextEditingController();
  final _note = TextEditingController();
  final _description = TextEditingController();
  final _phones = <_PhoneDraft>[_PhoneDraft()];
  List<AttachmentImageSlot> _logo = const [];
  List<ContentRelatedLink> _related = const [];
  bool _relatedTouched = false;
  var _prefillApplied = false;

  /// Data tayang saat usul perbaikan; dipakai mengirim ulang kolom yang
  /// tidak ada di form (titik peta, desa) supaya tidak terhapus.
  LayananEntry? _published;
  /// Null sampai user memilih (kecuali edit lewat query `category`).
  String? _category;
  String? _regionId;
  var _busy = false;

  bool get _isEdit => widget.layananId != null && widget.layananId!.isNotEmpty;

  @override
  String get draftKey => 'layanan:${widget.layananId ?? 'new'}';

  @override
  bool get draftHasContent => captureDraft().hasContent;

  @override
  String get draftToken => [
    _name.text,
    _address.text,
    _note.text,
    _description.text,
    _category,
    _regionId,
    for (final row in _phones) '${row.phone.text}\u0001${row.note.text}',
    for (final image in _logo)
      '${image.id}|${image.localPath}|${image.uploaded?.url}',
    if (_relatedTouched)
      for (final r in _related) '${r.kind}|${r.id}|${r.title}',
  ].join('\u0001');

  @override
  _LayananDraft captureDraft() => _LayananDraft(
    name: _name.text,
    address: _address.text,
    note: _note.text,
    description: _description.text,
    category: _category,
    regionId: _regionId,
    phones: [
      for (final row in _phones)
        _LayananPhoneDraft(
          phone: row.phone.text,
          note: row.note.text,
        ),
    ],
    logo: draftAttachmentSlots(_logo),
    related: List<ContentRelatedLink>.from(_related),
    relatedTouched: _relatedTouched,
  );

  @override
  void restoreDraft(_LayananDraft draft) {
    _name.text = draft.name;
    _address.text = draft.address;
    _note.text = draft.note;
    _description.text = draft.description;
    _category = draft.category;
    _regionId = draft.regionId;
    _logo = draft.logo;
    for (final row in _phones) {
      unwatchDraftControllers([row.phone, row.note]);
      row.dispose();
    }
    _phones
      ..clear()
      ..addAll(
        draft.phones.map((p) {
          final d = _PhoneDraft();
          d.phone.text = p.phone;
          d.note.text = p.note;
          return d;
        }),
      );
    if (_phones.isEmpty) {
      _phones.add(_PhoneDraft());
    }
    for (final row in _phones) {
      watchDraftControllers([row.phone, row.note]);
    }
    _related = List<ContentRelatedLink>.from(draft.related);
    _relatedTouched = draft.relatedTouched;
  }

  @override
  void onLocalDraftRestored() {
    if (mounted) setState(() {});
  }

  @override
  Map<String, dynamic> encodeDraft(_LayananDraft draft) => {
    'name': draft.name,
    'address': draft.address,
    'note': draft.note,
    'description': draft.description,
    'category': draft.category,
    'regionId': draft.regionId,
    'phones': [
      for (final phone in draft.phones)
        {'phone': phone.phone, 'note': phone.note},
    ],
    'logo': encodeAttachmentSlotsForDraft(draft.logo),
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
  _LayananDraft? decodeDraft(Map<String, dynamic> map) {
    final phonesRaw = map['phones'];
    final phones = <_LayananPhoneDraft>[];
    if (phonesRaw is List) {
      for (final item in phonesRaw) {
        if (item is! Map) continue;
        phones.add(
          _LayananPhoneDraft(
            phone: item['phone']?.toString() ?? '',
            note: item['note']?.toString() ?? '',
          ),
        );
      }
    }
    return _LayananDraft(
      name: map['name']?.toString() ?? '',
      address: map['address']?.toString() ?? '',
      note: map['note']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      category: map['category']?.toString(),
      regionId: map['regionId']?.toString(),
      phones: phones,
      logo: decodeAttachmentSlotsFromDraft(map['logo']),
      related: ContentRelatedLink.listFromJson(map['related']),
      relatedTouched: map['relatedTouched'] == true,
    );
  }

  void _applyRouteDefaults() {
    final incoming = widget.category;
    // Slug dari deep link; slug yang tidak ada di master ditolak API saat kirim.
    _category = (incoming != null && incoming.isNotEmpty) ? incoming : null;
    _regionId = widget.regionId;
  }

  void _clearFormEmpty() {
    _name.clear();
    _address.clear();
    _note.clear();
    _description.clear();
    _logo = const [];
    for (final row in _phones) {
      unwatchDraftControllers([row.phone, row.note]);
      row.dispose();
    }
    _phones
      ..clear()
      ..add(_PhoneDraft());
    for (final row in _phones) {
      watchDraftControllers([row.phone, row.note]);
    }
    _applyRouteDefaults();
    _related = const [];
    _relatedTouched = false;
    final published = _published;
    if (published != null) {
      _applyPublished(published);
      _related = List<ContentRelatedLink>.from(published.related);
    }
  }

  bool get _isUntouched =>
      _logo.isEmpty &&
      [
        _name,
        _address,
        _note,
        _description,
        for (final row in _phones) ...[row.phone, row.note],
      ].every((c) => c.text.trim().isEmpty);

  /// Isi form dari layanan tayang supaya usul perbaikan tinggal mengubah yang
  /// salah. API mengganti seluruh data, jadi kolom kosong ikut menghapus.
  void _applyPublished(LayananEntry entry) {
    _name.text = entry.name;
    _address.text = entry.addressText ?? '';
    _note.text = entry.note ?? '';
    _description.text = entry.description ?? '';
    _category = entry.category;
    _regionId = entry.regionId;
    for (final row in _phones) {
      unwatchDraftControllers([row.phone, row.note]);
      row.dispose();
    }
    _phones
      ..clear()
      ..addAll([
        for (final phone in entry.phones)
          _PhoneDraft()
            ..phone.text = phone.phone
            ..note.text = phone.note ?? '',
      ]);
    if (_phones.isEmpty) _phones.add(_PhoneDraft());
    for (final row in _phones) {
      watchDraftControllers([row.phone, row.note]);
    }
    final logoUrl = entry.logoUrl?.trim() ?? '';
    if (logoUrl.isNotEmpty) {
      _logo = [
        AttachmentImageSlot(
          id: 'logo-existing',
          localPath: '',
          uploaded: AttachmentUploadedImage(
            url: logoUrl,
            providerFileId: logoUrl,
            isPrimary: true,
          ),
        ),
      ];
    }
  }

  Future<void> _loadPrefill() async {
    if (_prefillApplied || !mounted) return;
    final slug = widget.layananSlug?.trim();
    if (slug == null || slug.isEmpty) return;
    try {
      final entry = await ref.read(layananApiProvider).bySlug(slug);
      if (!mounted || entry == null) return;
      _prefillApplied = true;
      setState(() {
        _published = entry;
        // Draft yang sudah dipulihkan menang atas data tayang.
        if (_isUntouched) _applyPublished(entry);
        if (!_relatedTouched && _related.isEmpty) {
          _related = List<ContentRelatedLink>.from(entry.related);
        }
      });
      sealDraftBaseline();
    } catch (_) {
      if (mounted) _prefillApplied = true;
    }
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

  Future<void> _resetForm() async {
    if (!draftHasContent) return;
    final l10n = AppLocalizations.of(context);
    final ok = await confirmFormDraftReset(context, l10n);
    if (!ok || !mounted) return;
    _clearFormEmpty();
    await abandonLocalDraft();
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _applyRouteDefaults();
    watchDraftControllers([_name, _address, _note, _description]);
    for (final row in _phones) {
      watchDraftControllers([row.phone, row.note]);
    }
    // Draft dulu, baru data tayang: draft tidak boleh menimpa hasil prefill.
    unawaited(loadLocalDraft().then((_) => _loadPrefill()));
    Future<void>.microtask(() {
      if (!mounted) return;
      unawaited(AnalyticsService.instance.logLayananContributeOpen());
    });
  }

  @override
  void dispose() {
    disposeLocalDraftBindings();
    _name.dispose();
    _address.dispose();
    _note.dispose();
    _description.dispose();
    for (final row in _phones) {
      row.dispose();
    }
    super.dispose();
  }

  void _addPhone() {
    if (_phones.length >= _maxPhones) return;
    final row = _PhoneDraft();
    watchDraftControllers([row.phone, row.note]);
    setState(() => _phones.add(row));
    noteDraftChanged();
  }

  void _removePhone(int index) {
    if (_phones.length <= 1) return;
    final row = _phones[index];
    unwatchDraftControllers([row.phone, row.note]);
    setState(() {
      _phones.removeAt(index).dispose();
    });
    noteDraftChanged();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    if (_logo.any((s) => s.uploading)) {
      showFToast(context: context, title: Text(l10n.layananWaitUpload));
      return;
    }
    if (_logo.any((s) => s.error)) {
      showFToast(
        context: context,
        title: Text(l10n.layananRemoveFailedLogo),
        variant: FToastVariant.destructive,
      );
      return;
    }
    final phones = <Map<String, String?>>[];
    for (final row in _phones) {
      final phone = row.phone.text.trim();
      if (phone.length < 8) continue;
      // WhatsApp di detail diisi otomatis dari nomor telepon.
      phones.add({
        'phone': phone,
        if (row.note.text.trim().isNotEmpty) 'note': row.note.text.trim(),
      });
    }
    final category = _category;
    if (category == null ||
        _name.text.trim().length < 3 ||
        phones.isEmpty ||
        _regionId == null) {
      await showAppErrorSheet(context, message: l10n.layananFormInvalid);
      return;
    }
    final logoUrl = _logo.isNotEmpty && _logo.first.isReady
        ? _logo.first.uploaded?.url
        : null;
    setState(() => _busy = true);
    try {
      await ref.read(layananApiProvider).submit({
        'kind': _isEdit ? 'edit' : 'new',
        if (_isEdit) 'layanan_id': widget.layananId,
        'category': category,
        'name': _name.text.trim(),
        'phones': phones,
        'region_id': _regionId,
        if (logoUrl != null && logoUrl.isNotEmpty) 'logo_url': logoUrl,
        if (_address.text.trim().isNotEmpty) 'address_text': _address.text.trim(),
        if (_note.text.trim().isNotEmpty) 'note': _note.text.trim(),
        if (_description.text.trim().isNotEmpty)
          'description': _description.text.trim(),
        ...layananUntouchedWire(_published, regionId: _regionId),
        ...layananContributionRelatedWire(
          _relatedTouched ? _related : null,
        ),
      });
      unawaited(AnalyticsService.instance.logLayananContributeSubmit());
      await commitLocalDraft();
      if (!mounted) return;
      // Invalidate sebelum navigate supaya daftar usulan memuat item baru.
      ref.invalidate(layananMineProvider);
      context.pushReplacement(LayananRouter.proposals.path);
    } catch (error) {
      if (!mounted) return;
      final message = layananErrorMessage(error);
      await showAppErrorSheet(
        context,
        message: message.isEmpty ? l10n.layananLoadFailed : message,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final kecamatan = ref.watch(regionsKecamatanProvider);
    final regions = kecamatan.value ?? const <Region>[];
    final regionName = regions.cast<Region?>().firstWhere(
      (r) => r!.id == _regionId,
      orElse: () => null,
    )?.name;
    return FScaffold(
      childPad: true,
      header: FHeader.nested(
        title: Text(_isEdit ? l10n.layananProposeEdit : l10n.layananPropose),
        prefixes: [FHeaderAction.back(onPress: () => context.pop())],
        suffixes: [
          if (draftHasContent)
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
            child: Text(_busy ? l10n.layananSending : l10n.layananSubmit),
          ),
        ),
      ),
      // Horizontal dari childPad FScaffold - jangan dobel padding ListView.
      child: ListView(
        padding: const EdgeInsets.only(bottom: 40),
        children: [
          FTextField(
            control: FTextFieldControl.managed(controller: _name),
            label: Text(l10n.layananName),
          ),
          const SizedBox(height: 12),
          FTileGroup(
            children: [
              FTile(
                title: Text(
                  layananCategoryById(
                        ref.watch(layananCategoriesProvider).value,
                        _category ?? '',
                      )?.name ??
                      l10n.layananPickCategory,
                ),
                subtitle: Text(l10n.layananCategory),
                onPress: () async {
                  // Kategori arsip hanya tampil bila sedang dipakai (mode edit).
                  final options = (ref.read(layananCategoriesProvider).value ??
                          const <LayananCategoryOption>[])
                      .where((c) => !c.isArchived || c.id == _category);
                  final picked = await showOptionPickerSheet<String>(
                    context,
                    title: l10n.layananCategory,
                    items: [
                      for (final c in options)
                        OptionPickerItem(
                          value: c.id,
                          label: c.name,
                          selected: _category == c.id,
                        ),
                    ],
                  );
                  if (picked != null) setState(() => _category = picked);
                },
              ),
              FTile(
                title: Text(regionName ?? l10n.layananPickKecamatan),
                subtitle: Text(l10n.layananKecamatan),
                onPress: () async {
                  final picked = await showOptionPickerSheet<String>(
                    context,
                    title: l10n.layananPickKecamatan,
                    searchable: true,
                    searchHint: l10n.layananPickKecamatan,
                    items: [
                      for (final region in regions)
                        OptionPickerItem(
                          value: region.id,
                          label: region.name,
                          selected: region.id == _regionId,
                        ),
                    ],
                  );
                  if (picked != null) setState(() => _regionId = picked);
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.layananPhone,
                  style: context.theme.typography.body.sm.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '${_phones.length}/$_maxPhones',
                style: context.theme.typography.body.xs.copyWith(
                  color: context.theme.colors.mutedForeground,
                ),
              ),
              if (_phones.length < _maxPhones)
                FButton.icon(
                  variant: .ghost,
                  onPress: _addPhone,
                  child: Icon(
                    FLucideIcons.plus,
                    size: 16,
                    semanticLabel: l10n.layananAddPhone,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          for (var i = 0; i < _phones.length; i++) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: FTextField(
                    control:
                        FTextFieldControl.managed(controller: _phones[i].phone),
                    label: _phones.length > 1
                        ? Text('${l10n.layananPhone} ${i + 1}')
                        : null,
                    hint: '0812xxxxxxx',
                    keyboardType: TextInputType.phone,
                  ),
                ),
                if (_phones.length > 1) ...[
                  const SizedBox(width: 4),
                  FButton.icon(
                    variant: .ghost,
                    onPress: () => _removePhone(i),
                    child: Icon(
                      FLucideIcons.trash,
                      size: 16,
                      semanticLabel: l10n.layananRemovePhone,
                    ),
                  ),
                ],
              ],
            ),
            // Keterangan baru berguna untuk membedakan beberapa nomor.
            if (_phones.length > 1 || _phones[i].note.text.isNotEmpty) ...[
              const SizedBox(height: 6),
              FTextField(
                control: FTextFieldControl.managed(controller: _phones[i].note),
                label: Text(l10n.layananPhoneNote),
                hint: l10n.layananPhoneNoteHint,
              ),
            ],
            const SizedBox(height: 8),
          ],
          OptionalFormSection(
            open:
                _isEdit ||
                _logo.isNotEmpty ||
                _related.isNotEmpty ||
                [
                  _address,
                  _note,
                  _description,
                ].any((c) => c.text.trim().isNotEmpty),
            contents: [
              l10n.layananLogoContents,
              l10n.usahaFormAddressContents,
              l10n.layananNoteContents,
              l10n.placeFormDescription,
            ],
            children: [
              Text(
                l10n.layananLogo,
                style: context.theme.typography.body.sm,
              ),
              const SizedBox(height: 8),
              AttachmentImagesField(
                busy: _busy,
                maxImages: 1,
                maxSizeMb: 5,
                lockedAspectRatio: kCropAspectRatioSquare,
                images: _logo,
                onChanged: (next) => setState(() {
                  _logo = next;
                  noteDraftChanged();
                }),
                upload: (file, {required bool isPrimary}) async {
                  try {
                    final url =
                        await ref.read(layananApiProvider).uploadImage(file);
                    return Either.right(
                      AttachmentUploadedImage(
                        url: url,
                        providerFileId: url,
                        isPrimary: true,
                      ),
                    );
                  } on LayananException catch (e) {
                    return Either.left(AttachmentUploadFailure(e.message));
                  }
                },
              ),
              const SizedBox(height: 12),
              FTextField(
                control: FTextFieldControl.managed(controller: _address),
                label: Text(l10n.layananAddress),
                minLines: 1,
                maxLines: 4,
              ),
              const SizedBox(height: 12),
              FTextField(
                control: FTextFieldControl.managed(controller: _note),
                label: Text(l10n.layananNote),
                maxLines: 3,
              ),
              const SizedBox(height: 12),
              AppMarkdownField(
                label: l10n.layananFormDescription,
                value: _description.text,
                placeholder: l10n.layananFormDescriptionHint,
                imagePurpose: 'layanan',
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
        ],
      ),
    );
  }
}

class _LayananPhoneDraft {
  const _LayananPhoneDraft({required this.phone, required this.note});

  final String phone;
  final String note;
}

class _LayananDraft {
  const _LayananDraft({
    required this.name,
    required this.address,
    required this.note,
    required this.description,
    required this.category,
    required this.regionId,
    required this.phones,
    required this.logo,
    this.related = const [],
    this.relatedTouched = false,
  });

  final String name;
  final String address;
  final String note;
  final String description;
  final String? category;
  final String? regionId;
  final List<_LayananPhoneDraft> phones;
  final List<AttachmentImageSlot> logo;
  final List<ContentRelatedLink> related;
  final bool relatedTouched;

  bool get hasContent {
    final phoneFilled = phones.any(
      (p) => p.phone.trim().isNotEmpty || p.note.trim().isNotEmpty,
    );
    return name.trim().isNotEmpty ||
        address.trim().isNotEmpty ||
        note.trim().isNotEmpty ||
        description.trim().isNotEmpty ||
        logo.isNotEmpty ||
        category != null ||
        phoneFilled ||
        phones.length > 1 ||
        relatedTouched ||
        related.isNotEmpty;
  }
}
