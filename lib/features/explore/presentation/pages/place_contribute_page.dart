import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import '../../../../core/network/network_providers.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/state/form_draft_attachments.dart';
import '../../../../shared/state/local_form_draft_store.dart';
import '../../../../shared/models/content_related_link.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../../shared/utils/form_draft_reset_sheet.dart';
import '../../../../shared/widgets/app_state_views.dart';
import '../../../../shared/widgets/attachment_images_field.dart';
import '../../../../shared/widgets/markdown/app_markdown_field.dart';
import '../../../../shared/widgets/option_picker_sheet.dart';
import '../../../../shared/widgets/contribute_form.dart';
import '../../../../shared/widgets/optional_form_section.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../data/place_contribution_api.dart';
import '../../../../shared/data/sambas_nominatim.dart';
import '../../domain/entities/place.dart';
import '../../domain/place_hours.dart';
import '../../domain/sambas_map_config.dart';
import '../../explore_router.dart';
import '../providers/places_browse_providers.dart';
import '../providers/places_providers.dart';
import '../widgets/sambas_map_view.dart';
import 'place_pin_picker_page.dart';

enum PlaceContributeMode { create, edit, photo }

const _types = [
  'sejarah',
  'alam',
  'religi',
  'tirta',
  'agro',
  'bahari',
  'budaya',
];

/// Usulan tempat baru, suntingan, atau foto langsung ke tempat yang sudah terbit.
class PlaceContributePage extends ConsumerStatefulWidget {
  const PlaceContributePage({
    super.key,
    required this.mode,
    this.slug,
    this.markOnMap = false,
    this.initialPoint,
  });

  final PlaceContributeMode mode;
  final String? slug;

  /// Mode edit dari "Tandai di peta": langsung buka peta begitu data tempat
  /// terisi, supaya pengguna tidak mencari kolomnya di form.
  final bool markOnMap;

  /// Titik awal mode create (shortcut pegman); menimpa titik draft.
  final LatLng? initialPoint;

  @override
  ConsumerState<PlaceContributePage> createState() =>
      _PlaceContributePageState();
}

