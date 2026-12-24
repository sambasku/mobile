import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/in_app_review_service.dart';
import '../../../../core/theme/f_colors_x.dart';
import '../../../../shared/reference/reference_data.dart';
import '../../../../shared/state/form_draft_attachments.dart';
import '../../../../shared/state/local_form_draft_store.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../../shared/utils/form_draft_reset_sheet.dart';
import '../../../../shared/utils/message_dialog.dart';
import '../../../../shared/widgets/attachment_images_field.dart';
import '../../../../shared/widgets/kbbi_source_notice.dart';
import '../../../activity/data/activity_feed_repository.dart' show FeedCategory;
import '../../../activity/presentation/providers/activity_feed_providers.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../../dictionary/presentation/dictionary_labels.dart';
import '../../../dictionary/presentation/providers/categories_provider.dart';
import '../../../dictionary/domain/entities/word_detail.dart';
import '../../../my_contributions/presentation/providers/my_contributions_providers.dart';
import '../../../review/presentation/providers/review_search_miss_providers.dart';
import '../../../search_miss/presentation/providers/search_miss_list_providers.dart';
import '../../data/kbbi_lookup_api.dart';
import '../../data/providers/contribution_data_providers.dart';
import '../../domain/failures/contribution_failure.dart';
import '../../domain/repositories/contribution_repository.dart';
import '../../domain/usecases/submit_anon_word_use_case.dart';
import '../models/contribute_meaning.dart';
import '../models/submit_word_state.dart';
import '../providers/contribute_reference_providers.dart';
import '../providers/lemma_check_providers.dart';
import '../providers/submit_word_providers.dart';
import '../utils/invalidate_word_detail.dart';
import '../widgets/contribute_form_fields.dart';
import '../widgets/contribute_images_field.dart';
import '../widgets/contribute_info_rows.dart';
import '../widgets/contribute_kind_sheet.dart';
import '../widgets/contribute_meanings_sheet.dart';
import '../widgets/contribute_pronunciation_sheet.dart';
import '../widgets/contribute_relations_sheet.dart';
import '../widgets/contribute_usage_sheet.dart';
import '../widgets/duplicate_meaning_vote_sheet.dart';
import '../widgets/kbbi_definition_sheet.dart';

/// Tab Beranda (`from=beranda`) saja yang memakai aksi **Ke beranda** setelah sukses.
@visibleForTesting
bool contributeSuccessFromBeranda(String? contributeFrom) =>
    contributeFrom == 'beranda';

class ContributePage extends ConsumerStatefulWidget {
  const ContributePage({
    super.key,
    this.initialLemma,
    this.initialSearchIn,
    this.initialSearchMissId,
    this.spellCorrection = false,
    this.contributeFrom,
  });

  final String? initialLemma;
  final String? initialSearchIn;
  final String? initialSearchMissId;

  /// G3b: form koreksi ejaan - term ketikan jadi varian, field isi ejaan benar.
  final bool spellCorrection;

  /// Query `from` pada `/contribute` - mengatur aksi ketiga dialog sukses.
  final String? contributeFrom;

  @override
  ConsumerState<ContributePage> createState() => _ContributePageState();
}

