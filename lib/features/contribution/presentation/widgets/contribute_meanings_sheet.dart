import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/reference/reference_data.dart';
import '../../data/kbbi_lookup_api.dart';
import '../../domain/usecases/submit_anon_word_use_case.dart';
import '../models/contribute_meaning.dart';
import '../providers/contribute_reference_providers.dart';
import 'contribute_form_fields.dart';
import 'contribute_sheet_scaffold.dart';
import 'kbbi_definition_sheet.dart';
import 'word_class_picker_sheet.dart';

/// Panel makna: terjemahan, penjelasan arti, dan kelas kata tiap makna.
Future<List<ContributeMeaning>?> showContributeMeaningsSheet(
  BuildContext context, {
  required List<ContributeMeaning> initial,
}) => showContributeSheet(
  context,
  builder: (_) => _MeaningsSheet(initial: initial),
);

/// Controller teks + nilai terakhir satu makna selama panel terbuka.
class _MeaningEditor {
  _MeaningEditor(this.value)
    : translation = TextEditingController(text: value.translation),
      definition = TextEditingController(text: value.definition);

  final TextEditingController translation;
  final TextEditingController definition;
  ContributeMeaning value;

  void dispose() {
    translation.dispose();
    definition.dispose();
  }
}

class _MeaningsSheet extends ConsumerStatefulWidget {
  const _MeaningsSheet({required this.initial});

  final List<ContributeMeaning> initial;

  @override
  ConsumerState<_MeaningsSheet> createState() => _MeaningsSheetState();
}

class _MeaningsSheetState extends ConsumerState<_MeaningsSheet> {
  final List<_MeaningEditor> _editors = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    widget.initial.forEach(_attach);
  }

  @override
  void dispose() {
    for (final e in _editors) {
      e.dispose();
    }
    super.dispose();
  }

  void _attach(ContributeMeaning value) {
    final editor = _MeaningEditor(value);
    editor.translation.addListener(() => _onTranslation(editor));
    editor.definition.addListener(() {
      editor.value = editor.value.withDefinition(editor.definition.text);
      _clearError();
    });
    _editors.add(editor);
  }

  void _clearError() {
    if (_error != null) setState(() => _error = null);
  }

  void _onTranslation(_MeaningEditor editor) {
    // Listener juga jalan saat kursor pindah; abaikan bila teksnya sama.
    if (editor.translation.text == editor.value.translation) return;
    final before = editor.value;
    editor.value = before.withTranslation(editor.translation.text);
    if (editor.definition.text != editor.value.definition) {
      editor.definition.text = editor.value.definition;
    }
    _clearError();
    if (before.wordClassId != editor.value.wordClassId) setState(() {});
  }

  void _add() => setState(() => _attach(const ContributeMeaning()));

  void _remove(_MeaningEditor editor) {
    setState(() {
      _editors.remove(editor);
      _error = null;
    });
    // Field masih terpasang sampai frame ini selesai.
    WidgetsBinding.instance.addPostFrameCallback((_) => editor.dispose());
  }

  Future<void> _pickKbbi(_MeaningEditor editor) async {
    final picked = await showKbbiDefinitionSheet(
      context,
      api: ref.read(kbbiLookupApiProvider),
      initialLemma: editor.translation.text.trim(),
    );
    if (!mounted || picked == null) return;
    final next = editor.value.withKbbi(
      lemma: picked.lemma,
      definition: picked.definition,
      wordClassId: matchContributeWordClassId(
        ref.read(referenceWordClassesProvider).value ?? const [],
        picked.wordClassCode,
        picked.wordClassLabel,
      ),
    );
    setState(() {
      editor.value = next;
      editor.translation.text = next.translation;
      editor.definition.text = next.definition;
      _error = null;
    });
  }

  Future<void> _pickWordClass(
    _MeaningEditor editor,
    List<ReferenceItem> items,
  ) async {
    final fallback = defaultContributeWordClassId(items);
    final picked = await showWordClassPickerSheet(
      context,
      items: [
        for (final e in items)
          WordClassPickItem(
            id: e.id,
            name: e.name,
            alias: e.alias,
            code: e.code,
          ),
      ],
      selectedId: editor.value.wordClassId ?? fallback,
    );
    if (!mounted || picked == null) return;
    setState(() {
      editor.value = editor.value.withWordClass(
        picked.id == fallback ? null : picked.id,
      );
    });
  }

  void _save() {
    // Makna pertama boleh kosong di sini: form utama yang menagihnya.
    final incomplete = _editors.indexWhere((e) => e.value.isEmpty, 1);
    if (incomplete > 0) {
      setState(() {
        _error = AppLocalizations.of(context)
            .contributeMeaningIncomplete(incomplete + 1);
      });
      return;
    }
    Navigator.of(context).pop([for (final e in _editors) e.value]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    return ContributeSheetScaffold(
      title: l10n.contributeMeaningLabel,
      error: _error,
      onSave: _save,
      children: [
        for (var i = 0; i < _editors.length; i++) ...[
          _MeaningCard(
            key: ObjectKey(_editors[i]),
            index: i,
            editor: _editors[i],
            onRemove: _editors.length > 1 ? () => _remove(_editors[i]) : null,
            onOpenKbbi: () => _pickKbbi(_editors[i]),
            onPickWordClass: (items) => _pickWordClass(_editors[i], items),
          ),
          const Gap(12),
        ],
        if (_editors.length < SubmitAnonWordUseCase.maxMeanings)
          FButton(
            variant: FButtonVariant.outline,
            onPress: _add,
            prefix: const Icon(FLucideIcons.plus, size: 16),
            child: Text(l10n.contributeAddMeaning),
          )
        else
          Text(
            l10n.contributeMaxMeanings(SubmitAnonWordUseCase.maxMeanings),
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
            ),
          ),
      ],
    );
  }
}

