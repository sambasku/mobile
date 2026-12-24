import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../dictionary/domain/entities/word_detail.dart';
import '../../../dictionary/presentation/dictionary_labels.dart';
import 'contribute_form_fields.dart';
import 'contribute_sheet_scaffold.dart';

/// Panel gaya bahasa dan konten sensitif (`usage_labels`).
Future<Set<String>?> showContributeUsageSheet(
  BuildContext context, {
  required Set<String> initial,
}) =>
    showContributeSheet(context, builder: (_) => _UsageSheet(initial: initial));

class _UsageSheet extends StatefulWidget {
  const _UsageSheet({required this.initial});

  final Set<String> initial;

  @override
  State<_UsageSheet> createState() => _UsageSheetState();
}

class _UsageSheetState extends State<_UsageSheet> {
  late Set<String> _selected = {...widget.initial};
  String? _error;

  void _toggle(String code) {
    final next = _selected.contains(code)
        ? ({..._selected}..remove(code))
        : {..._selected, code};
    setState(() {
      if (hasConflictingUsageLabels(next)) {
        _error = AppLocalizations.of(context).contributeRegisterConflict;
        return;
      }
      _selected = next;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ContributeSheetScaffold(
      title: l10n.contributeRegisterLabel,
      error: _error,
      onSave: () => Navigator.of(context).pop(_selected),
      children: [
        ContributeFieldLabel(
          l10n.contributeRegisterLabel,
          hint: l10n.contributeRegisterHint,
        ),
        ContributeChoiceChips(
          options: kRegisterUsageLabels,
          labelOf: (code) => usageLabelLabel(code, l10n),
          selected: _selected,
          onTap: _toggle,
        ),
        const Gap(16),
        ContributeFieldLabel(
          l10n.contributeWarningLabel,
          hint: l10n.contributeWarningHint,
        ),
        ContributeChoiceChips(
          options: kWarningUsageLabels,
          labelOf: (code) => usageLabelLabel(code, l10n),
          selected: _selected,
          onTap: _toggle,
        ),
      ],
    );
  }
}
