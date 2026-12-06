import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sambasku_markdown/sambasku_markdown.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/state/form_draft_attachments.dart';
import '../../../../shared/state/local_form_draft_store.dart';
import '../../../../shared/utils/compress_image_for_upload.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../../shared/utils/form_draft_reset_sheet.dart';
import '../../../../shared/utils/image_sheet_drawer.dart';
import '../../../../shared/widgets/attachment_images_field.dart';
import '../../../../shared/widgets/image_crop_page.dart';
import '../../../../shared/widgets/markdown/app_markdown_field.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../../explore/explore_router.dart';
import '../../data/community_api.dart';
import '../../domain/community_org.dart';
import '../providers/community_providers.dart';

class CommunityContributePage extends ConsumerStatefulWidget {
  const CommunityContributePage({super.key});

  @override
  ConsumerState<CommunityContributePage> createState() =>
      _CommunityContributePageState();
}

class _CommunityContributePageState
    extends ConsumerState<CommunityContributePage>
    with LocalDraftKeeper<_CommunityDraft> {
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _picker = ImagePicker();
  File? _logo;
  String _categoryId = CommunityCategory.lain.id;
  bool _submitting = false;

  @override
  String get draftKey => 'komunitas:new';

  @override
  bool get draftHasContent => captureDraft().hasContent;

  @override
  String get draftToken => [
    _name.text,
    _description.text,
    _categoryId,
    _logo?.path ?? '',
  ].join('\u0001');

  List<AttachmentImageSlot> _logoSlots() {
    final logo = _logo;
    if (logo == null) return const [];
    return [
      AttachmentImageSlot(id: 'community_logo', localPath: logo.path),
    ];
  }

  @override
  _CommunityDraft captureDraft() => _CommunityDraft(
    name: _name.text,
    description: _description.text,
    categoryId: _categoryId,
    logo: draftAttachmentSlots(_logoSlots()),
  );

  @override
  void restoreDraft(_CommunityDraft draft) {
    _name.text = draft.name;
    _description.text = draft.description;
    _categoryId = draft.categoryId;
    final slot = draft.logo.isEmpty ? null : draft.logo.first;
    if (slot != null &&
        slot.localPath.isNotEmpty &&
        File(slot.localPath).existsSync()) {
      _logo = File(slot.localPath);
    } else {
      _logo = null;
    }
  }

  @override
  void onLocalDraftRestored() {
    if (mounted) setState(() {});
  }

  @override
  Map<String, dynamic> encodeDraft(_CommunityDraft draft) => {
    'name': draft.name,
    'description': draft.description,
    'categoryId': draft.categoryId,
    'logo': encodeAttachmentSlotsForDraft(draft.logo),
  };

  @override
  _CommunityDraft? decodeDraft(Map<String, dynamic> map) {
    return _CommunityDraft(
      name: map['name']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      categoryId: map['categoryId']?.toString() ?? CommunityCategory.lain.id,
      logo: decodeAttachmentSlotsFromDraft(map['logo']),
    );
  }

  @override
  void initState() {
    super.initState();
    watchDraftControllers([_name, _description]);
    unawaited(loadLocalDraft());
    Future<void>.microtask(() {
      if (!mounted) return;
      unawaited(AnalyticsService.instance.logCommunityContributeOpen());
    });
  }

  @override
  void dispose() {
    disposeLocalDraftBindings();
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  void _clearFormEmpty() {
    _name.clear();
    _description.clear();
    _logo = null;
    _categoryId = CommunityCategory.lain.id;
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

  void _pickLogo() {
    showImageSheetDrawer(
      context,
      picker: _picker,
      filePicker: false,
      lockedAspectRatio: const CropAspectRatio(label: '1:1', ratio: 1),
      onPicked: (file) {
        if (!mounted) return;
        setState(() => _logo = file);
        noteDraftChanged();
      },
    );
  }

  Future<void> _submit() async {
    if (_submitting) return;
    final l10n = AppLocalizations.of(context);
    final name = _name.text.trim();
    final description = _description.text.trim();
    if (name.length < 2) {
      showFToast(
        context: context,
        title: Text(l10n.communityContributeNameRequired),
      );
      return;
    }
    if (stripMarkdownToPlainText(description).length < 10) {
      showFToast(
        context: context,
        title: Text(l10n.communityContributeDescRequired),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      String? logoUrl;
      final logo = _logo;
      if (logo != null) {
        final compressed = await compressImageForUpload(
          logo,
          maxWidth: 512,
          maxHeight: 512,
        );
        if (!mounted) return;
        logoUrl = await ref.read(
          uploadCommunityLogoProvider(compressed).future,
        );
      }
      if (!mounted) return;
      await ref.read(communityMineControllerProvider.notifier).submit(
        name: name,
        description: description,
        category: _categoryId,
        logoUrl: logoUrl,
      );
      unawaited(AnalyticsService.instance.logCommunityContributeSubmit());
      await commitLocalDraft();
      if (!mounted) return;
      showFToast(
        context: context,
        title: Text(l10n.communityContributeSuccess),
      );
      context.pushReplacement(ExploreRouter.communityProposals.path);
    } on CommunityException catch (e) {
      if (!mounted) return;
      await showAppErrorSheet(
        context,
        title: l10n.communityContributeFailed,
        message: e.message,
      );
    } catch (_) {
      if (!mounted) return;
      await showAppErrorSheet(
        context,
        title: l10n.communityContributeFailed,
        message: l10n.communitySaveFailed,
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final auth = ref.watch(authStatusProvider);
    final authed = auth.value?.isAuth == true;
    final catsAsync = ref.watch(communityCategoriesProvider);

    return FScaffold(
      header: FHeader.nested(
        title: Text(l10n.communityContributeTitle),
        prefixes: [
          FHeaderAction.back(
            onPress: () => context.canPop()
                ? context.pop()
                : context.go('/explore/komunitas'),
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
      footer: authed
          ? SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                child: FButton(
                  onPress: _submitting ? null : _submit,
                  prefix: _submitting
                      ? const FCircularProgress(size: .sm)
                      : null,
                  child: Text(
                    _submitting
                        ? l10n.communityContributeSubmitting
                        : l10n.communityContributeSubmit,
                  ),
                ),
              ),
            )
          : null,
      child: auth.when(
        loading: () => const Center(child: FCircularProgress()),
        error: (_, _) => _LoginGate(l10n: l10n),
        data: (_) => authed
            ? _FormBody(
                theme: theme,
                logo: _logo,
                name: _name,
                description: _description,
                categoryId: _categoryId,
                categories: catsAsync.asData?.value ??
                    [
                      for (final c in CommunityCategory.formValues)
                        CommunityCategoryRef(
                          id: c.id,
                          name: _fallbackCategoryLabel(l10n, c),
                        ),
                    ],
                onCategory: (id) {
                  setState(() => _categoryId = id);
                  noteDraftChanged();
                },
                onPickLogo: _pickLogo,
                submitting: _submitting,
                onDescriptionChanged: (next) {
                  _description.text = next;
                  setState(() {});
                },
              )
            : _LoginGate(l10n: l10n),
      ),
    );
  }
}

class _CommunityDraft {
  const _CommunityDraft({
    required this.name,
    required this.description,
    required this.categoryId,
    required this.logo,
  });

  final String name;
  final String description;
  final String categoryId;
  final List<AttachmentImageSlot> logo;

  bool get hasContent =>
      name.trim().isNotEmpty ||
      description.trim().isNotEmpty ||
      categoryId != CommunityCategory.lain.id ||
      logo.isNotEmpty;
}

String _fallbackCategoryLabel(AppLocalizations l10n, CommunityCategory c) =>
    switch (c) {
      CommunityCategory.seni => l10n.communityCategorySeni,
      CommunityCategory.bahasa => l10n.communityCategoryBahasa,
      CommunityCategory.pendidikan => l10n.communityCategoryPendidikan,
      CommunityCategory.ukm => l10n.communityCategoryUkm,
      CommunityCategory.lain => l10n.communityCategoryLain,
      CommunityCategory.semua => l10n.communityCategoryAll,
    };

class _FormBody extends StatelessWidget {
  const _FormBody({
    required this.theme,
    required this.logo,
    required this.name,
    required this.description,
    required this.categoryId,
    required this.categories,
    required this.onCategory,
    required this.onPickLogo,
    required this.submitting,
    required this.onDescriptionChanged,
  });

  final FThemeData theme;
  final File? logo;
  final TextEditingController name;
  final TextEditingController description;
  final String categoryId;
  final List<CommunityCategoryRef> categories;
  final ValueChanged<String> onCategory;
  final VoidCallback onPickLogo;
  final bool submitting;
  final ValueChanged<String> onDescriptionChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final selected = categories.cast<CommunityCategoryRef?>().firstWhere(
      (c) => c!.id == categoryId,
      orElse: () => categories.isEmpty
          ? const CommunityCategoryRef(id: 'lain', name: 'Lainnya')
          : categories.first,
    )!;

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        Center(
          child: Column(
            children: [
              GestureDetector(
                onTap: onPickLogo,
                child: Semantics(
                  button: true,
                  label: l10n.communityContributePickLogo,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: 120,
                      height: 120,
                      child: logo == null
                          ? Image.asset(
                              'assets/images/placeholder_512.png',
                              fit: BoxFit.cover,
                            )
                          : Image.file(logo!, fit: BoxFit.cover),
                    ),
                  ),
                ),
              ),
              const Gap(4),
              Text(
                l10n.communityContributePickLogo,
                style: theme.typography.body.xs.copyWith(
                  color: theme.colors.mutedForeground,
                ),
              ),
            ],
          ),
        ),
        const Gap(16),
        Text(
          l10n.communityContributeName,
          style: theme.typography.body.sm.copyWith(fontWeight: FontWeight.w600),
        ),
        const Gap(6),
        FTextField(
          control: FTextFieldControl.managed(controller: name),
          hint: l10n.communityContributeNameHint,
          maxLength: 100,
        ),
        const Gap(16),
        FTileGroup(
          children: [
            FSelectMenuTile<String>(
              key: ValueKey(selected.id),
              title: Text(l10n.communityContributeCategory),
              details: Text(selected.name),
              selectControl: FMultiValueControl.managedRadio(
                initial: selected.id,
                onChange: (values) {
                  if (values.length == 1) onCategory(values.first);
                },
              ),
              menu: [
                for (final c in categories)
                  FSelectTile(value: c.id, title: Text(c.name)),
              ],
            ),
          ],
        ),
        const Gap(16),
        AppMarkdownField(
          label: l10n.communityContributeDesc,
          value: description.text,
          placeholder: l10n.communityContributeDescHint,
          imagePurpose: 'community',
          enabled: !submitting,
          onChanged: onDescriptionChanged,
        ),
        const Gap(8),
        Text(
          l10n.communityContributeNote,
          style: theme.typography.body.xs.copyWith(
            color: theme.colors.mutedForeground,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

class _LoginGate extends StatelessWidget {
  const _LoginGate({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              FLucideIcons.users,
              size: 40,
              color: theme.colors.mutedForeground,
            ),
            const Gap(10),
            Text(
              l10n.communityContributeLoginGate,
              style: theme.typography.body.md.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const Gap(16),
            FButton(
              variant: FButtonVariant.outline,
              onPress: () => context.push('/login'),
              child: Text(l10n.commonLoginRequiredShort),
            ),
          ],
        ),
      ),
    );
  }
}