class _MeaningCard extends ConsumerWidget {
  const _MeaningCard({
    super.key,
    required this.index,
    required this.editor,
    required this.onRemove,
    required this.onOpenKbbi,
    required this.onPickWordClass,
  });

  final int index;
  final _MeaningEditor editor;
  final VoidCallback? onRemove;
  final VoidCallback onOpenKbbi;
  final ValueChanged<List<ReferenceItem>> onPickWordClass;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final onRemove = this.onRemove;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: theme.colors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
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
                if (onRemove != null)
                  FButton(
                    variant: FButtonVariant.ghost,
                    size: FButtonSizeVariant.sm,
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
            ContributeTranslationField(
              controller: editor.translation,
              label: l10n.contributeTranslationFieldLabel,
              onOpenKbbi: onOpenKbbi,
              textInputAction: TextInputAction.next,
            ),
            const Gap(12),
            ContributeFieldLabel(l10n.contributeDefinitionLabel),
            Semantics(
              label: l10n.contributeDefinitionLabel,
              child: FTextField(
                control: FTextFieldControl.managed(
                  controller: editor.definition,
                ),
                hint: l10n.contributeDefinitionHintField,
                minLines: 2,
                maxLines: 4,
                keyboardType: TextInputType.text,
                textAlignVertical: TextAlignVertical.top,
              ),
            ),
            const Gap(12),
            ContributeFieldLabel(l10n.contributeWordClassLabel),
            ref
                .watch(referenceWordClassesProvider)
                .when(
                  loading: () => const ContributeSelectFieldSkeleton(),
                  error: (_, _) => ContributeReferenceError(
                    message: l10n.contributeWordClassLoadFailed,
                    onRetry: () => ref.invalidate(referenceWordClassesProvider),
                  ),
                  data: (items) {
                    final id =
                        editor.value.wordClassId ??
                        defaultContributeWordClassId(items);
                    return ContributeSelectField(
                      selectedLabel: items
                          .where((e) => e.id == id)
                          .firstOrNull
                          ?.displayLabel,
                      hint: l10n.contributeWordClassPick,
                      onTap: () => onPickWordClass(items),
                    );
                  },
                ),
          ],
        ),
      ),
    );
  }
}
