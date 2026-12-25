import 'dart:async';

import 'package:forui/forui.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/state/form_draft_attachments.dart';
import '../../../../shared/state/local_form_draft_store.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../../shared/utils/form_draft_reset_sheet.dart';
import '../../../../shared/widgets/attachment_images_field.dart';
import '../../../../shared/widgets/markdown/app_markdown_field.dart';
import '../../../../shared/models/content_related_link.dart';
import '../../../../shared/utils/content_related_nav.dart';
import '../../../../shared/widgets/content_related_picker_sheet.dart';
import '../../../../shared/widgets/optional_form_section.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../data/culinary_contribution_api.dart';
import '../providers/cuisine_providers.dart';
import '../../../usaha/presentation/providers/usaha_browse_providers.dart';

enum CulinaryContributeMode { cuisine, usaha, link }

/// Lisensi baku foto warga (PRD kuliner): foto yang diunggah dari app
/// otomatis CC BY-SA 4.0 dan diatribusikan ke akun pengunggah.
const _ccBySa = 'CC BY-SA 4.0';

/// Form usulan kuliner. Tiga mode dalam satu layar supaya warga tidak
/// bingung memilih alur:
/// - [CulinaryContributeMode.cuisine] kuliner baru (boleh anonim)
/// - [CulinaryContributeMode.usaha] usaha/penjual baru (boleh anonim)
/// - [CulinaryContributeMode.link] tandai "tempat X jual kuliner Y" (wajib akun)
class CulinaryContributePage extends ConsumerStatefulWidget {
  const CulinaryContributePage({super.key, required this.mode});

  final CulinaryContributeMode mode;

  @override
  ConsumerState<CulinaryContributePage> createState() =>
      _CulinaryContributePageState();
}

