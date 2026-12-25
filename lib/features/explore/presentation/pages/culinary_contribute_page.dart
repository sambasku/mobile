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
import '../../../../shared/utils/form_draft_reset_sheet.dart';
import '../../../../shared/widgets/attachment_images_field.dart';
import '../../../../shared/widgets/markdown/app_markdown_field.dart';
import '../../../../shared/models/content_related_link.dart';
import '../../../../shared/widgets/contribute_form.dart';
import '../../../../shared/widgets/option_picker_sheet.dart';
import '../../../../shared/widgets/optional_form_section.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../data/culinary_contribution_api.dart';
import '../../explore_router.dart';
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
    showContributeIncomplete(context, message);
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
        _done();
      } on CulinaryException catch (e) {
        if (!mounted) return;
        await showContributeFailed(context, e.message);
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
    if (!contributePhotosReady(context, _images)) return;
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
      _done();
    } on CulinaryException catch (e) {
      if (!mounted) return;
      await showContributeFailed(context, e.message);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _done() {
    // Invalidate daftar usulan sebelum pindah halaman supaya item baru tayang.
    ref.invalidate(culinaryProposalsProvider);
    finishContribution(
      context,
      isAuth: ref.read(authStatusProvider).value?.isAuth == true,
      proposalsPath: ExploreRouter.cuisineProposals.path,
      fallbackPath: ExploreRouter.cuisineList.path,
    );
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

  Future<void> _resetForm() async {
    if (!draftHasContent) return;
    final l10n = AppLocalizations.of(context);
    final ok = await confirmFormDraftReset(context, l10n);
    if (!ok || !mounted) return;
    _clearFormEmpty();
    await abandonLocalDraft();
    if (mounted) setState(() {});
  }

  Widget _slugPicker({
    required IconData icon,
    required String label,
    required String placeholder,
    required String searchHint,
    required String? selected,
    required Map<String, String> names,
    required ValueChanged<String> onPicked,
  }) {
    return ContributePickTile(
      icon: icon,
      label: label,
      value: names[selected],
      placeholder: placeholder,
      onPress: _submitting
          ? null
          : () async {
              final picked = await showOptionPickerSheet<String>(
                context,
                title: placeholder,
                icon: icon,
                searchable: true,
                searchHint: searchHint,
                items: [
                  for (final MapEntry(key: slug, value: name) in names.entries)
                    OptionPickerItem(
                      value: slug,
                      label: name,
                      selected: slug == selected,
                    ),
                ],
              );
              if (picked == null || !mounted) return;
              setState(() => onPicked(picked));
              noteDraftChanged();
            },
    );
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
      footer: ContributeSubmitBar(busy: _submitting, onSubmit: _submit),
      child: ListView(
        padding: const EdgeInsets.only(bottom: 40),
        children: [
          ContributeFormIntro(
            isLink
                ? l10n.culinaryFormLinkIntro
                : l10n.contributeFormIntro(l10n.contributeFormNeedName),
          ),
          if (isLink) ...[
            // Slug tidak ditampilkan: user pilih dari nama, slug dikirim
            // diam-diam ke API (kontrak wire tetap slug).
            // ponytail: pilihan dibatasi halaman pertama katalog (client-side
            // search). Ganti filter server (`q`) kalau katalog membesar.
            _slugPicker(
              icon: FLucideIcons.utensilsCrossed,
              label: l10n.culinaryFormFieldCuisine,
              placeholder: l10n.culinaryFormPickCuisine,
              searchHint: l10n.culinaryFormSearchCuisine,
              selected: _cuisineSlug,
              names: {
                for (final c in ref.watch(cuisineProvider).value ?? [])
                  c.slug: c.name,
              },
              onPicked: (slug) => _cuisineSlug = slug,
            ),
            const Gap(12),
            _slugPicker(
              icon: FLucideIcons.store,
              label: l10n.culinaryFormFieldPlace,
              placeholder: l10n.culinaryFormPickPlace,
              searchHint: l10n.culinaryFormSearchPlace,
              selected: _placeSlug,
              names: {
                for (final u in ref
                    .watch(usahaBrowseProvider(const UsahaBrowseQuery()))
                    .value
                    ?.items ??
                    [])
                  u.slug: u.name,
              },
              onPicked: (slug) => _placeSlug = slug,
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
                  ? l10n.contributeFormCuisineExample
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
              ContributeFormLabel(l10n.formPhotoOptional),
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
                  l10n.contributeFormRelated,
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
                if (isCuisine)
                  ContributeRelatedField(
                links: _related,
                enabled: !_submitting,
                onChanged: (next) {
                  setState(() {
                    _related = next;
                    _relatedTouched = true;
                  });
                  noteDraftChanged();
                },
              ),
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
