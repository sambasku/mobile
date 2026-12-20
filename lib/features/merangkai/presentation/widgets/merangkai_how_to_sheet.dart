import 'dart:math' as math;

import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/hex_grid.dart';
import '../../domain/merangkai_constants.dart';

/// Ruang di atas sheet supaya tidak menutupi [FHeader.nested] layar main.
const _kSheetBelowHeader = 56.0;

/// Bottom sheet cara main Merangkai: langkah, contoh mini grid, arti highlight.
Future<void> showMerangkaiHowToSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    enableDrag: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      final top = MediaQuery.viewPaddingOf(sheetContext).top;
      return Padding(
        padding: EdgeInsets.only(top: top + _kSheetBelowHeader),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.72,
          minChildSize: 0.35,
          maxChildSize: 1,
          shouldCloseOnMinExtent: true,
          builder: (ctx, scrollController) {
            return Material(
              color: ctx.theme.colors.background,
              clipBehavior: Clip.antiAlias,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
              child: _MerangkaiHowToSheet(scrollController: scrollController),
            );
          },
        ),
      );
    },
  );
}

class _MerangkaiHowToSheet extends StatelessWidget {
  const _MerangkaiHowToSheet({required this.scrollController});

  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final heading = theme.typography.body.md.copyWith(
      fontWeight: FontWeight.w600,
    );
    final steps = [
      l10n.merangkaiHowToStepDrag,
      l10n.merangkaiHowToStepMin,
      l10n.merangkaiHowToStepDict,
      l10n.merangkaiHowToStepChallenge,
      if (merangkaiDailyFeaturesEnabled) l10n.merangkaiHowToStepDaily,
    ];

    return SafeArea(
      top: false,
      child: ListView(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        children: [
          Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: theme.colors.border,
                borderRadius: BorderRadius.circular(2),
              ),
              child: const SizedBox(width: 36, height: 4),
            ),
          ),
          const Gap(12),
          Text(
            l10n.merangkaiHowToTitle,
            style: theme.typography.body.lg.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
            const Gap(12),
            for (var i = 0; i < steps.length; i++) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${i + 1}.', style: heading),
                  const Gap(8),
                  Expanded(
                    child: Text(steps[i], style: theme.typography.body.sm),
                  ),
                ],
              ),
              const Gap(6),
            ],
            const Gap(10),
            Text(l10n.merangkaiHowToExampleTitle, style: heading),
            const Gap(8),
            const Center(child: _MerangkaiHowToExample()),
            const Gap(6),
            Text(
              l10n.merangkaiHowToExampleCaption,
              textAlign: TextAlign.center,
              style: theme.typography.body.xs.copyWith(
                color: theme.colors.mutedForeground,
              ),
            ),
            const Gap(16),
            Text(l10n.merangkaiHowToHighlightTitle, style: heading),
            const Gap(8),
            _LegendRow(
              variant: _LegendVariant.chain,
              text: l10n.merangkaiHowToHighlightChain,
            ),
            const Gap(8),
            _LegendRow(
              variant: _LegendVariant.success,
              text: l10n.merangkaiHowToHighlightOk,
            ),
            const Gap(8),
            _LegendRow(
              variant: _LegendVariant.error,
              text: l10n.merangkaiHowToHighlightMiss,
            ),
            const Gap(8),
            Text(
              l10n.merangkaiHowToMaxLenNote,
              style: theme.typography.body.xs.copyWith(
                color: theme.colors.mutedForeground,
              ),
            ),
            const Gap(16),
          FButton(
            onPress: () => Navigator.of(context).pop(),
            child: Text(l10n.merangkaiHowToClose),
          ),
        ],
      ),
    );
  }
}

enum _LegendVariant { chain, success, error }

class _LegendRow extends StatelessWidget {
  const _LegendRow({required this.variant, required this.text});

  final _LegendVariant variant;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _MiniHexSwatch(variant: variant),
        const Gap(12),
        Expanded(child: Text(text, style: context.theme.typography.body.sm)),
      ],
    );
  }
}

class _MiniHexSwatch extends StatelessWidget {
  const _MiniHexSwatch({required this.variant});

  final _LegendVariant variant;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final fill = switch (variant) {
      _LegendVariant.chain => colors.primary.withValues(alpha: 0.35),
      _LegendVariant.success => colors.primary.withValues(alpha: 0.35),
      _LegendVariant.error => colors.destructive.withValues(alpha: 0.32),
    };
    final stroke = switch (variant) {
      _LegendVariant.chain => colors.border,
      _LegendVariant.success => colors.primary,
      _LegendVariant.error => colors.destructive,
    };
    const hexSize = 28.0;
    return SizedBox(
      width: hexSize * 1.15,
      height: hexSize * 1.1,
      child: CustomPaint(
        painter: _SingleHexPainter(
          radius: hexSize * 0.45,
          fill: fill,
          stroke: stroke,
          strokeWidth: variant == _LegendVariant.chain ? 1 : 2.5,
          letter: variant == _LegendVariant.chain ? 'A' : null,
          textColor: colors.foreground,
        ),
      ),
    );
  }
}

/// Mini grid: rantai A-R-A pada hex berdempet (sama pola adjacency seperti main).
class _MerangkaiHowToExample extends StatelessWidget {
  const _MerangkaiHowToExample();

