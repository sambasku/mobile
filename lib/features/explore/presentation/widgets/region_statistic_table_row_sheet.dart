import 'dart:async';

import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/models/external_link.dart';
import '../../../../core/widgets/image_preview.dart';
import '../../../../core/utils/format_number.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/cached_network_image_with_fallback.dart';
import '../../../../shared/widgets/small_button.dart';
import '../../domain/statistic_ast.dart';

String formatStatisticListCellText(StatisticListColumn col, String raw) {
  if (col.type == StatisticFieldType.intType) {
    final n = int.tryParse(raw);
    if (n != null) return formatRibuan(n);
  }
  return raw;
}

const _kStatisticTableImageCellSize = 72.0;

Widget buildStatisticListTableCell({
  required StatisticListColumn col,
  required String raw,
  required TextStyle textStyle,
  bool compactImage = true,
  VoidCallback? onImagePress,
  String? imagePreviewSemanticsLabel,
}) {
  if (col.type == StatisticFieldType.url) {
    final href = raw.trim();
    if (href.isEmpty) return Text('-', style: textStyle);
    final uri = Uri.tryParse(href);
    if (uri == null || uri.scheme != 'https') {
      return Text('-', style: textStyle);
    }
    return Align(
      alignment: Alignment.centerLeft,
      child: SmallButton(
        label: col.label,
        variant: FButtonVariant.outline,
        onPress: () => launchExternalUrl(uri),
      ),
    );
  }
  if (col.type != StatisticFieldType.image) {
    final text = formatStatisticListCellText(col, raw);
    return Text(
      text,
      maxLines: col.field == 'no' ? 1 : 4,
      overflow: TextOverflow.ellipsis,
      style: textStyle.copyWith(
        fontWeight: col.field == 'no' ? FontWeight.w600 : null,
      ),
    );
  }
  final url = raw.trim();
  if (url.isEmpty) return Text('-', style: textStyle);
  final size = compactImage ? 48.0 : _kStatisticTableImageCellSize;
  final uri = Uri.tryParse(url);
  final previewReady = uri != null && uri.scheme == 'https';
  final image = ClipRRect(
    borderRadius: BorderRadius.circular(8),
    child: SizedBox(
      width: size,
      height: size,
      child: CachedNetworkImageWithFallback(
        imageUrl: url,
        fit: BoxFit.cover,
        expand: false,
      ),
    ),
  );
  if (onImagePress == null || !previewReady) {
    return Align(alignment: Alignment.centerLeft, child: image);
  }
  return Align(
    alignment: Alignment.centerLeft,
    child: Semantics(
      button: true,
      label: imagePreviewSemanticsLabel,
      child: InkWell(
        onTap: onImagePress,
        borderRadius: BorderRadius.circular(8),
        child: image,
      ),
    ),
  );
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
                          buildStatisticListTableCell(
                            col: columns[i],
                            raw: row[columns[i].field] ?? '',
                            textStyle: theme.typography.body.sm,
                            compactImage: false,
                            imagePreviewSemanticsLabel: l10n.dictImagePreview,
                            onImagePress:
                                columns[i].type == StatisticFieldType.image
                                ? () {
                                    final href =
                                        (row[columns[i].field] ?? '').trim();
                                    final u = Uri.tryParse(href);
                                    if (u == null || u.scheme != 'https') {
                                      return;
                                    }
                                    AppHaptics.light();
                                    unawaited(
                                      showImagePreview(
                                        sheetContext,
                                        urls: [href],
                                      ),
                                    );
                                  }
                                : null,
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