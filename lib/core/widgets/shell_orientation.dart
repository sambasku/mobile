import 'package:flutter/widgets.dart';

/// Landscape = shell pakai sidebar kiri (logo + action global di sana),
/// header halaman tidak mengulang wordmark / lonceng (#373).
bool isLandscapeOf(BuildContext context) =>
    MediaQuery.orientationOf(context) == Orientation.landscape;

/// Garis pembatas vertikal di tepi [child] yang menembus safe area atas dan
/// bawah sampai ujung layar. Konten shell landscape dibungkus `SafeArea`,
/// jadi border biasa berhenti di bawah status bar dan kelihatan putus (#373).
/// Inset dibaca dari `View` karena `SafeArea` sudah mengonsumsi
/// `MediaQuery.padding`.
class FullHeightSideLine extends StatelessWidget {
  const FullHeightSideLine({
    super.key,
    required this.color,
    required this.child,
    this.onRight = true,
  });

  final Color color;
  final Widget child;

  /// true = garis di tepi kanan [child], false = tepi kiri.
  final bool onRight;

  @override
  Widget build(BuildContext context) {
    final view = View.of(context);
    final inset = view.padding;
    final ratio = view.devicePixelRatio;
    return Stack(
      fit: StackFit.passthrough,
      clipBehavior: Clip.none,
      children: [
        child,
        Positioned(
          top: -inset.top / ratio,
          bottom: -inset.bottom / ratio,
          left: onRight ? null : 0,
          right: onRight ? 0 : null,
          width: 1,
          child: IgnorePointer(child: ColoredBox(color: color)),
        ),
      ],
    );
  }
}
