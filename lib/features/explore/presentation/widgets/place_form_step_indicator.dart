import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';

/// Indikator horizontal display-only untuk form usul wisata (4 langkah).
///
/// Tidak bisa diklik; navigasi tetap lewat footer Kembali / Lanjut.
class PlaceFormStepIndicator extends StatelessWidget {
  const PlaceFormStepIndicator({
    super.key,
    required this.currentStep,
    required this.labels,
    required this.semanticsLabel,
  });

  /// Indeks 0-based langkah aktif.
  final int currentStep;

  /// Label singkat per langkah (panjang sama dengan jumlah lingkaran).
  final List<String> labels;

  /// Satu string status untuk screen reader (mis. [placeFormStepOf]).
  final String semanticsLabel;

  static const double _diameter = 22;
  static const double _lineHeight = 2;

  @override
  Widget build(BuildContext context) {
    assert(labels.isNotEmpty);
    assert(currentStep >= 0 && currentStep < labels.length);

    final colors = context.theme.colors;
    final typography = context.theme.typography;
    final n = labels.length;

    return Semantics(
      label: semanticsLabel,
      child: ExcludeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < n; i++)
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: _diameter,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          if (i > 0)
                            Align(
                              alignment: Alignment.centerLeft,
                              child: FractionallySizedBox(
                                widthFactor: 0.5,
                                child: _Connector(
                                  height: _lineHeight,
                                  done: i <= currentStep,
                                  colors: colors,
                                ),
                              ),
                            ),
                          if (i < n - 1)
                            Align(
                              alignment: Alignment.centerRight,
                              child: FractionallySizedBox(
                                widthFactor: 0.5,
                                child: _Connector(
                                  height: _lineHeight,
                                  done: i < currentStep,
                                  colors: colors,
                                ),
                              ),
                            ),
                          _StepCircle(
                            index: i,
                            currentStep: currentStep,
                            diameter: _diameter,
                            colors: colors,
                            typography: typography,
                          ),
                        ],
                      ),
                    ),
                    const Gap(4),
                    Text(
                      labels[i],
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: typography.body.xs.copyWith(
                        fontWeight: i == currentStep
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: i == currentStep
                            ? colors.foreground
                            : colors.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Connector extends StatelessWidget {
  const _Connector({
    required this.height,
    required this.done,
    required this.colors,
  });

  final double height;
  final bool done;
  final FColors colors;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: done ? colors.primary : colors.border,
      child: SizedBox(height: height, width: double.infinity),
    );
  }
}

class _StepCircle extends StatelessWidget {
  const _StepCircle({
    required this.index,
    required this.currentStep,
    required this.diameter,
    required this.colors,
    required this.typography,
  });

  final int index;
  final int currentStep;
  final double diameter;
  final FColors colors;
  final FTypography typography;

  @override
  Widget build(BuildContext context) {
    final completed = index < currentStep;
    final active = index == currentStep;

    final Color bg;
    final Color border;
    final Color fg;
    if (completed) {
      bg = colors.primary;
      border = colors.primary;
      fg = colors.primaryForeground;
    } else if (active) {
      bg = colors.background;
      border = colors.primary;
      fg = colors.primary;
    } else {
      bg = colors.background;
      border = colors.border;
      fg = colors.mutedForeground;
    }

    return Container(
      width: diameter,
      height: diameter,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: Border.all(color: border, width: active ? 2 : 1.5),
      ),
      child: Text(
        '${index + 1}',
        style: typography.body.xs.copyWith(
          fontWeight: FontWeight.w600,
          color: fg,
          height: 1,
          fontSize: 11,
        ),
      ),
    );
  }
}
