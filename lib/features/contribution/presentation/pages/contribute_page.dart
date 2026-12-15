import 'dart:async';
import '../../../dictionary/presentation/dictionary_labels.dart';
import 'package:sambasku_mobile/l10n/app_localizations.dart';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../core/cache/cache_entry.dart';
import '../../../../core/cache/cache_key.dart';
import '../../../../core/cache/cache_providers.dart';
import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/network/network_providers.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/in_app_review_service.dart';
import '../../../../core/theme/f_colors_x.dart';
import '../../../../shared/utils/info_bottom_sheet.dart';
import '../../../activity/data/activity_feed_repository.dart' show FeedCategory;
import '../../../activity/presentation/providers/activity_feed_providers.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../../dictionary/domain/entities/word_detail.dart';
import '../../../dictionary/presentation/utils/pronunciation_format.dart';
import '../../../dictionary/presentation/widgets/usage_label_chips.dart';
import '../../../my_contributions/presentation/providers/my_contributions_providers.dart';
import '../../../search_miss/presentation/providers/search_miss_list_providers.dart';
import '../../../review/presentation/providers/review_search_miss_providers.dart';
import '../../domain/failures/contribution_failure.dart';
import '../../domain/repositories/contribution_repository.dart';
import '../../domain/usecases/submit_anon_word_use_case.dart';
import '../../domain/meaning_source.dart';
import '../models/submit_word_state.dart';
import '../providers/lemma_check_providers.dart';
import '../providers/submit_word_providers.dart';
import '../utils/invalidate_word_detail.dart';
import '../widgets/category_multi_picker_sheet.dart';
import '../widgets/contribute_images_field.dart';
import '../widgets/contribute_relations_sheet.dart';
import '../widgets/dialect_picker_sheet.dart';
import '../widgets/duplicate_meaning_vote_sheet.dart';
import '../widgets/kbbi_definition_sheet.dart';
import '../widgets/kbbi_translation_field.dart';
import '../widgets/knowledge_toggles.dart';
import '../widgets/word_class_picker_sheet.dart';
import '../../data/providers/contribution_data_providers.dart';
import '../../../dictionary/presentation/providers/categories_provider.dart';
import '../../../../shared/state/form_draft_attachments.dart';
import '../../../../shared/state/local_form_draft_store.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../../shared/utils/form_draft_reset_sheet.dart';
import '../../../../shared/utils/message_dialog.dart';
import '../../../../shared/widgets/attachment_images_field.dart';
import '../../../../shared/widgets/kbbi_source_notice.dart';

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

/// State lokal satu blok makna (controller + flag Definisi/Padanan).
class _MeaningDraft {
  _MeaningDraft({String? initialPadanan})
    : defCtrl = TextEditingController(),
      trCtrl = TextEditingController(text: initialPadanan ?? '');

  final TextEditingController defCtrl;
  final TextEditingController trCtrl;
  String? wordClassId;
  bool wantDefinition = false;
  bool wantPadanan = false;
  String savedDefinition = '';
  String savedTranslation = '';
  KbbiMeaningSnapshot? kbbiSnapshot;

  /// Guard saat apply pick supaya listener tidak clear snapshot.
  bool applyingKbbiPick = false;

  bool get modePicked => wantDefinition || wantPadanan;

  void dispose() {
    defCtrl.dispose();
    trCtrl.dispose();
  }
}

