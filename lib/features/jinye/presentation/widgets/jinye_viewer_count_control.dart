import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import 'jinye_viewers_sheet.dart';

/// Indikator mata + jumlah penonton (author). Tap buka sheet penonton.
class JinyeViewerCountControl extends StatelessWidget {
  const JinyeViewerCountControl({
    super.key,
    required this.jinyeId,
    required this.count,
    this.lightOnDark = false,
    this.onBeforeOpen,
  });

  final String jinyeId;
  final int count;
  final bool lightOnDark;
  final VoidCallback? onBeforeOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final fg = lightOnDark ? Colors.white : theme.colors.foreground;
    final label = l10n.jinyeViewerCountSemantics(count);

    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          onBeforeOpen?.call();
          showJinyeViewersSheet(context, jinyeId: jinyeId);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(FLucideIcons.eye, size: lightOnDark ? 20 : 18, color: fg),
              const SizedBox(width: 4),
              Text(
                '$count',
                style: (lightOnDark
                        ? theme.typography.body.sm
                        : theme.typography.body.xs)
                    .copyWith(
                  color: fg,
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