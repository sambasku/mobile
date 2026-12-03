import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Material, MaterialType;

import '../layout/pedigree_layout_metrics.dart';
import '../theme/pedigree_view_theme.dart';
import 'pedigree_node_action_bar.dart';
import 'pedigree_node_build_context.dart';
import 'pedigree_node_tap_target.dart';

/// Kartu node: foto selebar kartu, nama, baris fakta, garis aksen di dasar.
class PedigreeDefaultNodeCard extends StatelessWidget {
  const PedigreeDefaultNodeCard({
    super.key,
    required this.theme,
    required this.node,
    required this.avatarBuilder,
    this.onLongPress,
    this.selectedActions = const [],
  });

  final PedigreeViewTheme theme;
  final PedigreeNodeBuildContext node;
  final PedigreeAvatarBuilder avatarBuilder;
  final VoidCallback? onLongPress;
  final List<PedigreeNodeAction> selectedActions;

  @override
  Widget build(BuildContext context) {
    final highlighted = node.isSelected;
    final showFocal = node.isFocal;
    final showToolbar = node.isSelected && selectedActions.isNotEmpty;
    final person = node.person;
    final age = person.ageLabel?.trim();
    final born = person.birthDateLabel?.trim();

    final nameStyle = theme.nameTextStyle.copyWith(
      fontSize: 11,
      fontWeight: FontWeight.w700,
      color: theme.foreground,
      height: 1.1,
    );
    final metaStyle = theme.secondaryTextStyle.copyWith(
      fontSize: 9,
      fontWeight: FontWeight.w500,
      color: theme.foreground,
      height: 1.1,
    );

    final photo = SizedBox(
      width: kPedigreeNodeWidth,
      height: kPedigreePhotoHeight,
      child: avatarBuilder(
        context,
        node.personId,
        const Size(kPedigreeNodeWidth, kPedigreePhotoHeight),
      ),
    );

    final body = Padding(
      padding: const EdgeInsets.fromLTRB(
        kPedigreeLabelPaddingH,
        kPedigreeContentPaddingV,
        kPedigreeLabelPaddingH,
        kPedigreeContentPaddingV,
      ),
      child: Column(
        children: [
          SizedBox(
            height: kPedigreePrimaryLabelHeight,
            child: Center(
              child: Text(
                person.primaryLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: nameStyle,
              ),
            ),
          ),
          const SizedBox(height: kPedigreeLabelGap),
          SizedBox(
            height: kPedigreeMetaRowHeight,
            child: Row(
              children: [
                if (age != null && age.isNotEmpty)
                  _AgeLabel(label: age, style: metaStyle),
                if (born != null && born.isNotEmpty) ...[
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      born,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                      style: metaStyle,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );

    final stripe = ColoredBox(
      color: person.accentColor ?? theme.border,
      child: const SizedBox(
        width: kPedigreeNodeWidth,
        height: kPedigreeAccentStripeHeight,
      ),
    );

    final card = DecoratedBox(
      decoration: BoxDecoration(
        color: theme.background,
        borderRadius: BorderRadius.circular(kPedigreePersonCardRadius),
        border: Border.all(color: theme.border),
        boxShadow: [
          BoxShadow(
            color: theme.foreground.withValues(alpha: 0.08),
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(kPedigreePersonCardRadius),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [photo, body, stripe],
        ),
      ),
    );

    return SizedBox(
      width: kPedigreeNodeWidth,
      height: kPedigreeNodeHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          PedigreeNodeTapTarget(
            onToggle: node.onToggle,
            onLongPress: onLongPress,
            child: card,
          ),
          if (highlighted)
            Positioned.fill(
              child: _MarchingGenderBorder(
                color: person.accentColor ?? theme.primary,
              ),
            ),
          if (showFocal)
            const Positioned(
              right: 4,
              top: kPedigreePhotoHeight - 14,
              child: _FocalHeartbeatDot(),
            ),
          if (showToolbar)
            Positioned(
              top: 2,
              left: 0,
              right: 0,
              child: Material(
                type: MaterialType.transparency,
                child: PedigreeNodeActionBar(
                  theme: theme,
                  actions: selectedActions,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Angka usia ukuran normal, satuan (mis. "th") lebih kecil supaya tanggal
/// lahir dapat sisa lebar baris.
class _AgeLabel extends StatelessWidget {
  const _AgeLabel({required this.label, required this.style});

  final String label;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final split = label.lastIndexOf(' ');
    final number = split <= 0 ? label : label.substring(0, split);
    final unit = split <= 0 ? '' : label.substring(split + 1);
    final unitSize = (style.fontSize ?? 9) - 2;
    return Text.rich(
      TextSpan(
        text: number,
        style: style,
        children: [
          if (unit.isNotEmpty)
            TextSpan(
              text: unit,
              style: style.copyWith(fontSize: unitSize),
            ),
        ],
      ),
      maxLines: 1,
    );
  }
}

/// Titik hijau di kartu pusat. Detak dua kali, lalu jeda, supaya beda
/// dari bingkai orang yang sedang diketuk.
class _FocalHeartbeatDot extends StatefulWidget {
  const _FocalHeartbeatDot();

  @override
  State<_FocalHeartbeatDot> createState() => _FocalHeartbeatDotState();
}

class _FocalHeartbeatDotState extends State<_FocalHeartbeatDot>
    with SingleTickerProviderStateMixin {
  static const _green = Color(0xFF16A34A);

  late final AnimationController _beat;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _beat = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat();
    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: 1.0,
          end: 1.35,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 14,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.35,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeIn)),
        weight: 14,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.0,
          end: 1.18,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 12,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.18,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeIn)),
        weight: 16,
      ),
      TweenSequenceItem(tween: ConstantTween<double>(1), weight: 44),
    ]).animate(_beat);
  }

  @override
  void dispose() {
    _beat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ScaleTransition(
        scale: _scale,
        child: const DecoratedBox(
          decoration: BoxDecoration(
            color: _green,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Color(0x7316A34A),
                blurRadius: 4,
                spreadRadius: 0.5,
              ),
            ],
          ),
          child: SizedBox(width: 10, height: 10),
        ),
      ),
    );
  }
}

/// Bingkai kartu aktif: warna gender, garis putus-putus yang berjalan.
class _MarchingGenderBorder extends StatefulWidget {
  const _MarchingGenderBorder({required this.color});

