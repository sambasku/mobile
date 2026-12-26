import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show setEquals;
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/error/unexpected_error.dart';
import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/network/api_error_text.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../shared/domain/word_type_options.dart';
import '../../../../shared/state/local_form_draft_store.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../../shared/utils/form_draft_reset_sheet.dart';
import '../../../../shared/widgets/attachment_images_field.dart';
import '../../../../shared/widgets/kbbi_source_notice.dart';
import '../../../../shared/widgets/word_type_picker_sheet.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../../my_contributions/presentation/providers/my_contributions_providers.dart';
import '../../../contribution/presentation/utils/invalidate_word_detail.dart';
import '../../../contribution/presentation/widgets/category_multi_picker_sheet.dart';
import '../../../contribution/presentation/providers/contribute_reference_providers.dart';
import '../../../contribution/presentation/widgets/contribute_form_fields.dart';
import '../../../contribution/presentation/widgets/contribute_images_field.dart';
import '../../../contribution/presentation/widgets/kbbi_definition_sheet.dart';
import '../../../contribution/presentation/widgets/word_class_picker_sheet.dart';
import '../../../dictionary/domain/entities/word_detail.dart';
import '../../../dictionary/presentation/dictionary_labels.dart';
import '../../../dictionary/presentation/providers/categories_provider.dart';
import '../../../dictionary/presentation/providers/word_detail_providers.dart';
import '../../../dictionary/domain/pronunciation_format.dart';
import '../../../review/domain/entities/word_suggestion_review.dart';
import '../../../review/presentation/providers/review_suggestions_providers.dart';
import '../../domain/meaning_edit_order.dart';
import '../../domain/suggest_category.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/suggest_edit_feedback.dart';
import '../suggest_edit_labels.dart';
import '../models/suggest_edit_draft.dart';
import '../widgets/lemma_picker_field.dart';
import '../widgets/suggest_category_list.dart';
import '../widgets/suggest_form_parts.dart';
import '../../../../shared/change_history/change_history_controller.dart';
import '../../../../shared/reference/reference_data.dart';
import '../../../contribution/data/kbbi_lookup_api.dart';
import '../../../dictionary/domain/failures/dictionary_failure.dart';
import '../../../review/domain/failures/review_failure.dart';
import '../../data/suggest_edit_api.dart';

/// Form usul perubahan: pilih kategori dulu, lalu isi field kategori itu saja.
/// Draft tiap kategori tetap di memori selama halaman terbuka.
class SuggestEditPage extends ConsumerStatefulWidget {
  const SuggestEditPage({
    super.key,
    required this.wordId,
    this.initialCategory,
    this.initialMeaningId,
    this.initialPronunciationId,
    this.autoPickPhoto = false,
    this.reviewSuggestionId,
  });

  final String wordId;

  /// Mode tinjau: form ini dibuka dari usulan pending (`?review=`) untuk
  /// dikoreksi. Kategori dan isi awal diambil dari usulan; submit lewat
  /// `POST /admin/word-suggestions/:id/correct`.
  final String? reviewSuggestionId;

  /// Kategori yang langsung terpilih, mis. saat dibuka dari form tinjau
  /// dengan `?category=add_meaning`. Kalau kategori ini tidak tersedia untuk
  /// kata tersebut, daftar kategori tetap ditampilkan.
  final SuggestCategory? initialCategory;

  /// Makna kartu voting deck (`?meaning=`). Dipakai untuk prefill kategori
  /// yang butuh satu makna, dan ditaruh di atas section "Ubah makna".
  /// ID yang tidak ada di detail diabaikan.
  final String? initialMeaningId;

  /// Pelafalan dari tap baris IPA (`?pronunciation=`). Prefill kategori
  /// `change_pronunciation`. ID yang tidak ada di detail diabaikan.
  final String? initialPronunciationId;

  /// Langsung buka sheet pilih foto saat form `add_photo` pertama tampil
  /// (`?autoPick=1` dari container foto kosong di detail kata).
  final bool autoPickPhoto;

  @override
  ConsumerState<SuggestEditPage> createState() => _SuggestEditPageState();
}