class _ContributePageState extends ConsumerState<ContributePage>
    with LocalDraftKeeper<_ContributeDraft> {
  late final TextEditingController _lemmaCtrl;
  late final FocusNode _lemmaFocus;
  late final TextEditingController _pronunciationCtrl;
  late final TextEditingController _standardTranslationCtrl;
  late final List<_MeaningDraft> _meanings;

  /// false = mode standar (lemma + terjemahan). true = form lengkap.
  bool _advanced = false;
  String? _dialectId;
  bool _dialectSeeded = false;

  /// Id kelas kata `umum` setelah referensi termuat. Dipakai makna baru.
  String? _umumWordClassId;

  /// Definisi dan kelas kata dari pilihan KBBI. Kosong = entri tanpa definisi.
  String _standardDefinition = '';
  String? _standardWordClassId;
  KbbiMeaningSnapshot? _standardKbbiSnapshot;
  bool _applyingKbbiPick = false;

  /// API `word_type`: word | idiom | peribahasa | ungkapan. Default kata.
  String _wordType = 'word';

  /// Register & peringatan (`usage_labels`). Default kosong.
  final Set<String> _usageLabels = {};

  /// Kategori topik lemma (`category_ids`). Chip di atas detail kata.
  final Set<String> _categoryIds = {};

  ContributeRelationsDraft _relations = const ContributeRelationsDraft();
  List<ContributeImageSlot> _images = const [];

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
    _pronunciationCtrl.text,
    _standardTranslationCtrl.text,
    _advanced,
    _dialectId,
    _standardDefinition,
    _standardWordClassId,
    _wordType,
    _usageLabels.join(','),
    _categoryIds.join(','),
    _relations.variantsText,
    _relations.synonymsText,
    _relations.antonymsText,
    _relations.notesText,
    for (final m in _meanings)
      '${m.defCtrl.text}\u0001${m.trCtrl.text}\u0001${m.wordClassId}\u0001'
      '${m.wantDefinition}\u0001${m.wantPadanan}',
    for (final image in _images)
      '${image.id}|${image.localPath}|${image.uploaded?.url}',
  ].join('\u0001');

  @override
  _ContributeDraft captureDraft() => _ContributeDraft(
    lemma: _lemmaCtrl.text,
    pronunciation: _pronunciationCtrl.text,
    standardTranslation: _standardTranslationCtrl.text,
    advanced: _advanced,
    dialectId: _dialectId,
    standardDefinition: _standardDefinition,
    standardWordClassId: _standardWordClassId,
    wordType: _wordType,
    usageLabels: _usageLabels.toList(growable: false),
    categoryIds: _categoryIds.toList(growable: false),
    relations: _relations,
    images: draftAttachmentSlots(_images),
    meanings: [
      for (final m in _meanings)
        _ContributeMeaningDraft(
          definition: m.defCtrl.text,
          translation: m.trCtrl.text,
          wordClassId: m.wordClassId,
          wantDefinition: m.wantDefinition,
          wantPadanan: m.wantPadanan,
          savedDefinition: m.savedDefinition,
          savedTranslation: m.savedTranslation,
        ),
    ],
  );

  @override
  void restoreDraft(_ContributeDraft draft) {
    _lemmaCtrl.text = draft.lemma;
    _pronunciationCtrl.text = draft.pronunciation;
    _standardTranslationCtrl.text = draft.standardTranslation;
    _advanced = draft.advanced;
    _dialectId = draft.dialectId;
    _standardDefinition = draft.standardDefinition;
    _standardWordClassId = draft.standardWordClassId;
    _standardKbbiSnapshot = null;
    _wordType = draft.wordType;
    _usageLabels
      ..clear()
      ..addAll(draft.usageLabels);
    _categoryIds
      ..clear()
      ..addAll(draft.categoryIds);
    _relations = draft.relations;
    _images = draft.images;
    for (final m in _meanings) {
      unwatchDraftControllers([m.defCtrl, m.trCtrl]);
      m.dispose();
    }
    _meanings
      ..clear()
      ..addAll(
        draft.meanings.map((row) {
          final m = _MeaningDraft();
          m.defCtrl.text = row.definition;
          m.trCtrl.text = row.translation;
          m.wordClassId = row.wordClassId;
          m.wantDefinition = row.wantDefinition;
          m.wantPadanan = row.wantPadanan;
          m.savedDefinition = row.savedDefinition;
          m.savedTranslation = row.savedTranslation;
          m.defCtrl.addListener(_onFieldEdited);
          m.trCtrl.addListener(() => _onDraftTranslationEdited(m));
          return m;
        }),
      );
    if (_meanings.isEmpty) {
      final m = _MeaningDraft();
      m.wordClassId = _umumWordClassId;
      m.defCtrl.addListener(_onFieldEdited);
      m.trCtrl.addListener(() => _onDraftTranslationEdited(m));
      _meanings.add(m);
    }
    for (final m in _meanings) {
      watchDraftControllers([m.defCtrl, m.trCtrl]);
    }
  }

  @override
  void onLocalDraftRestored() {
    if (mounted) setState(() {});
  }

  @override
  Map<String, dynamic> encodeDraft(_ContributeDraft draft) => {
    'lemma': draft.lemma,
    'pronunciation': draft.pronunciation,
    'standardTranslation': draft.standardTranslation,
    'advanced': draft.advanced,
    'dialectId': draft.dialectId,
    'standardDefinition': draft.standardDefinition,
    'standardWordClassId': draft.standardWordClassId,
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
          'wantDefinition': m.wantDefinition,
          'wantPadanan': m.wantPadanan,
          'savedDefinition': m.savedDefinition,
          'savedTranslation': m.savedTranslation,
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
    final meanings = <_ContributeMeaningDraft>[];
    final meaningsRaw = map['meanings'];
    if (meaningsRaw is List) {
      for (final item in meaningsRaw) {
        if (item is! Map) continue;
        meanings.add(
          _ContributeMeaningDraft(
            definition: item['definition']?.toString() ?? '',
            translation: item['translation']?.toString() ?? '',
            wordClassId: item['wordClassId']?.toString(),
            wantDefinition: item['wantDefinition'] == true,
            wantPadanan: item['wantPadanan'] == true,
            savedDefinition: item['savedDefinition']?.toString() ?? '',
            savedTranslation: item['savedTranslation']?.toString() ?? '',
          ),
        );
      }
    }
    final usage = <String>[];
    final usageRaw = map['usageLabels'];
    if (usageRaw is List) {
      for (final item in usageRaw) {
        if (item is String && item.isNotEmpty) usage.add(item);
      }
    }
    final categories = <String>[];
    final catRaw = map['categoryIds'];
    if (catRaw is List) {
      for (final item in catRaw) {
        if (item is String && item.isNotEmpty) categories.add(item);
      }
    }
    return _ContributeDraft(
      lemma: map['lemma']?.toString() ?? '',
      pronunciation: map['pronunciation']?.toString() ?? '',
      standardTranslation: map['standardTranslation']?.toString() ?? '',
      advanced: map['advanced'] == true,
      dialectId: map['dialectId']?.toString(),
      standardDefinition: map['standardDefinition']?.toString() ?? '',
      standardWordClassId: map['standardWordClassId']?.toString(),
      wordType: map['wordType']?.toString() ?? 'word',
      usageLabels: usage,
      categoryIds: categories,
      relations: relations,
      images: decodeAttachmentSlotsFromDraft(map['images']),
      meanings: meanings,
    );
  }

  @override
  void initState() {
    super.initState();
    final isTranslationMiss = widget.initialSearchIn == 'translation';
    final spell = widget.spellCorrection;
    // Koreksi ejaan: field utama kosong (user isi yang benar); typo di banner.
    _lemmaCtrl = TextEditingController(
      text: spell
          ? ''
          : (isTranslationMiss ? '' : (widget.initialLemma ?? '')),
    );
    _lemmaFocus = FocusNode();
    _pronunciationCtrl = TextEditingController();
    _standardTranslationCtrl = TextEditingController(
      text: spell
          ? ''
          : (isTranslationMiss ? (widget.initialLemma ?? '') : ''),
    );
    _meanings = [
      _MeaningDraft(
        initialPadanan: spell
            ? null
            : (isTranslationMiss ? (widget.initialLemma ?? '') : null),
      ),
    ];
    watchDraftControllers([
      _lemmaCtrl,
      _pronunciationCtrl,
      _standardTranslationCtrl,
      for (final m in _meanings) ...[m.defCtrl, m.trCtrl],
    ]);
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
      _lemmaCtrl.addListener(_onFieldEdited);
      // Issue #170: cek ketersediaan lemma (indikator, non-blocking).
      _lemmaCtrl.addListener(() => _onLemmaChanged(_lemmaCtrl.text));
      _onLemmaChanged(_lemmaCtrl.text);
      _pronunciationCtrl.addListener(_onFieldEdited);
      _standardTranslationCtrl.addListener(_onStandardTranslationEdited);
      for (final m in _meanings) {
        m.defCtrl.addListener(_onFieldEdited);
        m.trCtrl.addListener(() => _onDraftTranslationEdited(m));
      }
    });
  }

  void _onFieldEdited() {
    ref.read(submitWordProvider.notifier).clearFieldErrors();
  }

  void _onLemmaChanged(String text) {
    ref.read(lemmaCheckProvider.notifier).onLemmaChanged(text);
  }

  void _onStandardTranslationEdited() {
    _onFieldEdited();
    if (_applyingKbbiPick) return;
    final snap = _standardKbbiSnapshot;
    if (snap == null) return;
    final text = _standardTranslationCtrl.text.trim();
    // Kosongkan padanan: biarkan definisi/kelas (kbbi_edited).
    if (text.isEmpty) {
      setState(() {});
      return;
    }
    // Padanan diganti ke teks lain → definisi KBBI tidak lagi dipercaya.
    if (text != snap.padanan.trim()) {
      setState(() {
        _standardDefinition = '';
        _standardWordClassId = null;
      });
    }
  }

  void _onDraftTranslationEdited(_MeaningDraft draft) {
    _onFieldEdited();
    if (draft.applyingKbbiPick) return;
    final snap = draft.kbbiSnapshot;
    if (snap == null) return;
    final text = draft.trCtrl.text.trim();
    if (text.isEmpty) {
      setState(() {});
      return;
    }
    if (text != snap.padanan.trim()) {
      setState(() {
        draft.defCtrl.text = '';
        draft.wordClassId = null;
      });
    }
  }

  MeaningSource _resolveStandardMeaningSource() {
    final source = resolveMeaningSource(
      snapshot: _standardKbbiSnapshot,
      padanan: _standardTranslationCtrl.text,
      definition: _standardDefinition,
      wordClassId: _standardWordClassId,
    );
    if (source == MeaningSource.manual && _standardKbbiSnapshot != null) {
      _standardKbbiSnapshot = null;
    }
    return source;
  }

  MeaningSource _resolveDraftMeaningSource(_MeaningDraft draft) {
    final source = resolveMeaningSource(
      snapshot: draft.kbbiSnapshot,
      padanan: draft.wantPadanan ? draft.trCtrl.text : '',
      definition: draft.wantDefinition ? draft.defCtrl.text : '',
      wordClassId: draft.wordClassId,
    );
    if (source == MeaningSource.manual && draft.kbbiSnapshot != null) {
      draft.kbbiSnapshot = null;
    }
    return source;
  }

  Future<void> _pastePronunciation() async {
    final l10n = AppLocalizations.of(context);
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim() ?? '';
    if (text.isEmpty) {
      if (!mounted) return;
      showFToast(
        context: context,
        title: Text(l10n.dictPronunciationClipboardEmpty),
      );
      return;
    }
    final raw = pronunciationRaw(text);
    _onFieldEdited();
    _pronunciationCtrl
      ..text = raw
      ..selection = TextSelection.collapsed(offset: raw.length);
  }

  @override
  void dispose() {
    disposeLocalDraftBindings();
    _lemmaCtrl.dispose();
    _lemmaFocus.dispose();
    _pronunciationCtrl.dispose();
    _standardTranslationCtrl.dispose();
    for (final m in _meanings) {
      m.dispose();
    }
    super.dispose();
  }

  List<String> _parseCsv(String raw) => raw
      .split(',')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList(growable: false);

  List<SubmitWordRelation> _buildRelatedWords() {
    final out = <SubmitWordRelation>[];
    for (final lemma in _parseCsv(_relations.synonymsText)) {
      out.add(SubmitWordRelation(relationType: 'synonym', lemma: lemma));
    }
    for (final lemma in _parseCsv(_relations.antonymsText)) {
      out.add(SubmitWordRelation(relationType: 'antonym', lemma: lemma));
    }
    return out;
  }

  void _addMeaning() {
    if (_meanings.length >= SubmitAnonWordUseCase.maxMeanings) return;
    _onFieldEdited();
    setState(() {
      final draft = _MeaningDraft();
      draft.wordClassId = _umumWordClassId;
      draft.defCtrl.addListener(_onFieldEdited);
      draft.trCtrl.addListener(() => _onDraftTranslationEdited(draft));
      watchDraftControllers([draft.defCtrl, draft.trCtrl]);
      _meanings.add(draft);
    });
    noteDraftChanged();
  }

  void _removeMeaning(int index) {
    if (_meanings.length <= 1) return;
    _onFieldEdited();
    setState(() {
      final removed = _meanings.removeAt(index);
      unwatchDraftControllers([removed.defCtrl, removed.trCtrl]);
      removed.dispose();
    });
    noteDraftChanged();
  }

  /// Form kosong di halaman yang sama setelah "Tambah lagi".
  void _resetFormForAnother() {
    for (final m in _meanings) {
      unwatchDraftControllers([m.defCtrl, m.trCtrl]);
      m.dispose();
    }
    _meanings.clear();
    final draft = _MeaningDraft();
    draft.wordClassId = _umumWordClassId;
    draft.defCtrl.addListener(_onFieldEdited);
    draft.trCtrl.addListener(() => _onDraftTranslationEdited(draft));
    watchDraftControllers([draft.defCtrl, draft.trCtrl]);
    _meanings.add(draft);

    _lemmaCtrl.clear();
    _pronunciationCtrl.clear();
    _standardTranslationCtrl.clear();
    setState(() {
      _advanced = false;
      _standardDefinition = '';
      _standardWordClassId = null;
      _standardKbbiSnapshot = null;
      _applyingKbbiPick = false;
      _wordType = 'word';
      _usageLabels.clear();
      _categoryIds.clear();
      _relations = const ContributeRelationsDraft();
      _images = const [];
    });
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
    for (final m in _meanings) {
      unwatchDraftControllers([m.defCtrl, m.trCtrl]);
      m.dispose();
    }
    _meanings.clear();
    final draft = _MeaningDraft();
    draft.wordClassId = _umumWordClassId;
    draft.defCtrl.addListener(_onFieldEdited);
    draft.trCtrl.addListener(() => _onDraftTranslationEdited(draft));
    watchDraftControllers([draft.defCtrl, draft.trCtrl]);
    _meanings.add(draft);
    _lemmaCtrl.clear();
    _pronunciationCtrl.clear();
    _standardTranslationCtrl.clear();
    _advanced = false;
    _standardDefinition = '';
    _standardWordClassId = null;
    _standardKbbiSnapshot = null;
    _applyingKbbiPick = false;
    _wordType = 'word';
    _usageLabels.clear();
    _categoryIds.clear();
    _relations = const ContributeRelationsDraft();
    _images = const [];
    await abandonLocalDraft();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final languagesAsync = ref.watch(_referenceLanguagesProvider);
    final wordClassesAsync = ref.watch(_referenceWordClassesProvider);
    final sambasLanguageId = languagesAsync.value
        ?.where((e) => e.code.toUpperCase() == 'SBS')
        .firstOrNull
        ?.id;
    final dialectsAsync = sambasLanguageId == null
        ? const AsyncValue<List<_OptionItem>>.data([])
        : ref.watch(_referenceDialectsProvider(sambasLanguageId));

    // Auto-select dialek is_default (umum) sekali; user tetap bisa ganti.
    final dialectItems = dialectsAsync.value;
    if (!_dialectSeeded &&
        _dialectId == null &&
        dialectItems != null &&
        dialectItems.isNotEmpty) {
      final def =
          dialectItems.where((e) => e.isDefault).firstOrNull ??
          dialectItems.where((e) => e.code.toLowerCase() == 'umum').firstOrNull;
      if (def != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || _dialectSeeded || _dialectId != null) return;
          setState(() {
            _dialectId = def.id;
            _dialectSeeded = true;
          });
        });
      } else {
        _dialectSeeded = true;
      }
    }

    // Isi kelas kata `umum` pada makna yang belum dipilih user.
    final wordClassItems = wordClassesAsync.value;
    final umum = wordClassItems
        ?.where((e) => e.code.toLowerCase() == 'umum')
        .firstOrNull;
    if (umum != null &&
        _meanings.any((m) => m.wordClassId == null || m.wordClassId!.isEmpty)) {
      final umumId = umum.id;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        var changed = _umumWordClassId != umumId;
        for (final m in _meanings) {
          if (m.wordClassId == null || m.wordClassId!.isEmpty) {
            m.wordClassId = umumId;
            changed = true;
          }
        }
        if (!changed) return;
        setState(() => _umumWordClassId = umumId);
      });
    } else if (umum != null && _umumWordClassId != umum.id) {
      final umumId = umum.id;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _umumWordClassId == umumId) return;
        setState(() => _umumWordClassId = umumId);
      });
    }

    final state = ref.watch(submitWordProvider);
    final notifier = ref.read(submitWordProvider.notifier);
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final isAuth = ref.watch(authStatusProvider).value?.isAuth ?? false;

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
          if (!showSpellBanner) ...[
            const Gap(16),
            FTileGroup(
              children: [
                FTile(
                  prefix: Icon(
                    FLucideIcons.listPlus,
                    color: theme.colors.primary,
                  ),
                  title: Text(l10n.contributeBulkTitle),
                  subtitle: Text(l10n.contributeBulkSubtitle),
                  suffix: const Icon(FLucideIcons.chevronRight),
                  onPress: () {
                    final params = Uri(
                      queryParameters: {
                        if ((widget.initialLemma ?? '').trim().isNotEmpty)
                          'lemma': widget.initialLemma!.trim(),
                        if (widget.initialSearchIn != null)
                          'search_in': widget.initialSearchIn!,
                        if (widget.initialSearchMissId != null)
                          'miss_id': widget.initialSearchMissId!,
                        if (widget.spellCorrection) 'correction': '1',
                        if (widget.contributeFrom != null)
                          'from': widget.contributeFrom!,
                      },
                    ).query;
                    context.push(
                      params.isEmpty
                          ? '/contribute/bulk'
                          : '/contribute/bulk?$params',
                    );
                  },
                ),
              ],
            ),
          ],
          const Gap(16),
          _FieldCaption(l10n.contributeHowToFill),
          _ContributeModeChips(
            advanced: _advanced,
            onChanged: (advanced) {
              _onFieldEdited();
              // Unfocus sebelum swap: matikan composing-rect callback
              // EditableText (assert "attached: is not true").
              FocusManager.instance.primaryFocus?.unfocus();
              // ponytail: tunda swap 1 tick event loop - frame berjalan
              // selesai normal dulu, swap kejadian di frame berikutnya.
              // Swap sinkron di frame yang sama meninggalkan SemanticsNode
              // basi ber-rect terbalik dari suffix "Ambil dari KBBI"
              // (MergeSemantics FTextField forui 0.22, duobaseio/forui#1160;
              // naikkan forui 0.26+ kalau SDK >= 3.47).
              Future<void>.delayed(Duration.zero, () {
                if (!mounted || advanced == _advanced) return;
                setState(() {
                  final turningOn = advanced && !_advanced;
                  _advanced = advanced;
                  if (!turningOn) return;
                  final text = _standardTranslationCtrl.text.trim();
                  final first = _meanings.first;
                  if (first.modePicked) return;
                  if (text.isNotEmpty) {
                    first.wantPadanan = true;
                    first.trCtrl.text = text;
                  }
                  final definition = _standardDefinition.trim();
                  if (definition.isNotEmpty) {
                    first.wantDefinition = true;
                    first.defCtrl.text = definition;
                  }
                  if (_standardWordClassId != null) {
                    first.wordClassId = _standardWordClassId;
                  }
                });
                noteDraftChanged();
              });
            },
          ),
          if (!_advanced)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                l10n.contributeMultiClassHint,
                style: theme.typography.body.sm.copyWith(
                  color: theme.colors.mutedForeground,
                ),
              ),
            ),
          const Gap(16),

          FTextField(
            control: FTextFieldControl.managed(controller: _lemmaCtrl),
            focusNode: _lemmaFocus,
            label: Text(l10n.contributeLemmaLabel),
            hint: l10n.contributeLemmaHint,
            textInputAction: TextInputAction.next,
          ),
          _inlineError(notifier.errorFor('lemma')),
          // Issue #170: indikator ketersediaan lemma - non-blocking.
          const _LemmaCheckIndicator(),

          // Mode sederhana: tanpa pelafalan. Mode lengkap: tetap ada (opsional).
          if (_advanced) ...[
            const Gap(16),
            _FieldCaption(
              l10n.contributePronunciationLabel,
              info: l10n.contributePronunciationHint,
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: FButton(
                variant: FButtonVariant.outline,
                onPress: _pastePronunciation,
                prefix: const Icon(FLucideIcons.clipboardPaste, size: 14),
                child: Text(l10n.dictAddPronunciationPaste),
              ),
            ),
            const Gap(8),
            FTextField(
              control: FTextFieldControl.managed(controller: _pronunciationCtrl),
              hint: l10n.contributePronunciationFieldHint,
              textInputAction: TextInputAction.next,
              style: .delta(
                contentTextStyle: .delta([
                  .all(
                    .delta(
                      fontFamily: GoogleFonts.charisSil().fontFamily,
                      fontSize: theme.typography.body.md.fontSize,
                      height: 1.3,
                    ),
                  ),
                ]),
              ),
            ),
            _inlineError(notifier.errorFor('pronunciation')),
            _inlineError(notifier.errorFor('pronunciation.value')),
          ],

          if (!_advanced) ...[
            const Gap(16),
            KbbiTranslationField(
              controller: _standardTranslationCtrl,
              onOpenKbbi: _openStandardKbbiSheet,
              label: Text(l10n.contributeTranslationLabel),
              hint: l10n.contributeTranslationHint,
              description: Text(l10n.contributeKbbiHint),
              textInputAction: TextInputAction.done,
            ),
            _inlineError(notifier.errorForMeaning(0, 'translation_texts')),
            _inlineError(notifier.errorForMeaning(0, 'definition')),
            const Gap(8),
            const KbbiSourceNotice(),
            if (_standardDefinition.trim().isNotEmpty) ...[
              const Gap(16),
              _FieldCaption(
                l10n.contributeDefinitionLabel,
                info: l10n.contributeDefinitionHint,
              ),
              Text(
                _standardDefinition.trim(),
                style: theme.typography.body.sm.copyWith(height: 1.4),
              ),
            ],
            const Gap(16),
            _FieldCaption(
              l10n.contributeKindLabel,
              info: l10n.contributeKindHint,
            ),
            _WordTypeChips(
              value: _wordType,
              onChanged: (v) {
                _onFieldEdited();
                setState(() {
                  _wordType = v;
                  noteDraftChanged();
                });
              },
            ),
            const Gap(16),
            _FieldCaption(
              l10n.contributeRegisterLabel,
              info: l10n.contributeRegisterHint,
            ),
            UsageLabelChips(
              options: kRegisterUsageLabels,
              selected: _usageLabels,
              onToggle: _toggleUsageLabel,
            ),
            const Gap(16),
            _FieldCaption(
              l10n.contributeWarningLabel,
              info: l10n.contributeWarningHint,
            ),
            UsageLabelChips(
              options: kWarningUsageLabels,
              selected: _usageLabels,
              onToggle: _toggleUsageLabel,
            ),
            _inlineError(notifier.errorFor('usage_labels')),
            const Gap(16),
            _FieldCaption(
              l10n.contributeCategoryLabel,
              info: l10n.contributeCategoryHint,
            ),
            _categorySelectField(l10n),
            _inlineError(notifier.errorFor('category_ids')),
          ] else ...[
            const Gap(16),
            _FieldCaption(l10n.contributeKindLabel),
            _WordTypeChips(
              value: _wordType,
              onChanged: (v) {
                _onFieldEdited();
                setState(() {
                  _wordType = v;
                  noteDraftChanged();
                });
              },
            ),
            _inlineError(notifier.errorFor('word_type')),
            const Gap(16),
            _FieldCaption(
              l10n.contributeRegisterLabel,
              info: l10n.contributeRegisterHint,
            ),
            UsageLabelChips(
              options: kRegisterUsageLabels,
              selected: _usageLabels,
              onToggle: _toggleUsageLabel,
            ),
            const Gap(16),
            _FieldCaption(
              l10n.contributeWarningLabel,
              info: l10n.contributeWarningHint,
            ),
            UsageLabelChips(
              options: kWarningUsageLabels,
              selected: _usageLabels,
              onToggle: _toggleUsageLabel,
            ),
            _inlineError(notifier.errorFor('usage_labels')),
            const Gap(16),
            _FieldCaption(
              l10n.contributeCategoryLabel,
              info: l10n.contributeCategoryHint,
            ),
            _categorySelectField(l10n),
            _inlineError(notifier.errorFor('category_ids')),
            const Gap(16),
            _FieldCaption(l10n.contributeDialectLabel),
            if (sambasLanguageId == null)
              const _SelectFieldSkeleton()
            else
              dialectsAsync.when(
                loading: () => const _SelectFieldSkeleton(),
                error: (e, _) => _BuildReferenceError(
                  message: l10n.contributeDialectLoadFailed,
                  onRetry: () => ref.invalidate(
                    _referenceDialectsProvider(sambasLanguageId),
                  ),
                ),
                data: (items) {
                  final selected = _dialectId == null
                      ? null
                      : items.where((e) => e.id == _dialectId).firstOrNull;
                  return _SelectField(
                    selectedLabel: selected?.name,
                    hint: items.isEmpty ? '-' : l10n.contributeDialectPick,
                    onTap: items.isEmpty
                        ? null
                        : () => _openDialectSheet(items),
                  );
                },
              ),
            _inlineError(notifier.errorFor('dialect_id')),
            _inlineError(notifier.errorFor('language_id')),
            const Gap(16),
            _FieldCaption(
              l10n.contributeMeaningLabel,
              info: l10n.contributeMeaningGuide,
            ),
            for (var i = 0; i < _meanings.length; i++) ...[
              _MeaningBlock(
                index: i,
                draft: _meanings[i],
                canRemove: _meanings.length > 1,
                isTranslationMiss: widget.initialSearchIn == 'translation',
                wordClassesAsync: wordClassesAsync,
                onRetryWordClasses: () =>
                    ref.invalidate(_referenceWordClassesProvider),
                onRemove: () => _removeMeaning(i),
                onWantDefinition: (v) => _setWantDefinition(i, v),
                onWantPadanan: (v) => _setWantPadanan(i, v),
                onPickWordClass: (items) => _openWordClassSheet(i, items),
                onOpenKbbi: () => _openKbbiSheet(i),
                definitionError: notifier.errorForMeaning(i, 'definition'),
                padananError: notifier.errorForMeaning(i, 'translation_texts'),
                wordClassError: notifier.errorForMeaning(i, 'word_class_id'),
              ),
              if (i < _meanings.length - 1) const Gap(12),
            ],
            const Gap(8),
            if (_meanings.length < SubmitAnonWordUseCase.maxMeanings)
              FButton(
                variant: FButtonVariant.outline,
                onPress: _addMeaning,
                prefix: Icon(FLucideIcons.plus, size: 16),
                child: Text(l10n.contributeAddMeaning),
              )
            else
              Text(
                l10n.contributeMaxMeanings(SubmitAnonWordUseCase.maxMeanings),
                style: theme.typography.body.sm.copyWith(
                  color: theme.colors.mutedForeground,
                ),
              ),
            const Gap(16),
            _FieldCaption(
              l10n.contributeCompletenessLabel,
              info: l10n.contributeCompletenessHint,
            ),
            _SelectField(
              selectedLabel: _relations.isEmpty
                  ? null
                  : _relations.summaryLabelOf(l10n),
              hint: l10n.contributeCompletenessHintField,
              onTap: _openRelationsSheet,
            ),
            const Gap(16),
            _FieldCaption(
              l10n.contributeImagesLabel,
              info: l10n.contributeImagesHint,
            ),
            ContributeImagesField(
              enabled: true,
              allowLocalPick: isAuth,
              images: _images,
              onChanged: (next) {
                setState(() => _images = next);
                noteDraftChanged();
              },
            ),
          ],
        ],
      ),
    );
  }

  void _setWantDefinition(int index, bool next) {
    final draft = _meanings[index];
    if (next == draft.wantDefinition) return;
    _onFieldEdited();
    setState(() {
      if (draft.wantDefinition && !next) {
        draft.savedDefinition = draft.defCtrl.text;
        draft.defCtrl.text = '-';
      } else if (!draft.wantDefinition && next) {
        draft.defCtrl.text = draft.savedDefinition == '-'
            ? ''
            : draft.savedDefinition;
      }
      draft.wantDefinition = next;
      if (!draft.wantDefinition &&
          (draft.defCtrl.text.trim().isEmpty ||
              draft.defCtrl.text.trim() == '-')) {
        draft.defCtrl.text = '-';
      } else if (draft.wantDefinition && draft.defCtrl.text.trim() == '-') {
        draft.defCtrl.text = '';
      }
    });
  }

  void _setWantPadanan(int index, bool next) {
    final draft = _meanings[index];
    if (next == draft.wantPadanan) return;
    _onFieldEdited();
    setState(() {
      if (draft.wantPadanan && !next) {
        draft.savedTranslation = draft.trCtrl.text;
        draft.trCtrl.text = '';
      } else if (!draft.wantPadanan && next) {
        draft.trCtrl.text = draft.savedTranslation;
      }
      draft.wantPadanan = next;
    });
  }

  void _toggleUsageLabel(String code) {
    _onFieldEdited();
    final selected = _usageLabels.contains(code);
    if (!selected) {
      final next = {..._usageLabels, code};
      if (hasConflictingUsageLabels(next)) {
        showFToast(
          context: context,
          title: Text(AppLocalizations.of(context).contributeRegisterConflict),
        );
        return;
      }
      setState(() => _usageLabels.add(code));
      noteDraftChanged();
      return;
    }
    setState(() => _usageLabels.remove(code));
    noteDraftChanged();
  }

  Widget _categorySelectField(AppLocalizations l10n) {
    final categoriesAsync = ref.watch(categoriesProvider);
    return categoriesAsync.when(
      loading: () => const _SelectFieldSkeleton(),
      error: (_, _) => _BuildReferenceError(
        message: l10n.contributeCategoryLoadFailed,
        onRetry: () => ref.invalidate(categoriesProvider),
      ),
      data: (items) {
        final selectedNames = [
          for (final c in items)
            if (_categoryIds.contains(c.id)) c.name,
        ];
        return _SelectField(
          selectedLabel: selectedNames.isEmpty
              ? null
              : selectedNames.join(', '),
          hint: items.isEmpty ? '-' : l10n.contributeCategoryPick,
          onTap: items.isEmpty
              ? null
              : () => _openCategorySheet(items),
        );
      },
    );
  }

  Future<void> _openCategorySheet(List<WordCategory> items) async {
    final picked = await showCategoryMultiPickerSheet(
      context,
      items: categoryPickItemsFrom(items),
      selectedIds: _categoryIds,
    );
    if (!mounted || picked == null) return;
    _onFieldEdited();
    setState(() {
      _categoryIds
        ..clear()
        ..addAll(picked);
    });
    noteDraftChanged();
  }

  Future<void> _openDialectSheet(List<_OptionItem> items) async {
    final picked = await showDialectPickerSheet(
      context,
      items: [
        for (final e in items)
          DialectPickItem(id: e.id, name: e.name, isDefault: e.isDefault),
      ],
      selectedId: _dialectId,
    );
    if (!mounted || picked == null) return;
    _onFieldEdited();
    setState(() {
      _dialectId = picked.id;
      _dialectSeeded = true;
    });
    noteDraftChanged();
  }

  Future<void> _openWordClassSheet(int index, List<_OptionItem> items) async {
    final draft = _meanings[index];
    final picked = await showWordClassPickerSheet(
      context,
      items: [
        for (final e in items)
          WordClassPickItem(id: e.id, name: e.name, alias: e.alias),
      ],
      selectedId: draft.wordClassId,
    );
    if (!mounted || picked == null) return;
    _onFieldEdited();
    setState(() => draft.wordClassId = picked.id);
    noteDraftChanged();
  }

  Future<void> _openRelationsSheet() async {
    final result = await showContributeRelationsSheet(
      context,
      initial: _relations,
      lemma: _lemmaCtrl.text,
    );
    if (!mounted || result == null) return;
    _onFieldEdited();
    setState(() => _relations = result);
    noteDraftChanged();
  }

  Future<void> _openStandardKbbiSheet() async {
    final dio = ref.read(dioProvider);
    final picked = await showKbbiDefinitionSheet(
      context,
      dio: dio,
      initialLemma: _standardTranslationCtrl.text.trim(),
    );
    if (!mounted || picked == null) return;

    final classes =
        ref.read(_referenceWordClassesProvider).value ?? const <_OptionItem>[];
    final matched = _matchWordClassId(
      classes,
      picked.wordClassCode,
      picked.wordClassLabel,
    );

    _onFieldEdited();
    setState(() {
      _applyingKbbiPick = true;
      final lemmaId = picked.lemma.trim();
      final definition = picked.definition.trim();
      if (lemmaId.isNotEmpty) {
        _standardTranslationCtrl.text = lemmaId;
      }
      _standardDefinition = definition;
      if (matched != null) _standardWordClassId = matched;
      _standardKbbiSnapshot = KbbiMeaningSnapshot(
        padanan: lemmaId,
        definition: definition,
        wordClassId: matched,
      );
      _applyingKbbiPick = false;
    });

    final l10n = AppLocalizations.of(context);
    final parts = <String>[l10n.historyFieldTranslation];
    if (_standardDefinition.isNotEmpty) parts.add('definisi');
    if (matched != null) parts.add('kelas kata');
    showFToast(
      context: context,
      title: Text(l10n.contributeKbbiFilled(parts.join(', '))),
    );
  }

  Future<void> _openKbbiSheet(int index) async {
    // Lookup KBBI publik - tamu tidak perlu login.
    final draft = _meanings[index];
    final dio = ref.read(dioProvider);
    final picked = await showKbbiDefinitionSheet(
      context,
      dio: dio,
      initialLemma: draft.trCtrl.text.trim(),
    );
    if (!mounted || picked == null) return;

    final classes =
        ref.read(_referenceWordClassesProvider).value ?? const <_OptionItem>[];
    final matched = _matchWordClassId(
      classes,
      picked.wordClassCode,
      picked.wordClassLabel,
    );

    _onFieldEdited();
    setState(() {
      draft.applyingKbbiPick = true;
      draft.wantDefinition = true;
      draft.wantPadanan = true;
      draft.defCtrl.text = picked.definition;
      // Lemma KBBI = padanan Indonesia
      final lemmaId = picked.lemma.trim();
      if (lemmaId.isNotEmpty) {
        draft.trCtrl.text = lemmaId;
      }
      if (matched != null) {
        draft.wordClassId = matched;
      }
      draft.kbbiSnapshot = KbbiMeaningSnapshot(
        padanan: lemmaId,
        definition: picked.definition.trim(),
        wordClassId: matched,
      );
      draft.applyingKbbiPick = false;
    });

    final l10n = AppLocalizations.of(context);
    final parts = <String>[l10n.contributeDefinitionLabel];
    if (matched != null) parts.add(l10n.suggestWordClassLabelShort);
    if (picked.lemma.trim().isNotEmpty) parts.add(l10n.historyFieldTranslation);
    showFToast(
      context: context,
      title: Text(l10n.contributeKbbiFilled(parts.join(', '))),
    );
  }

  Future<void> _submitForm() async {
    if (!_advanced) {
      if (_standardTranslationCtrl.text.trim().isEmpty) {
        showFToast(
          context: context,
          title: Text(
            AppLocalizations.of(context).contributeTranslationMissingTitle,
          ),
        );
        return;
      }
    } else {
      if (hasConflictingUsageLabels(_usageLabels)) {
        showFToast(
          context: context,
          title: Text(AppLocalizations.of(context).contributeRegisterConflict),
        );
        return;
      }
      final incomplete = _meanings.indexWhere((m) => !m.modePicked);
      if (incomplete >= 0) {
        showFToast(
          context: context,
          title: Text(
            AppLocalizations.of(
              context,
            ).contributeMeaningIncomplete(incomplete + 1),
          ),
        );
        return;
      }
      if (_images.any((e) => e.uploading)) {
        showFToast(
          context: context,
          title: Text(AppLocalizations.of(context).contributeWaitUpload),
        );
        return;
      }
      if (_images.any((e) => e.error)) {
        showFToast(
          context: context,
          title: Text(AppLocalizations.of(context).contributeRemoveFailedImage),
          variant: FToastVariant.destructive,
        );
        return;
      }
    }
    final notifier = ref.read(submitWordProvider.notifier);
    final languages =
        ref.read(_referenceLanguagesProvider).value ?? const <_OptionItem>[];
    final languageId =
        languages.where((e) => e.code.toUpperCase() == 'SBS').firstOrNull?.id ??
        '';
    final translationLanguageId =
        languages.where((e) => e.code.toUpperCase() == 'IDN').firstOrNull?.id ??
        '';
    // Mode Dasar juga kirim dialek umum bila sudah termuat. Jangan kirim
    // `dialect_id: null` - Zod `.optional()` menolak null (bukan omit).
    var dialectId = _dialectId;
    if ((dialectId == null || dialectId.isEmpty) && languageId.isNotEmpty) {
      final dialectItems = ref
          .read(_referenceDialectsProvider(languageId))
          .value;
      dialectId =
          dialectItems?.where((e) => e.isDefault).firstOrNull?.id ??
          dialectItems
              ?.where((e) => e.code.toLowerCase() == 'umum')
              .firstOrNull
              ?.id;
    }
    final notes = _relations.notesText.trim();
    final typedTypo = (widget.initialLemma ?? '').trim();
    final spellLemma = widget.spellCorrection &&
        widget.initialSearchIn != 'translation' &&
        typedTypo.isNotEmpty;
    final spellTranslation = widget.spellCorrection &&
        widget.initialSearchIn == 'translation' &&
        typedTypo.isNotEmpty;

    List<String> translationTextsFor(List<String> primary) {
      if (!spellTranslation) return primary;
      final out = <String>[...primary.where((t) => t.trim().isNotEmpty)];
      if (!out.any((t) => t.trim().toLowerCase() == typedTypo.toLowerCase())) {
        out.add(typedTypo);
      }
      return out;
    }

    final meanings = _advanced
        ? [
            for (final m in _meanings)
              SubmitAnonWordMeaningParams(
                wordClassId: m.wordClassId ?? '',
                definition: m.wantDefinition ? m.defCtrl.text : '-',
                isHaveDefinition: m.wantDefinition,
                isHaveTranslation: m.wantPadanan || spellTranslation,
                meaningSource: _resolveDraftMeaningSource(m).apiValue,
                translationTexts: translationTextsFor(
                  m.wantPadanan ? [m.trCtrl.text] : const [],
                ),
              ),
          ]
        : [
            SubmitAnonWordMeaningParams(
              wordClassId: _standardWordClassId ?? _umumWordClassId ?? '',
              definition: _standardDefinition.trim().isEmpty
                  ? '-'
                  : _standardDefinition.trim(),
              isHaveDefinition: _standardDefinition.trim().isNotEmpty,
              isHaveTranslation: true,
              meaningSource: _resolveStandardMeaningSource().apiValue,
              translationTexts: translationTextsFor([
                _standardTranslationCtrl.text,
              ]),
            ),
          ];

    final variants = <String>[
      if (_advanced) ..._parseCsv(_relations.variantsText),
      if (spellLemma) typedTypo,
    ];
    // Dedup case-insensitive, jaga urutan.
    final seen = <String>{};
    final spellingVariants = <String>[];
    for (final v in variants) {
      final key = v.trim().toLowerCase();
      if (key.isEmpty || seen.contains(key)) continue;
      seen.add(key);
      spellingVariants.add(v.trim());
    }

    await notifier.submit(
      lemma: _lemmaCtrl.text,
      languageId: languageId,
      meanings: meanings,
      dialectId: dialectId,
      wordType: _advanced ? _wordType : 'word',
      categoryIds: _categoryIds.toList(growable: false),
      usageLabels: _usageLabels.toList(growable: false),
      notes: _advanced && notes.isNotEmpty ? notes : null,
      spellingVariants: spellingVariants,
      relatedWords: _advanced ? _buildRelatedWords() : const [],
      translationLanguageId: translationLanguageId,
      images: _advanced ? readySubmitImages(_images) : const [],
      pronunciationValue: _advanced ? _pronunciationCtrl.text : null,
      searchMissId: widget.initialSearchMissId,
    );
  }

  Widget _inlineError(String? message) {
    if (message == null || message.isEmpty) return const SizedBox.shrink();
    final theme = context.theme;
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        message,
        style: theme.typography.body.sm.copyWith(color: theme.colors.error),
      ),
    );
  }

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
    final isAuth = ref.read(authStatusProvider).value?.isAuth ?? false;
    final successText = isAuth
        ? (lemma.isNotEmpty
              ? l10n.contributeSentPublishedBody(lemma)
              : l10n.contributeSentPublishedNoLemma)
        : l10n.contributeSentGuest;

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
          onPress: () => Navigator.of(dialogContext).pop(
            fromBeranda ? 'home' : 'close',
          ),
          child: Text(
            fromBeranda ? l10n.contributeGoHome : l10n.commonClose,
          ),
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

