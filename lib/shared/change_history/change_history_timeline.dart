import 'package:dio/dio.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../core/utils/format_datetime.dart';
import '../../l10n/app_localizations.dart';
import 'change_history_controller.dart';
import 'change_history_models.dart';
import 'change_history_values.dart';

/// Timeline riwayat perubahan: lingkaran bercentang di kiri, tanggal lalu
/// judul lalu keterangan di kanan. Tidak scroll sendiri: taruh di dalam
/// `ListView` halaman.
class ChangeHistoryTimeline extends ConsumerWidget {
  const ChangeHistoryTimeline({
    super.key,
    required this.path,
    required this.notFoundTitle,
    required this.emptyHint,
  });

  /// Path endpoint (`wordChangeHistoryPath`, `placeChangeHistoryPath`, dst).
  final String path;
  final String notFoundTitle;
  final String emptyHint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = changeHistoryControllerProvider(path);
    final async = ref.watch(provider);
    return async.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(child: FCircularProgress()),
      ),
      error: (e, _) {
        if (e is DioException && e.response?.statusCode == 404) {
          return _StateMessage(
            icon: FLucideIcons.searchX,
            title: notFoundTitle,
            subtitle: l10n.historyUnavailable,
          );
        }
        return Column(
          children: [
            _StateMessage(
              icon: FLucideIcons.circleAlert,
              title: l10n.historyLoadFailed,
              subtitle: l10n.historyRetryHint,
            ),
            const Gap(12),
            FButton(
              variant: FButtonVariant.outline,
              onPress: () => ref.invalidate(provider),
              child: Text(l10n.historyRetry),
            ),
          ],
        );
      },
      data: (state) {
        if (state.items.isEmpty) {
          return _StateMessage(
            icon: FLucideIcons.history,
            title: l10n.historyEmpty,
            subtitle: emptyHint,
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < state.items.length; i++)
              _TimelineRow(
                key: ValueKey(state.items[i].id),
                entry: state.items[i],
                isFirst: i == 0,
                isLast: i == state.items.length - 1 && !state.hasMore,
              ),
            if (state.hasMore)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: FButton(
                  variant: FButtonVariant.outline,
                  onPress: state.isLoadingMore
                      ? null
                      : () => ref.read(provider.notifier).loadMore(),
                  prefix: state.isLoadingMore
                      ? const FCircularProgress(size: .sm)
                      : null,
                  child: Text(l10n.historyLoadMore),
                ),
              ),
          ],
        );
      },
    );
  }
}

const _maxInlineFields = 3;

/// Baris teks diff saat ringkas.
const _collapsedLines = 5;

class _TimelineRow extends StatefulWidget {
  const _TimelineRow({
    super.key,
    required this.entry,
    required this.isFirst,
    required this.isLast,
  });

  final ChangeHistoryEntry entry;
  final bool isFirst;
  final bool isLast;

  @override
  State<_TimelineRow> createState() => _TimelineRowState();
}

