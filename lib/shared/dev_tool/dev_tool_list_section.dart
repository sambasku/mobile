import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';

/// Label grup + baris dipisah [Divider] (pola SimpleList, bukan FTileGroup).
Widget devToolListSection(
  BuildContext context, {
  String? label,
  required List<Widget> children,
}) {
  if (children.isEmpty) return const SizedBox.shrink();
  final theme = context.theme;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (label != null) ...[
        Text(
          label,
          style: theme.typography.body.xs.copyWith(
            fontWeight: FontWeight.w600,
            color: theme.colors.mutedForeground,
          ),
        ),
        const Gap(2),
      ],
      for (var i = 0; i < children.length; i++) ...[
        children[i],
        if (i < children.length - 1) const Divider(height: 1),
      ],
    ],
  );
}