class _ContributeMeaningDraft {
  const _ContributeMeaningDraft({
    required this.definition,
    required this.translation,
    required this.wordClassId,
    required this.wantDefinition,
    required this.wantPadanan,
    required this.savedDefinition,
    required this.savedTranslation,
  });

  final String definition;
  final String translation;
  final String? wordClassId;
  final bool wantDefinition;
  final bool wantPadanan;
  final String savedDefinition;
  final String savedTranslation;
}

class _ContributeDraft {
  const _ContributeDraft({
    required this.lemma,
    required this.pronunciation,
    required this.standardTranslation,
    required this.advanced,
    required this.dialectId,
    required this.standardDefinition,
    required this.standardWordClassId,
    required this.wordType,
    required this.usageLabels,
    required this.categoryIds,
    required this.relations,
    required this.images,
    required this.meanings,
  });

  final String lemma;
  final String pronunciation;
  final String standardTranslation;
  final bool advanced;
  final String? dialectId;
  final String standardDefinition;
  final String? standardWordClassId;
  final String wordType;
  final List<String> usageLabels;
  final List<String> categoryIds;
  final ContributeRelationsDraft relations;
  final List<AttachmentImageSlot> images;
  final List<_ContributeMeaningDraft> meanings;

  bool get hasContent {
    if (lemma.trim().isNotEmpty ||
        pronunciation.trim().isNotEmpty ||
        standardTranslation.trim().isNotEmpty ||
        standardDefinition.trim().isNotEmpty ||
        advanced ||
        (dialectId != null && dialectId!.isNotEmpty) ||
        wordType != 'word' ||
        usageLabels.isNotEmpty ||
        categoryIds.isNotEmpty ||
        !relations.isEmpty ||
        images.isNotEmpty) {
      return true;
    }
    for (final m in meanings) {
      if (m.definition.trim().isNotEmpty ||
          m.translation.trim().isNotEmpty ||
          m.wantDefinition ||
          m.wantPadanan ||
          (m.wordClassId != null && m.wordClassId!.isNotEmpty)) {
        return true;
      }
    }
    return meanings.length > 1;
  }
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

class _MeaningBlock extends StatelessWidget {
  const _MeaningBlock({
    required this.index,
    required this.draft,
    required this.canRemove,
    required this.isTranslationMiss,
    required this.wordClassesAsync,
    required this.onRetryWordClasses,
    required this.onRemove,
    required this.onWantDefinition,
    required this.onWantPadanan,
    required this.onPickWordClass,
    required this.onOpenKbbi,
    required this.definitionError,
    required this.padananError,
    required this.wordClassError,
  });