  final Color color;

  @override
  State<_MarchingGenderBorder> createState() => _MarchingGenderBorderState();
}

class _MarchingGenderBorderState extends State<_MarchingGenderBorder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion;

  @override
  void initState() {
    super.initState();
    _motion = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat();
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _motion,
        builder: (context, _) {
          return CustomPaint(
            painter: _MarchingBorderPainter(
              color: widget.color,
              phase: _motion.value,
            ),
          );
        },
      ),
    );
  }
}

class _MarchingBorderPainter extends CustomPainter {
  _MarchingBorderPainter({required this.color, required this.phase});

  final Color color;
  final double phase;

  static const _stroke = 2.0;
  static const _dash = 4.0;
  static const _gap = 3.0;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        _stroke / 2,
        _stroke / 2,
        size.width - _stroke,
        size.height - _stroke,
      ),
      const Radius.circular(kPedigreePersonCardRadius),
    );
    paintPedigreeDashedRRect(
      canvas,
      rect,
      color: color,
      phase: phase,
      strokeWidth: _stroke,
      dash: _dash,
      gap: _gap,
    );
  }

  @override
  bool shouldRepaint(covariant _MarchingBorderPainter oldDelegate) {
    return oldDelegate.phase != phase || oldDelegate.color != color;
  }
}

/// Garis putus-putus mengelilingi [rrect]. [phase] 0 sampai 1 menggeser pola.
void paintPedigreeDashedRRect(
  Canvas canvas,
  RRect rrect, {
  required Color color,
  double phase = 0,
  double strokeWidth = 2,
  double dash = 4,
  double gap = 3,
}) {
  final path = Path()..addRRect(rrect);
  final paint = Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = strokeWidth
    ..strokeCap = StrokeCap.butt;
  final cycle = dash + gap;
  final shift = phase * cycle;
  for (final metric in path.computeMetrics()) {
    var distance = shift - cycle;
    while (distance < metric.length) {
      final start = distance < 0 ? 0.0 : distance;
      final end = distance + dash;
      final clampedEnd = end > metric.length ? metric.length : end;
      if (clampedEnd > start) {
        canvas.drawPath(metric.extractPath(start, clampedEnd), paint);
      }
      distance += cycle;
    }
  }
}
