import 'dart:async';

import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../core/utils/https_url.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/state/form_draft_attachments.dart';
import '../../../../shared/state/local_form_draft_store.dart';
import '../../../../shared/models/content_related_link.dart';
import '../../../../shared/utils/content_related_nav.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../../shared/utils/form_draft_reset_sheet.dart';
import '../../../../shared/widgets/attachment_images_field.dart';
import '../../../../shared/widgets/content_related_picker_sheet.dart';
import '../../../../shared/widgets/markdown/app_markdown_field.dart';
import '../../../../shared/widgets/option_picker_sheet.dart';
import '../../../../shared/widgets/optional_form_section.dart';
import '../../../../shared/widgets/pasteable_url_field.dart';
import '../../../explore/domain/entities/region.dart';
import '../../../explore/presentation/pages/place_pin_picker_page.dart';
import '../../../explore/presentation/providers/regions_providers.dart';
import '../../domain/entities/usaha.dart';
import '../../usaha_router.dart';
import '../providers/usaha_providers.dart';
import '../usaha_labels.dart';

enum UsahaContributeMode { create, edit }

/// Form usulan usaha baru ATAU usulan perubahan (prefill).
/// Create: boleh anonim. Edit: wajib login, data dari detail.
class UsahaContributePage extends ConsumerStatefulWidget {
  const UsahaContributePage({
    super.key,
    this.mode = UsahaContributeMode.create,
    this.slug,
    this.initialPoint,
  });

  final UsahaContributeMode mode;
  final String? slug;

  /// Titik awal mode create (shortcut pegman); menimpa titik draft.
  final LatLng? initialPoint;

  @override
  ConsumerState<UsahaContributePage> createState() =>
      _UsahaContributePageState();
}