  final int index;
  final _MeaningDraft draft;
  final bool canRemove;
  final bool isTranslationMiss;
  final AsyncValue<List<_OptionItem>> wordClassesAsync;
  final VoidCallback onRetryWordClasses;
  final VoidCallback onRemove;
  final ValueChanged<bool> onWantDefinition;
  final ValueChanged<bool> onWantPadanan;
  final void Function(List<_OptionItem> items) onPickWordClass;
  final VoidCallback onOpenKbbi;
  final String? definitionError;
  final String? padananError;
  final String? wordClassError;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: theme.colors.border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.contributeMeaningN(index + 1),
                    style: theme.typography.body.sm.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (canRemove)
                  FButton(
                    variant: FButtonVariant.ghost,
                    onPress: onRemove,
                    child: Text(
                      l10n.contributeRemove,
                      style: theme.typography.body.sm.copyWith(
                        color: theme.colors.error,
                      ),
                    ),
                  ),
              ],
            ),
            const Gap(8),
            _FieldCaption(
              l10n.contributeWhatYouKnow,
              info: l10n.contributeWhatYouKnowGuide,
            ),
            KnowledgeToggles(
              wantDefinition: draft.wantDefinition,
              wantPadanan: draft.wantPadanan,
              onDefinitionChanged: onWantDefinition,
              onPadananChanged: onWantPadanan,
            ),
            Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 4),
              child: Text(
                knowledgeHint(
                  l10n,
                  wantDefinition: draft.wantDefinition,
                  wantPadanan: draft.wantPadanan,
                ),
                style: theme.typography.body.sm.copyWith(
                  color: theme.colors.mutedForeground,
                  height: 1.35,
                ),
              ),
            ),
            if (draft.modePicked) ...[
              if (draft.wantPadanan) ...[
                const Gap(8),
                _FieldCaption(
                  isTranslationMiss
                      ? l10n.contributeTranslationSbsLabel
                      : l10n.contributeTranslationLabel,
                  info: isTranslationMiss
                      ? l10n.contributeTranslationSbsHint
                      : l10n.contributeTranslationIdnGuide,
                ),
                KbbiTranslationField(
                  controller: draft.trCtrl,
                  onOpenKbbi: onOpenKbbi,
                  hint: isTranslationMiss
                      ? l10n.contributeTranslationSbsHintField
                      : l10n.contributeTranslationHint,
                  description: isTranslationMiss
                      ? null
                      : Text(l10n.contributeKbbiHint),
                  textInputAction: TextInputAction.next,
                ),
                _MeaningInlineError(padananError),
                const Gap(8),
                const KbbiSourceNotice(),
              ],
              const Gap(8),
              wordClassesAsync.when(
                loading: () => const _SelectFieldSkeleton(),
                error: (e, _) => _BuildReferenceError(
                  message: l10n.contributeWordClassLoadFailed,
                  onRetry: onRetryWordClasses,
                ),
                data: (items) {
                  final selected = draft.wordClassId == null
                      ? null
                      : items
                            .where((e) => e.id == draft.wordClassId)
                            .firstOrNull;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _FieldCaption(
                        l10n.contributeWordClassLabel,
                        info: l10n.contributeWordClassHint,
                      ),
                      _SelectField(
                        selectedLabel: selected?.displayLabel,
                        hint: l10n.contributeWordClassPick,
                        onTap: () => onPickWordClass(items),
                      ),
                    ],
                  );
                },
              ),
              _MeaningInlineError(wordClassError),
              if (draft.wantDefinition) ...[
                const Gap(8),
                _FieldCaption(
                  l10n.contributeDefinitionFieldLabel,
                  info: l10n.contributeDefinitionGuide,
                ),
                // #271: mulai 1 baris, tumbuh sampai 4 (pola terjemahan).
                FTextField(
                  control: FTextFieldControl.managed(controller: draft.defCtrl),
                  hint: l10n.contributeDefinitionHintField,
                  minLines: 1,
                  maxLines: 4,
                  keyboardType: TextInputType.text,
                  textAlignVertical: TextAlignVertical.top,
                ),
                _MeaningInlineError(definitionError),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _MeaningInlineError extends StatelessWidget {
  const _MeaningInlineError(this.message);

  final String? message;

  @override
  Widget build(BuildContext context) {
    if (message == null || message!.isEmpty) return const SizedBox.shrink();
    final theme = context.theme;
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        message!,
        style: theme.typography.body.sm.copyWith(color: theme.colors.error),
      ),
    );
  }
}

