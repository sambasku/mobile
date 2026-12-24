import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/f_colors_x.dart';

/// Satu baris "Tambah info lain".
class ContributeInfoRow {
  const ContributeInfoRow({
    required this.title,
    required this.hint,
    required this.onTap,
    this.summary,
    this.error,
    this.child,
  });

  final String title;

  /// Contoh isi, tampil selama baris masih kosong.
  final String hint;

  /// Ringkasan isi. Null = belum diisi.
  final String? summary;
  final String? error;
  final VoidCallback? onTap;

  /// Isi yang terbuka di dalam baris (gambar), bukan di panel.
  final Widget? child;
}

/// Kartu berisi baris info opsional. Tiap baris membuka panelnya sendiri.
class ContributeInfoRows extends StatelessWidget {
  const ContributeInfoRows({super.key, required this.rows});

  final List<ContributeInfoRow> rows;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Material(
      color: theme.colors.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0)
              Divider(height: 1, thickness: 1, color: theme.colors.border),
            _InfoRowTile(row: rows[i]),
          ],
        ],
      ),
    );
  }
}

class _InfoRowTile extends StatelessWidget {
  const _InfoRowTile({required this.row});

  final ContributeInfoRow row;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final summary = row.summary;
    final error = row.error;
    final filled = summary != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: row.onTap != null,
          child: InkWell(
            onTap: row.onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          row.title,
                          style: theme.typography.body.sm.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Gap(2),
                        Text(
                          summary ?? row.hint,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.typography.body.xs.copyWith(
                            color: filled
                                ? theme.colors.foreground
                                : theme.colors.mutedForeground,
                          ),
                        ),
                        if (error != null && error.isNotEmpty) ...[
                          const Gap(2),
                          Text(
                            error,
                            style: theme.typography.body.xs.copyWith(
                              color: theme.colors.error,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const Gap(12),
                  Icon(
                    filled ? FLucideIcons.check : FLucideIcons.plus,
                    size: 18,
                    color: filled
                        ? theme.colors.success
                        : theme.colors.mutedForeground,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (row.child != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            child: row.child,
          ),
      ],
    );
  }
}
