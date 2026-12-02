import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pedigree_view/pedigree_view.dart';

import '../../../../core/theme/f_colors_x.dart';

PedigreeViewTheme bejelujorPedigreeViewTheme(BuildContext context) {
  final theme = context.theme;
  return PedigreeViewTheme(
    paperColor: theme.colors.secondary.withValues(alpha: 0.45),
    dotColor: theme.colors.mutedForeground.withValues(alpha: 0.18),
    edgeColor: theme.colors.border,
    foreground: theme.colors.foreground,
    mutedForeground: theme.colors.mutedForeground,
    primary: theme.colors.primary,
    destructive: theme.colors.destructive,
    success: theme.colors.success,
    background: theme.colors.background,
    border: theme.colors.border,
    nameTextStyle: theme.typography.body.sm.copyWith(height: 1.25),
    secondaryTextStyle: theme.typography.body.xs.copyWith(height: 1.2),
  );
}
