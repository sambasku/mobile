import 'package:material_ui/material_ui.dart';

/// Color picker ringan (HSV): kotak saturasi/kecerahan + strip corak warna.
/// Tanpa dependency baru, tanpa widget Material, aman di pohon Forui.
class TextColorPicker extends StatefulWidget {
  const TextColorPicker({
    super.key,
    required this.color,
    required this.onChanged,
    required this.areaSemanticLabel,
    required this.hueSemanticLabel,
  });

  final Color color;
  final ValueChanged<Color> onChanged;
  final String areaSemanticLabel;
  final String hueSemanticLabel;

  @override
  State<TextColorPicker> createState() => _TextColorPickerState();
}

class _TextColorPickerState extends State<TextColorPicker> {
  static const _kAreaHeight = 140.0;
  static const _kHueHeight = 24.0;
  static const _kThumb = 22.0;

  late HSVColor _hsv;

  @override
  void initState() {
    super.initState();
    _hsv = HSVColor.fromColor(widget.color);
  }

  @override
  void didUpdateWidget(TextColorPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Warna berubah dari luar (mis. preset dipilih): sinkron. Kalau sama dengan
    // state sekarang, pertahankan hue (abu-abu/hitam/putih menghilangkan hue).
    if (widget.color != _hsv.toColor()) {
      _hsv = HSVColor.fromColor(widget.color);
    }
  }

  void _update(HSVColor next) {
    setState(() => _hsv = next);
    widget.onChanged(next.toColor());
  }

  void _onArea(Offset pos, Size size) {
    final s = (pos.dx / size.width).clamp(0.0, 1.0);
    final v = 1 - (pos.dy / size.height).clamp(0.0, 1.0);
    _update(_hsv.withSaturation(s).withValue(v));
  }

  void _onHue(Offset pos, double width) {
    final h = (pos.dx / width).clamp(0.0, 1.0) * 360;
    _update(_hsv.withHue(h >= 360 ? 359.999 : h));
  }

  Widget _thumb(Color fill) => Container(
    width: _kThumb,
    height: _kThumb,
    decoration: BoxDecoration(
      color: fill,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: Colors.white, width: 3),
      boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 3)],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final hueColor = HSVColor.fromAHSV(1, _hsv.hue, 1, 1).toColor();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, c) {
            final size = Size(c.maxWidth, _kAreaHeight);
            return Semantics(
              label: widget.areaSemanticLabel,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                // Drag vertikal + horizontal terpisah (bukan onPan) supaya menang
                // lawan scroll sheet di atasnya.
                onTapDown: (d) => _onArea(d.localPosition, size),
                onHorizontalDragUpdate: (d) => _onArea(d.localPosition, size),
                onVerticalDragUpdate: (d) => _onArea(d.localPosition, size),
                child: SizedBox(
                  height: _kAreaHeight,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Colors.white, hueColor],
                              ),
                            ),
                            child: const DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [Colors.transparent, Colors.black],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: _hsv.saturation * size.width - _kThumb / 2,
                        top: (1 - _hsv.value) * size.height - _kThumb / 2,
                        child: IgnorePointer(child: _thumb(_hsv.toColor())),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, c) {
            final width = c.maxWidth;
            return Semantics(
              label: widget.hueSemanticLabel,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (d) => _onHue(d.localPosition, width),
                onHorizontalDragUpdate: (d) => _onHue(d.localPosition, width),
                child: SizedBox(
                  height: _kHueHeight,
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.centerLeft,
                    children: [
                      Positioned.fill(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(_kHueHeight / 2),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  for (var i = 0; i <= 6; i++)
                                    HSVColor.fromAHSV(
                                      1,
                                      i * 60.0,
                                      1,
                                      1,
                                    ).toColor(),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: (_hsv.hue / 360) * width - _kThumb / 2,
                        child: IgnorePointer(child: _thumb(hueColor)),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