class _PlaceContributePageState extends ConsumerState<PlaceContributePage>
    with LocalDraftKeeper<_PlaceDraft> {
  final _name = TextEditingController();
  final _slugCtrl = TextEditingController();
  final _desc = TextEditingController();
  final _hours = TextEditingController();
  final _contact = TextEditingController();

  var _busy = false;
  var _filled = false;
  late var _openMapPending = widget.markOnMap;

  /// Id tempat saat mode edit/photo. Disimpan terpisah supaya draft restore
  /// dan katalog miss tidak menghilangkan place_id di payload submit.
  String? _placeId;

  /// Slug sudah terisi dari data lama (mode edit) - jangan ikut nama lagi.
  var _slugTouched = false;
  String _category = 'wisata';
  String? _type;
  String? _regionId;
  String? _regionName;
  String? _villageId;
  String? _villageName;
  LatLng? _point;
  List<PlaceOption> _regions = const [];
  List<PlaceOption> _villages = const [];
  List<AttachmentImageSlot> _images = const [];
  List<ContentRelatedLink> _related = const [];
  bool _relatedTouched = false;

  /// Batas foto: mode tambah-foto 5, usulan tempat 20.
  int get _maxImages => widget.mode == PlaceContributeMode.photo ? 5 : 20;

  @override
  String get draftKey => 'wisata:${widget.mode.name}:${widget.slug ?? 'new'}';

  @override
  bool get draftHasContent => captureDraft().hasContent;

  @override
  String get draftToken => [
    _placeId,
    _name.text,
    _desc.text,
    _hours.text,
    _contact.text,
    _category,
    _type,
    _regionId,
    _villageId,
    _point?.latitude,
    _point?.longitude,
    for (final image in _images)
      '${image.id}|${image.localPath}|${image.uploaded?.url}',
    if (_relatedTouched)
      for (final r in _related) '${r.kind}|${r.id}|${r.title}',
  ].join('\u0001');

  @override
  _PlaceDraft captureDraft() => _PlaceDraft(
    placeId: _placeId,
    name: _name.text,
    slug: _slugCtrl.text,
    slugTouched: _slugTouched,
    desc: _desc.text,
    hours: _hours.text,
    contact: _contact.text,
    category: _category,
    type: _type,
    regionId: _regionId,
    regionName: _regionName,
    villageId: _villageId,
    villageName: _villageName,
    lat: _point?.latitude,
    lng: _point?.longitude,
    images: draftAttachmentSlots(_images),
    related: List<ContentRelatedLink>.from(_related),
    relatedTouched: _relatedTouched,
  );

  @override
  void restoreDraft(_PlaceDraft draft) {
    _filled = true;
    _placeId = draft.placeId;
    _name.text = draft.name;
    _slugCtrl.text = draft.slug;
    _slugTouched = draft.slugTouched;
    _desc.text = draft.desc;
    _hours.text = draft.hours;
    _contact.text = draft.contact;
    _category = draft.category;
    _type = draft.type;
    _regionId = draft.regionId;
    _regionName = draft.regionName;
    _villageId = draft.villageId;
    _villageName = draft.villageName;
    _images = draft.images;
    if (draft.lat != null && draft.lng != null) {
      _point = LatLng(draft.lat!, draft.lng!);
    }
    _related = List<ContentRelatedLink>.from(draft.related);
    _relatedTouched = draft.relatedTouched;
  }

  @override
  void onLocalDraftRestored() {
    if (!mounted) return;
    setState(() {});
    _openMapIfPending();
  }

  void _openMapIfPending() {
    if (!_openMapPending) return;
    if (ref.read(authStatusProvider).value?.isAuth != true) return;
    _openMapPending = false;
    if (_point == null) unawaited(_openMap());
  }

  @override
  Map<String, dynamic> encodeDraft(_PlaceDraft draft) => {
    'placeId': draft.placeId,
    'name': draft.name,
    'slug': draft.slug,
    'slugTouched': draft.slugTouched,
    'desc': draft.desc,
    'hours': draft.hours,
    'contact': draft.contact,
    'category': draft.category,
    'type': draft.type,
    'regionId': draft.regionId,
    'regionName': draft.regionName,
    'villageId': draft.villageId,
    'villageName': draft.villageName,
    'lat': draft.lat,
    'lng': draft.lng,
    'images': encodeAttachmentSlotsForDraft(draft.images),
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
  _PlaceDraft? decodeDraft(Map<String, dynamic> map) {
    return _PlaceDraft(
      placeId: map['placeId']?.toString(),
      name: map['name']?.toString() ?? '',
      slug: map['slug']?.toString() ?? '',
      slugTouched: map['slugTouched'] == true,
      desc: map['desc']?.toString() ?? '',
      hours: map['hours']?.toString() ?? '',
      contact: map['contact']?.toString() ?? '',
      category: map['category']?.toString() ?? 'wisata',
      type: map['type']?.toString(),
      regionId: map['regionId']?.toString(),
      regionName: map['regionName']?.toString(),
      villageId: map['villageId']?.toString(),
      villageName: map['villageName']?.toString(),
      lat: (map['lat'] as num?)?.toDouble(),
      lng: (map['lng'] as num?)?.toDouble(),
      images: decodeAttachmentSlotsFromDraft(map['images']),
      related: ContentRelatedLink.listFromJson(map['related']),
      relatedTouched: map['relatedTouched'] == true,
    );
  }

  @override
  void initState() {
    super.initState();
    watchDraftControllers([_name, _slugCtrl, _desc, _hours, _contact]);
    final preset = widget.mode == PlaceContributeMode.create
        ? widget.initialPoint
        : null;
    if (preset != null) _point = preset;
    unawaited(
      loadLocalDraft().then((_) {
        // Draft lama boleh memuat titik lain; titik pilihan user menang.
        if (preset != null && mounted) setState(() => _point = preset);
      }),
    );
    unawaited(
      AnalyticsService.instance.logWisataContributeOpen(mode: widget.mode.name),
    );
    _name.addListener(_syncSlug);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadLookups());
  }

  @override
  void dispose() {
    disposeLocalDraftBindings();
    _name.dispose();
    _slugCtrl.dispose();
    _desc.dispose();
    _hours.dispose();
    _contact.dispose();
    super.dispose();
  }

  PlaceContributionApi get _api => PlaceContributionApi(ref.read(dioProvider));

  /// Slug diturunkan dari nama (tidak ditampilkan ke user). Saat menyunting,
  /// `_slugTouched` = true supaya slug lama (URL stabil) tidak ikut berubah.
  void _syncSlug() {
    if (_slugTouched) return;
    final next = slugifyPlace(_name.text);
    if (_slugCtrl.text == next) return;
    _slugCtrl.text = next;
  }

  void _apply(Place place) {
    _filled = true;
    _placeId = place.id;
    _slugTouched = true;
    _name.text = place.name;
    _slugCtrl.text = place.slug;
    _desc.text = place.shortDescription;
    _hours.text = place.hours ?? '';
    _contact.text = _contactText(place);
    _category = place.category.name;
    _type = place.type?.name;
    _regionId = place.regionId;
    if (place.hasCoordinates) {
      _point = LatLng(place.lat!, place.lng!);
    }
    _related = List<ContentRelatedLink>.from(place.contentRelated);
    _relatedTouched = false;
    sealDraftBaseline();
  }

  Future<void> _loadLookups() async {
    try {
      final regions = await _api.regions(type: 'kecamatan');
      if (!mounted) return;
      setState(() {
        _regions = regions;
        final match = regions.where((r) => r.id == _regionId);
        if (match.isNotEmpty) _regionName = match.first.name;
      });
      if (_regionId != null) await _loadVillages(_regionId!);
    } catch (_) {}
  }

  Future<void> _loadVillages(String parentId) async {
    try {
      final villages = await _api.regions(type: 'desa', parentId: parentId);
      if (!mounted) return;
      setState(() => _villages = villages);
    } catch (_) {}
  }

  Future<void> _pickCategory() async {
    final picked = await showOptionPickerSheet<String>(
      context,
      title: AppLocalizations.of(context).placeFormPickType,
      icon: FLucideIcons.listFilter,
      items: [
        for (final type in _types)
          OptionPickerItem(
            value: type,
            label: _typeLabel(AppLocalizations.of(context), type),
            selected: type == _type,
          ),
      ],
    );
    if (picked == null || !mounted) return;
    setState(() => _type = picked);
  }

  Future<void> _pickRegion() async {
    final picked = await showOptionPickerSheet<PlaceOption>(
      context,
      title: AppLocalizations.of(context).usahaFormPickDistrict,
      icon: FLucideIcons.mapPin,
      searchable: true,
      searchHint: AppLocalizations.of(context).usahaFormSearchDistrict,
      items: [
        for (final r in _regions)
          OptionPickerItem(
            value: r,
            label: r.name,
            selected: r.id == _regionId,
          ),
      ],
    );
    if (picked == null || !mounted) return;
    setState(() {
      _regionId = picked.id;
      _regionName = picked.name;
      _villageId = null;
      _villageName = null;
      _villages = const [];
    });
    await _loadVillages(picked.id);
  }

  Future<void> _pickVillage() async {
    if (_regionId == null) {
      _validationError(AppLocalizations.of(context).usahaFormDistrictRequired);
      return;
    }
    final picked = await showOptionPickerSheet<PlaceOption>(
      context,
      title: AppLocalizations.of(context).usahaFormPickVillage,
      icon: FLucideIcons.mapPin,
      searchable: true,
      searchHint: AppLocalizations.of(context).usahaFormSearchVillage,
      items: [
        for (final v in _villages)
          OptionPickerItem(
            value: v,
            label: v.name,
            selected: v.id == _villageId,
          ),
      ],
    );
    if (picked == null || !mounted) return;
    setState(() {
      _villageId = picked.id;
      _villageName = picked.name;
    });
  }

  void _validationError(String message) {
    showContributeIncomplete(context, message);
  }

  Future<void> _openMap() async {
    final result = await Navigator.of(context, rootNavigator: true)
        .push<PlacePinPick>(
          MaterialPageRoute(
            fullscreenDialog: true,
            builder: (_) =>
                PlacePinPickerPage(initial: _point, requireSambasBounds: true),
          ),
        );
    if (result == null || !mounted) return;
    setState(() => _point = result.point);
  }

  bool _validate() {
    final l10n = AppLocalizations.of(context);
    if (_name.text.trim().isEmpty) {
      _validationError(l10n.placeFormNameRequired);
      return false;
    }
    if (slugifyPlace(_name.text).isEmpty) {
      _validationError(l10n.placeFormNameInvalid);
      return false;
    }
    final point = _point;
    if (point != null && !inSambasBounds(point.latitude, point.longitude)) {
      _validationError(l10n.placeFormPointOutside);
      return false;
    }
    return true;
  }

  Future<void> _submit() async {
    if (_busy) return;
    // Upload sudah berjalan di AttachmentImagesField; submit hanya memakai
    // slot siap (pola form usul kata - upload-then-submit).
    if (!contributePhotosReady(context, _images)) return;
    final urls = [
      for (final s in _images)
        if (s.isReady && s.uploaded != null) s.uploaded!.url,
    ];
    if (widget.mode != PlaceContributeMode.photo && !_validate()) return;
    setState(() => _busy = true);
    try {
      if (widget.mode == PlaceContributeMode.photo) {
        final slug = widget.slug;
        if (slug == null || urls.isEmpty) {
          throw PlaceContributionException(
            AppLocalizations.of(context).placeFormPhotoRequired,
          );
        }
        await _api.appendImages(slug, urls);
        await commitLocalDraft();
        unawaited(
          AnalyticsService.instance.logWisataContributeSubmit(mode: 'photo'),
        );
        // Hard miss L1 katalog + invalidate detail + browse list supaya
        // cover baru tampil tanpa tunggu TTL / state browse lama di stack.
        try {
          await ref.read(placesRefreshProvider.future);
        } catch (_) {}
        ref.invalidate(placesProvider);
        ref.invalidate(placesBrowseProvider);
        ref.invalidate(placeBySlugProvider(slug));
        if (!mounted) return;
        showFToast(
          context: context,
          title: Text(AppLocalizations.of(context).placeFormPhotoToast),
        );
        context.pop();
        return;
      }
      final place = _currentPlace();
      final placeId = _placeId ?? place?.id;
      if (widget.mode == PlaceContributeMode.edit && placeId == null) {
        await showAppErrorSheet(
          context,
          message: AppLocalizations.of(context).placeFormEditPlaceMissing,
        );
        return;
      }
      await _api.submit({
        if (widget.mode == PlaceContributeMode.edit) 'place_id': placeId,
        // Slug tidak lagi diisi user: mode edit mempertahankan slug lama
        // (URL tetap stabil), mode create diturunkan dari nama.
        'slug': _slugCtrl.text.trim().isEmpty
            ? slugifyPlace(_name.text)
            : _slugCtrl.text.trim(),
        'name': _name.text.trim(),
        'category': _category,
        if (_type != null) 'type': _type,
        if (_point != null) 'lat': _point!.latitude,
        if (_point != null) 'lng': _point!.longitude,
        'short_description': _desc.text.trim(),
        if (_regionId != null) 'region_id': _regionId,
        if (_villageId != null) 'village_id': _villageId,
        if (_hours.text.trim().isNotEmpty) 'hours': _hours.text.trim(),
        if (_contact.text.trim().isNotEmpty) 'contact': _contact.text.trim(),
        if (urls.isNotEmpty)
          'images': [
            for (final url in urls) {'url': url},
          ],
        ...placeContributionRelatedWire(
          _relatedTouched ? _related : null,
        ),
      });
      await commitLocalDraft();
      unawaited(
        AnalyticsService.instance.logWisataContributeSubmit(
          mode: widget.mode.name,
        ),
      );
      if (!mounted) return;
      finishContribution(
        context,
        isAuth: true,
        proposalsPath: ExploreRouter.placeProposals.path,
        fallbackPath: '/explore',
      );
    } on PlaceContributionException catch (e) {
      if (!mounted) return;
      if (e.code == 'RATE_LIMITED') {
        showFToast(context: context, title: Text(e.message));
      } else {
        await showContributeFailed(context, e.message);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _clearFormEmpty() {
    _name.clear();
    _slugCtrl.clear();
    _desc.clear();
    _hours.clear();
    _contact.clear();
    _placeId = null;
    _slugTouched = false;
    _category = 'wisata';
    _type = null;
    _regionId = null;
    _regionName = null;
    _villageId = null;
    _villageName = null;
    _point = null;
    _images = const [];
    _related = const [];
    _relatedTouched = false;
    _filled = false;
  }

  Future<void> _resetForm() async {
    if (!draftHasContent) return;
    final l10n = AppLocalizations.of(context);
    final ok = await confirmFormDraftReset(context, l10n);
    if (!ok || !mounted) return;

    if (widget.mode == PlaceContributeMode.photo) {
      setState(() => _images = const []);
    } else if (widget.mode == PlaceContributeMode.create) {
      _clearFormEmpty();
    } else {
      _clearFormEmpty();
      final place = _currentPlace();
      if (place != null) {
        _apply(place);
      }
    }

    await abandonLocalDraft();
    if (mounted) setState(() {});
  }

  Place? _currentPlace() {
    final slug = widget.slug;
    if (slug == null) return null;
    final fromDetail = ref.read(placeBySlugProvider(slug)).asData?.value;
    if (fromDetail != null) return fromDetail;
    return ref
        .read(placesProvider)
        .value
        ?.where((p) => p.slug == slug)
        .firstOrNull;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authStatusProvider);
    final title = switch (widget.mode) {
      PlaceContributeMode.photo => l10n.placeActionAddPhoto,
      PlaceContributeMode.edit => l10n.contributeFormEditTitle,
      PlaceContributeMode.create => l10n.placeFormTitleCreate,
    };
    final loggedIn = auth.value?.isAuth == true;
    // Watch detail by slug supaya rebuild saat katalog miss tapi GET detail ok.
    if (widget.slug != null && widget.mode != PlaceContributeMode.create) {
      ref.watch(placeBySlugProvider(widget.slug!));
    }
    if (widget.mode != PlaceContributeMode.create && !_filled) {
      final place = _currentPlace();
      if (place != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || _filled) return;
          setState(() => _apply(place));
          _openMapIfPending();
        });
      }
    }

    final showForm = !auth.isLoading && loggedIn;
    final photoOnly = widget.mode == PlaceContributeMode.photo;

    return FScaffold(
      childPad: true,
      resizeToAvoidBottomInset: true,
      header: FHeader.nested(
        title: Text(title),
        prefixes: [
          FHeaderAction.back(
            onPress: () =>
                context.canPop() ? context.pop() : context.go('/explore'),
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
      // CTA sticky: pola lemma (SafeArea + padding 12,8,12,8 + spinner di prefix).
      footer: !showForm
          ? null
          : ContributeSubmitBar(
              busy: _busy,
              onSubmit: photoOnly && _images.isEmpty ? null : _submit,
              label: photoOnly ? l10n.placeFormSubmitPhoto : null,
            ),
      child: auth.isLoading
          ? const Center(child: FCircularProgress())
          : !loggedIn
          ? LoginRequiredView(
              icon: FLucideIcons.mapPin,
              title: l10n.placeFormLoginGate,
            )
          : widget.mode == PlaceContributeMode.photo
          ? _photoBody(l10n)
          : _formBody(l10n),
    );
  }

  Widget _photoBody(AppLocalizations l10n) {
    return ListView(
      children: [
        Text(
          l10n.placeFormPhotoBody,
          style: context.theme.typography.body.sm.copyWith(
            color: context.theme.colors.mutedForeground,
          ),
        ),
        const Gap(16),
        _imagesField(),
      ],
    );
  }

  Widget _formBody(AppLocalizations l10n) {
    final isEdit = widget.mode == PlaceContributeMode.edit;
    // Titik dari pegman peta: tampil langsung, tidak masuk info opsional.
    final pinFirst = widget.initialPoint != null;
    return ListView(
      padding: const EdgeInsets.only(bottom: 40),
      children: [
        ContributeFormIntro(
          isEdit
              ? l10n.contributeFormEditIntro
              : l10n.contributeFormIntro(l10n.contributeFormNeedName),
        ),
        FTextField(
          control: FTextFieldControl.managed(controller: _name),
          label: Text(l10n.placeFormName),
          hint: l10n.placeFormNameHint,
        ),
        const Gap(12),
        ContributePickTile(
          icon: FLucideIcons.mapPin,
          label: l10n.contributeFormDistrictOptional,
          value: _regionName,
          placeholder: l10n.usahaFormPickDistrict,
          onPress: _busy ? null : _pickRegion,
        ),
        if (pinFirst) ...[const Gap(12), ..._pinFields(l10n)],
        const Gap(12),
        ContributeFormLabel(l10n.formPhotoOptional),
        _imagesField(),
        OptionalFormSection(
          open:
              isEdit ||
              _type != null ||
              _villageId != null ||
              (!pinFirst && _point != null) ||
              _desc.text.trim().isNotEmpty ||
              _hours.text.trim().isNotEmpty ||
              _contact.text.trim().isNotEmpty ||
              _related.isNotEmpty,
          contents: [
            if (!pinFirst) l10n.placeFormPinContents,
            l10n.placeFormCategory,
            l10n.placeFormDescription,
            l10n.profileVillageLabel,
            l10n.placeInfoHours,
            l10n.placeInfoContactNote,
          ],
          children: [
            if (!pinFirst) ...[..._pinFields(l10n), const Gap(12)],
            ContributePickTile(
              icon: FLucideIcons.tags,
              label: l10n.placeFormCategory,
              value: _type == null ? null : _typeLabel(l10n, _type!),
              placeholder: l10n.placeFormPickCategory,
              onPress: _busy ? null : _pickCategory,
            ),
            const Gap(12),
            AppMarkdownField(
              label: l10n.placeFormDescription,
              value: _desc.text,
              placeholder: l10n.placeFormDescriptionHint,
              imagePurpose: 'place',
              imageUploadPath: '/api/v1/place-contributions/images',
              enabled: !_busy,
              onChanged: (next) {
                _desc.text = next;
                setState(() {});
                noteDraftChanged();
              },
            ),
            const Gap(12),
            ContributePickTile(
              icon: FLucideIcons.signpost,
              label: l10n.profileVillageLabel,
              value: _villageName,
              placeholder: l10n.usahaFormPickVillage,
              onPress: _busy ? null : _pickVillage,
            ),
            const Gap(12),
            ..._contactFields(l10n),
          ],
        ),
      ],
    );
  }

  /// Belum ada titik: cukup satu baris. Peta baru dimuat setelah titik dipilih.
  List<Widget> _pinFields(AppLocalizations l10n) => [
    if (_point == null)
      ContributePickTile(
        icon: FLucideIcons.mapPinned,
        label: l10n.usahaFormMapPin,
        value: null,
        placeholder: l10n.usahaFormMapPinHint,
        onPress: _busy ? null : _openMap,
      )
    else ...[
      GestureDetector(
        onTap: _openMap,
        child: AbsorbPointer(
          child: SizedBox(
            height: 220,
            child: _PinMap(point: _point, onPick: (_) {}),
          ),
        ),
      ),
      const Gap(6),
      Text(
        '${_point!.latitude.toStringAsFixed(6)}, ${_point!.longitude.toStringAsFixed(6)}',
        style: context.theme.typography.body.xs.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      const Gap(8),
      FButton(
        variant: .outline,
        onPress: () => setState(() {
          _point = null;
        }),
        child: Text(l10n.placePinPickerRemove),
      ),
    ],
  ];

  List<Widget> _contactFields(AppLocalizations l10n) {
    final hours = PlaceHoursDraft.decode(_hours.text);
    return [
      FTileGroup(
        label: Text(l10n.placeInfoHours),
        description: Text(
          hours.isLegacy
              ? l10n.placeFormHoursLegacy(hours.legacy!)
              : l10n.placeFormHoursHint,
        ),
        children: [
          _hoursTile(
            title: l10n.placeFormHoursOpen,
            value: hours.open?.toString(),
            placeholder: l10n.placeFormHoursPick,
            onPress: _busy
                ? null
                : () => _pickOpeningHour(
                    title: l10n.placeFormHoursOpen,
                    initial: hours.open ?? const FTime(8),
                    apply: (picked) => hours.withOpen(picked),
                  ),
          ),
          _hoursTile(
            title: l10n.placeFormHoursClose,
            value: hours.close?.toString(),
            placeholder: l10n.placeFormHoursPick,
            onPress: _busy
                ? null
                : () => _pickOpeningHour(
                    title: l10n.placeFormHoursClose,
                    initial: hours.close ?? hours.open ?? const FTime(17),
                    apply: (picked) => hours.withClose(picked),
                  ),
          ),
        ],
      ),
      if (!hours.isEmpty) ...[
        const Gap(8),
        FButton(
          variant: .outline,
          onPress: _busy
              ? null
              : () {
                  _hours.clear();
                  setState(() {});
                },
          child: Text(l10n.placeFormHoursClear),
        ),
      ],
      const Gap(12),
      FTextField(
        control: FTextFieldControl.managed(controller: _contact),
        label: Text(l10n.placeInfoContactNote),
        hint: l10n.placeFormContactHint,
        maxLines: 3,
      ),
      ContributeRelatedField(
        links: _related,
        enabled: !_busy,
        onChanged: (next) {
          setState(() {
            _related = next;
            _relatedTouched = true;
          });
          noteDraftChanged();
        },
      ),
    ];
  }

  FTile _hoursTile({
    required String title,
    required String? value,
    required String placeholder,
    required VoidCallback? onPress,
  }) {
    return FTile(
      prefix: const Icon(FLucideIcons.clock, size: 18),
      title: Text(title),
      subtitle: Text(value ?? placeholder),
      suffix: const Icon(FLucideIcons.chevronRight, size: 18),
      onPress: onPress,
    );
  }

  Future<void> _pickOpeningHour({
    required String title,
    required FTime initial,
    required PlaceHoursDraft Function(FTime picked) apply,
  }) async {
    final picked = await _pickTime(title: title, initial: initial);
    if (picked == null || !mounted) return;
    final next = apply(picked).encode();
    if (_hours.text != next) _hours.text = next;
    setState(() {});
  }

  /// Bottom sheet roda jam, sama dengan form acara.
  Future<FTime?> _pickTime({required String title, required FTime initial}) {
    var selected = initial;
    return showModalBottomSheet<FTime?>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        final l10n = AppLocalizations.of(sheetContext);
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: sheetContext.theme.typography.body.md.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Gap(12),
                SizedBox(
                  height: 200,
                  child: FTimePicker(
                    hour24: true,
                    control: FTimePickerControl.managed(
                      initial: initial,
                      onChange: (value) => selected = value,
                    ),
                  ),
                ),
                const Gap(12),
                FButton(
                  onPress: () => Navigator.of(sheetContext).pop(selected),
                  child: Text(l10n.placeFormHoursPick),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Field foto kanonik (sama dengan form usul kata): sheet kamera/galeri,
  /// upload segera, thumbnail + status + hapus, preview fullscreen.
  Widget _imagesField() {
    return AttachmentImagesField(
      busy: _busy,
      maxImages: _maxImages,
      maxSizeMb: 5,
      images: _images,
      onChanged: (next) => setState(() {
        _images = next;
        noteDraftChanged();
      }),
      upload: (file, {required bool isPrimary}) async {
        try {
          final url = await _api.uploadImage(file);
          return Either.right(
            AttachmentUploadedImage(
              url: url,
              providerFileId: url,
              isPrimary: isPrimary,
            ),
          );
        } on PlaceContributionException catch (e) {
          return Either.left(
            AttachmentUploadFailure(e.message, errorCode: e.code),
          );
        }
      },
    );
  }

}

class _PinMap extends StatefulWidget {
  const _PinMap({required this.point, required this.onPick});

  final LatLng? point;
  final ValueChanged<LatLng> onPick;

  @override
  State<_PinMap> createState() => _PinMapState();
}

class _PinMapState extends State<_PinMap> {
  MapLibreMapController? _controller;
  var _styleReady = false;

  @override
  void didUpdateWidget(_PinMap old) {
    super.didUpdateWidget(old);
    if (old.point != widget.point) _draw();
  }

  Future<void> _draw() async {
    final controller = _controller;
    if (controller == null || !_styleReady) return;
    await controller.clearCircles();
    final point = widget.point;
    if (point == null) return;
    await controller.addCircle(
      CircleOptions(
        geometry: point,
        circleRadius: 8,
        circleColor: '#E11D48',
        circleStrokeWidth: 2,
        circleStrokeColor: '#FFFFFF',
      ),
    );
    // Kamera ikut ke titik baru supaya marker selalu terlihat.
    if (!mounted) return;
    await controller.animateCamera(
      CameraUpdate.newLatLngZoom(point, SambasMapConfig.placeZoom),
    );
  }

  @override
  Widget build(BuildContext context) {
    final point = widget.point;
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SambasMapView(
        initialCameraPosition: CameraPosition(
          target: point ?? SambasMapConfig.center,
          zoom: point == null
              ? SambasMapConfig.fullscreenZoom
              : SambasMapConfig.placeZoom,
        ),
        annotationOrder: const [AnnotationType.circle],
        analyticsEntry: 'contribute',
        onMapCreated: (controller) => _controller = controller,
        onStyleLoaded: () {
          _styleReady = true;
          _draw();
        },
        onMapClick: (_, latLng) => widget.onPick(latLng),
      ),
    );
  }
}

class _PlaceDraft {
  const _PlaceDraft({
    required this.placeId,
    required this.name,
    required this.slug,
    required this.slugTouched,
    required this.desc,
    required this.hours,
    required this.contact,
    required this.category,
    required this.type,
    required this.regionId,
    required this.regionName,
    required this.villageId,
    required this.villageName,
    required this.lat,
    required this.lng,
    required this.images,
    this.related = const [],
    this.relatedTouched = false,
  });

  final String? placeId;
  final String name;
  final String slug;
  final bool slugTouched;
  final String desc;
  final String hours;
  final String contact;
  final String category;
  final String? type;
  final String? regionId;
  final String? regionName;
  final String? villageId;
  final String? villageName;
  final double? lat;
  final double? lng;
  final List<AttachmentImageSlot> images;
  final List<ContentRelatedLink> related;
  final bool relatedTouched;

  bool get hasContent =>
      relatedTouched ||
      name.trim().isNotEmpty ||
      desc.trim().isNotEmpty ||
      hours.trim().isNotEmpty ||
      contact.trim().isNotEmpty ||
      type != null ||
      regionId != null ||
      villageId != null ||
      lat != null ||
      lng != null ||
      images.isNotEmpty;
}

String slugifyPlace(String name) {
  final buf = StringBuffer();
  var dash = false;
  for (final unit in name.toLowerCase().codeUnits) {
    final ok = (unit >= 97 && unit <= 122) || (unit >= 48 && unit <= 57);
    if (ok) {
      buf.writeCharCode(unit);
      dash = false;
    } else if (!dash && buf.isNotEmpty) {
      buf.write('-');
      dash = true;
    }
  }
  var slug = buf.toString();
  if (slug.endsWith('-')) slug = slug.substring(0, slug.length - 1);
  if (slug.length > 80) slug = slug.substring(0, 80);
  if (slug.endsWith('-')) slug = slug.substring(0, slug.length - 1);
  return slug;
}

String _typeLabel(AppLocalizations l10n, String id) => switch (id) {
  'sejarah' => l10n.placeTypeSejarah,
  'alam' => l10n.placeTypeAlam,
  'religi' => l10n.placeTypeReligi,
  'tirta' => l10n.placeTypeTirta,
  'agro' => l10n.placeTypeAgro,
  'bahari' => l10n.placeTypeBahari,
  'budaya' => l10n.placeTypeBudaya,
  _ => id,
};

String _contactText(Place place) {
  final contact = place.contact;
  if (contact == null || contact.isEmpty) return '';
  return [
    contact.phone,
    contact.email,
    contact.note,
  ].whereType<String>().where((s) => s.isNotEmpty).join('\n');
}
