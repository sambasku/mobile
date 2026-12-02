import 'dart:math' as math;

import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// Editor crop awalan/akhiran: waveform + [RangeSlider].
///
/// Dipakai sheet pelafalan kata dan sheet rekam thread (Jinye/chat/komen/dll).
class AudioTrimEditor extends StatelessWidget {
  const AudioTrimEditor({
    super.key,
    required this.peaks,
    required this.totalSec,
    required this.range,
    required this.onChanged,
    this.minSelectionSec = 0.3,
    this.enabled = true,
    this.busy = false,
  });

  final List<double> peaks;
  final double totalSec;
  final RangeValues range;
  final ValueChanged<RangeValues> onChanged;
  final double minSelectionSec;
  final bool enabled;
  final bool busy;

  static String formatSec(double sec) {
    if (sec < 10) return sec.toStringAsFixed(1);
    return sec.round().toString();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);
    final selectionSec = (range.end - range.start).clamp(0.0, totalSec);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.dictRecTrim,
          style: theme.typography.body.sm.copyWith(fontWeight: FontWeight.w700),
        ),
        const Gap(4),
        Text(
          busy
              ? l10n.dictRecPreparingEditor
              : '${l10n.dictRecTrimRange(formatSec(selectionSec), formatSec(totalSec))} '
                    '${l10n.dictRecTrimSelectionLabel}',
          style: theme.typography.body.sm.copyWith(
            color: theme.colors.mutedForeground,
          ),
        ),
        if (!busy && totalSec > 0) ...[
          const Gap(8),
          SizedBox(
            height: 64,
            width: double.infinity,
            child: CustomPaint(
              painter: _TrimWaveformPainter(
                peaks: peaks,
                selectionStart: totalSec <= 0
                    ? 0
                    : (range.start / totalSec).clamp(0.0, 1.0),
                selectionEnd: totalSec <= 0
                    ? 1
                    : (range.end / totalSec).clamp(0.0, 1.0),
                barColor: theme.colors.mutedForeground.withValues(alpha: 0.35),
                selectedColor: theme.colors.primary,
                trackColor: theme.colors.secondary,
              ),
            ),
          ),
          if (peaks.isEmpty) ...[
            const Gap(4),
            Text(
              l10n.dictRecWaveformUnavailable,
              style: theme.typography.body.xs.copyWith(
                color: theme.colors.mutedForeground,
              ),
            ),
          ],
          // RangeSlider butuh ancestor Material (Forui sheet tidak punya).
          Material(
            type: MaterialType.transparency,
            child: RangeSlider(
              values: range,
              min: 0,
              max: totalSec <= 0 ? 1 : totalSec,
              divisions: (totalSec * 20).clamp(10, 600).round(),
              labels: RangeLabels(
                formatSec(range.start),
                formatSec(range.end),
              ),
              onChanged: !enabled
                  ? null
                  : (v) {
                      if (v.end - v.start < minSelectionSec) return;
                      onChanged(v);
                    },
            ),
          ),
        ],
      ],
    );
  }
}

class _TrimWaveformPainter extends CustomPainter {
  _TrimWaveformPainter({
    required this.peaks,
    required this.selectionStart,
    required this.selectionEnd,
    required this.barColor,
    required this.selectedColor,
    required this.trackColor,
  });

  final List<double> peaks;
  final double selectionStart;
  final double selectionEnd;
  final Color barColor;
  final Color selectedColor;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(8)),
      Paint()..color = trackColor.withValues(alpha: 0.5),
    );

    if (peaks.isEmpty || size.width <= 0 || size.height <= 0) return;

    final n = peaks.length;
    const gap = 1.0;
    final barW = math.max(1.0, (size.width - gap * (n - 1)) / n);
    final midY = size.height / 2;
    final maxH = size.height * 0.85;

    for (var i = 0; i < n; i++) {
      final t = (i + 0.5) / n;
      final inSel = t >= selectionStart && t <= selectionEnd;
      final h = math.max(2.0, peaks[i] * maxH);
      final x = i * (barW + gap);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(x + barW / 2, midY),
            width: barW,
            height: h,
          ),
          const Radius.circular(1),
        ),
        Paint()
          ..color = inSel ? selectedColor : barColor
          ..style = PaintingStyle.fill,
      );
    }

    final edge = Paint()
      ..color = selectedColor
      ..strokeWidth = 2;
    canvas.drawLine(
      Offset(selectionStart * size.width, 0),
      Offset(selectionStart * size.width, size.height),
      edge,
    );
    canvas.drawLine(
      Offset(selectionEnd * size.width, 0),
      Offset(selectionEnd * size.width, size.height),
      edge,
    );
  }

  @override
  bool shouldRepaint(covariant _TrimWaveformPainter oldDelegate) {
    return oldDelegate.peaks != peaks ||
        oldDelegate.selectionStart != selectionStart ||
        oldDelegate.selectionEnd != selectionEnd ||
        oldDelegate.barColor != barColor ||
        oldDelegate.selectedColor != selectedColor ||
        oldDelegate.trackColor != trackColor;
  }
}
