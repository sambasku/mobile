import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_fonts.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/reference/reference_data.dart';
import '../../../dictionary/presentation/utils/pronunciation_format.dart';
import '../providers/contribute_reference_providers.dart';
import 'contribute_form_fields.dart';
import 'contribute_sheet_scaffold.dart';
import 'dialect_picker_sheet.dart';

/// [dialectId] null = dialek bawaan.
typedef ContributePronunciation = ({String text, String? dialectId});

/// Panel cara baca (IPA) dan dialek.
Future<ContributePronunciation?> showContributePronunciationSheet(
  BuildContext context, {
  required ContributePronunciation initial,
}) => showContributeSheet(
  context,
  builder: (_) => _PronunciationSheet(initial: initial),
);

class _PronunciationSheet extends ConsumerStatefulWidget {
  const _PronunciationSheet({required this.initial});

  final ContributePronunciation initial;

  @override
  ConsumerState<_PronunciationSheet> createState() =>
      _PronunciationSheetState();
}

class _PronunciationSheetState extends ConsumerState<_PronunciationSheet> {
  late final _textCtrl = TextEditingController(text: widget.initial.text);
  late String? _dialectId = widget.initial.dialectId;
  String? _error;

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted) return;
    final text = data?.text?.trim() ?? '';
    if (text.isEmpty) {
      setState(() {
        _error = AppLocalizations.of(context).dictPronunciationClipboardEmpty;
      });
      return;
    }
    final raw = pronunciationRaw(text);
    setState(() => _error = null);
    _textCtrl
      ..text = raw
      ..selection = TextSelection.collapsed(offset: raw.length);
  }

  Future<void> _pickDialect(List<ReferenceItem> items) async {
    final fallback = defaultContributeDialectId(items);
    final picked = await showDialectPickerSheet(
      context,
      items: [
        for (final e in items)
          DialectPickItem(id: e.id, name: e.name, isDefault: e.isDefault),
      ],
      selectedId: _dialectId ?? fallback,
    );
    if (!mounted || picked == null) return;
    setState(() => _dialectId = picked.id == fallback ? null : picked.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    return ContributeSheetScaffold(
      title: l10n.contributePronunciationDialectLabel,
      error: _error,
      onSave: () =>
          Navigator.of(context)
              .pop((text: _textCtrl.text.trim(), dialectId: _dialectId)),
      children: [
        ContributeFieldLabel(
          l10n.contributePronunciationLabel,
          hint: l10n.contributePronunciationHint,
          action: FButton(
            variant: FButtonVariant.ghost,
            size: FButtonSizeVariant.sm,
            mainAxisSize: MainAxisSize.min,
            onPress: _paste,
            prefix: const Icon(FLucideIcons.clipboardPaste, size: 16),
            child: Text(l10n.dictAddPronunciationPaste),
          ),
        ),
        Semantics(
          label: l10n.contributePronunciationLabel,
          child: FTextField(
            control: FTextFieldControl.managed(controller: _textCtrl),
            hint: l10n.contributePronunciationFieldHint,
            textInputAction: TextInputAction.done,
            style: .delta(
              contentTextStyle: .delta([
                .all(
                  .delta(
                    fontFamily: AppFonts.charisSilFamily,
                    fontSize: theme.typography.body.md.fontSize,
                    height: 1.3,
                  ),
                ),
              ]),
            ),
          ),
        ),
        const Gap(16),
        ContributeFieldLabel(l10n.contributeDialectLabel),
        ref
            .watch(contributeSambasDialectsProvider)
            .when(
              loading: () => const ContributeSelectFieldSkeleton(),
              error: (_, _) => ContributeReferenceError(
                message: l10n.contributeDialectLoadFailed,
                onRetry: () {
                  ref.invalidate(referenceLanguagesProvider);
                  ref.invalidate(referenceDialectsProvider);
                },
              ),
              data: (items) {
                final id = _dialectId ?? defaultContributeDialectId(items);
                return ContributeSelectField(
                  selectedLabel: items
                      .where((e) => e.id == id)
                      .firstOrNull
                      ?.name,
                  hint: items.isEmpty ? '-' : l10n.contributeDialectPick,
                  onTap: items.isEmpty ? null : () => _pickDialect(items),
                );
              },
            ),
      ],
    );
  }
}