  static const _chain = [HexCoord(3, 2), HexCoord(3, 3), HexCoord(2, 3)];
  static const _letters = <HexCoord, String>{
    HexCoord(2, 2): 'K',
    HexCoord(2, 3): 'A',
    HexCoord(3, 2): 'A',
    HexCoord(3, 3): 'R',
    HexCoord(3, 4): 'S',
    HexCoord(4, 2): 'M',
    HexCoord(4, 3): 'N',
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    const hexSize = 26.0;
    final minR = 2;
    final maxR = 4;
    final minC = 2;
    final maxC = 4;
    final boardW = math.sqrt(3) * hexSize * (maxC - minC + 1.5);
    final boardH = hexSize * 1.5 * (maxR - minR) + hexSize * 2;
    return SizedBox(
      width: boardW,
      height: boardH,
      child: CustomPaint(
        painter: _HowToGridPainter(
          hexSize: hexSize,
          minR: minR,
          minC: minC,
          maxR: maxR,
          maxC: maxC,
          letters: _letters,
          chain: _chain,
          fill: colors.secondary,
          stroke: colors.border,
          chainFill: colors.primary.withValues(alpha: 0.35),
          pathLine: const Color(0xFFF59E0B).withValues(alpha: 0.55),
          textColor: colors.foreground,
        ),
      ),
    );
  }
}

class _SingleHexPainter extends CustomPainter {
  _SingleHexPainter({
    required this.radius,
    required this.fill,
    required this.stroke,
    required this.strokeWidth,
    required this.textColor,
    this.letter,
  });

  final double radius;
  final Color fill;
  final Color stroke;
  final double strokeWidth;
  final Color textColor;
  final String? letter;

  Path _hex(Offset c) {
    final path = Path();
    for (var i = 0; i < 6; i++) {
      final angle = math.pi / 180 * (60 * i - 30);
      final x = c.dx + radius * math.cos(angle);
      final y = c.dy + radius * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }

  @override
  void paint(Canvas canvas, Size sizeBox) {
    final center = Offset(sizeBox.width / 2, sizeBox.height / 2);
    final hex = _hex(center);
    canvas.drawPath(hex, Paint()..color = fill);
    canvas.drawPath(
      hex,
      Paint()
        ..color = stroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );
    final ch = letter;
    if (ch != null) {
      final tp = TextPainter(
        text: TextSpan(
          text: ch,
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.w800,
            fontSize: radius * 0.7,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _SingleHexPainter oldDelegate) => false;
}

class _HowToGridPainter extends CustomPainter {
  _HowToGridPainter({
    required this.hexSize,
    required this.minR,
    required this.minC,
    required this.maxR,
    required this.maxC,
    required this.letters,
    required this.chain,
    required this.fill,
    required this.stroke,
    required this.chainFill,
    required this.pathLine,
    required this.textColor,
  });

  final double hexSize;
  final int minR;
  final int minC;
  final int maxR;
  final int maxC;
  final Map<HexCoord, String> letters;
  final List<HexCoord> chain;
  final Color fill;
  final Color stroke;
  final Color chainFill;
  final Color pathLine;
  final Color textColor;

  Offset _center(int r, int c) {
    final localR = r - minR;
    final localC = c - minC;
    final width = math.sqrt(3) * hexSize;
    final x = localC * width + (localR.isOdd ? width / 2 : 0) + width / 2;
    final y = localR * hexSize * 1.5 + hexSize;
    return Offset(x, y);
  }

  Path _hex(Offset center) {
    final path = Path();
    for (var i = 0; i < 6; i++) {
      final angle = math.pi / 180 * (60 * i - 30);
      final x = center.dx + hexSize * math.cos(angle);
      final y = center.dy + hexSize * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }

  bool _onChain(HexCoord cell) =>
      chain.any((h) => h.r == cell.r && h.c == cell.c);

  @override
  void paint(Canvas canvas, Size sizeBox) {
    final tp = TextPainter(textDirection: TextDirection.ltr);
    final points = <Offset>[
      for (final cell in chain) _center(cell.r, cell.c),
    ];
    if (points.length >= 2) {
      final link = Path()..moveTo(points.first.dx, points.first.dy);
      for (var i = 1; i < points.length; i++) {
        link.lineTo(points[i].dx, points[i].dy);
      }
      canvas.drawPath(
        link,
        Paint()
          ..color = pathLine
          ..style = PaintingStyle.stroke
          ..strokeWidth = hexSize * 0.1
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    for (final entry in letters.entries) {
      final center = _center(entry.key.r, entry.key.c);
      final onChain = _onChain(entry.key);
      final hex = _hex(center);
      canvas.drawPath(
        hex,
        Paint()..color = onChain ? chainFill : fill,
      );
      canvas.drawPath(
        hex,
        Paint()
          ..color = stroke
          ..style = PaintingStyle.stroke
          ..strokeWidth = onChain ? 2 : 1,
      );
      tp.text = TextSpan(
        text: entry.value,
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.w800,
          fontSize: hexSize * 0.55,
        ),
      );
      tp.layout();
      tp.paint(
        canvas,
        center - Offset(tp.width / 2, tp.height / 2),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _HowToGridPainter oldDelegate) => false;
}