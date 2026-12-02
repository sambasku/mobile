import 'dart:math' as math;

import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

/// Grafik batang waveform (pola sama editor audio lemma / player thread).
///
/// [progress] 0..1 mewarnai batang kiri (posisi putar). Null = siluet idle
/// (semua [barColor]). [isPlaying] menghidupkan goyangan batang halus.
class AudioWaveform extends StatefulWidget {
  const AudioWaveform({
    super.key,
    required this.peaks,
    this.progress,
    this.height = 64,
    this.barColor,
    this.selectedColor,
    this.trackColor,
    this.isPlaying = false,
    this.showTrack = true,
  });

  final List<double> peaks;
  final double? progress;
  final double height;
  final Color? barColor;
  final Color? selectedColor;
  final Color? trackColor;
  final bool isPlaying;

  /// Kotak latar di belakang batang. Matikan untuk waveform di luar container.
  final bool showTrack;

  @override
  State<AudioWaveform> createState() => _AudioWaveformState();
}

class _AudioWaveformState extends State<AudioWaveform>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncPulse();
  }

  @override
  void didUpdateWidget(covariant AudioWaveform oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isPlaying != widget.isPlaying) {
      _syncPulse();
    }
  }

  void _syncPulse() {
    final disable = MediaQuery.disableAnimationsOf(context);
    if (widget.isPlaying && !disable) {
      if (!_pulse.isAnimating) {
        _pulse.repeat();
      }
    } else {
      _pulse.stop();
      _pulse.value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final barColor =
        widget.barColor ?? theme.colors.mutedForeground.withValues(alpha: 0.35);
    final selectedColor = widget.selectedColor ?? theme.colors.primary;
    final trackColor = widget.trackColor ?? theme.colors.secondary;

    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (context, _) {
          return CustomPaint(
            painter: _AudioWaveformPainter(
              peaks: widget.peaks,
              progress: widget.progress,
              phase: _pulse.value,
              isPlaying: widget.isPlaying &&
                  !MediaQuery.disableAnimationsOf(context),
              showTrack: widget.showTrack,
              barColor: barColor,
              selectedColor: selectedColor,
              trackColor: trackColor,
            ),
          );
        },
      ),
    );
  }
}

class _AudioWaveformPainter extends CustomPainter {
  _AudioWaveformPainter({
    required this.peaks,
    required this.progress,
    required this.phase,
    required this.isPlaying,
    required this.showTrack,
    required this.barColor,
    required this.selectedColor,
    required this.trackColor,
  });

  final List<double> peaks;
  final double? progress;
  final double phase;
  final bool isPlaying;
  final bool showTrack;
  final Color barColor;
  final Color selectedColor;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (showTrack) {
      final rect = Offset.zero & size;
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(10)),
        Paint()..color = trackColor.withValues(alpha: 0.35),
      );
    }

    if (peaks.isEmpty || size.width <= 0 || size.height <= 0) return;

    final n = peaks.length;
    const gap = 2.0;
    final barW = math.max(2.0, (size.width - gap * (n - 1)) / n);
    final midY = size.height / 2;
    final maxH = size.height * 0.88;
    final prog = progress;
    final twoPi = math.pi * 2;

    for (var i = 0; i < n; i++) {
      final t = (i + 0.5) / n;
      final active = prog == null ? false : t <= prog;
      final base = peaks[i];
      // Goyangan lembut hanya di zona yang sudah diputar (+ lookahead kecil).
      final live =
          isPlaying && (prog == null || t <= (prog + 0.06).clamp(0.0, 1.0));
      final wobble = live
          ? 0.72 +
              0.28 * math.sin(phase * twoPi * (0.9 + base * 0.5) + i * 0.4)
          : 1.0;
      final h = math.max(3.0, base * maxH * wobble);
      final x = i * (barW + gap);
      final color = prog == null
          ? barColor
          : (active ? selectedColor : barColor);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(x + barW / 2, midY),
            width: barW,
            height: h,
          ),
          Radius.circular(barW / 2),
        ),
        Paint()
          ..color = color
          ..style = PaintingStyle.fill,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AudioWaveformPainter oldDelegate) {
    return oldDelegate.peaks != peaks ||
        oldDelegate.progress != progress ||
        oldDelegate.phase != phase ||
        oldDelegate.isPlaying != isPlaying ||
        oldDelegate.showTrack != showTrack ||
        oldDelegate.barColor != barColor ||
        oldDelegate.selectedColor != selectedColor ||
        oldDelegate.trackColor != trackColor;
  }
}
