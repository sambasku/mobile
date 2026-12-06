import 'dart:async';

import 'package:fpdart/fpdart.dart' hide State;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/services/analytics_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/state/form_draft_attachments.dart';
import '../../../shared/state/local_form_draft_store.dart';
import '../../../shared/utils/error_bottom_sheet.dart';
import '../../../shared/utils/form_draft_reset_sheet.dart';
import '../../../shared/widgets/attachment_images_field.dart';
import '../../../shared/widgets/image_crop_page.dart';
import '../../../shared/widgets/markdown/app_markdown_field.dart';
import '../../../shared/widgets/option_picker_sheet.dart';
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
  });

  final String? regionId;
  final String? layananId;
  final String? category;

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
  /// Null sampai user memilih (kecuali edit lewat query `category`).
  String? _category;
  String? _regionId;
  var _busy = false;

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
    unawaited(loadLocalDraft());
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
        'kind': widget.layananId == null ? 'new' : 'edit',
        if (widget.layananId != null) 'layanan_id': widget.layananId,
        'category': category,
        'name': _name.text.trim(),
        'phones': phones,
        'region_id': _regionId,
        if (logoUrl != null && logoUrl.isNotEmpty) 'logo_url': logoUrl,
        if (_address.text.trim().isNotEmpty) 'address_text': _address.text.trim(),
        if (_note.text.trim().isNotEmpty) 'note': _note.text.trim(),
        if (_description.text.trim().isNotEmpty)
          'description': _description.text.trim(),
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
        title: Text(l10n.layananPropose),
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
          FTextField(
            control: FTextFieldControl.managed(controller: _name),
            label: Text(l10n.layananName),
          ),
          const SizedBox(height: 12),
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
                    label: Text('${l10n.layananPhone} ${i + 1}'),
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
            const SizedBox(height: 6),
            FTextField(
              control: FTextFieldControl.managed(controller: _phones[i].note),
              label: Text(l10n.layananPhoneNote),
              hint: l10n.layananPhoneNoteHint,
            ),
            const SizedBox(height: 8),
          ],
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
  });

  final String name;
  final String address;
  final String note;
  final String description;
  final String? category;
  final String? regionId;
  final List<_LayananPhoneDraft> phones;
  final List<AttachmentImageSlot> logo;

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
        phones.length > 1;
  }
}