class _TimelineRowState extends State<_TimelineRow> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);
    final entry = widget.entry;
    final fields = _visibleFields(entry, l10n);
    final shown = _expanded ? fields : fields.take(_maxInlineFields).toList();
    final hidden = fields.length - shown.length;

    final actor = entry.actorLabel ?? l10n.historySystem;
    final title = entry.actionLabel.isNotEmpty
        ? entry.actionLabel
        : _fallbackTitle(entry, l10n);
    final suggestedBy = entry.suggestedByLabel;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Rail(isFirst: widget.isFirst, isLast: widget.isLast),
          const Gap(8),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: widget.isLast ? 0 : 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.typography.body.xs.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Gap(2),
                  Text(
                    '${_timelineDate(entry.when)} · ${l10n.historyByActor(actor)}',
                    style: theme.typography.body.xs2.copyWith(
                      color: theme.colors.mutedForeground,
                    ),
                  ),
                  if (entry.fromSuggestion) ...[
                    const Gap(4),
                    Text(
                      suggestedBy != null && suggestedBy != actor
                          ? l10n.historySuggestedBy(suggestedBy)
                          : l10n.historyFromSuggestion,
                      style: theme.typography.body.xs2.copyWith(
                        color: theme.colors.mutedForeground,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  if (_showReason(entry.reason, fields.isNotEmpty)) ...[
                    const Gap(6),
                    Text(
                      l10n.historyReasonLine(entry.reason!),
                      style: theme.typography.body.xs2,
                    ),
                  ],
                  if (entry.reviewComment != null) ...[
                    const Gap(2),
                    Text(
                      l10n.historyReviewerNoteLine(entry.reviewComment!),
                      style: theme.typography.body.xs2.copyWith(
                        color: theme.colors.mutedForeground,
                      ),
                    ),
                  ],
                  for (final f in shown) _FieldDiff(field: f, entry: entry),
                  if (fields.length > _maxInlineFields)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: FButton(
                        variant: FButtonVariant.ghost,
                        size: FButtonSizeVariant.sm,
                        onPress: () => setState(() => _expanded = !_expanded),
                        child: Text(
                          _expanded
                              ? l10n.historyShowLess
                              : l10n.historyShowMoreChanges(hidden),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Hanya field yang bermakna untuk pembaca: bukan ID teknis, nilai tidak
  /// kosong setelah dibersihkan.
  List<_ResolvedField> _visibleFields(
    ChangeHistoryEntry entry,
    AppLocalizations l10n,
  ) {
    final out = <_ResolvedField>[];
    for (final f in entry.fields) {
      if (isTechnicalChangeField(f.field)) continue;
      final rawOld = friendlyChangeValue(f.displayOld, l10n);
      final rawNew = friendlyChangeValue(f.displayNew, l10n);
      // "-" = tidak ada nilai (data baru atau nilai dikosongkan).
      final oldValue = (rawOld == null || rawOld == '-') ? null : rawOld;
      final newValue = (rawNew == null || rawNew == '-') ? null : rawNew;
      if (oldValue == null && newValue == null) continue;
      out.add(
        _ResolvedField(
          label: changeHistoryFieldLabel(
            field: f.field,
            entity: f.entity,
            serverLabel: f.label,
            l10n: l10n,
          ),
          context: f.context,
          changeKind: f.changeKind,
          oldValue: oldValue,
          newValue: newValue,
        ),
      );
    }
    return out;
  }

  String _fallbackTitle(ChangeHistoryEntry entry, AppLocalizations l10n) {
    if (entry.isDuplicateVote) return l10n.historyDuplicateConfirm;
    if (entry.fromSuggestion) return l10n.historyFromSuggestion;
    return l10n.historyDirectEdit;
  }
}

/// Alasan yang hanya judul kategori ("Ubah kelas kata") tidak ditampilkan
/// kalau diff sebelum/sesudah sudah ada. Detail setelah titik dua tetap tampil.
bool _showReason(String? reason, bool hasDiff) {
  if (reason == null || reason.trim().isEmpty) return false;
  if (!hasDiff) return true;
  return reason.contains(':');
}

/// `27 Nov 2026` dari `formatDateTime` (`27 Nov 2026 09:14`).
String _timelineDate(DateTime? when) {
  if (when == null) return '-';
  final parts = formatDateTime(when).split(' ');
  if (parts.length < 3) return formatDateTime(when);
  return '${parts[0]} ${parts[1]} ${parts[2]}';
}

class _Rail extends StatelessWidget {
  const _Rail({required this.isFirst, required this.isLast});

  final bool isFirst;
  final bool isLast;

  static const _dot = 16.0;
  static const _top = 1.0;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return SizedBox(
      width: _dot,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          if (!(isFirst && isLast))
            Positioned(
              top: isFirst ? _top + _dot / 2 : 0,
              bottom: isLast ? null : 0,
              height: isLast ? _top + _dot / 2 : null,
              width: 1.5,
              child: ColoredBox(color: theme.colors.border),
            ),
          Padding(
            padding: const EdgeInsets.only(top: _top),
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.colors.primary,
              ),
              child: SizedBox(
                width: _dot,
                height: _dot,
                child: Icon(
                  FLucideIcons.check,
                  size: 10,
                  color: theme.colors.primaryForeground,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResolvedField {
  const _ResolvedField({
    required this.label,
    required this.oldValue,
    required this.newValue,
    this.context,
    this.changeKind,
  });

  final String label;
  final String? context;
  final String? changeKind;
  final String? oldValue;
  final String? newValue;
}

enum _DiffMode { updated, added, removed, single }

/// Ikon status field (+/−) dengan latar tipas warna aksen.
class _FieldDiffStatusIcon extends StatelessWidget {
  const _FieldDiffStatusIcon({
    required this.icon,
    required this.color,
    required this.semanticLabel,
  });

  final IconData icon;
  final Color color;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Icon(icon, size: 12, color: color, semanticLabel: semanticLabel),
      ),
    );
  }
}

class _FieldDiff extends StatefulWidget {
  const _FieldDiff({required this.field, required this.entry});

  final _ResolvedField field;
  final ChangeHistoryEntry entry;

  @override
  State<_FieldDiff> createState() => _FieldDiffState();
}

class _FieldDiffState extends State<_FieldDiff> {
  bool _textExpanded = false;

  /// Blok teks (0 tunggal, 1 sebelum, 2 sesudah) yang terpotong saat ringkas.
  final _clamped = <int>{};

  _DiffMode _resolveMode() {
    final field = widget.field;
    if (widget.entry.isDuplicateVote || field.changeKind == 'media_updated') {
      return _DiffMode.single;
    }
    if (field.changeKind == 'removed' ||
        (field.oldValue != null && field.newValue == null)) {
      return _DiffMode.removed;
    }
    if (field.changeKind == 'added' ||
        (field.oldValue == null && field.newValue != null)) {
      return _DiffMode.added;
    }
    return _DiffMode.updated;
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);
    final field = widget.field;
    final mode = _resolveMode();
    final oldValue = field.oldValue;
    final newValue = field.newValue;

    final bodyStyle = theme.typography.body.xs2;
    final mutedStyle = bodyStyle.copyWith(color: theme.colors.mutedForeground);
    // Satu blok teks (single/added/removed) atau dua blok (Sebelum/Sesudah).
    InlineSpan? only;
    InlineSpan? before;
    InlineSpan? after;
    if ((mode == _DiffMode.single || mode == _DiffMode.added) &&
        newValue != null) {
      only = TextSpan(text: newValue, style: bodyStyle);
    } else if (mode == _DiffMode.removed && oldValue != null) {
      only = TextSpan(
        text: oldValue,
        style: mutedStyle.copyWith(decoration: TextDecoration.lineThrough),
      );
    } else if (oldValue != null && newValue != null) {
      before = _diffSpan(
        context,
        text: oldValue,
        other: newValue,
        isBefore: true,
      );
      after = _diffSpan(
        context,
        text: newValue,
        other: oldValue,
        isBefore: false,
      );
    }

    // Tombol hanya muncul kalau teks benar-benar terpotong saat ringkas,
    // jadi "Selengkapnya"/"Ringkas" selalu mengubah tampilan (#501).
    // Tanpa FCard: border kartu mengganggu (#514).
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Builder(
        builder: (context) {
          final isLong = _clamped.isNotEmpty;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      field.label,
                      style: theme.typography.body.xs2.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.colors.foreground,
                      ),
                    ),
                  ),
                  if (mode == _DiffMode.added)
                    _FieldDiffStatusIcon(
                      icon: FLucideIcons.plus,
                      color: theme.colors.primary,
                      semanticLabel: l10n.historyBadgeAdded,
                    )
                  else if (mode == _DiffMode.removed)
                    _FieldDiffStatusIcon(
                      icon: FLucideIcons.minus,
                      color: theme.colors.destructive,
                      semanticLabel: l10n.historyBadgeRemoved,
                    ),
                ],
              ),
              if (field.context != null) ...[
                const Gap(2),
                Text(
                  field.context!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.typography.body.xs2.copyWith(
                    color: theme.colors.mutedForeground,
                  ),
                ),
              ],
              const Gap(4),
              if (only != null)
                _ClampedText(
                  span: only,
                  expanded: _textExpanded,
                  onClamped: (v) => _setClamped(0, v),
                )
              else if (before != null && after != null) ...[
                _DiffSideBlock(
                  label: l10n.historyLabelBefore,
                  accentColor: theme.colors.destructive,
                  child: _ClampedText(
                    span: before,
                    expanded: _textExpanded,
                    onClamped: (v) => _setClamped(1, v),
                  ),
                ),
                const Gap(6),
                _DiffSideBlock(
                  label: l10n.historyLabelAfter,
                  accentColor: theme.colors.primary,
                  child: _ClampedText(
                    span: after,
                    expanded: _textExpanded,
                    onClamped: (v) => _setClamped(2, v),
                  ),
                ),
              ],
              if (isLong) ...[
                const Gap(4),
                FButton(
                  variant: FButtonVariant.ghost,
                  size: FButtonSizeVariant.sm,
                  onPress: () => setState(() => _textExpanded = !_textExpanded),
                  child: Text(
                    _textExpanded
                        ? l10n.historyCollapseText
                        : l10n.historyExpandText,
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  /// Teks Sebelum/Sesudah; teks panjang diberi highlight kata yang beda.
  InlineSpan _diffSpan(
    BuildContext context, {
    required String text,
    required String other,
    required bool isBefore,
  }) {
    final theme = context.theme;
    final useWordDiff = text.length > 60 || other.length > 60;
    if (!useWordDiff) {
      return TextSpan(
        text: text,
        style: isBefore
            ? theme.typography.body.xs2.copyWith(
                color: theme.colors.mutedForeground,
                decoration: TextDecoration.lineThrough,
              )
            : theme.typography.body.xs2,
      );
    }

    return TextSpan(
      children: _buildWordDiffSpans(
        oldText: isBefore ? text : other,
        newText: isBefore ? other : text,
        isBefore: isBefore,
        baseStyle: isBefore
            ? theme.typography.body.xs2.copyWith(
                color: theme.colors.mutedForeground,
              )
            : theme.typography.body.xs2,
        highlightStyle: isBefore
            ? theme.typography.body.xs2.copyWith(
                color: theme.colors.destructive,
                backgroundColor: theme.colors.destructive.withValues(
                  alpha: 0.12,
                ),
                decoration: TextDecoration.lineThrough,
              )
            : theme.typography.body.xs2.copyWith(
                fontWeight: FontWeight.w600,
                backgroundColor: theme.colors.primary.withValues(alpha: 0.14),
              ),
      ),
    );
  }

  void _setClamped(int block, bool clamped) {
    if (clamped ? _clamped.add(block) : _clamped.remove(block)) {
      setState(() {});
    }
  }
}

/// Teks maksimal [_collapsedLines] baris saat ringkas; melapor ke induk kalau
/// benar-benar terpotong supaya tombol "Selengkapnya" tidak muncul sia-sia.
class _ClampedText extends StatefulWidget {
  const _ClampedText({
    required this.span,
    required this.expanded,
    required this.onClamped,
  });

  final InlineSpan span;
  final bool expanded;
  final ValueChanged<bool> onClamped;

  @override
  State<_ClampedText> createState() => _ClampedTextState();
}

class _ClampedTextState extends State<_ClampedText> {
  @override
  Widget build(BuildContext context) {
    if (!widget.expanded) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _report());
    }
    return Text.rich(
      widget.span,
      maxLines: widget.expanded ? null : _collapsedLines,
      overflow: widget.expanded ? TextOverflow.visible : TextOverflow.ellipsis,
    );
  }

  void _report() {
    if (!mounted) return;
    RenderParagraph? paragraph;
    void find(RenderObject o) {
      if (paragraph != null) return;
      if (o is RenderParagraph) {
        paragraph = o;
      } else {
        o.visitChildren(find);
      }
    }

    final root = context.findRenderObject();
    if (root == null || !root.attached) return;
    find(root);
    final p = paragraph;
    if (p != null && p.hasSize) widget.onClamped(p.didExceedMaxLines);
  }
}

class _DiffSideBlock extends StatelessWidget {
  const _DiffSideBlock({
    required this.label,
    required this.accentColor,
    required this.child,
  });

  final String label;
  final Color accentColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: accentColor, width: 2)),
      ),
      child: Padding(
        padding: const EdgeInsets.only(left: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.typography.body.xs2.copyWith(
                color: theme.colors.mutedForeground,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Gap(2),
            child,
          ],
        ),
      ),
    );
  }
}