class _UsahaContributePageState extends ConsumerState<UsahaContributePage>
    with LocalDraftKeeper<_UsahaDraft> {
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _address = TextEditingController();
  final _phone = TextEditingController();
  final _website = TextEditingController();
  final _social = TextEditingController();

  String? _categoryId;
  String? _categoryName;
  UsahaKind _kind = UsahaKind.product;
  Region? _kecamatan;
  Region? _desa;
  LatLng? _point;
  List<AttachmentImageSlot> _cover = const [];
  List<ContentRelatedLink> _related = const [];
  bool _relatedTouched = false;
  bool _wantsClaim = false;
  bool _submitting = false;
  bool _prefilled = false;

  /// Snapshot field awal (mode edit) untuk deteksi `fields` yang berubah.
  Map<String, String?> _baseline = const {};

  bool get _isEdit => widget.mode == UsahaContributeMode.edit;

  @override
  String get draftKey => 'usaha:${widget.mode.name}:${widget.slug ?? 'new'}';

  @override
  bool get draftHasContent => captureDraft().hasContent;

  @override
  String get draftToken => [
    _name.text,
    _description.text,
    _address.text,
    _phone.text,
    _website.text,
    _social.text,
    _categoryId,
    _kind.name,
    _kecamatan?.id,
    _desa?.id,
    _point?.latitude,
    _point?.longitude,
    _wantsClaim,
    for (final image in _cover)
      '${image.id}|${image.localPath}|${image.uploaded?.url}',
    if (_relatedTouched)
      for (final r in _related) '${r.kind}|${r.id}|${r.title}',
  ].join('\u0001');

  @override
  _UsahaDraft captureDraft() => _UsahaDraft(
    name: _name.text,
    description: _description.text,
    address: _address.text,
    phone: _phone.text,
    website: _website.text,
    social: _social.text,
    categoryId: _categoryId,
    categoryName: _categoryName,
    kind: _kind,
    kecamatan: _kecamatan,
    desa: _desa,
    lat: _point?.latitude,
    lng: _point?.longitude,
    cover: draftAttachmentSlots(_cover),
    wantsClaim: _wantsClaim,
    related: List<ContentRelatedLink>.from(_related),
    relatedTouched: _relatedTouched,
  );

  @override
  void restoreDraft(_UsahaDraft draft) {
    _prefilled = true;
    _name.text = draft.name;
    _description.text = draft.description;
    _address.text = draft.address;
    _phone.text = draft.phone;
    _website.text = draft.website;
    _social.text = draft.social;
    _categoryId = draft.categoryId;
    _categoryName = draft.categoryName;
    _kind = draft.kind;
    _kecamatan = draft.kecamatan;
    _desa = draft.desa;
    _cover = draft.cover;
    _wantsClaim = draft.wantsClaim;
    if (draft.lat != null && draft.lng != null) {
      _point = LatLng(draft.lat!, draft.lng!);
    }
    _related = List<ContentRelatedLink>.from(draft.related);
    _relatedTouched = draft.relatedTouched;
  }

  @override
  void onLocalDraftRestored() {
    if (mounted) setState(() {});
  }

  @override
  Map<String, dynamic> encodeDraft(_UsahaDraft draft) => {
    'name': draft.name,
    'description': draft.description,
    'address': draft.address,
    'phone': draft.phone,
    'website': draft.website,
    'social': draft.social,
    'categoryId': draft.categoryId,
    'categoryName': draft.categoryName,
    'kind': draft.kind.name,
    'kecamatan': _regionToDraftJson(draft.kecamatan),
    'desa': _regionToDraftJson(draft.desa),
    'lat': draft.lat,
    'lng': draft.lng,
    'cover': encodeAttachmentSlotsForDraft(draft.cover),
    'wantsClaim': draft.wantsClaim,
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
  _UsahaDraft? decodeDraft(Map<String, dynamic> map) {
    final kindName = map['kind']?.toString();
    var kind = UsahaKind.product;
    for (final value in UsahaKind.values) {
      if (value.name == kindName) {
        kind = value;
        break;
      }
    }
    return _UsahaDraft(
      name: map['name']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      address: map['address']?.toString() ?? '',
      phone: map['phone']?.toString() ?? '',
      website: map['website']?.toString() ?? '',
      social: map['social']?.toString() ?? '',
      categoryId: map['categoryId']?.toString(),
      categoryName: map['categoryName']?.toString(),
      kind: kind,
      kecamatan: _regionFromDraftJson(map['kecamatan']),
      desa: _regionFromDraftJson(map['desa']),
      lat: (map['lat'] as num?)?.toDouble(),
      lng: (map['lng'] as num?)?.toDouble(),
      cover: decodeAttachmentSlotsFromDraft(map['cover']),
      wantsClaim: map['wantsClaim'] == true,
      related: ContentRelatedLink.listFromJson(map['related']),
      relatedTouched: map['relatedTouched'] == true,
    );
  }

  @override
  void initState() {
    super.initState();
    watchDraftControllers([
      _name,
      _description,
      _address,
      _phone,
      _website,
      _social,
    ]);
    final preset = widget.mode == UsahaContributeMode.create
        ? widget.initialPoint
        : null;
    if (preset != null) _point = preset;
    unawaited(
      loadLocalDraft().then((_) {
        // Draft lama boleh memuat titik lain; titik pilihan user menang.
        if (preset != null && mounted) setState(() => _point = preset);
      }),
    );
    unawaited(AnalyticsService.instance.logUsahaContributeOpen());
  }

  void _applyUsaha(Usaha usaha) {
    if (_prefilled) return;
    _prefilled = true;
    _name.text = usaha.name;
    _description.text = usaha.description ?? '';
    _address.text = usaha.addressText ?? '';
    _phone.text = usaha.phone ?? usaha.whatsapp ?? '';
    _website.text = usaha.website ?? '';
    _social.text = usaha.socialUrl ?? '';
    _categoryId = usaha.categoryId ?? usaha.category?.id;
    _categoryName = usaha.category?.name;
    _kind = usaha.kind;
    if (usaha.hasCoordinates) {
      _point = LatLng(usaha.lat!, usaha.lng!);
    }
    if (usaha.coverUrl != null && usaha.coverUrl!.trim().isNotEmpty) {
      _cover = [
        AttachmentImageSlot(
          id: 'cover-existing',
          localPath: '',
          uploaded: AttachmentUploadedImage(
            url: usaha.coverUrl!,
            providerFileId: usaha.coverUrl!,
            isPrimary: true,
          ),
        ),
      ];
    }
    _related = List<ContentRelatedLink>.from(usaha.related);
    _relatedTouched = false;
    _baseline = _baselineFromUsaha(usaha);
  }

  /// Snapshot field published untuk deteksi `fields` - tanpa timpa form.
  Map<String, String?> _baselineFromUsaha(Usaha usaha) {
    final phone = (usaha.phone ?? usaha.whatsapp)?.trim();
    final description = usaha.description?.trim();
    final address = usaha.addressText?.trim();
    final website = usaha.website?.trim();
    final social = usaha.socialUrl?.trim();
    return {
      'name': usaha.name.trim(),
      'description': (description == null || description.isEmpty)
          ? null
          : description,
      'categoryId': usaha.categoryId ?? usaha.category?.id,
      'kind': usaha.kind.name,
      'addressText': (address == null || address.isEmpty) ? null : address,
      'phone': (phone == null || phone.isEmpty) ? null : phone,
      'website': (website == null || website.isEmpty) ? null : website,
      'socialUrl': (social == null || social.isEmpty) ? null : social,
      'coverUrl': usaha.coverUrl,
      'regionId': usaha.regionId,
      'villageId': usaha.villageId,
      ...usahaSuggestEditCoordBaseline(lat: usaha.lat, lng: usaha.lng),
    };
  }

  Future<void> _resolveRegionsForEdit(Usaha usaha) async {
    final regionsAsync = await ref.read(regionsProvider.future);
    final regions = regionsAsync ?? const <Region>[];
    if (!mounted) return;
    Region? kec;
    for (final r in regions.where((r) => r.type == RegionType.kecamatan)) {
      if (r.id == usaha.regionId) {
        kec = r;
        break;
      }
    }
    Region? desa;
    if (kec != null && usaha.villageId != null) {
      for (final v in regions.where(
        (r) => r.type == RegionType.desa && r.parentId == kec!.id,
      )) {
        if (v.id == usaha.villageId) {
          desa = v;
          break;
        }
      }
    }
    setState(() {
      _kecamatan = kec;
      _desa = desa;
    });
  }

  @override
  void dispose() {
    disposeLocalDraftBindings();
    _name.dispose();
    _description.dispose();
    _address.dispose();
    _phone.dispose();
    _website.dispose();
    _social.dispose();
    super.dispose();
  }

  void _warn(String message) {
    showAppErrorSheet(
      context,
      title: AppLocalizations.of(context).usahaFormIncompleteTitle,
      message: message,
    );
  }

  Future<void> _pickCategory() async {
    // Tunggu kategori selesai load (ref.read(.value) bisa null kalau
    // provider belum resolve - list jadi kosong padahal data ada).
    final l10n = AppLocalizations.of(context);
    final categories = await ref.read(usahaCategoriesProvider.future);
    if (!mounted) return;
    final picked = await showOptionPickerSheet<UsahaCategoryRef>(
      context,
      title: l10n.usahaFormPickCategory,
      icon: FLucideIcons.tags,
      searchable: true,
      searchHint: l10n.usahaFormSearchCategory,
      items: [
        for (final c in categories)
          OptionPickerItem(
            value: c,
            label: c.name,
            selected: c.id == _categoryId,
          ),
      ],
    );
    if (picked == null || !mounted) return;
    setState(() {
      _categoryId = picked.id;
      _categoryName = picked.name;
    });
  }

  Future<void> _pickKind() async {
    final l10n = AppLocalizations.of(context);
    final picked = await showOptionPickerSheet<UsahaKind>(
      context,
      title: l10n.usahaFormKind,
      icon: FLucideIcons.store,
      items: [
        for (final kind in UsahaKind.values)
          OptionPickerItem(
            value: kind,
            label: usahaKindLabel(l10n, kind),
            selected: kind == _kind,
          ),
      ],
    );
    if (picked == null || !mounted) return;
    setState(() => _kind = picked);
  }

  Future<void> _pickKecamatan() async {
    // Tunggu regions selesai load (ref.read(.value) bisa null kalau belum
    // pernah buka explore - list jadi kosong padahal data ada).
    final l10n = AppLocalizations.of(context);
    final regionsAsync = await ref.read(regionsProvider.future);
    final regions = regionsAsync ?? const <Region>[];
    if (!mounted) return;
    final picked = await showOptionPickerSheet<Region>(
      context,
      title: l10n.usahaFormPickDistrict,
      icon: FLucideIcons.mapPin,
      searchable: true,
      searchHint: l10n.usahaFormSearchDistrict,
      items: [
        for (final r in regions.where((r) => r.type == RegionType.kecamatan))
          OptionPickerItem(
            value: r,
            label: r.name,
            selected: r.id == _kecamatan?.id,
          ),
      ],
    );
    if (picked == null || !mounted) return;
    setState(() {
      _kecamatan = picked;
      _desa = null;
    });
  }

  Future<void> _pickDesa() async {
    final l10n = AppLocalizations.of(context);
    final kecamatan = _kecamatan;
    if (kecamatan == null) {
      _warn(l10n.usahaFormDistrictRequired);
      return;
    }
    // Tunggu regions selesai load (ref.read(.value) bisa null kalau belum
    // pernah buka explore - list jadi kosong padahal data ada).
    final regionsAsync = await ref.read(regionsProvider.future);
    final regions = regionsAsync ?? const <Region>[];
    if (!mounted) return;
    final picked = await showOptionPickerSheet<Region>(
      context,
      title: l10n.usahaFormPickVillage,
      icon: FLucideIcons.mapPin,
      searchable: true,
      searchHint: l10n.usahaFormSearchVillage,
      items: [
        for (final r in regions.where(
          (r) => r.type == RegionType.desa && r.parentId == kecamatan.id,
        ))
          OptionPickerItem(
            value: r,
            label: r.name,
            selected: r.id == _desa?.id,
          ),
      ],
    );
    if (picked == null || !mounted) return;
    setState(() => _desa = picked);
  }

  Future<void> _addRelated() async {
    if (_submitting) return;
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
    if (_submitting) return;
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
                  onPress: _submitting ? null : () => _removeRelated(row),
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
        onPress: _submitting || _related.length >= 12 ? null : _addRelated,
        child: Text(l10n.contentRelatedAdd),
      ),
    ];
  }

  Future<void> _openMap() async {
    final result = await Navigator.of(context, rootNavigator: true)
        .push<PlacePinPick>(
          MaterialPageRoute(
            fullscreenDialog: true,
            builder: (_) => PlacePinPickerPage(
              initial: _point,
              requireSambasBounds: false,
            ),
          ),
        );
    if (result == null || !mounted) return;
    setState(() => _point = result.point);
  }

  List<String> _changedFields({
    required String name,
    required String? description,
    required String? categoryId,
    required UsahaKind kind,
    required String? regionId,
    required String? villageId,
    required String? addressText,
    required double? lat,
    required double? lng,
    required String? phone,
    required String? website,
    required String? socialUrl,
    required String? coverUrl,
  }) {
    String? norm(String? v) {
      final t = v?.trim();
      return (t == null || t.isEmpty) ? null : t;
    }

    final current = <String, String?>{
      'name': name,
      'description': norm(description),
      'categoryId': categoryId,
      'kind': kind.name,
      'regionId': regionId,
      'villageId': villageId,
      'addressText': norm(addressText),
      ...usahaSuggestEditCoordBaseline(lat: lat, lng: lng),
      'phone': norm(phone),
      'whatsapp': norm(phone),
      'website': norm(website),
      'socialUrl': norm(socialUrl),
      'coverUrl': coverUrl,
    };
    final changed = <String>[];
    for (final entry in current.entries) {
      if (_baseline[entry.key] != entry.value) {
        changed.add(entry.key);
      }
    }
    // phone berubah -> whatsapp ikut (satu nomor di form).
    if (changed.contains('phone') && !changed.contains('whatsapp')) {
      changed.add('whatsapp');
    }
    // lat/lng wajib berpasangan di wire API (LATLNG_PAIR).
    coupleUsahaSuggestEditLatLngFields(changed);
    return changed;
  }

  void _clearFormEmpty() {
    _name.clear();
    _description.clear();
    _address.clear();
    _phone.clear();
    _website.clear();
    _social.clear();
    _categoryId = null;
    _categoryName = null;
    _kind = UsahaKind.product;
    _kecamatan = null;
    _desa = null;
    _point = null;
    _cover = const [];
    _related = const [];
    _relatedTouched = false;
    _wantsClaim = false;
    _baseline = const {};
  }

  Future<void> _resetForm() async {
    if (!draftHasContent) return;
    final l10n = AppLocalizations.of(context);
    final ok = await confirmFormDraftReset(context, l10n);
    if (!ok || !mounted) return;

    _clearFormEmpty();
    _prefilled = false;

    if (_isEdit) {
      final slug = widget.slug ?? '';
      final usaha = ref.read(usahaBySlugProvider(slug)).value;
      if (usaha != null) {
        _applyUsaha(usaha);
        await _resolveRegionsForEdit(usaha);
        sealDraftBaseline();
      }
    }

    await abandonLocalDraft();
    if (mounted) setState(() {});
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final name = _name.text.trim();
    if (name.length < 3) {
      _warn(l10n.usahaFormNameTooShort);
      return;
    }
    final kecamatan = _kecamatan;
    if (kecamatan == null) {
      _warn(l10n.usahaFormDistrictMissing);
      return;
    }
    // Foto utama diunggah segera oleh AttachmentImagesField; guard supaya
    // cover yang masih upload/gagal tidak didrop diam-diam saat submit.
    if (_cover.any((s) => s.uploading)) {
      showFToast(context: context, title: Text(l10n.usahaFormWaitUpload));
      return;
    }
    if (_cover.any((s) => s.error)) {
      showFToast(
        context: context,
        title: Text(l10n.usahaFormRemoveFailedPhoto),
        variant: FToastVariant.destructive,
      );
      return;
    }
    final description = _description.text.trim();
    final phone = _phone.text.trim();
    final websiteRaw = _website.text.trim();
    final socialRaw = _social.text.trim();
    String website = '';
    String social = '';
    if (websiteRaw.isNotEmpty) {
      final normalized = normalizeHttpsUrl(websiteRaw);
      if (normalized == null) {
        _warn(l10n.usahaFormUrlInvalid);
        return;
      }
      website = normalized;
      _website.text = normalized;
    }
    if (socialRaw.isNotEmpty) {
      final normalized = normalizeHttpsUrl(socialRaw);
      if (normalized == null) {
        _warn(l10n.usahaFormUrlInvalid);
        return;
      }
      social = normalized;
      _social.text = normalized;
    }
    final address = _address.text.trim();
    setState(() => _submitting = true);
    final api = ref.read(usahaContributionApiProvider);
    // Submit hanya memakai URL hasil upload (upload-then-submit).
    final coverUrl = _cover.isNotEmpty && _cover.first.isReady
        ? _cover.first.uploaded?.url
        : null;
    try {
      if (_isEdit) {
        final slug = widget.slug;
        if (slug == null || slug.isEmpty) {
          throw UsahaException(l10n.usahaSuggestEditFailed);
        }
        final fields = _changedFields(
          name: name,
          description: description,
          categoryId: _categoryId,
          kind: _kind,
          regionId: kecamatan.id,
          villageId: _desa?.id,
          addressText: address,
          lat: _point?.latitude,
          lng: _point?.longitude,
          phone: phone,
          website: website,
          socialUrl: social,
          coverUrl: coverUrl,
        );
        if (fields.isEmpty && !_relatedTouched) {
          _warn(l10n.usahaFormIncompleteTitle);
          return;
        }
        await api.suggestEdit(
          slug: slug,
          body: {
            if (fields.contains('name')) 'name': name,
            if (fields.contains('description'))
              'description': description.isEmpty ? null : description,
            if (fields.contains('categoryId')) 'category_id': _categoryId,
            if (fields.contains('kind')) 'kind': _kind.name,
            if (fields.contains('regionId')) 'region_id': kecamatan.id,
            if (fields.contains('villageId')) 'village_id': _desa?.id,
            if (fields.contains('addressText'))
              'address_text': address.isEmpty ? null : address,
            ...usahaSuggestEditCoordWire(
              fields: fields,
              lat: _point?.latitude,
              lng: _point?.longitude,
            ),
            if (fields.contains('phone')) 'phone': phone.isEmpty ? null : phone,
            if (fields.contains('whatsapp'))
              'whatsapp': phone.isEmpty ? null : phone,
            if (fields.contains('website'))
              'website': website.isEmpty ? null : website,
            if (fields.contains('socialUrl'))
              'social_url': social.isEmpty ? null : social,
            if (fields.contains('coverUrl')) 'cover_url': coverUrl,
            if (fields.isNotEmpty) 'fields': fields,
            ...usahaContributionRelatedWire(
              _relatedTouched ? _related : null,
            ),
          },
        );
      } else {
        await api.submit(
          UsahaContributionDraft(
            name: name,
            regionId: kecamatan.id,
            description: description,
            categoryId: _categoryId,
            kind: _kind,
            villageId: _desa?.id,
            addressText: address,
            lat: _point?.latitude,
            lng: _point?.longitude,
            phone: phone,
            website: website,
            socialUrl: social,
            coverUrl: coverUrl,
            wantsClaim: _wantsClaim,
            related: _relatedTouched ? _related : null,
          ),
        );
      }
      await commitLocalDraft();
      unawaited(AnalyticsService.instance.logUsahaContributeSubmit());
      if (!mounted) return;
      // keepAlive: invalidate sebelum sheet/navigate supaya daftar usulan
      // langsung memuat item baru tanpa pull-to-refresh.
      ref.invalidate(usahaProposalsControllerProvider);
      final goProposals = await showModalBottomSheet<bool>(
        context: context,
        useRootNavigator: true,
        isScrollControlled: true,
        builder: (ctx) => SafeArea(
          top: false,
          child: FTileGroup(
            children: [
              FTile(
                title: Text(
                  _isEdit ? l10n.usahaSuggestEditSent : l10n.usahaProposalSent,
                ),
                subtitle: Text(
                  _isEdit
                      ? l10n.usahaSuggestEditSentBody
                      : l10n.usahaProposalSentBody,
                ),
              ),
              FTile(
                title: Text(l10n.usahaSeeProposals),
                onPress: () => Navigator.pop(ctx, true),
              ),
              FTile(
                title: Text(l10n.usahaBackToList),
                onPress: () => Navigator.pop(ctx, false),
              ),
            ],
          ),
        ),
      );
      if (!mounted) return;
      if (goProposals == true) {
        context.pushReplacement(UsahaRouter.proposals.path);
      } else if (_isEdit && widget.slug != null) {
        context.go(UsahaRouter.detailPath(widget.slug!));
      } else {
        context.go(UsahaRouter.list.path);
      }
    } on UsahaException catch (e) {
      if (!mounted) return;
      await showAppErrorSheet(
        context,
        message: e.message,
        title: _isEdit ? l10n.usahaSuggestEditFailed : l10n.usahaProposalFailed,
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;

    if (_isEdit) {
      final slug = widget.slug ?? '';
      final usahaAsync = ref.watch(usahaBySlugProvider(slug));
      usahaAsync.whenData((usaha) {
        if (usaha == null) return;
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          if (!mounted) return;
          // Draft restore set _prefilled tanpa baseline - isi snapshot
          // dari usaha published supaya field-diff tetap akurat.
          if (_prefilled) {
            if (_baseline.isEmpty) {
              _baseline = _baselineFromUsaha(usaha);
              if (mounted) setState(() {});
            }
            return;
          }
          _applyUsaha(usaha);
          await _resolveRegionsForEdit(usaha);
          sealDraftBaseline();
          if (mounted) setState(() {});
        });
      });
    }

    final title = _isEdit
        ? l10n.usahaSuggestEditTitle
        : l10n.usahaContributeAction;
    final intro = _isEdit ? l10n.usahaSuggestEditIntro : l10n.usahaFormIntro;
    final ctaBusy = _isEdit
        ? l10n.usahaSuggestEditSubmitting
        : l10n.placeFormSending;
    final ctaIdle = _isEdit
        ? l10n.usahaSuggestEditSubmit
        : l10n.usahaSubmitProposal;
    // Titik dari pegman peta: tampil langsung, tidak masuk info opsional.
    final pinFirst = widget.initialPoint != null;
    final pinTile = FTileGroup(
      children: [
        FTile(
          prefix: const Icon(FLucideIcons.mapPinned, size: 18),
          title: Text(l10n.usahaFormMapPin),
          subtitle: Text(
            _point == null
                ? l10n.usahaFormMapPinHint
                : '${_point!.latitude.toStringAsFixed(5)}, ${_point!.longitude.toStringAsFixed(5)}',
          ),
          onPress: _openMap,
        ),
      ],
    );

    return FScaffold(
      childPad: true,
      header: FHeader.nested(
        title: Text(title),
        prefixes: [
          FHeaderAction.back(
            onPress: () => context.canPop()
                ? context.pop()
                : context.go(UsahaRouter.list.path),
          ),
        ],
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
      // CTA sticky: pola lemma (spinner di prefix, label tetap di child).
      footer: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: FButton(
            onPress: _submitting ? null : _submit,
            prefix: _submitting ? const FCircularProgress() : null,
            child: Text(_submitting ? ctaBusy : ctaIdle),
          ),
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.only(bottom: 40),
        children: [
          Text(
            intro,
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
          const Gap(16),
          FTextField(
            control: FTextFieldControl.managed(controller: _name),
            label: Text(l10n.usahaFormName),
            hint: l10n.usahaFormNameHint,
            textCapitalization: TextCapitalization.words,
          ),
          const Gap(12),
          FTileGroup(
            children: [
              FTile(
                prefix: const Icon(FLucideIcons.mapPin, size: 18),
                title: Text(l10n.usahaFormDistrict),
                subtitle: Text(_kecamatan?.name ?? l10n.usahaFormRequired),
                onPress: _pickKecamatan,
              ),
            ],
          ),
          if (pinFirst) ...[const Gap(10), pinTile],
          const Gap(12),
          Text(l10n.formPhotoOptional, style: theme.typography.body.sm),
          const Gap(6),
          // Panel foto seragam dengan form usul kata / diskusi
          // (AttachmentImagesField kanonik: sheet kamera/galeri, upload
          // segera, thumbnail + status upload + hapus di pojok).
          AttachmentImagesField(
            busy: _submitting,
            maxImages: 1,
            maxSizeMb: 5,
            images: _cover,
            onChanged: (next) => setState(() {
              _cover = next;
              noteDraftChanged();
            }),
            upload: (file, {required bool isPrimary}) async {
              try {
                final url = await ref
                    .read(usahaContributionApiProvider)
                    .uploadImage(file);
                return Either.right(
                  AttachmentUploadedImage(
                    url: url,
                    providerFileId: url,
                    isPrimary: true,
                  ),
                );
              } on UsahaException catch (e) {
                return Either.left(AttachmentUploadFailure(e.message));
              }
            },
          ),
          OptionalFormSection(
            open:
                _isEdit ||
                _categoryId != null ||
                _kind != UsahaKind.product ||
                _desa != null ||
                (!pinFirst && _point != null) ||
                _wantsClaim ||
                _related.isNotEmpty ||
                [
                  _description,
                  _address,
                  _phone,
                  _website,
                  _social,
                ].any((c) => c.text.trim().isNotEmpty),
            contents: [
              l10n.usahaFormPhone,
              l10n.usahaFormCategory,
              l10n.placeFormDescription,
              l10n.usahaFormAddressContents,
              if (!pinFirst) l10n.placeFormPinContents,
              l10n.usahaFormSocial,
            ],
            children: [
              Text(
                l10n.usahaFormContactSection,
                style: theme.typography.body.sm.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Gap(8),
              // Satu nomor untuk telepon + WhatsApp; backend mengisi whatsapp
              // dari phone (lihat toNewPayload di usaha-contribution.controller).
              FTextField(
                control: FTextFieldControl.managed(controller: _phone),
                label: Text(l10n.usahaFormPhone),
                hint: '0812xxxxxxx',
                keyboardType: TextInputType.phone,
              ),
              const Gap(10),
              PasteableUrlField(
                controller: _website,
                label: Text(l10n.usahaFormWebsite),
                hint: l10n.usahaFormWebsiteHint,
              ),
              const Gap(10),
              PasteableUrlField(
                controller: _social,
                label: Text(l10n.usahaFormSocial),
                hint: l10n.usahaFormSocialHint,
              ),
              if (!_isEdit) ...[
                const Gap(16),
                FTileGroup(
                  children: [
                    FTile(
                      prefix: const Icon(FLucideIcons.keyRound, size: 18),
                      title: Text(l10n.usahaFormClaim),
                      subtitle: Text(l10n.usahaFormClaimBody),
                      suffix: FSwitch(
                        semanticsLabel: l10n.usahaFormClaim,
                        value: _wantsClaim,
                        onChange: (value) => setState(() {
                          _wantsClaim = value;
                        }),
                      ),
                    ),
                  ],
                ),
              ],
              const Gap(16),
              FTileGroup(
                children: [
                  FTile(
                    prefix: const Icon(FLucideIcons.tags, size: 18),
                    title: Text(l10n.usahaFormCategory),
                    subtitle: Text(_categoryName ?? l10n.usahaFormNotSelected),
                    onPress: _pickCategory,
                  ),
                  FTile(
                    prefix: const Icon(FLucideIcons.store, size: 18),
                    title: Text(l10n.usahaFormKindLabel),
                    subtitle: Text(usahaKindLabel(l10n, _kind)),
                    onPress: _pickKind,
                  ),
                  FTile(
                    prefix: const Icon(FLucideIcons.signpost, size: 18),
                    title: Text(l10n.usahaFormVillage),
                    subtitle: Text(_desa?.name ?? l10n.usahaFormNotSelected),
                    onPress: _pickDesa,
                  ),
                ],
              ),
              const Gap(10),
              AppMarkdownField(
                label: l10n.usahaFormDescription,
                value: _description.text,
                placeholder: l10n.usahaFormDescriptionHint,
                imagePurpose: 'usaha',
                enabled: !_submitting,
                onChanged: (next) {
                  _description.text = next;
                  setState(() {});
                  noteDraftChanged();
                },
              ),
              const Gap(10),
              FTextField(
                control: FTextFieldControl.managed(controller: _address),
                label: Text(l10n.usahaFormAddress),
                hint: l10n.usahaFormAddressHint,
                maxLines: 2,
              ),
              if (!pinFirst) ...[const Gap(10), pinTile],
              ..._relatedFields(l10n),
            ],
          ),
        ],
      ),
    );
  }
}

Map<String, dynamic>? _regionToDraftJson(Region? region) {
  if (region == null) return null;
  return {
    'id': region.id,
    'slug': region.slug,
    'name': region.name,
    'type': region.type.name,
    'parentId': region.parentId,
    'lat': region.lat,
    'lng': region.lng,
    'code': region.code,
  };
}

Region? _regionFromDraftJson(Object? raw) {
  if (raw is! Map) return null;
  final map = Map<String, dynamic>.from(raw);
  final id = map['id']?.toString();
  final slug = map['slug']?.toString();
  final name = map['name']?.toString();
  final typeName = map['type']?.toString();
  if (id == null ||
      id.isEmpty ||
      slug == null ||
      slug.isEmpty ||
      name == null ||
      name.isEmpty ||
      typeName == null) {
    return null;
  }
  RegionType? type;
  for (final value in RegionType.values) {
    if (value.name == typeName) {
      type = value;
      break;
    }
  }
  if (type == null) return null;
  return Region(
    id: id,
    slug: slug,
    name: name,
    type: type,
    parentId: map['parentId']?.toString(),
    lat: (map['lat'] as num?)?.toDouble(),
    lng: (map['lng'] as num?)?.toDouble(),
    code: map['code']?.toString(),
  );
}

class _UsahaDraft {
  const _UsahaDraft({
    required this.name,
    required this.description,
    required this.address,
    required this.phone,
    required this.website,
    required this.social,
    required this.categoryId,
    required this.categoryName,
    required this.kind,
    required this.kecamatan,
    required this.desa,
    required this.lat,
    required this.lng,
    required this.cover,
    required this.wantsClaim,
    this.related = const [],
    this.relatedTouched = false,
  });

  final String name;
  final String description;
  final String address;
  final String phone;
  final String website;
  final String social;
  final String? categoryId;
  final String? categoryName;
  final UsahaKind kind;
  final Region? kecamatan;
  final Region? desa;
  final double? lat;
  final double? lng;
  final List<AttachmentImageSlot> cover;
  final bool wantsClaim;
  final List<ContentRelatedLink> related;
  final bool relatedTouched;

  bool get hasContent =>
      relatedTouched ||
      name.trim().isNotEmpty ||
      description.trim().isNotEmpty ||
      address.trim().isNotEmpty ||
      phone.trim().isNotEmpty ||
      website.trim().isNotEmpty ||
      social.trim().isNotEmpty ||
      categoryId != null ||
      kind != UsahaKind.product ||
      kecamatan != null ||
      desa != null ||
      lat != null ||
      lng != null ||
      cover.isNotEmpty ||
      wantsClaim ||
      related.isNotEmpty;
}
