import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/bejelujor_sync_fields.dart';

/// Diff field-by-field (Phase 5D). Dipakai konflik LWW dan merge.
///
/// Return map field → nilai yang dipilih, atau null kalau batal.
Future<Map<String, Object?>?> showBejelujorFieldDiffSheet({
  required BuildContext context,
  required String title,
  required Map<String, Object?> mine,
  required Map<String, Object?> theirs,
  String? mineLabel,
  String? theirsLabel,
  /// Kalau diisi, label field pakai ARB, nilai diformat, hanya bidang beda.
  String? syncEntity,
}) {
  final l10n = AppLocalizations.of(context);
  final keys = {...mine.keys, ...theirs.keys}.toList()..sort();
  return showModalBottomSheet<Map<String, Object?>>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (_) => _FieldDiffSheet(
      title: title,
      keys: keys,
      mine: mine,
      theirs: theirs,
      mineLabel: mineLabel ?? l10n.bejelujorDiffMine,
      theirsLabel: theirsLabel ?? l10n.bejelujorDiffTheirs,
      syncEntity: syncEntity,
    ),
  );
}

class _FieldDiffSheet extends StatefulWidget {
  const _FieldDiffSheet({
    required this.title,
    required this.keys,
    required this.mine,
    required this.theirs,
    required this.mineLabel,
    required this.theirsLabel,
    this.syncEntity,
  });

  final String title;
  final List<String> keys;
  final Map<String, Object?> mine;
  final Map<String, Object?> theirs;
  final String mineLabel;
  final String theirsLabel;
  final String? syncEntity;

  @override
  State<_FieldDiffSheet> createState() => _FieldDiffSheetState();
}

class _FieldDiffSheetState extends State<_FieldDiffSheet> {
  late final Map<String, Object?> _picked = {
    for (final k in widget.keys)
      k: widget.theirs.containsKey(k) ? widget.theirs[k] : widget.mine[k],
  };

  bool get _syncMode => widget.syncEntity != null;

  List<String> get _visibleKeys {
    if (!_syncMode) return widget.keys;
    return [
      for (final k in widget.keys)
        if (!_valuesEqual(widget.mine[k], widget.theirs[k])) k,
    ];
  }

  static bool _valuesEqual(Object? a, Object? b) => a == b;

  static bool _pickedIs(Object? picked, Object? candidate) =>
      _valuesEqual(picked, candidate);

  String _fmt(AppLocalizations l10n, String key, Object? v) =>
      bejelujorSyncFieldDisplayValue(l10n, key, v);

  void _pickAll({required bool mine}) {
    setState(() {
      for (final k in _visibleKeys) {
        _picked[k] = mine ? widget.mine[k] : widget.theirs[k];
      }
    });
  }

  void _pick(String key, Object? value) {
    setState(() => _picked[key] = value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final colors = theme.colors;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final height = MediaQuery.sizeOf(context).height * 0.75;
    final visible = _visibleKeys;

    return SafeArea(
      top: false,
      child: SizedBox(
        height: height,
        child: Padding(
          padding: EdgeInsets.fromLTRB(12, 12, 12, 12 + bottom),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.title,
                style: theme.typography.body.lg.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (_syncMode) ...[
                const Gap(6),
                Text(
                  l10n.bejelujorConflictDiffIntro,
                  style: theme.typography.body.sm.copyWith(
                    color: colors.mutedForeground,
                  ),
                ),
                const Gap(8),
                Row(
                  children: [
                    Expanded(
                      child: FButton(
                        variant: FButtonVariant.outline,
                        onPress: () => _pickAll(mine: true),
                        child: Text(l10n.bejelujorDiffPickMineAll),
                      ),
                    ),
                    const Gap(6),
                    Expanded(
                      child: FButton(
                        variant: FButtonVariant.outline,
                        onPress: () => _pickAll(mine: false),
                        child: Text(l10n.bejelujorDiffPickTheirsAll),
                      ),
                    ),
                  ],
                ),
              ] else
                const Gap(8),
              Expanded(
                child: ListView.separated(
                  itemCount: visible.length,
                  separatorBuilder: (_, _) => const Gap(12),
                  itemBuilder: (context, i) {
                    final key = visible[i];
                    final a = widget.mine[key];
                    final b = widget.theirs[key];
                    final fieldTitle = _syncMode
                        ? bejelujorSyncFieldLabel(l10n, key)
                        : key;
                    final picked = _picked[key];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          fieldTitle,
                          style: theme.typography.body.md.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Gap(6),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _DiffOptionCard(
                                sourceLabel: widget.mineLabel,
                                valueText: _fmt(l10n, key, a),
                                selected: _pickedIs(picked, a),
                                chosenLabel: l10n.bejelujorDiffChosen,
                                onPress: () => _pick(key, a),
                              ),
                            ),
                            const Gap(6),
                            Expanded(
                              child: _DiffOptionCard(
                                sourceLabel: widget.theirsLabel,
                                valueText: _fmt(l10n, key, b),
                                selected: _pickedIs(picked, b),
                                chosenLabel: l10n.bejelujorDiffChosen,
                                onPress: () => _pick(key, b),
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
              const Gap(8),
              FButton(
                onPress: () =>
                    Navigator.pop(context, Map<String, Object?>.from(_picked)),
                child: Text(l10n.bejelujorDiffApply),
              ),
              const Gap(8),
              FButton(
                variant: FButtonVariant.ghost,
                onPress: () => Navigator.pop(context),
                child: Text(l10n.bejelujorCancel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DiffOptionCard extends StatelessWidget {
  const _DiffOptionCard({
    required this.sourceLabel,
    required this.valueText,
    required this.selected,
    required this.chosenLabel,
    required this.onPress,
  });

  final String sourceLabel;
  final String valueText;
  final bool selected;
  final String chosenLabel;
  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colors = theme.colors;
    final borderColor = selected ? colors.primary : colors.border;
    final bg = selected
        ? colors.primary.withValues(alpha: 0.08)
        : colors.secondary;

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onPress,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor, width: selected ? 2 : 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      sourceLabel,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.typography.body.xs.copyWith(
                        color: colors.mutedForeground,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (selected)
                    FBadge(
                      variant: FBadgeVariant.primary,
                      child: Text(chosenLabel),
                    ),
                ],
              ),
              const Gap(4),
              Text(
                valueText,
                style: theme.typography.body.sm.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}