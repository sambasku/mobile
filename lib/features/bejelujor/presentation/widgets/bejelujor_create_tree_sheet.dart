import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/keyboard_dismiss_exclusion.dart';
import '../../domain/bejelujor_models.dart';

/// Batas nama orang sama dengan API (`name` maksimal 200).
const bejelujorFirstPersonNameMaxLength = 200;

const _createSexOptions = [BejelujorSex.male, BejelujorSex.female];

/// Data yang dikembalikan sheet buat silsilah. Nama sudah dipangkas.
class BejelujorNewTreeDraft {
  const BejelujorNewTreeDraft({
    required this.title,
    required this.firstPersonName,
    required this.firstPersonSex,
  });

  final String title;
  final String firstPersonName;
  final BejelujorSex firstPersonSex;
}

/// Sheet buat silsilah. Null kalau dibatalkan.
Future<BejelujorNewTreeDraft?> showBejelujorCreateTreeSheet(
  BuildContext context,
) {
  return showModalBottomSheet<BejelujorNewTreeDraft>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (_) => const _CreateTreeSheet(),
  );
}

class _CreateTreeSheet extends StatefulWidget {
  const _CreateTreeSheet();

  @override
  State<_CreateTreeSheet> createState() => _CreateTreeSheetState();
}

class _CreateTreeSheetState extends State<_CreateTreeSheet> {
  final _titleCtrl = TextEditingController();
  final _firstCtrl = TextEditingController();
  BejelujorSex? _sex;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _firstCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final name = _firstCtrl.text.trim();
    final tooLong = name.length > bejelujorFirstPersonNameMaxLength;
    final canCreate = name.isNotEmpty && !tooLong && _sex != null;

    return KeyboardDismissExclusion(
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(12, 12, 12, 12 + bottomInset),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.bejelujorNewTree,
                  style: theme.typography.body.lg.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Gap(12),
                FTextField(
                  control: FTextFieldControl.managed(
                    controller: _titleCtrl,
                    onChange: (_) {},
                  ),
                  hint: l10n.bejelujorTreeTitleHint,
                ),
                const Gap(8),
                FTextField(
                  control: FTextFieldControl.managed(
                    controller: _firstCtrl,
                    onChange: (_) => setState(() {}),
                  ),
                  hint: l10n.bejelujorFirstPersonHint,
                ),
                if (tooLong) ...[
                  const Gap(6),
                  Text(
                    l10n.bejelujorFirstPersonNameTooLong,
                    style: theme.typography.body.sm.copyWith(
                      color: theme.colors.destructive,
                    ),
                  ),
                ],
                const Gap(8),
                Text(
                  l10n.bejelujorSexLabel,
                  style: theme.typography.body.sm.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Gap(4),
                Row(
                  children: [
                    for (final option in _createSexOptions) ...[
                      if (option != _createSexOptions.first) const Gap(4),
                      Expanded(child: _sexChip(context, l10n, option)),
                    ],
                  ],
                ),
                const Gap(12),
                FButton(
                  onPress: canCreate
                      ? () => Navigator.pop(
                          context,
                          BejelujorNewTreeDraft(
                            title: _titleCtrl.text.trim(),
                            firstPersonName: name,
                            firstPersonSex: _sex!,
                          ),
                        )
                      : null,
                  child: Text(l10n.bejelujorCreateTree),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sexChip(
    BuildContext context,
    AppLocalizations l10n,
    BejelujorSex option,
  ) {
    final selected = _sex == option;
    final theme = context.theme;
    final label = switch (option) {
      BejelujorSex.male => l10n.bejelujorSexMale,
      BejelujorSex.female => l10n.bejelujorSexFemale,
      BejelujorSex.unknown => l10n.bejelujorSexUnknown,
    };
    return GestureDetector(
      onTap: () => setState(() => _sex = option),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? theme.colors.primary : theme.colors.border,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: theme.typography.body.xs.copyWith(
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? theme.colors.primary : theme.colors.foreground,
            ),
          ),
        ),
      ),
    );
  }
}
