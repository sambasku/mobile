import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

/// Slot kosong bergaya lemma word detail: dashed border + imagePlus + label.
/// Dipakai CTA "Tambah foto/cover/poster" saat belum ada gambar.
class EmptyImageCtaSlot extends StatelessWidget {
  const EmptyImageCtaSlot({
    super.key,
    required this.width,
    required this.height,
    required this.label,
    required this.onPress,
    this.enabled = true,
    this.iconSize = 20,
    this.labelFontSize = 10,
  });

  final double width;
  final double height;
  final String label;
  final VoidCallback onPress;
  final bool enabled;
  final double iconSize;
  final double labelFontSize;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: FTappable(
        onPress: enabled ? onPress : null,
        child: SizedBox(
          width: width,
          height: height,
          child: CustomPaint(
            painter: DashedRRectBorderPainter(
              color: theme.colors.mutedForeground.withValues(alpha: 0.45),
              radius: 12,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: theme.colors.secondary.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      FLucideIcons.imagePlus,
                      size: iconSize,
                      color: theme.colors.mutedForeground,
                    ),
                    const Gap(4),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.typography.body.xs.copyWith(
                        fontSize: labelFontSize,
                        height: 1.15,
                        color: theme.colors.mutedForeground,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Painter border dashed rounded - diekspor untuk slot CTA gambar kosong.
class DashedRRectBorderPainter extends CustomPainter {
  const DashedRRectBorderPainter({
    required this.color,
    required this.radius,
  });

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(radius),
        ),
      );
    const dashLength = 4.0;
    const gapLength = 3.0;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = (distance + dashLength).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashLength + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(covariant DashedRRectBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}
