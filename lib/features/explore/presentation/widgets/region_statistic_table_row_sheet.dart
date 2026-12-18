import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/format_number.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/statistic_ast.dart';

String formatStatisticListCellText(StatisticListColumn col, String raw) {
  if (col.type == StatisticFieldType.intType) {
    final n = int.tryParse(raw);
    if (n != null) return formatRibuan(n);
  }
  return raw;
}

Future<void> showStatisticTableRowSheet(
  BuildContext context, {
  required List<StatisticListColumn> columns,
  required Map<String, String> row,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    enableDrag: true,
    builder: (sheetContext) {
      final l10n = AppLocalizations.of(sheetContext);
      final theme = sheetContext.theme;
      final maxFraction = (0.72).clamp(0.35, 0.9);

      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: maxFraction * 0.55,
        minChildSize: 0.28,
        maxChildSize: maxFraction,
        shouldCloseOnMinExtent: true,
        builder: (ctx, scrollController) {
          return Material(
            color: Theme.of(ctx).colorScheme.surface,
            child: Column(
              children: [
                const SizedBox(height: 8),
                Center(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: theme.colors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                    child: const SizedBox(width: 36, height: 4),
                  ),
                ),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      l10n.exploreStatistikTableRowDetailTitle,
                      style: theme.typography.body.md.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const Gap(8),
                Expanded(
                  child: SingleChildScrollView(
                    controller: scrollController,
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var i = 0; i < columns.length; i++) ...[
                          if (i > 0)
                            Divider(
                              height: 20,
                              thickness: 1,
                              color: theme.colors.border,
                            ),
                          Text(
                            columns[i].label,
                            style: theme.typography.body.xs.copyWith(
                              color: theme.colors.mutedForeground,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Gap(4),
                          Text(
                            formatStatisticListCellText(
                              columns[i],
                              row[columns[i].field] ?? '',
                            ),
                            style: theme.typography.body.sm,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}