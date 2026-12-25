import 'dart:async';

import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_error_text.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/utils/https_url.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/content_related_link.dart';
import '../../../../shared/state/form_draft_attachments.dart';
import '../../../../shared/state/local_form_draft_store.dart';
import '../../../../shared/utils/content_related_nav.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../../shared/utils/form_draft_reset_sheet.dart';
import '../../../../shared/widgets/attachment_images_field.dart';
import '../../../../shared/widgets/content_related_picker_sheet.dart';
import '../../../../shared/widgets/image_crop_page.dart';
import '../../../../shared/widgets/markdown/app_markdown_field.dart';
import '../../../../shared/widgets/option_picker_sheet.dart';
import '../../../../shared/widgets/optional_form_section.dart';
import '../../../../shared/widgets/pasteable_url_field.dart';
import '../../data/encyclopedia_markdown_upload.dart';
import '../../data/encyclopedia_providers.dart';
import '../../domain/encyclopedia.entity.dart';
import '../../encyclopedia_router.dart';
import '../providers/encyclopedia_contribution_providers.dart';
import '../providers/encyclopedia_detail_providers.dart';
import '../providers/encyclopedia_list_providers.dart';
import '../utils/encyclopedia_auth.dart';
import '../utils/encyclopedia_back.dart';

/// Rasio crop sampul = hero detail (16:10).
const _kCoverAspect = CropAspectRatio(label: '16:10', ratio: 16 / 10);

class EncyclopediaContributionPage extends ConsumerStatefulWidget {
  const EncyclopediaContributionPage({
    super.key,
    this.articleSlug,
    this.contributionId,
  });

  /// Mode usul perbaikan artikel published (query `article_slug`).
  final String? articleSlug;

  /// Mode ubah usulan yang belum diverifikasi (query `contribution_id`).
  final String? contributionId;

  @override
  ConsumerState<EncyclopediaContributionPage> createState() =>
      _EncyclopediaContributionPageState();
}