class _SuggestEditPageState extends ConsumerState<SuggestEditPage>
    with LocalDraftKeeper<SuggestEditDraft> {
  static const _formPageKey = ValueKey<String>('suggest-edit-form');

  AppLocalizations get _l10n => AppLocalizations.of(context);

  SuggestCategory? _category;
  String? _meaningId;
  bool _prefilled = false;
  bool _reviewSeeded = false;
  bool _autoPickPhoto = false;
  bool _submitting = false;
  bool _draftLoadStarted = false;
  Map<String, String> _fieldErrors = const {};

  /// Isian baru saja diambil dari KBBI: tampilkan sumbernya.
  bool _kbbiFilled = false;

  /// #425: form kategori adalah route navigator ini, bukan layar yang
  /// menolak pop. Swipe iOS / predictive back hanya hidup kalau route
  /// benar-benar boleh di-pop.
  final GlobalKey<NavigatorState> _categoryNavKey = GlobalKey<NavigatorState>();

  // #230: Ubah makna - draft per makna, semua makna bisa diubah sekaligus.
  final Map<String, ({TextEditingController def, TextEditingController pad})>
  _meaningDrafts = {};

  /// Kartu makna yang dibuka/ditutup pengguna. Tanpa isi = ikut bawaan.
  final Map<String, bool> _meaningOpen = {};

  // Ubah kelas kata (makna terpilih).
  String? _wordClassId;

  // Ubah jenis entri (kata / idiom / peribahasa / ungkapan).
  String _wordType = 'word';

  // Tambah makna.
  final _addDefinitionCtrl = TextEditingController();
  final _addPadananCtrl = TextEditingController();
  String? _addWordClassId;

  // Tambah / ubah contoh (#244).
  final _sentenceCtrl = TextEditingController();
  final _sentenceTranslationCtrl = TextEditingController();
  String? _exampleId;

  // Ubah pelafalan tertulis.
  final _pronunciationCtrl = TextEditingController();
  String? _pronunciationId;

  // Foto.
  List<ContributeImageSlot> _addImages = [];
  List<ContributeImageSlot> _replacementImages = [];
  final Set<String> _removeImageIds = {};
  String? _setPrimaryImageId;

  // Relasi + variasi.
  final _synonymCtrl = TextEditingController();
  final _antonymCtrl = TextEditingController();
  // PRD relasi-lemma: relasi bentuk/akar memakai satu controller (satu
  // kategori = satu tipe, cermin _synonymCtrl/_antonymCtrl).
  final _relationCtrl = TextEditingController();
  final Set<String> _removeRelationIds = {};
  final _variantCtrl = TextEditingController();
  final Map<String, String> _removeVariants = {};

  // Kelompok makna: usul grup baru atau gabung grup yang sudah ada.
  final _groupNameCtrl = TextEditingController();
  final _groupMembersCtrl = TextEditingController();
  final Set<String> _leaveGroupIds = {};

  // Lainnya.
  final _lemmaCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  // Kategori topik lemma (chip).
  final Set<String> _topicCategoryIds = {};

  // Label register & peringatan (`usage_labels`).
  final Set<String> _usageLabels = {};

  final _reasonTextCtrl = TextEditingController();

  List<TextEditingController> get _staticDraftControllers => [
    _addDefinitionCtrl,
    _addPadananCtrl,
    _sentenceCtrl,
    _sentenceTranslationCtrl,
    _pronunciationCtrl,
    _synonymCtrl,
    _antonymCtrl,
    _relationCtrl,
    _variantCtrl,
    _groupNameCtrl,
    _groupMembersCtrl,
    _lemmaCtrl,
    _notesCtrl,
    _reasonTextCtrl,
  ];

  @override
  String get draftKey {
    final review = widget.reviewSuggestionId?.trim();
    final scope = (review != null && review.isNotEmpty)
        ? 'review:$review'
        : 'user';
    return 'lemma:suggest_edit:${widget.wordId}:$scope';
  }

  @override
  bool get draftHasContent => captureDraft().hasContent;

  @override
  String get draftToken => [
    _category?.code,
    _meaningId,
    _wordClassId,
    _wordType,
    for (final c in _staticDraftControllers) c.text,
    for (final e in _meaningDrafts.entries)
      '${e.key}\u0001${e.value.def.text}\u0001${e.value.pad.text}',
    _topicCategoryIds.join(','),
    _usageLabels.join(','),
    _removeImageIds.join(','),
    _setPrimaryImageId,
    _removeRelationIds.join(','),
    _removeVariants.entries.map((e) => '${e.key}=${e.value}').join(','),
    _leaveGroupIds.join(','),
    for (final image in _addImages)
      'a:${image.id}|${image.localPath}|${image.uploaded?.url}',
    for (final image in _replacementImages)
      'r:${image.id}|${image.localPath}|${image.uploaded?.url}',
  ].join('\u0001');

  @override
  SuggestEditDraft captureDraft() => SuggestEditDraft(
    categoryCode: _category?.code,
    meaningId: _meaningId,
    wordClassId: _wordClassId,
    wordType: _wordType,
    addDefinition: _addDefinitionCtrl.text,
    addPadanan: _addPadananCtrl.text,
    addWordClassId: _addWordClassId,
    sentence: _sentenceCtrl.text,
    sentenceTranslation: _sentenceTranslationCtrl.text,
    exampleId: _exampleId,
    pronunciation: _pronunciationCtrl.text,
    pronunciationId: _pronunciationId,
    synonym: _synonymCtrl.text,
    antonym: _antonymCtrl.text,
    relation: _relationCtrl.text,
    variant: _variantCtrl.text,
    groupName: _groupNameCtrl.text,
    groupMembers: _groupMembersCtrl.text,
    lemma: _lemmaCtrl.text,
    notes: _notesCtrl.text,
    reasonText: _reasonTextCtrl.text,
    topicCategoryIds: _topicCategoryIds.toList(growable: false),
    usageLabels: _usageLabels.toList(growable: false),
    removeImageIds: _removeImageIds.toList(growable: false),
    setPrimaryImageId: _setPrimaryImageId,
    removeRelationIds: _removeRelationIds.toList(growable: false),
    removeVariants: Map<String, String>.from(_removeVariants),
    leaveGroupIds: _leaveGroupIds.toList(growable: false),
    addImages: draftAttachmentSlots(_addImages),
    replacementImages: draftAttachmentSlots(_replacementImages),
    meaningDrafts: {
      for (final e in _meaningDrafts.entries)
        e.key: (definition: e.value.def.text, padanan: e.value.pad.text),
    },
  );

  @override
  void restoreDraft(SuggestEditDraft draft) {
    _category = SuggestCategory.values
        .where((c) => c.code == draft.categoryCode)
        .firstOrNull;
    _meaningId = draft.meaningId;
    _wordClassId = draft.wordClassId;
    _wordType = draft.wordType;
    _addDefinitionCtrl.text = draft.addDefinition;
    _addPadananCtrl.text = draft.addPadanan;
    _addWordClassId = draft.addWordClassId;
    _sentenceCtrl.text = draft.sentence;
    _sentenceTranslationCtrl.text = draft.sentenceTranslation;
    _exampleId = draft.exampleId;
    _pronunciationCtrl.text = draft.pronunciation;
    _pronunciationId = draft.pronunciationId;
    _synonymCtrl.text = draft.synonym;
    _antonymCtrl.text = draft.antonym;
    _relationCtrl.text = draft.relation;
    _variantCtrl.text = draft.variant;
    _groupNameCtrl.text = draft.groupName;
    _groupMembersCtrl.text = draft.groupMembers;
    _lemmaCtrl.text = draft.lemma;
    _notesCtrl.text = draft.notes;
    _reasonTextCtrl.text = draft.reasonText;
    _topicCategoryIds
      ..clear()
      ..addAll(draft.topicCategoryIds);
    _usageLabels
      ..clear()
      ..addAll(draft.usageLabels);
    _removeImageIds
      ..clear()
      ..addAll(draft.removeImageIds);
    _setPrimaryImageId = draft.setPrimaryImageId;
    _removeRelationIds
      ..clear()
      ..addAll(draft.removeRelationIds);
    _removeVariants
      ..clear()
      ..addAll(draft.removeVariants);
    _leaveGroupIds
      ..clear()
      ..addAll(draft.leaveGroupIds);
    _addImages = draft.addImages;
    _replacementImages = draft.replacementImages;
    for (final d in _meaningDrafts.values) {
      unwatchDraftControllers([d.def, d.pad]);
      d.def.dispose();
      d.pad.dispose();
    }
    _meaningDrafts.clear();
    for (final e in draft.meaningDrafts.entries) {
      final pair = (
        def: TextEditingController(text: e.value.definition),
        pad: TextEditingController(text: e.value.padanan),
      );
      _meaningDrafts[e.key] = pair;
      watchDraftControllers([pair.def, pair.pad]);
    }
  }

  @override
  void onLocalDraftRestored() {
    if (mounted) setState(() {});
  }

  @override
  Map<String, dynamic> encodeDraft(SuggestEditDraft draft) => draft.toJson();

  @override
  SuggestEditDraft? decodeDraft(Map<String, dynamic> map) =>
      SuggestEditDraft.fromJson(map);

  @override
  void initState() {
    super.initState();
    watchDraftControllers(_staticDraftControllers);
  }

  @override
  void dispose() {
    disposeLocalDraftBindings();
    for (final d in _meaningDrafts.values) {
      d.def.dispose();
      d.pad.dispose();
    }
    for (final c in _staticDraftControllers) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _resetForm() async {
    if (!draftHasContent) return;
    final l10n = AppLocalizations.of(context);
    final ok = await confirmFormDraftReset(context, l10n);
    if (!ok || !mounted) return;
    _category = null;
    _meaningId = null;
    _wordClassId = null;
    _addDefinitionCtrl.clear();
    _addPadananCtrl.clear();
    _addWordClassId = null;
    _sentenceCtrl.clear();
    _sentenceTranslationCtrl.clear();
    _exampleId = null;
    _pronunciationCtrl.clear();
    _pronunciationId = null;
    _synonymCtrl.clear();
    _antonymCtrl.clear();
    _relationCtrl.clear();
    _variantCtrl.clear();
    _groupNameCtrl.clear();
    _groupMembersCtrl.clear();
    _reasonTextCtrl.clear();
    _topicCategoryIds.clear();
    _usageLabels.clear();
    _removeImageIds.clear();
    _setPrimaryImageId = null;
    _removeRelationIds.clear();
    _removeVariants.clear();
    _leaveGroupIds.clear();
    _addImages = [];
    _replacementImages = [];
    for (final d in _meaningDrafts.values) {
      unwatchDraftControllers([d.def, d.pad]);
      d.def.dispose();
      d.pad.dispose();
    }
    _meaningDrafts.clear();
    _meaningOpen.clear();
    _kbbiFilled = false;
    _prefilled = false;
    _draftLoadStarted = false;
    await abandonLocalDraft();
    if (mounted) setState(() {});
  }

  WordMeaning? _meaningOf(WordDetail detail) =>
      detail.meanings.where((m) => m.id == _meaningId).firstOrNull ??
      detail.meanings.firstOrNull;

  void _selectMeaning(WordMeaning m) {
    _meaningId = m.id;
    _wordClassId = m.wordClassId;
  }

  void _initTopicCategories(WordDetail detail) => _topicCategoryIds
    ..clear()
    ..addAll(detail.categories.map((c) => c.id));

  void _initUsageLabels(WordDetail detail) => _usageLabels
    ..clear()
    ..addAll(detail.usageLabels);

  void _toggleUsageLabel(String code) {
    final selected = _usageLabels.contains(code);
    if (!selected) {
      final next = {..._usageLabels, code};
      if (hasConflictingUsageLabels(next)) {
        showFToast(
          context: context,
          title: Text(_l10n.contributeRegisterConflict),
        );
        return;
      }
      setState(() => _usageLabels.add(code));
      return;
    }
    setState(() => _usageLabels.remove(code));
  }

  /// Lazy: makna baru setelah detail di-refetch tetap dapat draft.
  ({TextEditingController def, TextEditingController pad}) _draftFor(
    WordMeaning m,
  ) => _meaningDrafts.putIfAbsent(m.id, () {
    final pair = (
      def: TextEditingController(text: m.definitionText ?? ''),
      pad: TextEditingController(text: suggestPadananOf(m)),
    );
    watchDraftControllers([pair.def, pair.pad]);
    return pair;
  });

  void _prefillOnce(WordDetail detail) {
    if (_prefilled) return;
    _prefilled = true;
    _lemmaCtrl.text = detail.lemma;
    _notesCtrl.text = detail.notes ?? '';
    _wordType = detail.wordType;
    final preferred = meaningsPreferredFirst(
      detail.meanings,
      widget.initialMeaningId,
      idOf: (m) => m.id,
    ).firstOrNull;
    if (preferred != null) _selectMeaning(preferred);
    _applyInitialCategory(detail);
    if (!_draftLoadStarted) {
      _draftLoadStarted = true;
      unawaited(loadLocalDraft());
    }
  }

  void _applyInitialCategory(WordDetail detail) {
    final requested = widget.initialCategory;
    if (requested == null) return;
    // Kalau kategori tidak punya sasaran di kata ini (mis. "Ubah foto"
    // pada kata tanpa foto), tetap tampilkan daftar - jangan buka form
    // yang tidak pernah bisa dipilih dari daftar.
    if (!suggestCategoriesFor(detail).contains(requested)) return;
    _category = requested;
    _prepareCategory(detail, requested);
    _autoPickPhoto =
        requested == SuggestCategory.addPhoto && widget.autoPickPhoto;
  }

  /// Isi awal form satu kategori dari data kata sekarang.
  void _prepareCategory(WordDetail detail, SuggestCategory category) {
    switch (category) {
      case SuggestCategory.addExample:
        // Kolom kalimat dipakai bersama "Ubah contoh": jangan bawa contoh
        // lama ke contoh baru.
        if (_exampleId != null) _clearExample();
      case SuggestCategory.changeExample:
        _clearExample();
        final examples = _flatExamples(detail);
        if (examples.length == 1) _selectExample(examples.single);
      case SuggestCategory.changePronunciation:
        _pronunciationId = null;
        _pronunciationCtrl.clear();
        _prefillPronunciation(detail);
      case SuggestCategory.changeCategories:
        _initTopicCategories(detail);
      case SuggestCategory.changeUsageLabels:
        _initUsageLabels(detail);
      default:
        break;
    }
  }

  void _clearExample() {
    _exampleId = null;
    _sentenceCtrl.clear();
    _sentenceTranslationCtrl.clear();
  }

  void _prefillPronunciation(WordDetail detail) {
    final preferred =
        detail.pronunciations
            .where((p) => p.id == widget.initialPronunciationId)
            .firstOrNull ??
        (detail.pronunciations.length == 1
            ? detail.pronunciations.first
            : null);
    if (preferred != null) _selectPronunciation(preferred);
  }

  void _selectPronunciation(WordPronunciation pronunciation) {
    _pronunciationId = pronunciation.id;
    _pronunciationCtrl.text = pronunciationRaw(pronunciation.value);
    _fieldErrors = const {};
  }

  WordPronunciation? _pronunciationOf(WordDetail detail) =>
      detail.pronunciations.where((p) => p.id == _pronunciationId).firstOrNull;

  List<WordExample> _flatExamples(WordDetail detail) => [
    for (final m in detail.meanings) ...m.examples,
  ];

  WordExample? _exampleOf(WordDetail detail) =>
      _flatExamples(detail).where((e) => e.id == _exampleId).firstOrNull;

  void _selectExample(WordExample example) {
    _exampleId = example.id;
    _sentenceCtrl.text = example.sourceSentence;
    _sentenceTranslationCtrl.text = example.targetSentence ?? '';
    _fieldErrors = const {};
  }

  Future<String?> _resolveIdnLanguageId(WordMeaning? meaning) async {
    final known = meaning?.translations.firstOrNull?.languageId;
    if (known != null && known.isNotEmpty) return known;
    return referenceLanguageId(
      await ref.read(referenceLanguagesProvider.future),
      'IDN',
    );
  }

  Future<void> _pickWordClass(
    List<ReferenceItem> items, {
    required bool forAdd,
  }) async {
    final picked = await showWordClassPickerSheet(
      context,
      items: [
        for (final e in items)
          WordClassPickItem(id: e.id, name: e.name, alias: e.alias),
      ],
      selectedId: forAdd ? _addWordClassId : _wordClassId,
    );
    if (!mounted || picked == null) return;
    setState(
      () => forAdd ? _addWordClassId = picked.id : _wordClassId = picked.id,
    );
  }

  Future<void> _pickWordType() async {
    final picked = await showWordTypePickerSheet(context, selected: _wordType);
    if (!mounted || picked == null) return;
    setState(() => _wordType = picked);
  }

  Future<void> _pickMeaning(WordDetail detail) async {
    final picked = await showModalBottomSheet<WordMeaning>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: FTileGroup(
            label: Text(_l10n.suggestPickMeaning),
            children: [
              for (final m in detail.meanings)
                FTile(
                  title: Text(
                    suggestMeaningLabel(m),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  suffix: m.id == _meaningOf(detail)?.id
                      ? const Icon(FLucideIcons.check, size: 18)
                      : null,
                  onPress: () => Navigator.of(sheetContext).pop(m),
                ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || picked == null) return;
    setState(() => _selectMeaning(picked));
  }

  Future<void> _openKbbiSheet({
    required bool forAdd,
    ({TextEditingController def, TextEditingController pad})? draft,
  }) async {
    final padCtrl = forAdd ? _addPadananCtrl : draft!.pad;
    final picked = await showKbbiDefinitionSheet(
      context,
      api: ref.read(kbbiLookupApiProvider),
      initialLemma: padCtrl.text.trim().isNotEmpty
          ? padCtrl.text.trim()
          : _lemmaCtrl.text.trim(),
    );
    if (!mounted || picked == null) return;
    final classes =
        ref.read(referenceWordClassesProvider).value ?? const <ReferenceItem>[];
    // Ubah makna tidak boleh membawa kelas kata (kategori sendiri).
    final matched = forAdd
        ? matchContributeWordClassId(
            classes,
            picked.wordClassCode,
            picked.wordClassLabel,
          )
        : null;
    setState(() {
      (forAdd ? _addDefinitionCtrl : draft!.def).text = picked.definition;
      if (picked.lemma.trim().isNotEmpty) padCtrl.text = picked.lemma.trim();
      if (matched != null) _addWordClassId = matched;
      _kbbiFilled = true;
    });
  }

  Future<void> _showError(String message, {String? title}) => showAppErrorSheet(
    context,
    message: message,
    title: title ?? AppLocalizations.of(context).suggestUnexpectedError,
  );

  /// Susun proposed_changes kategori aktif. `null` = belum ada perubahan;
  /// [StateError] = isian tidak bisa dipakai (pesan untuk user).
  Future<Map<String, dynamic>?> _buildProposed(WordDetail detail) async {
    final meaning = _meaningOf(detail);
    switch (_category!) {
      case SuggestCategory.changeMeaning:
        // #230: kirim semua makna yang berubah, bukan cuma yang terpilih.
        final anyPadChanged = detail.meanings.any(
          (m) => _draftFor(m).pad.text.trim() != suggestPadananOf(m),
        );
        return buildChangeMeaning(
          meanings: [
            for (final m in detail.meanings)
              (
                meaningId: m.id,
                originalDefinition: m.definitionText ?? '',
                definition: _draftFor(m).def.text,
                originalPadanan: suggestPadananOf(m),
                padanan: _draftFor(m).pad.text,
              ),
          ],
          padananLanguageId: anyPadChanged
              ? await _resolveIdnLanguageId(detail.meanings.firstOrNull)
              : null,
        );
      case SuggestCategory.changeWordClass:
        return buildChangeWordClass(
          meaningId: meaning!.id,
          originalWordClassId: meaning.wordClassId,
          wordClassId: _wordClassId,
        );
      case SuggestCategory.changeWordType:
        return buildChangeWordType(
          originalWordType: detail.wordType,
          wordType: _wordType,
        );
      case SuggestCategory.addMeaning:
        return buildAddMeaning(
          wordClassId: _addWordClassId,
          definition: _addDefinitionCtrl.text,
          padanan: _addPadananCtrl.text,
          padananLanguageId: _addPadananCtrl.text.trim().isEmpty
              ? null
              : await _resolveIdnLanguageId(meaning),
        );
      case SuggestCategory.addPhoto:
        final images = _imageAdds(_addImages);
        return images.isEmpty ? null : {'images': images};
      case SuggestCategory.changePhoto:
        final images = [
          for (final id in _removeImageIds)
            {'action': 'remove', 'image_id': id},
          if (_setPrimaryImageId != null &&
              !_removeImageIds.contains(_setPrimaryImageId))
            {'action': 'set_primary', 'image_id': _setPrimaryImageId},
          ..._imageAdds(_replacementImages),
        ];
        final touchesExisting = images.any((i) => i['action'] != 'add');
        return touchesExisting ? {'images': images} : null;
      case SuggestCategory.synonym:
      case SuggestCategory.antonym:
      // PRD relasi-lemma: kategori relasi baru - satu kategori satu tipe.
      case SuggestCategory.variantOf:
      case SuggestCategory.nonstandardOf:
      case SuggestCategory.derivedFrom:
        final type = _category!.code;
        final ctrl = switch (_category!) {
          SuggestCategory.synonym => _synonymCtrl,
          SuggestCategory.antonym => _antonymCtrl,
          _ => _relationCtrl,
        };
        // Lemma dikirim apa adanya; API resolve (kata yang belum ada
        // dibuat sebagai kata baru saat usulan disetujui verifikator).
        return buildRelations(
          relationType: type,
          addLemmas: splitCsv(ctrl.text),
          removeWordIds: _removeRelationIds
              .where((k) => k.startsWith('$type|'))
              .map((k) => k.substring(type.length + 1)),
        );
      case SuggestCategory.meaningGroup:
        return buildGroups(
          newGroupName: _groupNameCtrl.text,
          newGroupLemmas: splitCsv(_groupMembersCtrl.text),
          leaveGroupIds: _leaveGroupIds,
        );
      case SuggestCategory.spellingVariant:
        return buildVariants(
          lemma: detail.lemma,
          existingForms: detail.variants.map((v) => v.form),
          addForms: splitCsv(_variantCtrl.text),
          removeFormTypes: _removeVariants,
        );
      case SuggestCategory.lemmaNotes:
        return buildLemmaNotes(
          originalLemma: detail.lemma,
          lemma: _lemmaCtrl.text,
          originalNotes: detail.notes ?? '',
          notes: _notesCtrl.text,
        );
      case SuggestCategory.changeCategories:
        return buildChangeCategories(
          originalIds: {for (final c in detail.categories) c.id},
          selectedIds: _topicCategoryIds,
        );
      case SuggestCategory.changeUsageLabels:
        return buildChangeUsageLabels(
          original: detail.usageLabels.toSet(),
          selected: _usageLabels,
        );
      case SuggestCategory.changeExample:
        final example = _exampleOf(detail);
        if (example == null) {
          throw StateError(_l10n.suggestPickExample);
        }
        final sentence = _sentenceCtrl.text.trim();
        if (sentence.isEmpty) {
          throw StateError(_l10n.suggestExampleFirst);
        }
        return buildChangeExample(
          exampleId: example.id,
          originalSourceSentence: example.sourceSentence,
          sourceSentence: sentence,
          originalTargetSentence: example.targetSentence,
          targetSentence: _sentenceTranslationCtrl.text,
        );
      case SuggestCategory.changePronunciation:
        final pronunciation = _pronunciationOf(detail);
        if (pronunciation == null) {
          throw StateError(_l10n.suggestPickPronunciation);
        }
        final raw = pronunciationRaw(_pronunciationCtrl.text);
        if (raw.isEmpty) {
          throw StateError(_l10n.dictAddPronunciationEmpty);
        }
        return buildChangePronunciation(
          pronunciationId: pronunciation.id,
          originalValue: pronunciationRaw(pronunciation.value),
          value: raw,
        );
      case SuggestCategory.addExample:
        throw StateError(_l10n.suggestExampleFirst);
    }
  }

  List<Map<String, dynamic>> _imageAdds(List<ContributeImageSlot> slots) => [
    for (final slot in slots)
      if (slot.isReady && slot.uploaded != null)
        {
          'action': 'add',
          'url': slot.uploaded!.url,
          'provider_file_id': slot.uploaded!.providerFileId,
          'provider': ?slot.uploaded!.provider,
          'sha': ?slot.uploaded!.sha,
          'alt_text': ?slot.uploaded!.altText,
          'is_primary': slot.uploaded!.isPrimary,
          // Kredit Media Explorer (Unsplash/Pixabay/Openverse) - wajib supaya
          // apply usulan tidak kehilangan atribusi di word_images.
          'attribution': ?slot.uploaded!.attribution?.toJson(),
        },
  ];

  /// Isi awal form tinjau dari usulan. Sekali saja, saat usulan sudah tersedia.
  void _seedReview(WordDetail detail, WordSuggestionDetail suggestion) {
    if (_reviewSeeded) return;
    _reviewSeeded = true;
    final category = reviewCorrectableCategory(suggestion.reasonCode);
    if (category == null) return;
    _category = category;
    _applyProposalPrefill(detail, category, suggestion.proposedChanges);
  }

  static List<Map<String, dynamic>> _rowsOf(
    Map<String, dynamic> proposed,
    String key,
  ) => [
    for (final row in proposed[key] as List? ?? const [])
      if (row is Map) Map<String, dynamic>.from(row),
  ];

  static List<String> _idsOf(Object? raw) =>
      raw is List ? [for (final id in raw) id.toString()] : const [];

  /// Padanan dari `translations[0].translationText` (bentuk domain usulan).
  static String? _proposedPadanan(Map<String, dynamic> row) {
    final list = row['translations'];
    if (list is! List || list.isEmpty) return null;
    final first = list.first;
    return first is Map ? first['translationText']?.toString() : null;
  }

  /// Isi field kategori dari usulan. Nilai asal (`original*`) tetap dari kata
  /// sekarang, jadi `_buildProposed` menghitung diff yang sama seperti usul.
  void _applyProposalPrefill(
    WordDetail detail,
    SuggestCategory category,
    Map<String, dynamic> proposed,
  ) {
    final meanings = _rowsOf(proposed, 'meanings');
    switch (category) {
      case SuggestCategory.changeMeaning:
        for (final row in meanings) {
          final meaning = detail.meanings
              .where((m) => m.id == row['meaningId'])
              .firstOrNull;
          if (meaning == null) continue;
          final draft = _draftFor(meaning);
          _meaningOpen[meaning.id] = true;
          final definition = row['definition'];
          if (definition is String) draft.def.text = definition;
          final padanan = _proposedPadanan(row);
          if (padanan != null) draft.pad.text = padanan;
        }
      case SuggestCategory.changeWordClass:
        final row = meanings.firstOrNull;
        final meaning = detail.meanings
            .where((m) => m.id == row?['meaningId'])
            .firstOrNull;
        if (row == null || meaning == null) return;
        _selectMeaning(meaning);
        _wordClassId = row['wordClassId']?.toString();
      case SuggestCategory.changeWordType:
        _wordType = proposed['wordType']?.toString() ?? _wordType;
      case SuggestCategory.addMeaning:
        final row = meanings.firstOrNull;
        if (row == null) return;
        _addWordClassId = row['wordClassId']?.toString();
        _addDefinitionCtrl.text = row['definition']?.toString() ?? '';
        _addPadananCtrl.text = _proposedPadanan(row) ?? '';
      case SuggestCategory.changeExample:
        final row = _rowsOf(proposed, 'examples').firstOrNull;
        if (row == null) return;
        _exampleId = row['exampleId']?.toString();
        final example = _exampleOf(detail);
        if (example != null) _selectExample(example);
        _sentenceCtrl.text =
            row['sourceSentence']?.toString() ?? _sentenceCtrl.text;
        if (row.containsKey('targetSentence')) {
          _sentenceTranslationCtrl.text =
              row['targetSentence']?.toString() ?? '';
        }
      case SuggestCategory.changePronunciation:
        final row = _rowsOf(proposed, 'pronunciations').firstOrNull;
        if (row == null) return;
        _pronunciationId = row['pronunciationId']?.toString();
        _pronunciationCtrl.text = row['value']?.toString() ?? '';
      case SuggestCategory.lemmaNotes:
        _lemmaCtrl.text = proposed['lemma']?.toString() ?? detail.lemma;
        _notesCtrl.text = proposed['notes']?.toString() ?? detail.notes ?? '';
      case SuggestCategory.changeCategories:
        _initTopicCategories(detail);
        _topicCategoryIds
          ..addAll(_idsOf(proposed['categoryIdsToAdd']))
          ..removeAll(_idsOf(proposed['categoryIdsToRemove']));
      case SuggestCategory.changeUsageLabels:
        _initUsageLabels(detail);
        _usageLabels
          ..addAll(_idsOf(proposed['usageLabelsToAdd']))
          ..removeAll(_idsOf(proposed['usageLabelsToRemove']));
      default:
        break;
    }
  }

  /// Submit mode tinjau: kirim hasil form ke endpoint koreksi usulan.
  Future<void> _submitReview(WordDetail detail) async {
    if (_submitting || _category == null) return;
    setState(() {
      _submitting = true;
      _fieldErrors = const {};
    });
    try {
      final proposed = await _buildProposed(detail);
      if (!mounted) return;
      if (proposed == null) {
        await _showError(
          _l10n.suggestNothingChangedFor(
            suggestCategoryLabel(_category!, _l10n).toLowerCase(),
          ),
          title: _l10n.suggestNothingChanged,
        );
        return;
      }
      final reasonText = _reasonTextCtrl.text.trim();
      final result = await ref
          .read(wordSuggestionReviewRepositoryProvider)
          .correct(
            widget.reviewSuggestionId!,
            correctedChanges: proposed,
            comment: reasonText.isEmpty ? null : reasonText,
          );
      if (!mounted) return;
      await result.fold<Future<void>>(
        (failure) => _showError(failure.message),
        (_) => _onReviewCorrected(detail),
      );
    } on DioException catch (e) {
      await _handleDioError(e);
    } on StateError catch (e) {
      if (mounted) await _showError(e.message);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _onReviewCorrected(WordDetail detail) async {
    final suggestionId = widget.reviewSuggestionId!;
    invalidateReviewSuggestions(ref);
    ref.invalidate(reviewSuggestionDetailProvider(suggestionId));
    await invalidateWordDetailCaches(ref, widget.wordId, detail.lemma);
    await commitLocalDraft();
    if (!mounted) return;
    showFToast(
      context: context,
      title: Text(_l10n.reviewSuggestionCorrectedToast),
    );
    context.go('/review/suggestions');
  }

  Future<void> _submit(WordDetail detail) async {
    if (_submitting || _category == null) return;
    if (_isReview) {
      await _submitReview(detail);
      return;
    }
    setState(() {
      _submitting = true;
      _fieldErrors = const {};
    });
    try {
      if (_category == SuggestCategory.addExample) {
        await _submitExample(detail);
        return;
      }
      final proposed = await _buildProposed(detail);
      if (!mounted) return;
      if (proposed == null) {
        await _showError(
          _l10n.suggestNothingChangedFor(
            suggestCategoryLabel(_category!, _l10n).toLowerCase(),
          ),
          title: _l10n.suggestNothingChanged,
        );
        return;
      }
      final status = await ref
          .read(suggestEditApiProvider)
          .submit(
            wordId: widget.wordId,
            proposedChanges: proposed,
            reasonCode: _category!.code,
            reasonText: _reasonTextCtrl.text.trim(),
          );
      if (!mounted) return;
      AnalyticsService.instance.log(
        AnalyticsEvents.suggestEditSubmit,
        params: {'word_id': widget.wordId, 'category': _category!.code},
      );
      final selfApplied = suggestEditWasSelfApplied(
        responseStatus: status,
        actorRole: ref.read(authStatusProvider).value?.role,
      );
      AppHaptics.success();
      showFToast(
        context: context,
        title: Text(
          suggestEditSuccessToast(
            selfApplied: selfApplied,
            publishedFirst:
                !detail.isVerified && _category!.publishesBeforeReview,
            lemma: detail.lemma,
            l10n: AppLocalizations.of(context),
          ),
        ),
      );
      // Issue #159: flush L1 + Riverpod, kalau tidak detail refetch data basi.
      await invalidateWordDetailCaches(ref, widget.wordId, detail.lemma);
      await commitLocalDraft();
      if (!mounted) return;
      ref.invalidate(
        changeHistoryControllerProvider(wordChangeHistoryPath(widget.wordId)),
      );
      // #264: ganti form di stack (bukan pop+push) supaya back tidak
      // membuka lagi form usulan yang sudah terkirim.
      if (!selfApplied) {
        ref.invalidate(myContributionsListControllerProvider);
        context.pushReplacement('/contributions');
      } else {
        context.pop();
      }
    } on DioException catch (e) {
      await _handleDioError(e);
    } on StateError catch (e) {
      if (mounted) await _showError(e.message);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _submitExample(WordDetail detail) async {
    final meaning = _meaningOf(detail)!;
    final sentence = _sentenceCtrl.text.trim();
    final translation = _sentenceTranslationCtrl.text.trim();
    if (sentence.isEmpty) {
      setState(() => _fieldErrors = {'sentence': _l10n.suggestExampleFirst});
      return;
    }
    final targetLang = translation.isEmpty
        ? null
        : await _resolveIdnLanguageId(meaning);
    final published = await ref
        .read(suggestEditApiProvider)
        .addExample(
          meaningId: meaning.id,
          sourceLanguageId: detail.languageId,
          sentence: sentence,
          targetLanguageId: targetLang,
          translation: translation,
        );
    if (!mounted) return;
    AnalyticsService.instance.log(
      AnalyticsEvents.suggestEditSubmit,
      params: {
        'word_id': widget.wordId,
        'category': SuggestCategory.addExample.code,
      },
    );
    showFToast(
      context: context,
      title: Text(
        published
            ? _l10n.suggestExamplePublishedToast
            : _l10n.suggestExampleQueuedToast,
      ),
    );
    await invalidateWordDetailCaches(ref, widget.wordId, detail.lemma);
    await commitLocalDraft();
    if (!mounted) return;
    GoRouter.of(context).pop();
  }

  Future<void> _handleDioError(DioException e) async {
    if (!mounted) return;
    final data = e.response?.data;
    final code = e.apiCode;
    final message = e.errorText(_l10n.suggestSubmitFailed);

    if (code == 'RATE_LIMITED') {
      showFToast(context: context, title: Text(message));
      return;
    }
    if (code == 'VALIDATION_ERROR' && data is Map && data['details'] is List) {
      final inline = <String, String>{};
      String? unmapped;
      for (final d in (data['details'] as List).whereType<Map>()) {
        final key = suggestFieldKey(d['field']?.toString() ?? '');
        final msg = d['message']?.toString() ?? message;
        if (key == null) {
          unmapped ??= msg;
        } else {
          inline.putIfAbsent(key, () => msg);
        }
      }
      setState(() => _fieldErrors = inline);
      if (unmapped != null) {
        await _showError(unmapped, title: _l10n.suggestReviewForm);
      }
      return;
    }
    if (code == 'SUGGESTION_STALE_DATA') {
      // Foto/makna yang ditandai bisa sudah hilang: muat ulang, kosongkan tanda.
      setState(() {
        _removeImageIds.clear();
        _setPrimaryImageId = null;
        _removeRelationIds.clear();
        _removeVariants.clear();
      });
      await invalidateWordDetailCaches(
        ref,
        widget.wordId,
        ref.read(wordDetailProvider(widget.wordId)).value?.lemma ?? '',
      );
      if (!mounted) return;
    }
    await _showError(
      message,
      title: code == 'SUGGESTION_ALREADY_PENDING'
          ? _l10n.suggestStillPendingTitle
          : _l10n.suggestUnexpectedError,
    );
  }

  bool get _isReview => widget.reviewSuggestionId != null;

  /// #264: dari form kategori → listing opsi dulu; dari listing → keluar.
  /// State tetap di `_category`. Form non-review di-pop lewat navigator dalam
  /// (#425), bukan `canPop: false` yang mematikan swipe.
  void _onBack() {
    if (_isReview) {
      context.pop();
      return;
    }
    final inner = _categoryNavKey.currentState;
    if (inner != null && inner.canPop()) {
      inner.pop();
      return;
    }
    context.pop();
  }

  void _onCategoryPageRemoved(Page<Object?> page) {
    if (page.key != _formPageKey || _category == null) return;
    setState(() {
      _category = null;
      _autoPickPhoto = false;
    });
  }

  void _openCategory(WordDetail detail, SuggestCategory category) {
    setState(() {
      _category = category;
      _autoPickPhoto = false;
      _kbbiFilled = false;
      _fieldErrors = const {};
      _prepareCategory(detail, category);
    });
    noteDraftChanged();
    AnalyticsService.instance.log(
      AnalyticsEvents.suggestEditCategoryPick,
      params: {'word_id': widget.wordId, 'category': category.code},
    );
  }

  Widget _scaffold({
    required String title,
    required Widget child,
    Widget? footer,
  }) {
    return FScaffold(
      header: FHeader.nested(
        title: Text(title),
        prefixes: [FHeaderAction.back(onPress: _onBack)],
        suffixes: [
          if (draftHasContent)
            Tooltip(
              message: _l10n.contributeFormResetTooltip,
              child: FHeaderAction(
                icon: const Icon(FLucideIcons.trash),
                onPress: _resetForm,
              ),
            ),
        ],
      ),
      footer: footer,
      child: child,
    );
  }

  Widget _submitFooter(
    WordDetail detail,
    SuggestCategory category,
    String? role,
  ) {
    final theme = context.theme;
    final copy = suggestEditPreSubmitCopy(role, _l10n);
    final cta = category == SuggestCategory.addExample
        ? _l10n.suggestSendExample
        : _isReview
        ? _l10n.reviewSuggestionCorrectCta
        : copy.cta;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              suggestAfterSubmitNote(
                role: role,
                category: category,
                wordVerified: detail.isVerified,
                l10n: _l10n,
              ),
              textAlign: TextAlign.center,
              style: theme.typography.body.xs.copyWith(
                color: theme.colors.mutedForeground,
              ),
            ),
            const Gap(8),
            FButton(
              onPress: _submitting ? null : () => _submit(detail),
              prefix: _submitting ? const FCircularProgress() : null,
              child: Text(_submitting ? copy.ctaBusy : cta),
            ),
          ],
        ),
      ),
    );
  }

  /// Layar form satu kategori: judulnya nama perubahan yang sedang dibuat.
  Widget _formScaffold(
    WordDetail detail,
    SuggestCategory category,
    String? role,
  ) => _scaffold(
    title: suggestCategoryLabel(category, _l10n),
    footer: _submitFooter(detail, category, role),
    child: _buildCategoryForm(detail, category),
  );

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authStatusProvider).value;
    final detailAsync = ref.watch(wordDetailProvider(widget.wordId));
    final reviewAsync = widget.reviewSuggestionId == null
        ? null
        : ref.watch(reviewSuggestionDetailProvider(widget.reviewSuggestionId!));

    if (auth?.isAuth != true) {
      return FScaffold(
        header: FHeader.nested(
          title: Text(_l10n.suggestSuggestChangeCta),
          prefixes: [FHeaderAction.back(onPress: () => context.pop())],
        ),
        child: Center(
          child: FButton(
            onPress: () => context.push('/login'),
            child: Text(_l10n.suggestLoginPrompt),
          ),
        ),
      );
    }

    // Judul daftar ikut tile detail kata - satu sumber.
    final listTitle = suggestEditEntryTileCopy(auth?.role, _l10n).title;

    // Isi awal dipasang sebelum layar disusun, supaya judul, footer, dan
    // canPop sudah mengikuti kategori di frame yang sama.
    final loadedDetail = detailAsync.asData?.value;
    final loadedReview = reviewAsync?.asData?.value;
    if (loadedDetail != null) {
      _prefillOnce(loadedDetail);
      if (loadedReview != null) _seedReview(loadedDetail, loadedReview);
    }
    final category = _category;

    Widget loading() => _scaffold(
      title: listTitle,
      child: const Center(child: FCircularProgress()),
    );
    Widget failed(Object e) => _scaffold(
      title: listTitle,
      child: Center(child: Text(_loadErrorText(e))),
    );
    Widget list(WordDetail detail) => _scaffold(
      title: listTitle,
      child: SuggestCategoryList(
        detail: detail,
        onSelect: (c) => _openCategory(detail, c),
      ),
    );

    if (_isReview) {
      return detailAsync.when(
        loading: loading,
        error: (e, _) => failed(e),
        data: (detail) => reviewAsync!.when(
          loading: loading,
          error: (e, _) => failed(e),
          data: (_) => category == null
              ? list(detail)
              : _formScaffold(detail, category, auth?.role),
        ),
      );
    }

    // #264 + #425: system back dan swipe sama dengan header.
    // Form adalah route dalam (boleh di-pop). Route luar ditolak hanya
    // selagi route dalam masih ada, supaya back tidak lompat ke luar.
    return PopScope(
      canPop: category == null,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        final inner = _categoryNavKey.currentState;
        if (inner != null && inner.canPop()) inner.pop();
      },
      child: detailAsync.when(
        loading: loading,
        error: (e, _) => failed(e),
        data: (detail) => Navigator(
          key: _categoryNavKey,
          pages: [
            MaterialPage<void>(
              key: const ValueKey<String>('suggest-edit-categories'),
              child: list(detail),
            ),
            if (category != null)
              MaterialPage<void>(
                key: _formPageKey,
                child: _formScaffold(detail, category, auth?.role),
              ),
          ],
          onDidRemovePage: _onCategoryPageRemoved,
        ),
      ),
    );
  }

  Widget _buildCategoryForm(WordDetail detail, SuggestCategory category) {
    // #230: Ubah makna menampilkan semua makna - pemilih makna hanya untuk
    // kategori lain yang butuh satu makna.
    final picksMeaning =
        category.needsMeaning &&
        category != SuggestCategory.changeMeaning &&
        detail.meanings.length > 1;
    return ListView(
      padding: const EdgeInsets.fromLTRB(0, 4, 0, 8),
      children: [
        Semantics(
          label: _l10n.suggestEditingLemmaSemantics(detail.lemma),
          excludeSemantics: true,
          child: Text(
            detail.lemma,
            style: context.theme.typography.body.md.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const Gap(12),
        if (picksMeaning) ...[
          ContributeFieldLabel(_l10n.suggestMeaningSection),
          ContributeSelectField(
            selectedLabel: suggestMeaningLabel(_meaningOf(detail)!),
            hint: _l10n.suggestPickMeaning,
            onTap: () => _pickMeaning(detail),
          ),
          const Gap(12),
        ],
        ..._sectionFor(category, detail),
        if (category != SuggestCategory.addExample) ...[
          const Gap(8),
          SuggestReasonField(
            controller: _reasonTextCtrl,
            error: _fieldErrors['reason'],
          ),
        ],
      ],
    );
  }

  Widget? _errorText(String key) {
    final msg = _fieldErrors[key];
    return msg == null ? null : Text(msg);
  }

  List<Widget> _sectionFor(SuggestCategory category, WordDetail detail) {
    switch (category) {
      case SuggestCategory.changeMeaning:
        return _changeMeaningSection(detail);
      case SuggestCategory.changeWordClass:
        return [_wordClassField(forAdd: false, meaning: _meaningOf(detail))];
      case SuggestCategory.changeWordType:
        return [
          ContributeFieldLabel(_l10n.suggestWordTypeLabel),
          ContributeSelectField(
            selectedLabel: wordTypeOptionLabel(_wordType),
            hint: _l10n.suggestWordTypePicker,
            onTap: _pickWordType,
          ),
          ContributeInlineError(_fieldErrors['word_type']),
          SuggestCurrentValue(
            value: wordTypeOptionLabel(detail.wordType),
            changed: _wordType != detail.wordType,
          ),
        ];
      case SuggestCategory.addMeaning:
        return [
          ..._meaningFields(
            pad: _addPadananCtrl,
            def: _addDefinitionCtrl,
            onOpenKbbi: () => _openKbbiSheet(forAdd: true),
          ),
          const Gap(12),
          _wordClassField(forAdd: true),
          if (_kbbiFilled) const KbbiSourceNotice(),
        ];
      case SuggestCategory.addExample:
        return _exampleFields();
      case SuggestCategory.changeExample:
        final items = _flatExamples(detail);
        final selected = _exampleOf(detail);
        return [
          if (items.length > 1) ...[
            SuggestPickTiles(
              label: _l10n.suggestPickExample,
              items: [
                for (final e in items)
                  (
                    id: e.id,
                    title: e.sourceSentence,
                    subtitle: (e.targetSentence ?? '').trim().isEmpty
                        ? null
                        : e.targetSentence,
                  ),
              ],
              selectedId: _exampleId,
              onPick: (id) => setState(
                () => _selectExample(items.firstWhere((e) => e.id == id)),
              ),
            ),
            const Gap(12),
          ],
          if (selected != null) ..._exampleFields(original: selected),
        ];
      case SuggestCategory.changePronunciation:
        final items = detail.pronunciations;
        final selected = _pronunciationOf(detail);
        return [
          if (items.length > 1) ...[
            SuggestPickTiles(
              label: _l10n.suggestPickPronunciation,
              items: [
                for (final p in items)
                  (
                    id: p.id,
                    title: pronunciationDisplay(p.value),
                    subtitle: p.notation,
                  ),
              ],
              selectedId: _pronunciationId,
              onPick: (id) => setState(
                () => _selectPronunciation(items.firstWhere((p) => p.id == id)),
              ),
            ),
            const Gap(12),
          ],
          if (selected != null) ...[
            FTextField(
              control: FTextFieldControl.managed(
                controller: _pronunciationCtrl,
              ),
              label: Text(_l10n.suggestPronunciationFieldLabel),
              hint: _l10n.dictAddPronunciationHint,
              error: _errorText('pronunciation'),
            ),
            SuggestCurrentText(
              controller: _pronunciationCtrl,
              original: pronunciationRaw(selected.value),
            ),
          ],
        ];
      case SuggestCategory.addPhoto:
        return [
          ContributeImagesField(
            enabled: true,
            images: _addImages,
            openPickerOnMount: _autoPickPhoto,
            onChanged: (next) => setState(() => _addImages = next),
          ),
        ];
      case SuggestCategory.changePhoto:
        return [
          ContributeFieldLabel(_l10n.suggestExistingPhotos),
          for (final img in detail.images)
            SuggestExistingPhotoRow(
              image: img,
              removed: _removeImageIds.contains(img.id),
              markedPrimary: _setPrimaryImageId == img.id,
              onRemovedChange: (removed) => setState(() {
                if (removed) {
                  _removeImageIds.add(img.id);
                  if (_setPrimaryImageId == img.id) _setPrimaryImageId = null;
                } else {
                  _removeImageIds.remove(img.id);
                }
              }),
              onSetPrimary: () => setState(() => _setPrimaryImageId = img.id),
            ),
          const Gap(8),
          ContributeFieldLabel(
            _l10n.suggestReplacementPhotos,
            hint: _l10n.suggestReplacementPhotosHint,
          ),
          ContributeImagesField(
            enabled: true,
            images: _replacementImages,
            onChanged: (next) => setState(() => _replacementImages = next),
          ),
        ];
      case SuggestCategory.synonym:
      case SuggestCategory.antonym:
      // PRD relasi-lemma: pola form sama dengan sinonim/antonim - teks
      // CSV lemma + hapus relasi yang ada; beda hanya tipe relasinya.
      case SuggestCategory.variantOf:
      case SuggestCategory.nonstandardOf:
      case SuggestCategory.derivedFrom:
        return _relationSection(category, detail);
      case SuggestCategory.meaningGroup:
        return [
          _removeList(
            label: _l10n.suggestLeaveGroup,
            items: [
              for (final g in detail.meaningGroups)
                (id: g.groupId, label: g.name),
            ],
            isRemoved: _leaveGroupIds.contains,
            onChange: (id, removed) =>
                removed ? _leaveGroupIds.add(id) : _leaveGroupIds.remove(id),
          ),
          ContributeFieldLabel(
            _l10n.suggestNewGroupName,
            hint: _l10n.suggestGroupExplainer,
          ),
          FTextField(
            control: FTextFieldControl.managed(controller: _groupNameCtrl),
            hint: _l10n.suggestNewGroupNameHint,
            error: _errorText('name'),
          ),
          const Gap(12),
          LemmaPickerField(
            controller: _groupMembersCtrl,
            label: _l10n.suggestOtherMembers,
            hint: _l10n.suggestRelationPickHint,
            error: _errorText('group_lemma'),
            excludeLemmas: {detail.lemma},
          ),
        ];
      case SuggestCategory.spellingVariant:
        return [
          _removeList(
            label: _l10n.suggestExistingItems,
            items: [
              for (final v in detail.variants) (id: v.form, label: v.form),
            ],
            isRemoved: _removeVariants.containsKey,
            onChange: (form, removed) {
              if (!removed) {
                _removeVariants.remove(form);
                return;
              }
              _removeVariants[form] = detail.variants
                  .firstWhere((v) => v.form == form)
                  .variantType;
            },
          ),
          FTextField(
            control: FTextFieldControl.managed(controller: _variantCtrl),
            label: Text(_l10n.suggestAddVariant),
            hint: _l10n.suggestAddVariantHint,
          ),
        ];
      case SuggestCategory.lemmaNotes:
        return [
          FTextField(
            control: FTextFieldControl.managed(controller: _lemmaCtrl),
            label: Text(_l10n.suggestLemmaLabel),
            error: _errorText('lemma'),
          ),
          SuggestCurrentText(controller: _lemmaCtrl, original: detail.lemma),
          const Gap(12),
          FTextField(
            control: FTextFieldControl.managed(controller: _notesCtrl),
            label: Text(_l10n.suggestNotesLabel),
            hint: _l10n.suggestNotesHint,
            error: _errorText('notes'),
            maxLines: 4,
            minLines: 1,
          ),
          SuggestCurrentText(
            controller: _notesCtrl,
            original: detail.notes ?? '',
          ),
        ];
      case SuggestCategory.changeCategories:
        return [_topicCategoryField(detail)];
      case SuggestCategory.changeUsageLabels:
        return _usageLabelsSection(detail);
    }
  }

  /// #230: semua makna tampil dan bisa diubah sekaligus. Lebih dari satu =
  /// kartu lipat, makna `?meaning=` (#232) paling atas dan terbuka.
  List<Widget> _changeMeaningSection(WordDetail detail) {
    final ordered = meaningsPreferredFirst(
      detail.meanings,
      widget.initialMeaningId,
      idOf: (m) => m.id,
    );
    List<Widget> fields(WordMeaning m, {required bool showErrors}) {
      final draft = _draftFor(m);
      return _meaningFields(
        pad: draft.pad,
        def: draft.def,
        original: m,
        showErrors: showErrors,
        onOpenKbbi: () => _openKbbiSheet(forAdd: false, draft: draft),
      );
    }

    return [
      if (ordered.length == 1)
        ...fields(ordered.first, showErrors: true)
      else
        for (final (index, m) in ordered.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: ListenableBuilder(
              listenable: Listenable.merge([
                _draftFor(m).def,
                _draftFor(m).pad,
              ]),
              builder: (context, _) {
                final changed = _meaningChanged(m);
                // Error server tidak menyebut maknanya: buka semua yang diubah.
                final hasError = changed && _fieldErrors.isNotEmpty;
                final open = hasError || (_meaningOpen[m.id] ?? index == 0);
                return SuggestMeaningCard(
                  title: suggestMeaningLabel(m),
                  changed: changed,
                  open: open,
                  onToggle: () => setState(() => _meaningOpen[m.id] = !open),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: fields(m, showErrors: hasError),
                  ),
                );
              },
            ),
          ),
      if (_kbbiFilled) const KbbiSourceNotice(),
    ];
  }

  bool _meaningChanged(WordMeaning m) {
    final draft = _draftFor(m);
    return draft.def.text.trim() != (m.definitionText ?? '').trim() ||
        draft.pad.text.trim() != suggestPadananOf(m).trim();
  }

  /// Terjemahan + definisi. [original] = makna yang diubah; null = makna baru.
  List<Widget> _meaningFields({
    required TextEditingController pad,
    required TextEditingController def,
    required VoidCallback onOpenKbbi,
    WordMeaning? original,
    bool showErrors = true,
  }) => [
    ContributeTranslationField(
      controller: pad,
      label: _l10n.suggestTranslationField,
      onOpenKbbi: onOpenKbbi,
    ),
    if (showErrors) ContributeInlineError(_fieldErrors['padanan']),
    if (original != null)
      SuggestCurrentText(controller: pad, original: suggestPadananOf(original)),
    const Gap(12),
    ContributeFieldLabel(_l10n.suggestDefinitionLabel),
    // #271: mulai 1 baris, tumbuh sampai 4 (pola terjemahan).
    FTextField(
      control: FTextFieldControl.managed(controller: def),
      hint: _l10n.suggestDefinitionPlaceholder,
      error: showErrors ? _errorText('definition') : null,
      minLines: 1,
      maxLines: 4,
      keyboardType: TextInputType.text,
      textAlignVertical: TextAlignVertical.top,
    ),
    if (original != null)
      SuggestCurrentText(controller: def, original: original.definitionText ?? ''),
  ];

  /// Kalimat + artinya. [original] = contoh yang diubah; null = contoh baru.
  List<Widget> _exampleFields({WordExample? original}) => [
    FTextField(
      control: FTextFieldControl.managed(controller: _sentenceCtrl),
      label: Text(_l10n.suggestExampleLabel),
      hint: _l10n.suggestExampleLangHint,
      error: _errorText('sentence'),
      maxLines: 3,
      minLines: 1,
    ),
    if (original != null)
      SuggestCurrentText(
        controller: _sentenceCtrl,
        original: original.sourceSentence,
      ),
    const Gap(12),
    FTextField(
      control: FTextFieldControl.managed(controller: _sentenceTranslationCtrl),
      label: Text(_l10n.suggestExampleTranslationLabel),
      hint: _l10n.suggestExampleTranslationHint,
      error: _errorText('sentence_translation'),
      maxLines: 3,
      minLines: 1,
    ),
    if (original != null)
      SuggestCurrentText(
        controller: _sentenceTranslationCtrl,
        original: original.targetSentence ?? '',
      ),
  ];

  List<Widget> _relationSection(SuggestCategory category, WordDetail detail) {
    final type = category.code;
    return [
      _removeList(
        label: _l10n.suggestExistingItems,
        items: [
          for (final r in detail.relatedWords)
            if (r.relationType == type)
              (id: '$type|${r.wordId}', label: r.lemma),
        ],
        isRemoved: _removeRelationIds.contains,
        onChange: (id, removed) => removed
            ? _removeRelationIds.add(id)
            : _removeRelationIds.remove(id),
      ),
      LemmaPickerField(
        controller: switch (category) {
          SuggestCategory.synonym => _synonymCtrl,
          SuggestCategory.antonym => _antonymCtrl,
          _ => _relationCtrl,
        },
        label: _l10n.suggestAddRelation(
          suggestCategoryLabel(category, _l10n).toLowerCase(),
        ),
        hint: switch (category) {
          SuggestCategory.variantOf => _l10n.suggestVariantOfHint,
          SuggestCategory.nonstandardOf => _l10n.suggestNonstandardOfHint,
          SuggestCategory.derivedFrom => _l10n.suggestDerivedHint,
          _ => _l10n.suggestRelationPickHint,
        },
        error: _errorText('relation_lemma'),
        excludeLemmas: {detail.lemma},
      ),
    ];
  }

  Widget _removeList({
    required String label,
    required List<({String id, String label})> items,
    required bool Function(String id) isRemoved,
    required void Function(String id, bool removed) onChange,
  }) => SuggestRemoveList(
    label: label,
    items: items,
    isRemoved: isRemoved,
    onChange: (id, removed) {
      setState(() => onChange(id, removed));
      noteDraftChanged();
    },
  );

  List<Widget> _usageLabelsSection(WordDetail detail) {
    final original = detail.usageLabels.toSet();
    return [
      for (final (label, hint, options) in [
        (
          _l10n.contributeRegisterLabel,
          _l10n.contributeRegisterHint,
          kRegisterUsageLabels,
        ),
        (
          _l10n.contributeWarningLabel,
          _l10n.contributeWarningHint,
          kWarningUsageLabels,
        ),
      ]) ...[
        ContributeFieldLabel(label, hint: hint),
        ContributeChoiceChips(
          options: options,
          labelOf: (code) => usageLabelLabel(code, _l10n),
          selected: _usageLabels,
          onTap: _toggleUsageLabel,
        ),
        const Gap(16),
      ],
      SuggestCurrentValue(
        value:
            suggestCurrentSummary(
              SuggestCategory.changeUsageLabels,
              detail,
              _l10n,
            ) ??
            '',
        changed: !setEquals(original, _usageLabels),
      ),
    ];
  }

  Widget _topicCategoryField(WordDetail detail) {
    return ref
        .watch(categoriesProvider)
        .when(
          loading: () => const ContributeSelectFieldSkeleton(),
          error: (_, _) => ContributeReferenceError(
            message: _l10n.contributeCategoryLoadFailed,
            onRetry: () => ref.invalidate(categoriesProvider),
          ),
          data: (items) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ContributeFieldLabel(_l10n.suggestTopicCategoryLabel),
              ContributeSelectField(
                selectedLabel: [
                  for (final c in items)
                    if (_topicCategoryIds.contains(c.id)) c.name,
                ].join(', '),
                hint: _l10n.suggestCategoryPickHint,
                maxLines: 3,
                onTap: items.isEmpty ? null : () => _pickTopicCategories(items),
              ),
              SuggestCurrentValue(
                value: detail.categories.map((c) => c.name).join(', '),
                changed: !setEquals({
                  for (final c in detail.categories) c.id,
                }, _topicCategoryIds),
              ),
            ],
          ),
        );
  }

  Future<void> _pickTopicCategories(List<WordCategory> items) async {
    final picked = await showCategoryMultiPickerSheet(
      context,
      items: categoryPickItemsFrom(items),
      selectedIds: _topicCategoryIds,
    );
    if (!mounted || picked == null) return;
    setState(() {
      _topicCategoryIds
        ..clear()
        ..addAll(picked);
    });
  }

  Widget _wordClassField({required bool forAdd, WordMeaning? meaning}) {
    final selectedId = forAdd ? _addWordClassId : _wordClassId;
    return ref
        .watch(referenceWordClassesProvider)
        .when(
          loading: () => const ContributeSelectFieldSkeleton(),
          error: (_, _) => ContributeReferenceError(
            message: _l10n.suggestWordClassLoadFailed,
            onRetry: () => ref.invalidate(referenceWordClassesProvider),
          ),
          data: (items) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ContributeFieldLabel(
                forAdd
                    ? _l10n.suggestWordClassLabel
                    : _l10n.suggestWordClassLabelShort,
              ),
              ContributeSelectField(
                selectedLabel: items
                    .where((e) => e.id == selectedId)
                    .firstOrNull
                    ?.displayLabel,
                hint: _l10n.suggestWordClassPicker,
                onTap: () => _pickWordClass(items, forAdd: forAdd),
              ),
              ContributeInlineError(_fieldErrors['word_class']),
              if (meaning != null)
                SuggestCurrentValue(
                  value: meaning.wordClassName ?? '',
                  changed: selectedId != meaning.wordClassId,
                ),
            ],
          ),
        );
  }
}

String _loadErrorText(Object error) => switch (error) {
  DictionaryFailure() => error.message,
  ReviewFailure() => error.message,
  _ => safeErrorText(error),
};