class _CulinaryContributePageState extends ConsumerState<CulinaryContributePage>
    with LocalDraftKeeper<_CulinaryDraft> {
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _ingredients = TextEditingController();
  final _address = TextEditingController();
  final _locationHint = TextEditingController();

  /// Slug tidak ditampilkan ke user - dipilih lewat nama, slug dikirim diam-diam.
  String? _cuisineSlug;
  String? _placeSlug;
  List<AttachmentImageSlot> _images = const [];
  List<ContentRelatedLink> _related = const [];
  bool _relatedTouched = false;
  bool _submitting = false;

  @override
  String get draftKey => 'kuliner:${widget.mode.name}';

  @override
  bool get draftHasContent => captureDraft().hasContent;

  @override
  String get draftToken => [
    _name.text,
    _description.text,
    _ingredients.text,
    _address.text,
    _locationHint.text,
    _cuisineSlug,
    _placeSlug,
    for (final image in _images)
      '${image.id}|${image.localPath}|${image.uploaded?.url}',
    if (_relatedTouched)
      for (final r in _related) '${r.kind}|${r.id}|${r.title}',
  ].join('\u0001');

  @override
  _CulinaryDraft captureDraft() => _CulinaryDraft(
    name: _name.text,
    description: _description.text,
    ingredients: _ingredients.text,
    address: _address.text,
    locationHint: _locationHint.text,
    cuisineSlug: _cuisineSlug,
    placeSlug: _placeSlug,
    images: draftAttachmentSlots(_images),
    related: List<ContentRelatedLink>.from(_related),
    relatedTouched: _relatedTouched,
  );

  @override
  void restoreDraft(_CulinaryDraft draft) {
    _name.text = draft.name;
    _description.text = draft.description;
    _ingredients.text = draft.ingredients;
    _address.text = draft.address;
    _locationHint.text = draft.locationHint;
    _cuisineSlug = draft.cuisineSlug;
    _placeSlug = draft.placeSlug;
    _images = draft.images;
    _related = List<ContentRelatedLink>.from(draft.related);
    _relatedTouched = draft.relatedTouched;
  }

  @override
  void onLocalDraftRestored() {
    if (mounted) setState(() {});
  }

  @override
  Map<String, dynamic> encodeDraft(_CulinaryDraft draft) => {
    'name': draft.name,
    'description': draft.description,
    'ingredients': draft.ingredients,
    'address': draft.address,
    'locationHint': draft.locationHint,
    'cuisineSlug': draft.cuisineSlug,
    'placeSlug': draft.placeSlug,
    'images': encodeAttachmentSlotsForDraft(draft.images),
    'related': [
      for (final r in draft.related)
        {'kind': r.kind, 'id': r.id, 'title': r.title, 'slug': r.slug},
    ],
    if (draft.relatedTouched) 'relatedTouched': true,
  };

  @override
  _CulinaryDraft? decodeDraft(Map<String, dynamic> map) {
    return _CulinaryDraft(
      name: map['name']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      ingredients: map['ingredients']?.toString() ?? '',
      address: map['address']?.toString() ?? '',
      locationHint: map['locationHint']?.toString() ?? '',
      cuisineSlug: map['cuisineSlug']?.toString(),
      placeSlug: map['placeSlug']?.toString(),
      images: decodeAttachmentSlotsFromDraft(map['images']),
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
      _ingredients,
      _address,
      _locationHint,
    ]);
    unawaited(loadLocalDraft());
    unawaited(
      AnalyticsService.instance.logKulinerContributeOpen(
        mode: widget.mode.name,
      ),
    );
  }

  @override
  void dispose() {
    disposeLocalDraftBindings();
    for (final c in [
      _name,
      _description,
      _ingredients,
      _address,
      _locationHint,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _warn(String message) {
    showAppErrorSheet(
      context,
      title: AppLocalizations.of(context).usahaFormIncompleteTitle,
      message: message,
    );
  }

  String _titleOf(AppLocalizations l10n) => switch (widget.mode) {
    CulinaryContributeMode.cuisine => l10n.culinaryFormTitleCuisine,
    CulinaryContributeMode.usaha => l10n.culinaryFormTitlePlace,
    CulinaryContributeMode.link => l10n.culinaryFormTitleLink,
  };

  Future<void> _submit() async {
    final api = ref.read(culinaryContributionApiProvider);
    if (widget.mode == CulinaryContributeMode.link) {
      final cuisine = _cuisineSlug;
      final place = _placeSlug;
      if (cuisine == null || place == null) {
        _warn(AppLocalizations.of(context).culinaryFormPickBoth);
        return;
      }
      setState(() => _submitting = true);
      try {
        await api.submitLink(cuisineSlug: cuisine, placeSlug: place);
        await commitLocalDraft();
        unawaited(
          AnalyticsService.instance.logKulinerContributeSubmit(mode: 'link'),
        );
        if (!mounted) return;
        await _done();
      } on CulinaryException catch (e) {
        if (!mounted) return;
        await showAppErrorSheet(
          context,
          title: AppLocalizations.of(context).exploreEditFailed,
          message: e.message,
        );
      } finally {
        if (mounted) setState(() => _submitting = false);
      }
      return;
    }

    final name = _name.text.trim();
    final l10n = AppLocalizations.of(context);
    if (name.length < 3) {
      _warn(l10n.culinaryFormNameTooShort);
      return;
    }
    if (widget.mode == CulinaryContributeMode.cuisine && name.length > 120) {
      _warn(l10n.culinaryFormNameTooLong);
      return;
    }

    // Upload sudah berjalan di AttachmentImagesField (pola form usul kata);
    // submit hanya memakai URL slot siap.
    if (_images.any((s) => s.uploading)) {
      showFToast(
        context: context,
        title: Text(AppLocalizations.of(context).usahaFormWaitUpload),
      );
      return;
    }
    if (_images.any((s) => s.error)) {
      showFToast(
        context: context,
        title: Text(AppLocalizations.of(context).usahaFormRemoveFailedPhoto),
        variant: FToastVariant.destructive,
      );
      return;
    }
    final readyUrls = [
      for (final s in _images)
        if (s.isReady && s.uploaded != null) s.uploaded!.url,
    ];
    setState(() => _submitting = true);
    try {
      // Atribusi otomatis: pemilik = nama tampilan akun (login) atau
      // "Warga SambasKu" (anonim), lisensi selalu CC BY-SA 4.0 (PRD kuliner).
      // #281: kirim semua foto siap (bukan hanya yang pertama).
      final auth = ref.read(authStatusProvider).value;
      final owner = (auth?.displayName ?? '').trim().isNotEmpty
          ? auth!.displayName!.trim()
          : auth?.username?.trim() ?? '';
      final ownerName = owner.isNotEmpty ? owner : 'Warga SambasKu';
      final images = [
        for (var i = 0; i < readyUrls.length; i++)
          {
            'url': readyUrls[i],
            'is_main': i == 0,
            'attribution': {
              'name': ownerName,
              'license': _ccBySa,
            },
          },
      ];

      if (widget.mode == CulinaryContributeMode.cuisine) {
        await api.submitNewCuisine(
          name: name,
          description: _description.text,
          ingredients: _ingredients.text,
          images: images,
          related: _relatedTouched ? _related : null,
        );
      } else {
        await api.submitNewPlace(
          name: name,
          description: _description.text,
          addressText: _address.text,
          locationHint: _locationHint.text,
        );
      }
      await commitLocalDraft();
      unawaited(
        AnalyticsService.instance.logKulinerContributeSubmit(
          mode: widget.mode.name,
        ),
      );
      if (!mounted) return;
      await _done();
    } on CulinaryException catch (e) {
      if (!mounted) return;
      await showAppErrorSheet(
        context,
        title: AppLocalizations.of(context).exploreEditFailed,
        message: e.message,
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _done() async {
    // Invalidate daftar usulan sebelum sheet/pop supaya item baru tayang.
    ref.invalidate(culinaryProposalsProvider);
    await showAppErrorSheet(
      context,
      title: AppLocalizations.of(context).exploreEditSent,
      message: AppLocalizations.of(context).culinaryFormSentBody,
    );
    if (!mounted) return;
    context.canPop() ? context.pop() : context.go('/explore/cuisine');
  }


  void _clearFormEmpty() {
    _name.clear();
    _description.clear();
    _ingredients.clear();
    _address.clear();
    _locationHint.clear();
    _cuisineSlug = null;
    _placeSlug = null;
    _images = const [];
    _related = const [];
    _relatedTouched = false;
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
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final isLink = widget.mode == CulinaryContributeMode.link;
    final isCuisine = widget.mode == CulinaryContributeMode.cuisine;
    return FScaffold(
      childPad: true,
      header: FHeader.nested(
        title: Text(_titleOf(l10n)),
        prefixes: [
          FHeaderAction.back(
            onPress: () => context.canPop()
                ? context.pop()
                : context.go('/explore/cuisine'),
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
            child: Text(
              _submitting ? l10n.placeFormSending : l10n.exploreEditSubmit,
            ),
          ),
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.only(top: 8, bottom: 16),
        children: [
          Text(
            isLink ? l10n.culinaryFormLinkIntro : l10n.culinaryFormIntro,
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
          const Gap(16),
          if (isLink) ...[
            // Slug tidak ditampilkan: user pilih dari nama, slug dikirim
            // diam-diam ke API (kontrak wire tetap slug).
            // ponytail: pilihan dibatasi halaman pertama katalog (client-side
            // search). Ganti filter server (`q`) kalau katalog membesar.
            FSelect<String>.search(
              items: {
                for (final c in ref.watch(cuisineProvider).value ?? [])
                  c.name: c.slug,
              },
              label: Text(l10n.culinaryFormFieldCuisine),
              hint: l10n.culinaryFormSearchCuisine,
              control: FSelectControl.managed(
                initial: _cuisineSlug,
                onChange: (value) => setState(() {
                  _cuisineSlug = value;
                }),
              ),
            ),
            const Gap(10),
            FSelect<String>.search(
              items: {
                for (final u in ref
                    .watch(usahaBrowseProvider(const UsahaBrowseQuery()))
                    .value
                    ?.items ??
                    [])
                  u.name: u.slug,
              },
              label: Text(l10n.culinaryFormFieldPlace),
              hint: l10n.culinaryFormSearchPlace,
              control: FSelectControl.managed(
                initial: _placeSlug,
                onChange: (value) => setState(() {
                  _placeSlug = value;
                }),
              ),
            ),
          ] else ...[
            FTextField(
              control: FTextFieldControl.managed(controller: _name),
              label: Text(
                isCuisine
                    ? l10n.culinaryFormNameCuisineLabel
                    : l10n.culinaryFormNamePlaceLabel,
              ),
              hint: isCuisine
                  ? l10n.culinaryFormNameCuisineLabel
                  : l10n.culinaryFormNamePlaceHint,
              textCapitalization: TextCapitalization.words,
            ),
            if (!isCuisine) ...[
              const Gap(10),
              FTextField(
                control: FTextFieldControl.managed(controller: _address),
                label: Text(l10n.culinaryFormAddressOptional),
                hint: l10n.culinaryFormAddressHint,
                maxLines: 2,
              ),
            ],
            if (isCuisine) ...[
              const Gap(16),
              Text(l10n.formPhotoOptional, style: theme.typography.body.sm),
              const Gap(6),
              // Foto opsional - field kanonik (pola form usul kata): sheet
              // kamera/galeri, upload segera, thumbnail + status + hapus.
              AttachmentImagesField(
                busy: _submitting,
                maxImages: 5,
                maxSizeMb: 5,
                images: _images,
                onChanged: (next) => setState(() {
                  _images = next;
                  noteDraftChanged();
                }),
                upload: (file, {required bool isPrimary}) async {
                  try {
                    final url = await ref
                        .read(culinaryContributionApiProvider)
                        .uploadImage(file);
                    return Either.right(
                      AttachmentUploadedImage(
                        url: url,
                        providerFileId: url,
                        isPrimary: isPrimary,
                      ),
                    );
                  } on CulinaryException catch (e) {
                    return Either.left(
                      AttachmentUploadFailure(e.message, errorCode: e.code),
                    );
                  }
                },
              ),
              // Foto dari app otomatis CC BY-SA atas nama pengunggah -
              // tidak perlu form atribusi manual (PRD kuliner).
              if (_images.isNotEmpty) ...[
                const Gap(8),
                Text(
                  l10n.culinaryFormPhotoAttribution(_ccBySa),
                  style: theme.typography.body.xs.copyWith(
                    color: theme.colors.mutedForeground,
                  ),
                ),
              ],
            ],
            OptionalFormSection(
              open:
                  _description.text.trim().isNotEmpty ||
                  _ingredients.text.trim().isNotEmpty ||
                  _locationHint.text.trim().isNotEmpty ||
                  _related.isNotEmpty,
              contents: [
                l10n.placeFormDescription,
                if (isCuisine) ...[
                  l10n.culinaryFormIngredientsContents,
                  l10n.contentRelatedAdd,
                ] else
                  l10n.culinaryFormLocationHintContents,
              ],
              children: [
                AppMarkdownField(
                  label: l10n.usahaFormDescription,
                  value: _description.text,
                  imagePurpose: 'culinary',
                  imageUploadPath: '/api/v1/culinary-contributions/images',
                  enabled: !_submitting,
                  onChanged: (next) {
                    _description.text = next;
                    setState(() {});
                    noteDraftChanged();
                  },
                ),
                const Gap(10),
                if (isCuisine)
                  AppMarkdownField(
                    label: l10n.culinaryFormIngredientsOptional,
                    value: _ingredients.text,
                    placeholder: l10n.culinaryFormIngredientsMdHint,
                    imagePurpose: 'culinary',
                    imageUploadPath: '/api/v1/culinary-contributions/images',
                    enabled: !_submitting,
                    onChanged: (next) {
                      _ingredients.text = next;
                      setState(() {});
                      noteDraftChanged();
                    },
                  )
                else ...[
                  FTextField(
                    control: FTextFieldControl.managed(controller: _locationHint),
                    label: Text(l10n.culinaryFormLocationHintOptional),
                    hint: l10n.culinaryFormLocationHintHint,
                  ),
                ],
                if (isCuisine) ..._relatedFields(l10n),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _CulinaryDraft {
  const _CulinaryDraft({
    required this.name,
    required this.description,
    required this.ingredients,
    required this.address,
    required this.locationHint,
    required this.cuisineSlug,
    required this.placeSlug,
    required this.images,
    this.related = const [],
    this.relatedTouched = false,
  });

  final String name;
  final String description;
  final String ingredients;
  final String address;
  final String locationHint;
  final String? cuisineSlug;
  final String? placeSlug;
  final List<AttachmentImageSlot> images;
  final List<ContentRelatedLink> related;
  final bool relatedTouched;

  bool get hasContent =>
      relatedTouched ||
      name.trim().isNotEmpty ||
      description.trim().isNotEmpty ||
      ingredients.trim().isNotEmpty ||
      address.trim().isNotEmpty ||
      locationHint.trim().isNotEmpty ||
      (cuisineSlug != null && cuisineSlug!.isNotEmpty) ||
      (placeSlug != null && placeSlug!.isNotEmpty) ||
      images.isNotEmpty ||
      related.isNotEmpty;
}
