import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/bejelujor_models.dart';

/// Aksi orang terpilih, melayang di bawah supaya kartu di kanvas tetap bersih.
class BejelujorPedigreeSelectionDock extends StatelessWidget {
  const BejelujorPedigreeSelectionDock({
    super.key,
    required this.l10n,
    required this.person,
    required this.isFocal,
    required this.onAddRelation,
    required this.onEdit,
    required this.onDelete,
    required this.onSetFocal,
    this.setFocalLabel,
    this.setFocalOpensOtherTree = false,
  });

  final AppLocalizations l10n;
  final BejelujorPerson person;
  final bool isFocal;
  final VoidCallback onAddRelation;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onSetFocal;

  /// Label khusus saat orang tua orang ini ada di sudut pandang lain.
  final String? setFocalLabel;
  final bool setFocalOpensOtherTree;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final label = person.displayLabel(l10n.bejelujorPersonUnknown);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.background.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: theme.colors.border.withValues(alpha: 0.65)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 3, 3, 3),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.typography.body.xs.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Gap(6),
            _DockButton(
              icon: FLucideIcons.plus,
              semanticsLabel: l10n.bejelujorAddRelation,
              onPress: onAddRelation,
            ),
            const Gap(2),
            _DockButton(
              icon: FLucideIcons.pencil,
              semanticsLabel: l10n.bejelujorPersonMenuEdit,
              onPress: onEdit,
            ),
            if (!isFocal) ...[
              const Gap(2),
              _DockButton(
                icon: setFocalOpensOtherTree
                    ? FLucideIcons.network
                    : FLucideIcons.waypoints,
                semanticsLabel: setFocalLabel ?? l10n.bejelujorSetFocalPerson,
                onPress: onSetFocal,
              ),
            ],
            const Gap(2),
            _DockButton(
              icon: FLucideIcons.trash2,
              semanticsLabel: l10n.bejelujorDeletePerson,
              onPress: onDelete,
              color: theme.colors.destructive,
            ),
          ],
        ),
      ),
    );
  }
}

class _DockButton extends StatelessWidget {
  const _DockButton({
    required this.icon,
    required this.semanticsLabel,
    required this.onPress,
    this.color,
  });

  final IconData icon;
  final String semanticsLabel;
  final VoidCallback onPress;
  final Color? color;

  static const _size = 34.0;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Semantics(
      button: true,
      label: semanticsLabel,
      child: Tooltip(
        message: semanticsLabel,
        child: FTappable(
          onPress: onPress,
          child: SizedBox(
            width: _size,
            height: _size,
            child: Center(
              child: Icon(
                icon,
                size: 17,
                color: color ?? theme.colors.foreground,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