class _EncyclopediaContributionPageState
    extends ConsumerState<EncyclopediaContributionPage>
    with LocalDraftKeeper<_EncyclopediaDraft> {
  final _titleController = TextEditingController();
  final _tagsController = TextEditingController();
  final _sourceUrlController = TextEditingController();
  String _bodyMd = '';
  String? _categoryId;
  List<AttachmentImageSlot> _cover = const [];
  List<ContentRelatedLink> _related = const [];
  bool _relatedTouched = false;

  /// ULID artikel target (mode edit artikel published).
  String? _articleId;

  bool _prefilled = false;
  bool _submitting = false;
  bool _authChecked = false;

  bool get _isEditingContribution =>
      widget.contributionId != null && widget.contributionId!.isNotEmpty;

  @override
  String get draftKey =>
      'ensiklopedia:${widget.contributionId ?? widget.articleSlug ?? 'new'}';

  @override
  bool get draftHasContent => captureDraft().hasContent;

  @override
  String get draftToken => [
    _articleId,
    _titleController.text,
    _tagsController.text,
    _sourceUrlController.text,
    _bodyMd,
    _categoryId,
    for (final image in _cover)
      '${image.id}|${image.localPath}|${image.uploaded?.url}',
    if (_relatedTouched)
      for (final r in _related) '${r.kind}:${r.id}',
  ].join('\u0001');

  @override
  _EncyclopediaDraft captureDraft() => _EncyclopediaDraft(
    articleId: _articleId,
    title: _titleController.text,
    tags: _tagsController.text,
    sourceUrl: _sourceUrlController.text,
    bodyMd: _bodyMd,
    categoryId: _categoryId,
    cover: draftAttachmentSlots(_cover),
    related: _related,
    relatedTouched: _relatedTouched,
  );

  @override
  void restoreDraft(_EncyclopediaDraft draft) {
    _articleId = draft.articleId;
    _titleController.text = draft.title;
    _tagsController.text = draft.tags;
    _related = draft.related;
    _relatedTouched = draft.relatedTouched;
    _sourceUrlController.text = draft.sourceUrl;
    _bodyMd = draft.bodyMd;
    _categoryId = draft.categoryId;
    _cover = draft.cover;
    if (draft.articleId != null || draft.hasContent) {
      _prefilled = true;
    }
  }

  @override
  void onLocalDraftRestored() {
    if (mounted) setState(() {});
  }

  @override
  Map<String, dynamic> encodeDraft(_EncyclopediaDraft draft) => {
    'articleId': draft.articleId,
    'title': draft.title,
    'tags': draft.tags,
    'sourceUrl': draft.sourceUrl,
    'bodyMd': draft.bodyMd,
    'categoryId': draft.categoryId,
    'cover': encodeAttachmentSlotsForDraft(draft.cover),
    'relatedTouched': draft.relatedTouched,
    'related': [
      for (final r in draft.related)
        {
          'kind': r.kind,
          'id': r.id,
          'title': r.title,
          if (r.slug != null) 'slug': r.slug,
          if (r.coverUrl != null) 'cover_url': r.coverUrl,
        },
    ],
  };

  @override
  _EncyclopediaDraft? decodeDraft(Map<String, dynamic> map) {
    return _EncyclopediaDraft(
      articleId: map['articleId']?.toString(),
      title: map['title']?.toString() ?? '',
      tags: map['tags']?.toString() ?? '',
      sourceUrl: map['sourceUrl']?.toString() ?? '',
      bodyMd: map['bodyMd']?.toString() ?? '',
      categoryId: map['categoryId']?.toString(),
      cover: decodeAttachmentSlotsFromDraft(map['cover']),
      related: ContentRelatedLink.listFromJson(map['related']),
      relatedTouched: map['relatedTouched'] == true,
    );
  }

  void _setCoverFromUrl(String? url, {String? originalUrl}) {
    final trimmed = url?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      _cover = const [];
      return;
    }
    final ori = originalUrl?.trim();
    _cover = [
      AttachmentImageSlot(
        id: 'cover-existing',
        localPath: '',
        uploaded: AttachmentUploadedImage(
          url: trimmed,
          providerFileId: trimmed,
          originalUrl: (ori != null && ori.isNotEmpty) ? ori : null,
          isPrimary: true,
        ),
      ),
    ];
  }

  String? get _readyCoverUrl {
    if (_cover.isEmpty || !_cover.first.isReady) return null;
    return _cover.first.uploaded?.url;
  }

  String? get _readyCoverOri {
    if (_cover.isEmpty || !_cover.first.isReady) return null;
    final ori = _cover.first.uploaded?.originalUrl?.trim();
    if (ori != null && ori.isNotEmpty) return ori;
    return null;
  }

  @override
  void initState() {
    super.initState();
    watchDraftControllers([
      _titleController,
      _tagsController,
      _sourceUrlController,
    ]);
    unawaited(loadLocalDraft());
    WidgetsBinding.instance.addPostFrameCallback((_) => _ensureAuth());
    Future<void>.microtask(() {
      if (!mounted) return;
      unawaited(AnalyticsService.instance.logEncyclopediaContributeOpen());
    });
  }

  Future<void> _ensureAuth() async {
    if (!mounted || _authChecked) return;
    _authChecked = true;
    final l10n = AppLocalizations.of(context);
    final ok = await ensureEncyclopediaAuth(
      context,
      ref,
      body: l10n.encyclopediaLoginContributeBody,
    );
    if (!ok && mounted) {
      encyclopediaPopOrGoExplore(context);
    }
  }

  @override
  void dispose() {
    disposeLocalDraftBindings();
    _titleController.dispose();
    _tagsController.dispose();
    _sourceUrlController.dispose();
    super.dispose();
  }

  String? _selectedCategoryName(List<EncyclopediaCategory> categories) {
    final id = _categoryId;
    if (id == null || id.isEmpty) return null;
    for (final category in categories) {
      if (category.id == id) return category.name;
    }
    return null;
  }

  Future<void> _pickCategory(List<EncyclopediaCategory> categories) async {
    if (_submitting || categories.isEmpty) return;
    final l10n = AppLocalizations.of(context);
    final picked = await showOptionPickerSheet<String>(
      context,
      title: l10n.encyclopediaFieldCategory,
      icon: FLucideIcons.listFilter,
      items: [
        for (final category in categories)
          OptionPickerItem(
            value: category.id,
            label: category.name,
            selected: category.id == _categoryId,
          ),
      ],
    );
    if (!mounted || picked == null || picked.isEmpty) return;
    setState(() => _categoryId = picked);
  }

  void _applyArticle(EncyclopediaArticle article) {
    _prefilled = true;
    _articleId = article.id;
    _titleController.text = article.title;
    _bodyMd = article.bodyMd;
    _categoryId = article.category.id;
    _tagsController.text = article.tags.join(', ');
    _sourceUrlController.text = article.sourceUrl ?? '';
    _setCoverFromUrl(article.coverUrl, originalUrl: article.coverOri);
    _related = List<ContentRelatedLink>.from(article.related);
    sealDraftBaseline();
  }

  void _applyContribution(MyContributionItem item) {
    _prefilled = true;
    _articleId = item.articleId;
    final p = item.payload;
    if (p != null) {
      _titleController.text = p.title;
      _bodyMd = p.bodyMd;
      _categoryId = p.categoryId;
      _tagsController.text = p.tags.join(', ');
      _sourceUrlController.text = p.sourceUrl ?? '';
      _setCoverFromUrl(p.coverUrl, originalUrl: p.coverOri);
      _related = List<ContentRelatedLink>.from(p.related);
    }
    sealDraftBaseline();
  }

  Map<String, dynamic> _payloadBody() {
    final source = _sourceUrlController.text.trim();
    final coverUrl = _readyCoverUrl;
    final coverOri = _readyCoverOri;
    return {
      'title': _titleController.text.trim(),
      'excerpt': '',
      'body_md': _bodyMd.trim(),
      'category_id': _categoryId!,
      'tags': _tagsController.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(),
      // PATCH mengganti seluruh payload - null = hapus sampul.
      'cover_url': coverUrl,
      'cover_ori': coverOri,
      if (source.isNotEmpty) 'source_url': source,
      if (_relatedTouched)
        'related': _related.map((e) => e.toRefJson()).toList(),
    };
  }

  Future<void> _addRelated() async {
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
    setState(() {
      _related = _related.where((e) => e.id != row.id).toList();
      _relatedTouched = true;
    });
    noteDraftChanged();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    final l10n = AppLocalizations.of(context);
    if (_categoryId == null || _categoryId!.isEmpty) {
      showFToast(context: context, title: Text(l10n.encyclopediaCategoryEmpty));
      return;
    }
    if (_titleController.text.trim().isEmpty || _bodyMd.trim().isEmpty) {
      showFToast(context: context, title: Text(l10n.encyclopediaFieldRequired));
      return;
    }
    final sourceRaw = _sourceUrlController.text.trim();
    var source = '';
    if (sourceRaw.isNotEmpty) {
      final normalized = normalizeHttpsUrl(sourceRaw);
      if (normalized == null) {
        showFToast(
          context: context,
          title: Text(l10n.encyclopediaFieldSourceUrlHttpsRequired),
        );
        return;
      }
      source = normalized;
      _sourceUrlController.text = normalized;
    }
    if (_cover.any((s) => s.uploading)) {
      showFToast(context: context, title: Text(l10n.encyclopediaCoverWaitUpload));
      return;
    }
    if (_cover.any((s) => s.error)) {
      showFToast(
        context: context,
        title: Text(l10n.encyclopediaCoverRemoveFailed),
        variant: FToastVariant.destructive,
      );
      return;
    }

    if (_isEditingContribution) {
      final id = widget.contributionId!;
      setState(() => _submitting = true);
      try {
        await ref
            .read(encyclopediaRepositoryProvider)
            .updateContribution(id, _payloadBody());
        await commitLocalDraft();
        if (!mounted) return;
        ref.invalidate(myEncyclopediaContributionsProvider);
        context.pushReplacement(EncyclopediaRouter.myContributions.path);
      } on DioException catch (e) {
        if (!mounted) return;
        await showAppErrorSheet(
          context,
          message: _encyclopediaSubmitErrorMessage(
            e,
            l10n,
            fallback: l10n.encyclopediaUpdateFailed,
          ),
        );
      } catch (_) {
        if (!mounted) return;
        await showAppErrorSheet(
          context,
          message: l10n.encyclopediaUpdateFailed,
        );
      } finally {
        if (mounted) setState(() => _submitting = false);
      }
      return;
    }

    final isEditArticle = widget.articleSlug != null;
    if (isEditArticle && (_articleId == null || _articleId!.isEmpty)) {
      showFToast(
        context: context,
        title: Text(l10n.encyclopediaEditArticleMissing),
      );
      return;
    }
    final payload = SubmitEncyclopediaContributionPayload(
      kind: isEditArticle ? 'edit' : 'new',
      title: _titleController.text.trim(),
      excerpt: '',
      bodyMd: _bodyMd.trim(),
      categoryId: _categoryId!,
      tags: _tagsController.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(),
      articleId: isEditArticle ? _articleId : null,
      coverUrl: _readyCoverUrl,
      coverOri: _readyCoverOri,
      sourceUrl: source.isEmpty ? null : source,
      related: _relatedTouched ? _related : null,
    );
    setState(() => _submitting = true);
    try {
      await ref
          .read(encyclopediaRepositoryProvider)
          .submitContribution(payload);
      unawaited(AnalyticsService.instance.logEncyclopediaContributeSubmit());
      await commitLocalDraft();
      if (!mounted) return;
      ref.invalidate(myEncyclopediaContributionsProvider);
      context.pushReplacement(EncyclopediaRouter.myContributions.path);
    } on DioException catch (e) {
      if (!mounted) return;
      await showAppErrorSheet(
        context,
        message: _encyclopediaSubmitErrorMessage(
          e,
          l10n,
          fallback: l10n.encyclopediaSubmitFailed,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      await showAppErrorSheet(
        context,
        message: l10n.encyclopediaSubmitFailed,
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }


  void _clearFormEmpty() {
    _titleController.clear();
    _tagsController.clear();
    _sourceUrlController.clear();
    _bodyMd = '';
    _categoryId = null;
    _cover = const [];
    _related = const [];
    _relatedTouched = false;
    _articleId = null;
    _prefilled = false;
  }

  Future<void> _resetForm() async {
    if (!draftHasContent) return;
    final l10n = AppLocalizations.of(context);
    final ok = await confirmFormDraftReset(context, l10n);
    if (!ok || !mounted) return;

    _clearFormEmpty();

    final contributionId = widget.contributionId;
    if (contributionId != null && contributionId.isNotEmpty) {
      final items = ref.read(myEncyclopediaContributionsProvider).asData?.value;
      if (items != null) {
        for (final item in items) {
          if (item.id == contributionId) {
            _applyContribution(item);
            break;
          }
        }
      }
    } else {
      final slug = widget.articleSlug;
      if (slug != null) {
        final article = ref.read(encyclopediaArticleProvider(slug)).asData?.value;
        if (article != null) {
          _applyArticle(article);
        }
      }
    }

    await abandonLocalDraft();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final categories = ref.watch(encyclopediaCategoriesProvider).value ?? [];
    final selectedCategory = _selectedCategoryName(categories);
    final bodyEmpty = _bodyMd.trim().isEmpty;

    final contributionId = widget.contributionId;
    if (contributionId != null &&
        contributionId.isNotEmpty &&
        !_prefilled) {
      final items =
          ref.watch(myEncyclopediaContributionsProvider).asData?.value;
      if (items != null) {
        MyContributionItem? match;
        for (final item in items) {
          if (item.id == contributionId) {
            match = item;
            break;
          }
        }
        if (match != null) {
          final found = match;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted || _prefilled) return;
            setState(() => _applyContribution(found));
          });
        }
      }
    }

    final slug = widget.articleSlug;
    if (slug != null && !_prefilled && !_isEditingContribution) {
      final article = ref.watch(encyclopediaArticleProvider(slug)).asData?.value;
      if (article != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || _prefilled) return;
          setState(() => _applyArticle(article));
        });
      }
    }

    final titleText = _isEditingContribution
        ? l10n.encyclopediaContributeUpdateTitle
        : (widget.articleSlug == null
              ? l10n.encyclopediaContributeTitle
              : l10n.encyclopediaContributeEditTitle);
    final ctaText = _isEditingContribution
        ? l10n.encyclopediaUpdateButton
        : l10n.encyclopediaSubmitButton;

    return FScaffold(
      childPad: true,
      header: FHeader.nested(
        title: Text(titleText),
        prefixes: [
          FHeaderAction.back(
            onPress: () => encyclopediaPopOrGoExplore(context),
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
      footer: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: FButton(
            onPress: _submitting ? null : _submit,
            prefix: _submitting ? const FCircularProgress() : null,
            child: Text(ctaText),
          ),
        ),
      ),
      // Horizontal dari childPad FScaffold - jangan dobel padding scroll.
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 8, bottom: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FTextField(
              control: FTextFieldControl.managed(controller: _titleController),
              label: Text(l10n.encyclopediaFieldTitle),
              hint: l10n.encyclopediaFieldTitlePlaceholder,
              textInputAction: TextInputAction.next,
            ),
            const Gap(12),
            if (categories.isEmpty)
              Text(
                l10n.encyclopediaLoadFailed,
                style: theme.typography.body.sm.copyWith(
                  color: theme.colors.mutedForeground,
                ),
              )
            else ...[
              Text(
                l10n.encyclopediaFieldCategory,
                style: theme.typography.body.sm.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colors.foreground,
                ),
              ),
              const Gap(6),
              FTileGroup(
                children: [
                  FTile(
                    title: Text(
                      selectedCategory ??
                          l10n.encyclopediaFieldCategoryPlaceholder,
                      style: selectedCategory == null
                          ? theme.typography.body.sm.copyWith(
                              color: theme.colors.mutedForeground,
                            )
                          : null,
                    ),
                    suffix: Icon(
                      FLucideIcons.chevronDown,
                      color: theme.colors.mutedForeground,
                    ),
                    onPress: _submitting
                        ? null
                        : () => _pickCategory(categories),
                  ),
                ],
              ),
            ],
            const Gap(12),
            AppMarkdownField(
              label: l10n.encyclopediaFieldBody,
              value: _bodyMd,
              placeholder: l10n.encyclopediaBodyTapHint,
              description:
                  bodyEmpty ? null : l10n.encyclopediaBodyHasContentHint,
              editorTitle: l10n.mdEditorTitle,
              imagePurpose: 'encyclopedia',
              enabled: !_submitting,
              onChanged: (next) {
                setState(() {
                  _bodyMd = next;
                  noteDraftChanged();
                });
              },
            ),
            OptionalFormSection(
              open:
                  _isEditingContribution ||
                  widget.articleSlug != null ||
                  _tagsController.text.trim().isNotEmpty ||
                  _sourceUrlController.text.trim().isNotEmpty ||
                  _cover.isNotEmpty ||
                  _related.isNotEmpty,
              contents: [
                l10n.encyclopediaFieldCover,
                l10n.formTagsContents,
                l10n.encyclopediaFieldSourceUrl,
                l10n.contentRelatedAdd,
              ],
              children: [
                FTextField(
                  control: FTextFieldControl.managed(controller: _tagsController),
                  label: Text(l10n.encyclopediaFieldTags),
                  hint: l10n.encyclopediaFieldTagsPlaceholder,
                ),
                const Gap(12),
                PasteableUrlField(
                  controller: _sourceUrlController,
                  enabled: !_submitting,
                  label: Text(l10n.encyclopediaFieldSourceUrl),
                  hint: l10n.encyclopediaFieldSourceUrlHint,
                  textInputAction: TextInputAction.next,
                ),
                const Gap(12),
                Text(
                  l10n.encyclopediaFieldCover,
                  style: theme.typography.body.sm.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colors.foreground,
                  ),
                ),
                const Gap(4),
                Text(
                  l10n.encyclopediaFieldCoverHint,
                  style: theme.typography.body.sm.copyWith(
                    color: theme.colors.mutedForeground,
                  ),
                ),
                const Gap(6),
                AttachmentImagesField(
                  busy: _submitting,
                  maxImages: 1,
                  maxSizeMb: 5,
                  lockedAspectRatio: _kCoverAspect,
                  images: _cover,
                  onChanged: (next) => setState(() {
                    _cover = next;
                    noteDraftChanged();
                  }),
                  upload: (file, {required bool isPrimary}) async {
                    try {
                      final url = await ref
                          .read(encyclopediaMarkdownUploadProvider(l10n))
                          .upload(file);
                      return Either.right(
                        AttachmentUploadedImage(
                          url: url,
                          providerFileId: url,
                          isPrimary: true,
                        ),
                      );
                    } on EncyclopediaMarkdownUploadException catch (e) {
                      return Either.left(AttachmentUploadFailure(e.message));
                    }
                  },
                ),
                const Gap(12),
                Text(
                  l10n.contentRelatedSection,
                  style: theme.typography.body.sm.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colors.foreground,
                  ),
                ),
                const Gap(4),
                Text(
                  l10n.contentRelatedFormHint,
                  style: theme.typography.body.sm.copyWith(
                    color: theme.colors.mutedForeground,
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
                          suffix: IconButton(
                            onPressed: _submitting
                                ? null
                                : () => _removeRelated(row),
                            icon: const Icon(FLucideIcons.x, size: 16),
                          ),
                        ),
                    ],
                  ),
                const Gap(6),
                FButton(
                  variant: FButtonVariant.outline,
                  onPress: _submitting || _related.length >= 12
                      ? null
                      : _addRelated,
                  child: Text(l10n.contentRelatedAdd),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EncyclopediaDraft {
  const _EncyclopediaDraft({
    required this.articleId,
    required this.title,
    required this.tags,
    required this.sourceUrl,
    required this.bodyMd,
    required this.categoryId,
    this.cover = const [],
    this.related = const [],
    this.relatedTouched = false,
  });

  final String? articleId;
  final String title;
  final String tags;
  final String sourceUrl;
  final String bodyMd;
  final String? categoryId;
  final List<AttachmentImageSlot> cover;
  final List<ContentRelatedLink> related;
  final bool relatedTouched;

  bool get hasContent =>
      (articleId != null && articleId!.isNotEmpty) ||
      title.trim().isNotEmpty ||
      tags.trim().isNotEmpty ||
      sourceUrl.trim().isNotEmpty ||
      bodyMd.trim().isNotEmpty ||
      cover.isNotEmpty ||
      related.isNotEmpty ||
      (categoryId != null && categoryId!.isNotEmpty);
}

String _encyclopediaSubmitErrorMessage(
  DioException error,
  AppLocalizations l10n, {
  required String fallback,
}) {
  return error.errorText(fallback);
}