class _ContributePageState extends ConsumerState<ContributePage>
    with LocalDraftKeeper<_ContributeDraft> {
  late final TextEditingController _lemmaCtrl;
  late final FocusNode _lemmaFocus;

  /// Terjemahan makna pertama. Makna lain hanya bisa diubah lewat panel.
  late final TextEditingController _translationCtrl;

  /// Selalu berisi minimal satu makna.
  List<ContributeMeaning> _meanings = const [ContributeMeaning()];

  String _pronunciation = '';

  /// Null = dialek bawaan.
  String? _dialectId;

  /// API `word_type`: word | idiom | peribahasa | ungkapan. Default kata.
  String _wordType = contributeWordTypes.first;

  /// Register & peringatan (`usage_labels`). Default kosong.
  Set<String> _usageLabels = const {};

  /// Kategori topik lemma (`category_ids`). Chip di atas detail kata.
  Set<String> _categoryIds = const {};

  ContributeRelationsDraft _relations = const ContributeRelationsDraft();
  List<ContributeImageSlot> _images = const [];

  /// Baris Gambar diketuk: field lampiran terbuka di dalam baris.
  bool _imagesOpen = false;

  /// Nilai [draftHasContent] saat build terakhir (tombol kosongkan form).
  bool _hadContent = false;

  @override
  String get draftKey {
    final miss = widget.initialSearchMissId?.trim();
    final lemma = (widget.initialLemma ?? '').trim().toLowerCase();
    final mode = widget.spellCorrection ? 'spell' : 'new';
    final scope = (miss != null && miss.isNotEmpty)
        ? 'miss:$miss'
        : (lemma.isEmpty ? 'blank' : 'lemma:$lemma');
    return 'lemma:contribute:$mode:$scope';
  }

  @override
  bool get draftHasContent => captureDraft().hasContent;

  @override
  String get draftToken => [
    _lemmaCtrl.text,
    _pronunciation,
    _dialectId,
    _wordType,
    _usageLabels.join(','),
    _categoryIds.join(','),
    _relations.variantsText,
    _relations.synonymsText,
    _relations.antonymsText,
    _relations.notesText,
    for (final m in _meanings)
      '${m.definition}\u0001${m.translation}\u0001${m.wordClassId}',
    for (final image in _images)
      '${image.id}|${image.localPath}|${image.uploaded?.url}',
  ].join('\u0001');

  @override
  _ContributeDraft captureDraft() => _ContributeDraft(
    lemma: _lemmaCtrl.text,
    pronunciation: _pronunciation,
    dialectId: _dialectId,
    wordType: _wordType,
    usageLabels: _usageLabels.toList(growable: false),
    categoryIds: _categoryIds.toList(growable: false),
    relations: _relations,
    images: draftAttachmentSlots(_images),
    meanings: _meanings,
  );

  @override
  void restoreDraft(_ContributeDraft draft) {
    _pronunciation = draft.pronunciation;
    _dialectId = draft.dialectId;
    _wordType = draft.wordType;
    _usageLabels = draft.usageLabels.toSet();
    _categoryIds = draft.categoryIds.toSet();
    _relations = draft.relations;
    _images = draft.images;
    _meanings = draft.meanings.isEmpty
        ? const [ContributeMeaning()]
        : draft.meanings;
    _lemmaCtrl.text = draft.lemma;
    _translationCtrl.text = _meanings.first.translation;
  }

  @override
  void onLocalDraftRestored() {
    if (mounted) setState(() {});
  }

  @override
  Map<String, dynamic> encodeDraft(_ContributeDraft draft) => {
    'lemma': draft.lemma,
    'pronunciation': draft.pronunciation,
    'dialectId': draft.dialectId,
    'wordType': draft.wordType,
    'usageLabels': draft.usageLabels,
    'categoryIds': draft.categoryIds,
    'relations': {
      'variantsText': draft.relations.variantsText,
      'synonymsText': draft.relations.synonymsText,
      'antonymsText': draft.relations.antonymsText,
      'notesText': draft.relations.notesText,
    },
    'images': encodeAttachmentSlotsForDraft(draft.images),
    'meanings': [
      for (final m in draft.meanings)
        {
          'definition': m.definition,
          'translation': m.translation,
          'wordClassId': m.wordClassId,
        },
    ],
  };

  @override
  _ContributeDraft? decodeDraft(Map<String, dynamic> map) {
    final relationsRaw = map['relations'];
    final relations = relationsRaw is Map
        ? ContributeRelationsDraft(
            variantsText: relationsRaw['variantsText']?.toString() ?? '',
            synonymsText: relationsRaw['synonymsText']?.toString() ?? '',
            antonymsText: relationsRaw['antonymsText']?.toString() ?? '',
            notesText: relationsRaw['notesText']?.toString() ?? '',
          )
        : const ContributeRelationsDraft();
    return _ContributeDraft(
      lemma: map['lemma']?.toString() ?? '',
      pronunciation: map['pronunciation']?.toString() ?? '',
      dialectId: map['dialectId']?.toString(),
      wordType: map['wordType']?.toString() ?? contributeWordTypes.first,
      usageLabels: _decodeStrings(map['usageLabels']),
      categoryIds: _decodeStrings(map['categoryIds']),
      relations: relations,
      images: decodeAttachmentSlotsFromDraft(map['images']),
      meanings: _decodeMeanings(map),
    );
  }

  List<String> _decodeStrings(Object? raw) => [
    if (raw is List)
      for (final item in raw)
        if (item is String && item.isNotEmpty) item,
  ];

  List<ContributeMeaning> _decodeMeanings(Map<String, dynamic> map) {
    // Draft dari versi dua mode: mode Sederhana menyimpan isinya terpisah.
    if (map.containsKey('advanced') && map['advanced'] != true) {
      return [
        ContributeMeaning(
          translation: map['standardTranslation']?.toString() ?? '',
          definition: map['standardDefinition']?.toString() ?? '',
          wordClassId: map['standardWordClassId']?.toString(),
        ),
      ];
    }
    final raw = map['meanings'];
    return [
      if (raw is List)
        for (final item in raw)
          if (item is Map)
            ContributeMeaning(
              translation: item['translation']?.toString() ?? '',
              // Versi dua mode menulis "-" saat penjelasan arti tidak dicentang.
              definition: switch (item['definition']?.toString() ?? '') {
                '-' => '',
                final text => text,
              },
              wordClassId: item['wordClassId']?.toString(),
            ),
    ];
  }

  @override
  void initState() {
    super.initState();
    final isTranslationMiss = widget.initialSearchIn == 'translation';
    // Koreksi ejaan: field utama kosong (user isi yang benar); typo di banner.
    final prefill = widget.spellCorrection ? '' : (widget.initialLemma ?? '');
    _lemmaCtrl = TextEditingController(text: isTranslationMiss ? '' : prefill);
    _lemmaFocus = FocusNode();
    _translationCtrl = TextEditingController(
      text: isTranslationMiss ? prefill : '',
    );
    _meanings = [ContributeMeaning(translation: _translationCtrl.text)];
    _lemmaCtrl.addListener(_onLemmaEdited);
    _translationCtrl.addListener(_onTranslationEdited);
    watchDraftControllers([_lemmaCtrl, _translationCtrl]);
    unawaited(loadLocalDraft());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final guest = !(ref.read(authStatusProvider).value?.isAuth ?? false);
      AnalyticsService.instance.log(
        AnalyticsEvents.contributeStart,
        params: {
          'guest': guest ? 1 : 0,
          'from': widget.initialSearchMissId != null ? 'search_miss' : 'form',
        },
      );
      ref
          .read(submitWordProvider.notifier)
          .initPrefill(
            lemma: widget.initialLemma,
            searchIn: widget.initialSearchIn,
            searchMissId: widget.initialSearchMissId,
          );
      // Issue #170: cek ketersediaan lemma (indikator, non-blocking).
      ref.read(lemmaCheckProvider.notifier).onLemmaChanged(_lemmaCtrl.text);
    });
  }

  @override
  void dispose() {
    disposeLocalDraftBindings();
    _lemmaCtrl.dispose();
    _lemmaFocus.dispose();
    _translationCtrl.dispose();
    super.dispose();
  }

  void _onFieldEdited() {
    ref.read(submitWordProvider.notifier).clearFieldErrors();
    // Tombol kosongkan form muncul begitu ada isian.
    if (draftHasContent != _hadContent) setState(() {});
  }

  void _onLemmaEdited() {
    _onFieldEdited();
    ref.read(lemmaCheckProvider.notifier).onLemmaChanged(_lemmaCtrl.text);
  }

  void _onTranslationEdited() {
    final before = _meanings.first;
    // Listener juga jalan saat kursor pindah; abaikan bila teksnya sama.
    if (_translationCtrl.text == before.translation) return;
    final after = before.withTranslation(_translationCtrl.text);
    _meanings = [after, ..._meanings.skip(1)];
    _onFieldEdited();
    if (after.definition != before.definition ||
        after.wordClassId != before.wordClassId) {
      setState(() {});
    }
  }

  /// Simpan perubahan dari panel info lain.
  void _applyEdit(VoidCallback change) {
    ref.read(submitWordProvider.notifier).clearFieldErrors();
    setState(change);
    noteDraftChanged();
  }

  void _setMeanings(List<ContributeMeaning> next) {
    _applyEdit(() => _meanings = next);
    _translationCtrl.text = next.first.translation;
  }

  void _clearForm() {
    setState(() {
      _meanings = const [ContributeMeaning()];
      _pronunciation = '';
      _dialectId = null;
      _wordType = contributeWordTypes.first;
      _usageLabels = const {};
      _categoryIds = const {};
      _relations = const ContributeRelationsDraft();
      _images = const [];
      _imagesOpen = false;
    });
    _lemmaCtrl.clear();
    _translationCtrl.clear();
  }

  /// Form kosong di halaman yang sama setelah "Tambah lagi".
  void _resetFormForAnother() {
    _clearForm();
    unawaited(abandonLocalDraft());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _lemmaFocus.requestFocus();
    });
  }

  Future<void> _resetFormFromHeader() async {
    if (!draftHasContent) return;
    final l10n = AppLocalizations.of(context);
    final ok = await confirmFormDraftReset(context, l10n);
    if (!ok || !mounted) return;
    _clearForm();
    await abandonLocalDraft();
  }

  Future<void> _openMeaningsSheet() async {
    final result = await showContributeMeaningsSheet(
      context,
      initial: _meanings,
    );
    if (!mounted || result == null) return;
    _setMeanings(result);
  }

  Future<void> _openKindSheet() async {
    final result = await showContributeKindSheet(
      context,
      initial: (wordType: _wordType, categoryIds: _categoryIds),
    );
    if (!mounted || result == null) return;
    _applyEdit(() {
      _wordType = result.wordType;
      _categoryIds = result.categoryIds;
    });
  }

  Future<void> _openUsageSheet() async {
    final result = await showContributeUsageSheet(
      context,
      initial: _usageLabels,
    );
    if (!mounted || result == null) return;
    _applyEdit(() => _usageLabels = result);
  }

  Future<void> _openRelationsSheet() async {
    final result = await showContributeRelationsSheet(
      context,
      initial: _relations,
      lemma: _lemmaCtrl.text,
    );
    if (!mounted || result == null) return;
    _applyEdit(() => _relations = result);
  }

  Future<void> _openPronunciationSheet() async {
    final result = await showContributePronunciationSheet(
      context,
      initial: (text: _pronunciation, dialectId: _dialectId),
    );
    if (!mounted || result == null) return;
    _applyEdit(() {
      _pronunciation = result.text;
      _dialectId = result.dialectId;
    });
  }

  /// Lookup KBBI publik: tamu tidak perlu login.
  Future<void> _openKbbiSheet() async {
    final picked = await showKbbiDefinitionSheet(
      context,
      api: ref.read(kbbiLookupApiProvider),
      initialLemma: _translationCtrl.text.trim(),
    );
    if (!mounted || picked == null) return;
    final first = _meanings.first.withKbbi(
      lemma: picked.lemma,
      definition: picked.definition,
      wordClassId: matchContributeWordClassId(
        ref.read(referenceWordClassesProvider).value ?? const [],
        picked.wordClassCode,
        picked.wordClassLabel,
      ),
    );
    _setMeanings([first, ..._meanings.skip(1)]);
    showFToast(
      context: context,
      title: Text(AppLocalizations.of(context).contributeKbbiFilled),
    );
  }

  /// Null = tidak ada isinya, jadi baris tampil sebagai belum diisi.
  String? _join(Iterable<String> parts) =>
      parts.isEmpty ? null : parts.join(' · ');

  List<ContributeInfoRow> _infoRows(
    AppLocalizations l10n,
    SubmitWordNotifier notifier, {
    required bool isAuth,
  }) {
    final wordClasses = ref.watch(referenceWordClassesProvider).value;
    final dialects = ref.watch(contributeSambasDialectsProvider).value;
    final categories = ref.watch(categoriesProvider).value;

    String? nameOf(
      List<ReferenceItem>? items,
      String? id,
      String? fallbackId,
    ) => id == null || id == fallbackId
        ? null
        : items?.where((e) => e.id == id).firstOrNull?.name;

    final first = _meanings.first;
    final wordClass = nameOf(
      wordClasses,
      first.wordClassId,
      wordClasses == null ? null : defaultContributeWordClassId(wordClasses),
    );
    final dialect = nameOf(
      dialects,
      _dialectId,
      dialects == null ? null : defaultContributeDialectId(dialects),
    );
    final categoryNames = [
      for (final c in categories ?? const <WordCategory>[])
        if (_categoryIds.contains(c.id)) c.name,
    ];

    String? firstError(Iterable<String?> errors) =>
        errors.whereType<String>().where((e) => e.isNotEmpty).firstOrNull;

    final meaningErrors = [
      for (var i = 0; i < _meanings.length; i++)
        if (firstError([
              // Error terjemahan makna pertama tampil di kolomnya sendiri.
              if (i > 0) notifier.errorForMeaning(i, 'translation_texts'),
              notifier.errorForMeaning(i, 'definition'),
              notifier.errorForMeaning(i, 'word_class_id'),
            ])
            case final message?)
          _meanings.length > 1
              ? '${l10n.contributeMeaningN(i + 1)}: $message'
              : message,
    ];

    return [
      ContributeInfoRow(
        title: l10n.contributeMeaningLabel,
        hint: l10n.contributeMeaningRowHint,
        // Beberapa makna: sebut semuanya, karena form utama hanya memuat
        // terjemahan makna pertama.
        summary: _meanings.length > 1
            ? _join([
                l10n.contributeMeaningCount(_meanings.length),
                [
                  for (final m in _meanings)
                    if (!m.isEmpty)
                      (m.hasTranslation ? m.translation : m.definition).trim(),
                ].join(', '),
              ])
            : _join([
                ?wordClass,
                if (first.hasDefinition) first.definition.trim(),
              ]),
        error: _join(meaningErrors),
        onTap: _openMeaningsSheet,
      ),
      ContributeInfoRow(
        title: l10n.contributeKindCategoryLabel,
        hint: l10n.contributeKindCategoryHint,
        summary: _join([
          if (_wordType != contributeWordTypes.first)
            wordTypeLabel(_wordType, l10n),
          if (categoryNames.isNotEmpty) categoryNames.join(', '),
        ]),
        error: firstError([
          notifier.errorFor('word_type'),
          notifier.errorFor('category_ids'),
        ]),
        onTap: _openKindSheet,
      ),
      ContributeInfoRow(
        title: l10n.contributeRegisterLabel,
        hint: l10n.contributeRegisterRowHint,
        summary: _usageLabels.isEmpty
            ? null
            : [
                for (final code in kUsageLabels)
                  if (_usageLabels.contains(code)) usageLabelLabel(code, l10n),
              ].join(', '),
        error: notifier.errorFor('usage_labels'),
        onTap: _openUsageSheet,
      ),
      ContributeInfoRow(
        title: l10n.contributeCompletenessLabel,
        hint: l10n.contributeCompletenessHint,
        summary: _relations.isEmpty ? null : _relations.summaryLabelOf(l10n),
        onTap: _openRelationsSheet,
      ),
      ContributeInfoRow(
        title: l10n.contributePronunciationDialectLabel,
        hint: l10n.contributePronunciationDialectHint,
        summary: _join([
          if (_pronunciation.isNotEmpty) _pronunciation,
          ?dialect,
        ]),
        error: firstError([
          notifier.errorFor('pronunciation'),
          notifier.errorFor('pronunciation.value'),
          notifier.errorFor('dialect_id'),
          notifier.errorFor('language_id'),
        ]),
        onTap: _openPronunciationSheet,
      ),
      ContributeInfoRow(
        title: l10n.contributeImagesLabel,
        hint: isAuth ? l10n.contributeImagesRowHint : l10n.contributeImagesHint,
        summary: _images.isEmpty
            ? null
            : l10n.contributeImagesCount(_images.length),
        // Field tetap terpasang selama ada gambar supaya unggahan yang masih
        // berjalan tidak terputus.
        onTap: _images.isEmpty
            ? () => setState(() => _imagesOpen = !_imagesOpen)
            : null,
        child: _imagesOpen || _images.isNotEmpty
            ? ContributeImagesField(
                enabled: true,
                allowLocalPick: isAuth,
                openPickerOnMount: _imagesOpen,
                images: _images,
                onChanged: (next) => _applyEdit(() => _images = next),
              )
            : null,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(submitWordProvider);
    final notifier = ref.read(submitWordProvider.notifier);
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final isAuth = ref.watch(authStatusProvider).value?.isAuth ?? false;
    // Dibutuhkan saat kirim: muat sejak form dibuka.
    ref.watch(referenceLanguagesProvider);
    _hadContent = draftHasContent;

    ref.listen<SubmitWordState>(submitWordProvider, (prev, next) {
      if (next.result != null && prev?.result == null) {
        // Issue #28: buang cache detail kata sebelum apa pun (feed, detail
        // via deep link) sempat membaca data lama tanpa label pending.
        final success = next.successResult;
        if (success != null) {
          unawaited(
            invalidateWordDetailCaches(
              ref,
              success.wordId,
              _lemmaCtrl.text.trim(),
            ),
          );
        }
        // #262: usulan yang menaut/cocok miss menutup "Dicari warga" di
        // server (filter pending). Invalidate list miss + feed supaya
        // kartu/chip hilang tanpa pull-to-refresh.
        ref.invalidate(searchMissListProvider);
        if (widget.initialSearchMissId != null) {
          ref.invalidate(reviewSearchMissProvider);
        }
        for (final category in FeedCategory.values) {
          ref.invalidate(activityFeedProvider(category));
        }
        unawaited(() async {
          await commitLocalDraft();
          if (!context.mounted) return;
          AppHaptics.success();
          // ponytail: show lemma user typed, not server ULID
          await _showSuccessDialog(context, _lemmaCtrl.text.trim());
          unawaited(InAppReviewService.maybePrompt());
        }());
        return;
      }

      final failure = next.failure;
      if (failure is ContributionFailure && prev?.failure != failure) {
        if (failure.isDuplicateMeaning) {
          // ignore: unawaited_futures
          _handleDuplicateMeaning(context, failure, isAuth);
          return;
        }
        if (failure.isValidationError) {
          showFToast(
            context: context,
            title: Text(l10n.contributeCheckFieldsTitle),
            variant: FToastVariant.destructive,
          );
          return;
        }
        if (failure.isRateLimited) {
          showFToast(
            context: context,
            title: Text(failure.message),
            variant: FToastVariant.destructive,
          );
          ref.read(submitWordProvider.notifier).clearError();
          return;
        }
        final message = failure.message.isNotEmpty ? failure.message : null;
        if (message != null && context.mounted) {
          showAppErrorSheet(context, message: message).whenComplete(() {
            if (context.mounted) {
              ref.read(submitWordProvider.notifier).clearError();
            }
          });
        }
      }
    });

    final typedTypo = (widget.initialLemma ?? '').trim();
    final showSpellBanner = widget.spellCorrection && typedTypo.isNotEmpty;

    return FScaffold(
      header: FHeader.nested(
        title: Text(
          showSpellBanner
              ? l10n.contributeSpellCorrectTitle
              : l10n.contributeTitle,
        ),
        prefixes: [
          FHeaderAction.back(
            onPress: () => context.canPop() ? context.pop() : context.go('/'),
          ),
        ],
        suffixes: [
          if (draftHasContent)
            Tooltip(
              message: l10n.contributeFormResetTooltip,
              child: FHeaderAction(
                icon: const Icon(FLucideIcons.trash),
                onPress: _resetFormFromHeader,
              ),
            ),
        ],
      ),
      footer: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FButton(
                onPress: state.isSubmitting ? null : _submitForm,
                prefix: state.isSubmitting ? const FCircularProgress() : null,
                child: Text(
                  state.isSubmitting
                      ? l10n.contributeSubmitting
                      : l10n.contributeSubmitCta,
                ),
              ),
            ],
          ),
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(0, 4, 0, 8),
        children: [
          Text(
            isAuth ? l10n.contributeSentPending : l10n.contributeSentGuest,
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
          if (showSpellBanner) ...[
            const Gap(12),
            FTileGroup(
              children: [
                FTile(
                  title: Text(l10n.contributeSpellTypedLabel(typedTypo)),
                  subtitle: Text(l10n.contributeSpellCorrectHint),
                ),
              ],
            ),
          ],
          const Gap(16),
          ContributeFieldLabel(l10n.contributeLemmaLabel),
          Semantics(
            label: l10n.contributeLemmaLabel,
            child: FTextField(
              control: FTextFieldControl.managed(controller: _lemmaCtrl),
              focusNode: _lemmaFocus,
              hint: l10n.contributeLemmaHint,
              textInputAction: TextInputAction.next,
            ),
          ),
          ContributeInlineError(notifier.errorFor('lemma')),
          // Issue #170: indikator ketersediaan lemma - non-blocking.
          const _LemmaCheckIndicator(),
          const Gap(12),
          ContributeTranslationField(
            controller: _translationCtrl,
            label: l10n.contributeTranslationLabel,
            onOpenKbbi: _openKbbiSheet,
            textInputAction: TextInputAction.done,
          ),
          ContributeInlineError(
            notifier.errorForMeaning(0, 'translation_texts'),
          ),
          if (_meanings.first.kbbi != null) ...[
            const Gap(4),
            const KbbiSourceNotice(),
          ],
          const Gap(20),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.contributeMoreInfoTitle,
                  style: theme.typography.body.sm.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                l10n.contributeMoreInfoOptional,
                style: theme.typography.body.xs.copyWith(
                  color: theme.colors.mutedForeground,
                ),
              ),
            ],
          ),
          const Gap(8),
          ContributeInfoRows(rows: _infoRows(l10n, notifier, isAuth: isAuth)),
          if (!showSpellBanner) ...[
            const Gap(12),
            FButton(
              variant: FButtonVariant.ghost,
              onPress: _openBulk,
              prefix: const Icon(FLucideIcons.listPlus, size: 18),
              child: Flexible(
                child: Text(
                  l10n.contributeBulkTitle,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _openBulk() {
    final params = Uri(
      queryParameters: {
        if ((widget.initialLemma ?? '').trim().isNotEmpty)
          'lemma': widget.initialLemma!.trim(),
        if (widget.initialSearchIn != null)
          'search_in': widget.initialSearchIn!,
        if (widget.initialSearchMissId != null)
          'miss_id': widget.initialSearchMissId!,
        if (widget.spellCorrection) 'correction': '1',
        if (widget.contributeFrom != null) 'from': widget.contributeFrom!,
      },
    ).query;
    context.push(
      params.isEmpty ? '/contribute/bulk' : '/contribute/bulk?$params',
    );
  }

  Future<void> _submitForm() async {
    final l10n = AppLocalizations.of(context);
    final incomplete = _meanings.indexWhere((m) => m.isEmpty);
    if (incomplete >= 0) {
      showFToast(
        context: context,
        title: Text(
          incomplete == 0
              ? l10n.contributeTranslationMissingTitle
              : l10n.contributeMeaningIncomplete(incomplete + 1),
        ),
      );
      return;
    }
    if (_images.any((e) => e.uploading)) {
      showFToast(context: context, title: Text(l10n.contributeWaitUpload));
      return;
    }
    if (_images.any((e) => e.error)) {
      showFToast(
        context: context,
        title: Text(l10n.contributeRemoveFailedImage),
        variant: FToastVariant.destructive,
      );
      return;
    }

    final languages = ref.read(referenceLanguagesProvider).value;
    final wordClasses = ref.read(referenceWordClassesProvider).value;
    final dialects = ref.read(contributeSambasDialectsProvider).value;
    final defaultWordClassId = wordClasses == null
        ? null
        : defaultContributeWordClassId(wordClasses);
    // Dialek umum tetap dikirim bila sudah termuat. Jangan kirim
    // `dialect_id: null` - Zod `.optional()` menolak null (bukan omit).
    final dialectId =
        _dialectId ??
        (dialects == null ? null : defaultContributeDialectId(dialects));

    final notes = _relations.notesText.trim();
    final typedTypo = (widget.initialLemma ?? '').trim();
    final isTranslationMiss = widget.initialSearchIn == 'translation';
    final hasTypo = widget.spellCorrection && typedTypo.isNotEmpty;
    final spellLemma = hasTypo && !isTranslationMiss;
    final spellTranslation = hasTypo && isTranslationMiss;

    List<String> translationTextsOf(ContributeMeaning m) {
      final text = m.translation.trim();
      return [
        if (text.isNotEmpty) text,
        if (spellTranslation && text.toLowerCase() != typedTypo.toLowerCase())
          typedTypo,
      ];
    }

    // Dedup case-insensitive, jaga urutan.
    final seen = <String>{};
    final spellingVariants = [
      for (final v in [
        ..._parseCsv(_relations.variantsText),
        if (spellLemma) typedTypo,
      ])
        if (seen.add(v.toLowerCase())) v,
    ];

    await ref
        .read(submitWordProvider.notifier)
        .submit(
          lemma: _lemmaCtrl.text,
          languageId: contributeLanguageId(languages, 'SBS'),
          meanings: [
            for (final m in _meanings)
              SubmitAnonWordMeaningParams(
                wordClassId: m.wordClassId ?? defaultWordClassId ?? '',
                definition: m.hasDefinition ? m.definition.trim() : '-',
                isHaveDefinition: m.hasDefinition,
                isHaveTranslation: m.hasTranslation || spellTranslation,
                meaningSource: m.source.apiValue,
                translationTexts: translationTextsOf(m),
              ),
          ],
          dialectId: dialectId,
          wordType: _wordType,
          categoryIds: _categoryIds.toList(growable: false),
          usageLabels: _usageLabels.toList(growable: false),
          notes: notes.isEmpty ? null : notes,
          spellingVariants: spellingVariants,
          relatedWords: _buildRelatedWords(),
          translationLanguageId: contributeLanguageId(languages, 'IDN'),
          images: readySubmitImages(_images),
          pronunciationValue: _pronunciation.isEmpty ? null : _pronunciation,
          searchMissId: widget.initialSearchMissId,
        );
  }

  List<String> _parseCsv(String raw) => raw
      .split(',')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList(growable: false);

  List<SubmitWordRelation> _buildRelatedWords() => [
    for (final lemma in _parseCsv(_relations.synonymsText))
      SubmitWordRelation(relationType: 'synonym', lemma: lemma),
    for (final lemma in _parseCsv(_relations.antonymsText))
      SubmitWordRelation(relationType: 'antonym', lemma: lemma),
  ];

  Future<void> _handleDuplicateMeaning(
    BuildContext context,
    ContributionFailure failure,
    bool isAuth,
  ) async {
    final lemma = failure.duplicateLemma?.trim().isNotEmpty == true
        ? failure.duplicateLemma!.trim()
        : (_lemmaCtrl.text.trim().isNotEmpty
              ? _lemmaCtrl.text.trim()
              : 'kata ini');
    final wordId = failure.duplicateWordId;
    final meaningId = failure.duplicateMeaningId;
    if (wordId == null || meaningId == null) {
      showFToast(
        context: context,
        title: Text(failure.message),
        variant: FToastVariant.destructive,
      );
      return;
    }

    final choice = await showDuplicateMeaningVoteSheet(
      context: context,
      lemma: lemma,
      isAuthenticated: isAuth,
    );
    if (!context.mounted || choice == null) return;

    if (choice == DuplicateMeaningVoteChoice.login) {
      await context.push('/login');
      return;
    }

    final value = choice == DuplicateMeaningVoteChoice.upvote ? 1 : -1;
    final repo = ref.read(contributionRepositoryProvider);
    final result = await repo.confirmDuplicateMeaning(
      wordId: wordId,
      meaningId: meaningId,
      value: value,
    );
    if (!context.mounted) return;
    await result.match(
      (err) async {
        showFToast(
          context: context,
          title: Text(err.message),
          variant: FToastVariant.destructive,
        );
      },
      (message) async {
        final goHistory = await showFMessageDialog<bool>(
          context: context,
          title: Text(AppLocalizations.of(context).contributeHistoryRecorded),
          body: Text(message),
          actions: (dialogContext) => [
            FButton(
              onPress: () => Navigator.of(dialogContext).pop(true),
              child: Text(AppLocalizations.of(context).contributeSeeHistory),
            ),
            FButton(
              variant: FButtonVariant.outline,
              onPress: () => Navigator.of(dialogContext).pop(false),
              child: Text(AppLocalizations.of(context).commonClose),
            ),
          ],
        );
        if (!context.mounted) return;
        if (goHistory == true) {
          context.push('/words/$wordId/history');
        }
      },
    );
  }

  Future<void> _showSuccessDialog(BuildContext context, String lemma) async {
    final l10n = AppLocalizations.of(context);
    final successText = lemma.isNotEmpty
        ? l10n.contributeSentPublishedBody(lemma)
        : l10n.contributeSentPublishedNoLemma;

    final fromBeranda = contributeSuccessFromBeranda(widget.contributeFrom);

    final choice = await showFMessageDialog<String>(
      context: context,
      barrierDismissible: false,
      title: Text(l10n.contributeSentTitle),
      body: Text(successText),
      actions: (dialogContext) => [
        FButton(
          onPress: () => Navigator.of(dialogContext).pop('again'),
          child: Text(l10n.contributeAddAnother),
        ),
        FButton(
          variant: FButtonVariant.outline,
          onPress: () => Navigator.of(dialogContext).pop('list'),
          child: Text(l10n.contributeSeeProposals),
        ),
        FButton(
          variant: FButtonVariant.ghost,
          onPress: () =>
              Navigator.of(dialogContext).pop(fromBeranda ? 'home' : 'close'),
          child: Text(fromBeranda ? l10n.contributeGoHome : l10n.commonClose),
        ),
      ],
    );
    if (!context.mounted) return;
    // Form sudah terkirim. Jangan biarkan /contribute tetap di bawah
    // halaman berikutnya: tombol kembali akan membuka isian yang sama lagi.
    switch (choice) {
      case 'again':
        ref.read(submitWordProvider.notifier).resetForAnother();
        _resetFormForAnother();
      case 'list':
        ref.invalidate(myContributionsListControllerProvider);
        context.pushReplacement('/contributions');
      case 'home':
        context.go('/');
      case 'close':
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/');
        }
      default:
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/');
        }
    }
  }
}

class _ContributeDraft {
  const _ContributeDraft({
    required this.lemma,
    required this.pronunciation,
    required this.dialectId,
    required this.wordType,
    required this.usageLabels,
    required this.categoryIds,
    required this.relations,
    required this.images,
    required this.meanings,
  });

  final String lemma;
  final String pronunciation;
  final String? dialectId;
  final String wordType;
  final List<String> usageLabels;
  final List<String> categoryIds;
  final ContributeRelationsDraft relations;
  final List<AttachmentImageSlot> images;
  final List<ContributeMeaning> meanings;

  bool get hasContent =>
      lemma.trim().isNotEmpty ||
      pronunciation.trim().isNotEmpty ||
      dialectId != null ||
      wordType != contributeWordTypes.first ||
      usageLabels.isNotEmpty ||
      categoryIds.isNotEmpty ||
      !relations.isEmpty ||
      images.isNotEmpty ||
      meanings.length > 1 ||
      meanings.any((m) => !m.isEmpty || m.wordClassId != null);
}

/// Indikator ketersediaan lemma (issue #170). Labeling saja - tidak
/// memblokir submit. Idle / error jaringan = hilang total.
class _LemmaCheckIndicator extends ConsumerWidget {
  const _LemmaCheckIndicator();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final check = ref.watch(lemmaCheckProvider);
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;

    if (check.checking) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 6),
            // Bar tipis + gerak lebih lambat dari default Forui (1s/500ms)
            // supaya tidak terburu-buru di hint kecil ini.
            child: const FProgress(
              style: FProgressStyleDelta.delta(
                constraints: BoxConstraints.tightFor(height: 3),
                motion: FProgressMotionDelta.delta(
                  period: Duration(milliseconds: 1600),
                  interval: Duration(milliseconds: 900),
                  curve: Curves.easeInOut,
                ),
              ),
            ),
          ),
          const Gap(6),
          Text(
            l10n.contributeChecking,
            style: theme.typography.body.xs.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
        ],
      );
    }

    if (check.exists == true) {
      final wordId = check.wordId;
      return GestureDetector(
        onTap: () => context.push('/words/$wordId'),
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(
                  FLucideIcons.circleAlert,
                  size: 14,
                  color: theme.colors.warning,
                ),
              ),
              const Gap(6),
              Expanded(
                child: Text(
                  l10n.contributeDuplicateExists,
                  style: theme.typography.body.xs.copyWith(
                    color: theme.colors.mutedForeground,
                  ),
                ),
              ),
              const Gap(6),
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(
                  FLucideIcons.chevronRight,
                  size: 16,
                  color: theme.colors.mutedForeground,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (check.exists == false) {
      return Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(
                FLucideIcons.circleCheck,
                size: 14,
                color: theme.colors.primary,
              ),
            ),
            const Gap(6),
            Expanded(
              child: Text(
                l10n.contributeLemmaAvailable,
                style: theme.typography.body.xs.copyWith(
                  color: theme.colors.mutedForeground,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