class _SelectField extends StatelessWidget {
  const _SelectField({
    required this.selectedLabel,
    required this.hint,
    required this.onTap,
  });

  final String? selectedLabel;
  final String hint;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final hasValue = selectedLabel != null && selectedLabel!.isNotEmpty;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            border: Border.all(color: theme.colors.border),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  hasValue ? selectedLabel! : hint,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.typography.body.sm.copyWith(
                    color: hasValue
                        ? theme.colors.foreground
                        : theme.colors.mutedForeground,
                  ),
                ),
              ),
              Icon(
                FLucideIcons.chevronsUpDown,
                size: 16,
                color: theme.colors.mutedForeground,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FieldCaption extends StatelessWidget {
  const _FieldCaption(this.text, {this.info});

  final String text;
  final String? info;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Flexible(
            child: Text(
              text,
              style: theme.typography.body.sm.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colors.foreground,
              ),
            ),
          ),
          if (info != null) ...[const Gap(4), _InfoTip(message: info!)],
        ],
      ),
    );
  }
}

/// Ikon ⓘ - tap buka penjelasan via bottom sheet (bukan tooltip/popover).
class _InfoTip extends StatelessWidget {
  const _InfoTip({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => showAppInfoSheet(context, message: message),
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Icon(
          FLucideIcons.info,
          size: 16,
          color: theme.colors.mutedForeground,
        ),
      ),
    );
  }
}

