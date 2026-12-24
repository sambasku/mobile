import 'dart:math' as math;

import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/merangkai_models.dart';

/// Hasil akhir mode tantangan: membal sekali, plus percikan saat menang.
class MerangkaiResultPanel extends StatefulWidget {
  const MerangkaiResultPanel({super.key, required this.session});

  final MerangkaiSession session;

  @override
  State<MerangkaiResultPanel> createState() => _MerangkaiResultPanelState();
}

class _MerangkaiResultPanelState extends State<MerangkaiResultPanel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fx = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );
  late final Animation<double> _pop = Tween(begin: 0.4, end: 1.0)
      .chain(
        CurveTween(curve: const Interval(0, 0.35, curve: Curves.easeOutBack)),
      )
      .animate(_fx);
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _fx.value = 1;
    } else {
      _fx.forward();
    }
  }

  @override
  void dispose() {
    _fx.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.theme.colors;
    final typography = context.theme.typography;
    final session = widget.session;
    final won = session.status == 'won';
    final accent = won ? colors.primary : colors.mutedForeground;

    return CustomPaint(
      painter: won
          ? _SparkPainter(
              animation: _fx,
              colors: [
                colors.primary,
                const Color(0xFFF59E0B),
                const Color(0xFF6AAA64),
              ],
            )
          : null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ScaleTransition(
            scale: _pop,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.16),
                shape: BoxShape.circle,
              ),
              child: Icon(
                won ? FLucideIcons.trophy : FLucideIcons.timerOff,
                size: 32,
                color: accent,
              ),
            ),
          ),
          const Gap(10),
          Text(
            won ? l10n.merangkaiWinTitle : l10n.merangkaiLoseTitle,
            textAlign: TextAlign.center,
            style: typography.body.lg.copyWith(fontWeight: FontWeight.w800),
          ),
          const Gap(4),
          Text(
            won
                ? l10n.merangkaiWinSubtitle(
                    session.foundCount,
                    session.secondsRemaining ?? 0,
                  )
                : l10n.merangkaiLoseSubtitle(
                    session.foundCount,
                    session.target ?? 5,
                  ),
            textAlign: TextAlign.center,
            style: typography.body.sm.copyWith(color: colors.mutedForeground),
          ),
        ],
      ),
    );
  }
}

/// Percikan menyebar dari ikon piala lalu jatuh dan memudar.
class _SparkPainter extends CustomPainter {
  _SparkPainter({required this.animation, required this.colors})
    : super(repaint: animation);

  static const _count = 28;

  final Animation<double> animation;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    if (!animation.isAnimating) return;
    final t = animation.value;
    final origin = Offset(size.width / 2, 30);
    final spread = Curves.easeOutCubic.transform(t);
    for (var i = 0; i < _count; i++) {
      final angle = 2 * math.pi * i / _count + (i.isOdd ? 0.12 : 0);
      final reach = 70.0 + 14 * (i % 5);
      final center =
          origin +
          Offset(
            math.cos(angle) * reach * spread,
            math.sin(angle) * reach * spread + 50 * t * t,
          );
      canvas
        ..save()
        ..translate(center.dx, center.dy)
        ..rotate(angle + t * 5)
        ..drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-3, -2, 6, 4),
            const Radius.circular(1.5),
          ),
          Paint()
            ..color = colors[i % colors.length].withValues(
              alpha: (1 - t).clamp(0.0, 1.0),
            ),
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(covariant _SparkPainter old) => old.animation != animation;
}
