import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../suggest_edit/presentation/widgets/lemma_picker_field.dart';
import 'contribute_form_fields.dart';
import 'contribute_sheet_scaffold.dart';

/// Hasil panel ejaan lain, sinonim, antonim, dan catatan.
class ContributeRelationsDraft {
  const ContributeRelationsDraft({
    this.variantsText = '',
    this.synonymsText = '',
    this.antonymsText = '',
    this.notesText = '',
  });

  final String variantsText;
  final String synonymsText;
  final String antonymsText;
  final String notesText;

  bool get isEmpty =>
      variantsText.trim().isEmpty &&
      synonymsText.trim().isEmpty &&
      antonymsText.trim().isEmpty &&
      notesText.trim().isEmpty;

  /// Ringkasan singkat untuk baris di form utama. Kosong bila [isEmpty].
  String summaryLabelOf(AppLocalizations l10n) {
    final parts = <String>[];
    final v = _commaCount(variantsText);
    final s = _commaCount(synonymsText);
    final a = _commaCount(antonymsText);
    if (v > 0) parts.add(l10n.contributeRelationsSummaryVariants(v));
    if (s > 0) parts.add(l10n.contributeRelationsSummarySynonyms(s));
    if (a > 0) parts.add(l10n.contributeRelationsSummaryAntonyms(a));
    if (notesText.trim().isNotEmpty) {
      parts.add(l10n.contributeRelationsSummaryNotes);
    }
    return parts.join(' · ');
  }

  static int _commaCount(String raw) =>
      raw.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).length;
}

/// Panel ejaan lain, sinonim, antonim, dan catatan.
Future<ContributeRelationsDraft?> showContributeRelationsSheet(
  BuildContext context, {
  required ContributeRelationsDraft initial,
  required String lemma,
}) {
  return showContributeSheet<ContributeRelationsDraft>(
    context,
    builder: (_) =>
        _ContributeRelationsSheetBody(initial: initial, lemma: lemma),
  );
}

class _ContributeRelationsSheetBody extends ConsumerStatefulWidget {
  const _ContributeRelationsSheetBody({
    required this.initial,
    required this.lemma,
  });

  final ContributeRelationsDraft initial;
  final String lemma;

  @override
  ConsumerState<_ContributeRelationsSheetBody> createState() =>
      _ContributeRelationsSheetBodyState();
}

