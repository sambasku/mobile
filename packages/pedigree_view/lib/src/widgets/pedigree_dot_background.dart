import 'dart:ui';

import 'package:flutter/widgets.dart';

import '../theme/pedigree_view_theme.dart';

class PedigreeDotBackground extends StatelessWidget {
  const PedigreeDotBackground({
    super.key,
    required this.theme,
    this.gridStep = 14,
    this.dotRadius = 0.55,
  });

  final PedigreeViewTheme theme;
  final double gridStep;
  final double dotRadius;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: theme.paperColor,
      child: CustomPaint(
        painter: _PedigreeDotGridPainter(
          dotColor: theme.dotColor,
          step: gridStep,
          radius: dotRadius,
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _PedigreeDotGridPainter extends CustomPainter {
  const _PedigreeDotGridPainter({
    required this.dotColor,
    required this.step,
    required this.radius,
  });

  final Color dotColor;
  final double step;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = dotColor;
    var y = step / 2;
    while (y < size.height) {
      var x = step / 2;
      while (x < size.width) {
        canvas.drawCircle(Offset(x, y), radius, paint);
        x += step;
      }
      y += step;
    }
  }

  @override
  bool shouldRepaint(covariant _PedigreeDotGridPainter oldDelegate) {
    return oldDelegate.dotColor != dotColor ||
        oldDelegate.step != step ||
        oldDelegate.radius != radius;
  }
}
