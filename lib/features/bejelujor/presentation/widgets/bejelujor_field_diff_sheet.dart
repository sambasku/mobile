import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';

/// Diff field-by-field (Phase 5D). Dipakai konflik LWW dan merge.
///
/// Return map field → nilai yang dipilih, atau null kalau batal.
Future<Map<String, Object?>?> showBejelujorFieldDiffSheet({
  required BuildContext context,
  required String title,
  required Map<String, Object?> mine,
  required Map<String, Object?> theirs,
  String mineLabel = 'Milikmu',
  String theirsLabel = 'Server',
}) {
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
      mineLabel: mineLabel,
      theirsLabel: theirsLabel,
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
  });

  final String title;
  final List<String> keys;
  final Map<String, Object?> mine;
  final Map<String, Object?> theirs;
  final String mineLabel;
  final String theirsLabel;

  @override
  State<_FieldDiffSheet> createState() => _FieldDiffSheetState();
}

class _FieldDiffSheetState extends State<_FieldDiffSheet> {
  late final Map<String, Object?> _picked = {
    for (final k in widget.keys) k: widget.theirs.containsKey(k) ? widget.theirs[k] : widget.mine[k],
  };

  String _fmt(Object? v) => v == null ? '∅' : '$v';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final height = MediaQuery.sizeOf(context).height * 0.75;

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
              const Gap(8),
              Expanded(
                child: ListView.separated(
                  itemCount: widget.keys.length,
                  separatorBuilder: (_, _) => const Gap(8),
                  itemBuilder: (context, i) {
                    final key = widget.keys[i];
                    final a = widget.mine[key];
                    final b = widget.theirs[key];
                    final same = a == b;
                    return FTileGroup(
                      children: [
                        FTile(
                          title: Text(key),
                          subtitle: Text(
                            same
                                ? _fmt(a)
                                : '${widget.mineLabel}: ${_fmt(a)}\n${widget.theirsLabel}: ${_fmt(b)}',
                          ),
                        ),
                        if (!same)
                          FTile(
                            title: Text(widget.mineLabel),
                            onPress: () => setState(() => _picked[key] = a),
                            suffix: _picked[key] == a
                                ? const Icon(FLucideIcons.check, size: 16)
                                : null,
                          ),
                        if (!same)
                          FTile(
                            title: Text(widget.theirsLabel),
                            onPress: () => setState(() => _picked[key] = b),
                            suffix: _picked[key] == b
                                ? const Icon(FLucideIcons.check, size: 16)
                                : null,
                          ),
                      ],
                    );
                  },
                ),
              ),
              FButton(
                onPress: () => Navigator.pop(context, Map<String, Object?>.from(_picked)),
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
