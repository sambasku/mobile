import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

/// Picker HSV ringan (hue slider + bidang S/V).
class HsvColorPicker extends StatefulWidget {
  const HsvColorPicker({
    super.key,
    required this.color,
    required this.onChanged,
    this.hueSemanticsLabel,
    this.areaSemanticsLabel,
    this.planeHeight = 160,
    this.compact = false,
  });

  final Color color;
  final ValueChanged<Color> onChanged;
  final String? hueSemanticsLabel;
  final String? areaSemanticsLabel;
  final double planeHeight;
  final bool compact;

  @override
  State<HsvColorPicker> createState() => _HsvColorPickerState();
}

class _HsvColorPickerState extends State<HsvColorPicker> {
  late HSVColor _hsv;

  double get _planeHeight => widget.planeHeight;
  double get _hueGap => widget.compact ? 6 : 12;
  double get _knobSize => widget.compact ? 10 : 12;
  double get _thumbRadius => widget.compact ? 7 : 10;
  double get _trackHeight => widget.compact ? 6 : 10;

  @override
  void initState() {
    super.initState();
    _hsv = HSVColor.fromColor(widget.color);
  }

  @override
  void didUpdateWidget(covariant HsvColorPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.color != oldWidget.color) {
      _hsv = HSVColor.fromColor(widget.color);
    }
  }

  void _emit(HSVColor next) {
    setState(() => _hsv = next);
    widget.onChanged(next.toColor());
  }

  void _onPlane(Offset local, Size size) {
    final s = (local.dx / size.width).clamp(0.0, 1.0);
    final v = (1 - local.dy / size.height).clamp(0.0, 1.0);
    _emit(_hsv.withSaturation(s).withValue(v));
  }

  @override
  Widget build(BuildContext context) {
    final hueColor = HSVColor.fromAHSV(1, _hsv.hue, 1, 1).toColor();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: widget.areaSemanticsLabel,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final size = Size(constraints.maxWidth, _planeHeight);
              final knobX = _hsv.saturation * size.width;
              final knobY = (1 - _hsv.value) * size.height;
              return GestureDetector(
                onPanDown: (d) => _onPlane(d.localPosition, size),
                onPanUpdate: (d) => _onPlane(d.localPosition, size),
                onTapDown: (d) => _onPlane(d.localPosition, size),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(widget.compact ? 8 : 10),
                  child: SizedBox(
                    height: _planeHeight,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.white,
                                hueColor,
                              ],
                            ),
                          ),
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black,
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          left: knobX.clamp(_knobSize, size.width - _knobSize) -
                              _knobSize,
                          top: knobY.clamp(_knobSize, size.height - _knobSize) -
                              _knobSize,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: widget.compact ? 1.5 : 2,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x66000000),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                            child: SizedBox(
                              width: _knobSize,
                              height: _knobSize,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        SizedBox(height: _hueGap),
        Semantics(
          label: widget.hueSemanticsLabel,
          slider: true,
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: _trackHeight,
              thumbShape: RoundSliderThumbShape(
                enabledThumbRadius: _thumbRadius,
              ),
              overlayShape: SliderComponentShape.noOverlay,
            ),
            child: Slider(
              value: _hsv.hue,
              min: 0,
              max: 360,
              onChanged: (h) => _emit(_hsv.withHue(h)),
              activeColor: hueColor,
              inactiveColor: context.theme.colors.muted,
            ),
          ),
        ),
      ],
    );
  }
}