class _SelectFieldSkeleton extends StatelessWidget {
  const _SelectFieldSkeleton();

  @override
  Widget build(BuildContext context) {
    final materialBrightness = Theme.of(context).brightness;
    final isDark = materialBrightness == Brightness.dark;
    final muted = context.theme.colors.muted;
    PaintingEffect shimmerResolver(Brightness brightness) => ShimmerEffect(
      baseColor: isDark
          ? muted.withValues(alpha: 0.35)
          : const Color(0xFFE7E7EA),
      highlightColor: isDark
          ? muted.withValues(alpha: 0.55)
          : const Color(0xFFF4F4F5),
      duration: const Duration(milliseconds: 1500),
    );

    return SkeletonizerConfig(
      data: SkeletonizerConfigData(effectResolver: shimmerResolver),
      child: Skeletonizer(
        enabled: true,
        child: IgnorePointer(
          child: _SelectField(
            selectedLabel: AppLocalizations.of(
              context,
            ).contributeDialectLoading,
            hint: AppLocalizations.of(context).contributeDialectPick,
            onTap: null,
          ),
        ),
      ),
    );
  }
}

class _OptionItem {
  const _OptionItem({
    required this.id,
    required this.name,
    this.code = '',
    this.alias,
    this.isDefault = false,
  });
  final String id;
  final String name;
  final String code;
  final String? alias;
  final bool isDefault;

