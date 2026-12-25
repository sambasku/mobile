import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/state/local_form_draft_store.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../../shared/utils/form_draft_reset_sheet.dart';
import '../../../../shared/widgets/markdown/app_markdown_field.dart';
import '../../../../shared/widgets/option_picker_sheet.dart';
import '../../../../shared/widgets/optional_form_section.dart';
import '../../data/tutur_adat_providers.dart';
import '../../domain/tutur_adat.entity.dart';
import '../../tutur_adat_router.dart';
import '../providers/tutur_adat_contribution_providers.dart';
import '../providers/tutur_adat_detail_providers.dart';
import '../providers/tutur_adat_list_providers.dart';
import '../utils/tutur_adat_auth.dart';
import '../utils/tutur_adat_back.dart';
import '../utils/tutur_adat_category_order.dart';

class TuturAdatContributionPage extends ConsumerStatefulWidget {
  const TuturAdatContributionPage({
    super.key,
    this.entrySlug,
    this.contributionId,
  });

  final String? entrySlug;
  final String? contributionId;

  @override
  ConsumerState<TuturAdatContributionPage> createState() =>
      _TuturAdatContributionPageState();
}

class _TuturAdatContributionPageState
    extends ConsumerState<TuturAdatContributionPage>
    with LocalDraftKeeper<_TuturAdatDraft> {
  final _titleController = TextEditingController();
  final _tagsController = TextEditingController();
  String _bodyMd = '';
  String? _categoryId;
  String? _entryId;
  bool _prefilled = false;
  bool _submitting = false;
  bool _authChecked = false;

  bool get _isEditingContribution =>
      widget.contributionId != null && widget.contributionId!.isNotEmpty;

  @override
  String get draftKey =>
      'tutur-adat:${widget.contributionId ?? widget.entrySlug ?? 'new'}';

  @override
  bool get draftHasContent => captureDraft().hasContent;

  @override
  String get draftToken => [
    _entryId,
    _titleController.text,
    _tagsController.text,
    _bodyMd,
    _categoryId,
  ].join('\u0001');

  @override
  _TuturAdatDraft captureDraft() => _TuturAdatDraft(
    entryId: _entryId,
    title: _titleController.text,
    tags: _tagsController.text,
    bodyMd: _bodyMd,
    categoryId: _categoryId,
  );

  @override
  void restoreDraft(_TuturAdatDraft draft) {
    _entryId = draft.entryId;
    _titleController.text = draft.title;
    _tagsController.text = draft.tags;
    _bodyMd = draft.bodyMd;
    _categoryId = draft.categoryId;
    if (draft.entryId != null || draft.hasContent) {
      _prefilled = true;
    }
  }

  @override
  void onLocalDraftRestored() {
    if (mounted) setState(() {});
  }

  @override
  Map<String, dynamic> encodeDraft(_TuturAdatDraft draft) => {
    'entryId': draft.entryId,
    'title': draft.title,
    'tags': draft.tags,
    'bodyMd': draft.bodyMd,
    'categoryId': draft.categoryId,
  };

  @override
  _TuturAdatDraft? decodeDraft(Map<String, dynamic> map) {
    return _TuturAdatDraft(
      entryId: map['entryId']?.toString(),
      title: map['title']?.toString() ?? '',
      tags: map['tags']?.toString() ?? '',
      bodyMd: map['bodyMd']?.toString() ?? '',
      categoryId: map['categoryId']?.toString(),
    );
  }

  @override
  void initState() {
    super.initState();
    watchDraftControllers([_titleController, _tagsController]);
    unawaited(loadLocalDraft());
    WidgetsBinding.instance.addPostFrameCallback((_) => _ensureAuth());
    Future<void>.microtask(() {
      if (!mounted) return;
      unawaited(AnalyticsService.instance.logTuturAdatContributeOpen());
    });
  }

  Future<void> _ensureAuth() async {
    if (!mounted || _authChecked) return;
    _authChecked = true;
    final l10n = AppLocalizations.of(context);
    final ok = await ensureTuturAdatAuth(
      context,
      ref,
      body: l10n.tuturAdatLoginContributeBody,
    );
    if (!ok && mounted) {
      tuturAdatPopOrGoExplore(context);
    }
  }

  @override
  void dispose() {
    disposeLocalDraftBindings();
    _titleController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  String? _selectedCategoryName(List<TuturAdatCategory> categories) {
    final id = _categoryId;
    if (id == null || id.isEmpty) return null;
    for (final category in categories) {
      if (category.id == id) return category.name;
    }
    return null;
  }

  Future<void> _pickCategory(List<TuturAdatCategory> categories) async {
    if (_submitting || categories.isEmpty) return;
    final l10n = AppLocalizations.of(context);
    final picked = await showOptionPickerSheet<String>(
      context,
      title: l10n.tuturAdatFieldCategory,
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

  void _applyEntry(TuturAdatEntry entry) {
    _prefilled = true;
    _entryId = entry.id;
    _titleController.text = entry.title;
    _bodyMd = entry.bodyMd;
    _categoryId = entry.category?.id ?? entry.categoryId;
    _tagsController.text = entry.tags.join(', ');
    sealDraftBaseline();
  }

  void _applyContribution(TuturAdatMyContributionItem item) {
    _prefilled = true;
    _entryId = item.entryId;
    final p = item.payload;
    if (p != null) {
      _titleController.text = p.title;
      _bodyMd = p.bodyMd;
      _categoryId = p.categoryId;
      _tagsController.text = p.tags.join(', ');
    }
    sealDraftBaseline();
  }

  Map<String, dynamic> _payloadBody() => {
    'title': _titleController.text.trim(),
    'body_md': _bodyMd.trim(),
    'category_id': _categoryId!,
    'tags': _tagsController.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList(),
  };

  Future<void> _submit() async {
    if (_submitting) return;
    final l10n = AppLocalizations.of(context);
    if (_categoryId == null || _categoryId!.isEmpty) {
      showFToast(context: context, title: Text(l10n.tuturAdatCategoryEmpty));
      return;
    }
    if (_titleController.text.trim().isEmpty || _bodyMd.trim().isEmpty) {
      showFToast(context: context, title: Text(l10n.tuturAdatFieldRequired));
      return;
    }

    if (_isEditingContribution) {
      final id = widget.contributionId!;
      setState(() => _submitting = true);
      try {
        await ref
            .read(tuturAdatRepositoryProvider)
            .updateContribution(id, _payloadBody());
        await commitLocalDraft();
        if (!mounted) return;
        ref.invalidate(myTuturAdatContributionsProvider);
        context.pushReplacement(TuturAdatRouter.myContributions.path);
      } catch (_) {
        if (!mounted) return;
        await showAppErrorSheet(
          context,
          message: l10n.tuturAdatUpdateFailed,
        );
      } finally {
        if (mounted) setState(() => _submitting = false);
      }
      return;
    }

    final isEditEntry = widget.entrySlug != null;
    if (isEditEntry && (_entryId == null || _entryId!.isEmpty)) {
      showFToast(
        context: context,
        title: Text(l10n.tuturAdatEditEntryMissing),
      );
      return;
    }

    final payload = SubmitTuturAdatContributionPayload(
      kind: isEditEntry ? 'edit' : 'new',
      title: _titleController.text.trim(),
      bodyMd: _bodyMd.trim(),
      categoryId: _categoryId!,
      tags: _tagsController.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(),
      entryId: isEditEntry ? _entryId : null,
    );

    setState(() => _submitting = true);
    try {
      await ref.read(tuturAdatRepositoryProvider).submitContribution(payload);
      unawaited(AnalyticsService.instance.logTuturAdatContributeSubmit());
      await commitLocalDraft();
      if (!mounted) return;
      ref.invalidate(myTuturAdatContributionsProvider);
      context.pushReplacement(TuturAdatRouter.myContributions.path);
    } catch (_) {
      if (!mounted) return;
      await showAppErrorSheet(
        context,
        message: l10n.tuturAdatSubmitFailed,
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _clearFormEmpty() {
    _titleController.clear();
    _tagsController.clear();
    _bodyMd = '';
    _categoryId = null;
    _entryId = null;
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
      final items = ref.read(myTuturAdatContributionsProvider).asData?.value;
      if (items != null) {
        for (final item in items) {
          if (item.id == contributionId) {
            _applyContribution(item);
            break;
          }
        }
      }
    } else {
      final slug = widget.entrySlug;
      if (slug != null) {
        final entry = ref.read(tuturAdatEntryProvider(slug)).asData?.value;
        if (entry != null) {
          _applyEntry(entry);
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
    final categories = sortTuturAdatCategories(
      ref.watch(tuturAdatCategoriesProvider).value ?? [],
    );
    final selectedCategory = _selectedCategoryName(categories);
    final bodyEmpty = _bodyMd.trim().isEmpty;

    final contributionId = widget.contributionId;
    if (contributionId != null &&
        contributionId.isNotEmpty &&
        !_prefilled) {
      final items = ref.watch(myTuturAdatContributionsProvider).asData?.value;
      if (items != null) {
        TuturAdatMyContributionItem? match;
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

    final slug = widget.entrySlug;
    if (slug != null && !_prefilled && !_isEditingContribution) {
      final entry = ref.watch(tuturAdatEntryProvider(slug)).asData?.value;
      if (entry != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || _prefilled) return;
          setState(() => _applyEntry(entry));
        });
      }
    }

    final titleText = _isEditingContribution
        ? l10n.tuturAdatContributeUpdateTitle
        : (widget.entrySlug == null
              ? l10n.tuturAdatContributeTitle
              : l10n.tuturAdatContributeEditTitle);
    final ctaText = _isEditingContribution
        ? l10n.tuturAdatUpdateButton
        : l10n.tuturAdatSubmitButton;

    return FScaffold(
      childPad: true,
      header: FHeader.nested(
        title: Text(titleText),
        prefixes: [
          FHeaderAction.back(
            onPress: () => tuturAdatPopOrGoExplore(context),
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
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 8, bottom: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FTextField(
              control: FTextFieldControl.managed(controller: _titleController),
              label: Text(l10n.tuturAdatFieldTitle),
              hint: l10n.tuturAdatFieldTitlePlaceholder,
              textInputAction: TextInputAction.next,
            ),
            const Gap(12),
            if (categories.isEmpty)
              Text(
                l10n.tuturAdatLoadFailed,
                style: theme.typography.body.sm.copyWith(
                  color: theme.colors.mutedForeground,
                ),
              )
            else ...[
              Text(
                l10n.tuturAdatFieldCategory,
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
                          l10n.tuturAdatFieldCategoryPlaceholder,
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
              label: l10n.tuturAdatFieldBody,
              value: _bodyMd,
              placeholder: l10n.tuturAdatBodyTapHint,
              description: bodyEmpty ? null : l10n.tuturAdatBodyHasContentHint,
              editorTitle: l10n.mdEditorTitle,
              formattingEnabled: false,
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
                  widget.entrySlug != null ||
                  _tagsController.text.trim().isNotEmpty,
              contents: [l10n.formTagsContents],
              children: [
                FTextField(
                  control: FTextFieldControl.managed(controller: _tagsController),
                  label: Text(l10n.tuturAdatFieldTags),
                  hint: l10n.tuturAdatFieldTagsPlaceholder,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TuturAdatDraft {
  const _TuturAdatDraft({
    required this.entryId,
    required this.title,
    required this.tags,
    required this.bodyMd,
    required this.categoryId,
  });

  final String? entryId;
  final String title;
  final String tags;
  final String bodyMd;
  final String? categoryId;

  bool get hasContent =>
      (entryId != null && entryId!.isNotEmpty) ||
      title.trim().isNotEmpty ||
      tags.trim().isNotEmpty ||
      bodyMd.trim().isNotEmpty ||
      (categoryId != null && categoryId!.isNotEmpty);
}