class _ContributeRelationsSheetBodyState
    extends ConsumerState<_ContributeRelationsSheetBody> {
  late final TextEditingController _variantsCtrl;
  late final TextEditingController _synonymsCtrl;
  late final TextEditingController _antonymsCtrl;
  late final TextEditingController _notesCtrl;

  @override
  void initState() {
    super.initState();
    _variantsCtrl = TextEditingController(text: widget.initial.variantsText);
    _synonymsCtrl = TextEditingController(text: widget.initial.synonymsText);
    _antonymsCtrl = TextEditingController(text: widget.initial.antonymsText);
    _notesCtrl = TextEditingController(text: widget.initial.notesText);
    _variantsCtrl.addListener(_onEdited);
    _synonymsCtrl.addListener(_onEdited);
    _antonymsCtrl.addListener(_onEdited);
  }

  void _onEdited() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _variantsCtrl.removeListener(_onEdited);
    _synonymsCtrl.removeListener(_onEdited);
    _antonymsCtrl.removeListener(_onEdited);
    _variantsCtrl.dispose();
    _synonymsCtrl.dispose();
    _antonymsCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  List<String> _parseCsv(String raw) => raw
      .split(',')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList(growable: false);

  List<String> _fieldErrors({
    required AppLocalizations l10n,
    required String label,
    required String raw,
    required int maxItems,
  }) {
    final errors = <String>[];
    final items = _parseCsv(raw);
    if (items.length > maxItems) {
      errors.add(l10n.contributeRelationsMaxItems(maxItems, label));
    }
    final lemma = widget.lemma.trim().toLowerCase();
    final seen = <String>{};
    for (final item in items) {
      final lower = item.toLowerCase();
      if (lemma.isNotEmpty && lower == lemma) {
        errors.add(l10n.contributeRelationsDuplicateLemma(item));
      }
      if (!seen.add(lower)) {
        errors.add(l10n.contributeRelationsDuplicateItem(item));
      }
    }
    return errors;
  }

  List<String> _allErrors() {
    final l10n = AppLocalizations.of(context);
    final errors = <String>[
      ..._fieldErrors(
        l10n: l10n,
        label: l10n.contributeRelationsLabelVariants,
        raw: _variantsCtrl.text,
        maxItems: 10,
      ),
      ..._fieldErrors(
        l10n: l10n,
        label: l10n.contributeRelationsLabelSynonyms,
        raw: _synonymsCtrl.text,
        maxItems: 5,
      ),
      ..._fieldErrors(
        l10n: l10n,
        label: l10n.contributeRelationsLabelAntonyms,
        raw: _antonymsCtrl.text,
        maxItems: 5,
      ),
    ];
    final relatedTotal =
        _parseCsv(_synonymsCtrl.text).length +
        _parseCsv(_antonymsCtrl.text).length;
    if (relatedTotal > 5) {
      errors.add(l10n.contributeRelationsRelatedMax);
    }
    // Cross-duplikat antar sinonim/antonim
    final syn = _parseCsv(_synonymsCtrl.text)
        .map((e) => e.toLowerCase())
        .toSet();
    for (final a in _parseCsv(_antonymsCtrl.text)) {
      if (syn.contains(a.toLowerCase())) {
        errors.add(l10n.contributeRelationsSynAntonymConflict(a));
      }
    }
    return errors;
  }

  void _save() {
    Navigator.of(context).pop(
      ContributeRelationsDraft(
        variantsText: _variantsCtrl.text,
        synonymsText: _synonymsCtrl.text,
        antonymsText: _antonymsCtrl.text,
        notesText: _notesCtrl.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final errors = _allErrors();

    return ContributeSheetScaffold(
      title: l10n.contributeRelationsSheetTitle,
      error: errors.isEmpty ? null : errors.join('\n'),
      onSave: errors.isEmpty ? _save : null,
      children: [
        ContributeFieldLabel(l10n.contributeRelationsVariantsLabel),
        Semantics(
          label: l10n.contributeRelationsVariantsLabel,
          child: FTextField(
            control: FTextFieldControl.managed(controller: _variantsCtrl),
            hint: l10n.contributeRelationsVariantsHint,
            textInputAction: TextInputAction.next,
          ),
        ),
        const Gap(12),
        // #265: sinonim/antonim = pilih lemma existing via bottomsheet.
        LemmaPickerField(
          controller: _synonymsCtrl,
          label: l10n.contributeRelationsSynonymsLabel,
          hint: l10n.suggestRelationPickHint,
          excludeLemmas: {
            if (widget.lemma.trim().isNotEmpty) widget.lemma.trim(),
            ..._parseCsv(_antonymsCtrl.text),
          },
        ),
        const Gap(12),
        LemmaPickerField(
          controller: _antonymsCtrl,
          label: l10n.contributeRelationsAntonymsLabel,
          hint: l10n.suggestRelationPickHint,
          excludeLemmas: {
            if (widget.lemma.trim().isNotEmpty) widget.lemma.trim(),
            ..._parseCsv(_synonymsCtrl.text),
          },
        ),
        const Gap(12),
        ContributeFieldLabel(l10n.contributeRelationsNotesLabel),
        Semantics(
          label: l10n.contributeRelationsNotesLabel,
          child: FTextField(
            control: FTextFieldControl.managed(controller: _notesCtrl),
            hint: l10n.contributeRelationsNotesHint,
            keyboardType: TextInputType.multiline,
            maxLines: 3,
            minLines: 1,
          ),
        ),
      ],
    );
  }
}