  String get displayLabel =>
      (alias == null || alias!.isEmpty) ? name : '$name ($alias)';
}

final _referenceLanguagesProvider = FutureProvider<List<_OptionItem>>((
  ref,
) async {
  final cache = ref.watch(cachedJsonClientProvider);
  final dio = ref.watch(dioProvider);
  final key = buildCacheKey(
    method: 'GET',
    path: '/api/v1/languages',
    query: const {'is_active': 'true'},
  );
  final data = await cache.getOrFetch(
    key: key,
    cacheClass: CacheClass.referenceStatic,
    fetch: () async {
      final resp = await dio.get<dynamic>('/api/v1/languages?is_active=true');
      final body = resp.data;
      if (body is! Map) {
        throw StateError('Envelope languages tidak valid');
      }
      return Map<String, dynamic>.from(body);
    },
  );
  final arr = data['data'];
  if (arr is! List) return [];
  return arr
      .whereType<Map>()
      .map(
        (e) => _OptionItem(
          id: e['id']?.toString() ?? '',
          name: e['name']?.toString() ?? '(?)',
          code: e['code']?.toString() ?? '',
        ),
      )
      .where((e) => e.id.isNotEmpty)
      .toList(growable: false);
});

final _referenceWordClassesProvider = FutureProvider<List<_OptionItem>>((
  ref,
) async {
  final cache = ref.watch(cachedJsonClientProvider);
  final dio = ref.watch(dioProvider);
  final key = buildCacheKey(method: 'GET', path: '/api/v1/word-classes');
  final data = await cache.getOrFetch(
    key: key,
    cacheClass: CacheClass.referenceStatic,
    fetch: () async {
      final resp = await dio.get<dynamic>('/api/v1/word-classes');
      final body = resp.data;
      if (body is! Map) {
        throw StateError('Envelope word-classes tidak valid');
      }
      return Map<String, dynamic>.from(body);
    },
  );
  final arr = data['data'];
  if (arr is! List) return [];
  return arr
      .whereType<Map>()
      .map(
        (e) => _OptionItem(
          id: e['id']?.toString() ?? '',
          name: e['name']?.toString() ?? '(?)',
          code: e['code']?.toString() ?? '',
          alias: e['alias']?.toString(),
        ),
      )
      .where((e) => e.id.isNotEmpty)
      .toList(growable: false);
});