/// Highlight perbedaan kata pada teks panjang memakai LCS ringan.
List<InlineSpan> _buildWordDiffSpans({
  required String oldText,
  required String newText,
  required bool isBefore,
  required TextStyle baseStyle,
  required TextStyle highlightStyle,
}) {
  final oldTokens = oldText.split(RegExp(r'\s+'));
  final newTokens = newText.split(RegExp(r'\s+'));
  // Batasi ukuran tabel LCS agar tetap instan di frame UI.
  if (oldTokens.length > 100 || newTokens.length > 100) {
    return [TextSpan(text: isBefore ? oldText : newText, style: baseStyle)];
  }

  final m = oldTokens.length;
  final n = newTokens.length;
  final dp = List.generate(m + 1, (_) => List<int>.filled(n + 1, 0));
  for (var i = m - 1; i >= 0; i--) {
    for (var j = n - 1; j >= 0; j--) {
      if (oldTokens[i] == newTokens[j]) {
        dp[i][j] = dp[i + 1][j + 1] + 1;
      } else {
        dp[i][j] = dp[i + 1][j] >= dp[i][j + 1] ? dp[i + 1][j] : dp[i][j + 1];
      }
    }
  }

  final matchedOld = List<bool>.filled(m, false);
  final matchedNew = List<bool>.filled(n, false);
  var i = 0;
  var j = 0;
  while (i < m && j < n) {
    if (oldTokens[i] == newTokens[j]) {
      matchedOld[i] = true;
      matchedNew[j] = true;
      i++;
      j++;
    } else if (dp[i + 1][j] >= dp[i][j + 1]) {
      i++;
    } else {
      j++;
    }
  }

  final tokens = isBefore ? oldTokens : newTokens;
  final matched = isBefore ? matchedOld : matchedNew;
  final spans = <InlineSpan>[];
  for (var idx = 0; idx < tokens.length; idx++) {
    final suffix = idx == tokens.length - 1 ? '' : ' ';
    spans.add(
      TextSpan(
        text: '${tokens[idx]}$suffix',
        style: matched[idx] ? baseStyle : highlightStyle,
      ),
    );
  }
  return spans;
}

class _StateMessage extends StatelessWidget {
  const _StateMessage({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 8),
      child: Column(
        children: [
          Icon(icon, size: 36, color: theme.colors.mutedForeground),
          const Gap(12),
          Text(
            title,
            style: theme.typography.body.md.copyWith(
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          const Gap(6),
          Text(
            subtitle,
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
              height: 1.35,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