String? _matchWordClassId(
  List<_OptionItem> classes,
  String? code,
  String? label,
) {
  final normalizedCode = code?.trim().toLowerCase();
  if (normalizedCode != null && normalizedCode.isNotEmpty) {
    final byCode = classes
        .where((c) => c.code.toLowerCase() == normalizedCode)
        .firstOrNull;
    if (byCode != null) return byCode.id;
    if (normalizedCode == 'a') {
      final adj = classes
          .where((c) => c.code.toLowerCase() == 'adj')
          .firstOrNull;
      if (adj != null) return adj.id;
    }
  }
  final normalizedLabel = label?.trim().toLowerCase();
  if (normalizedLabel != null && normalizedLabel.isNotEmpty) {
    return classes
        .where((c) => c.name.toLowerCase() == normalizedLabel)
        .firstOrNull
        ?.id;
  }
  return null;
}

final _referenceDialectsProvider =
    FutureProvider.family<List<_OptionItem>, String>((ref, languageId) async {
      final cache = ref.watch(cachedJsonClientProvider);
      final dio = ref.watch(dioProvider);
      final query = <String, dynamic>{'language_id': languageId};
      final key = buildCacheKey(
        method: 'GET',
        path: '/api/v1/dialects',
        query: query,
      );
      final data = await cache.getOrFetch(
        key: key,
        cacheClass: CacheClass.referenceStatic,
        fetch: () async {
          final resp = await dio.get<dynamic>(
            '/api/v1/dialects',
            queryParameters: query,
          );
          final body = resp.data;
          if (body is! Map) {
            throw StateError('Envelope dialects tidak valid');
          }
          return Map<String, dynamic>.from(body);
        },
      );
      final arr = data['data'];
      if (arr is! List) return [];
      return arr
          .whereType<Map>()
          .map(
            (e) => _OptionItem(
              id: e['id']?.toString() ?? '',
              name: e['name']?.toString() ?? '(?)',
              code: e['code']?.toString() ?? '',
              isDefault: e['is_default'] == true,
            ),
          )
          .where((e) => e.id.isNotEmpty)
          .toList(growable: false);
    });

class _BuildReferenceError extends StatelessWidget {
  const _BuildReferenceError({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            message,
            style: context.theme.typography.body.sm.copyWith(
              color: context.theme.colors.error,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        FButton(
          onPress: onRetry,
          variant: FButtonVariant.ghost,
          child: Text(AppLocalizations.of(context).contributeRetry),
        ),
      ],
    );
  }
}

const _wordTypeOptions = <String>['word', 'idiom', 'peribahasa', 'ungkapan'];

class _ContributeModeChips extends StatelessWidget {
  const _ContributeModeChips({required this.advanced, required this.onChanged});

  final bool advanced;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ModeChip(
            label: AppLocalizations.of(context).contributeModeSimple,
            selected: !advanced,
            onTap: () => onChanged(false),
          ),
        ),
        const Gap(8),
        Expanded(
          child: _ModeChip(
            label: AppLocalizations.of(context).contributeModeComplete,
            selected: advanced,
            onTap: () => onChanged(true),
          ),
        ),
      ],
    );
  }
}

class _ModeChip extends StatelessWidget {
  const _ModeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return GestureDetector(
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: selected
              ? theme.colors.primary.withValues(alpha: 0.08)
              : theme.colors.background,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? theme.colors.primary : theme.colors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: theme.typography.body.sm.copyWith(
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected ? theme.colors.primary : theme.colors.foreground,
            ),
          ),
        ),
      ),
    );
  }
}

/// Picker jenis entri - pola chip sama seperti dialek (rekam) / filter komentar.
class _WordTypeChips extends StatelessWidget {
  const _WordTypeChips({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final opt in _wordTypeOptions)
          GestureDetector(
            onTap: () => onChanged(opt),
            child: FBadge(
              variant: value == opt
                  ? FBadgeVariant.primary
                  : FBadgeVariant.secondary,
              child: Text(wordTypeLabel(opt, AppLocalizations.of(context))),
            ),
          ),
      ],
    );
  }
}
