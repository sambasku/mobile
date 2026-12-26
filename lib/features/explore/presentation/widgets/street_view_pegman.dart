import 'dart:async';
import 'dart:math' as math;

import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/widgets/floating_overlay_icon_button.dart';

/// Kuning sama dengan dot pending di profil. Ikon zinc gelap di atas amber.
const _gold = Color(0xFFF59E0B);
const _iconOnGold = Color(0xFF18181B);

/// Tombol pegman: tap = tampilkan petunjuk, tahan lalu seret ke peta dan
/// lepas = [onDrop] dengan posisi KAKI pegman (koordinat global layar).
///
/// Animasi: tahan = tombol mengecil + cincin "mengisi" sampai drag aktif;
/// drag = pegman muncul dari kaki (pop), melayang naik-turun pelan.
class StreetViewPegman extends StatefulWidget {
  const StreetViewPegman({
    super.key,
    required this.tooltip,
    required this.onTap,
    required this.onDrop,
  });

  final String tooltip;
  final VoidCallback onTap;
  final ValueChanged<Offset> onDrop;

  /// Ikon diangkat di atas jari supaya titik jatuh tidak tertutup.
  /// Posisi jari = kaki + [feetLift] ke bawah.
  static const feetLift = 40.0;
  static const _holdDelay = Duration(milliseconds: 180);
  static const _buttonSize = 44.0;
  static const _pinWidth = 44.0;
  static const _pinHeight = 58.0; // kepala 44 + ujung runcing

  @override
  State<StreetViewPegman> createState() => _StreetViewPegmanState();
}

class _StreetViewPegmanState extends State<StreetViewPegman>
    with SingleTickerProviderStateMixin {
  /// Sesi ini user sudah pernah menyeret pegman: goyang pemancing berhenti.
  static bool _discovered = false;

  bool _pressed = false; // jari menempel, drag belum aktif
  bool _dragging = false;

  // Goyang kecil berkala supaya user sadar tombol ini bisa diseret.
  late final _wiggle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  );
  Timer? _wiggleTimer;

  @override
  void initState() {
    super.initState();
    _wiggleTimer = Timer.periodic(const Duration(seconds: 5), (_) => _nudge());
    // Goyang pertama cepat setelah layar muncul.
    Timer(const Duration(milliseconds: 1200), _nudge);
  }

  void _nudge() {
    if (!mounted || _discovered || _pressed || _dragging) return;
    if (MediaQuery.disableAnimationsOf(context)) return;
    _wiggle.forward(from: 0);
  }

  @override
  void dispose() {
    _wiggleTimer?.cancel();
    _wiggle.dispose();
    super.dispose();
  }

  void _setPressed(bool v) {
    if (_pressed != v && mounted) setState(() => _pressed = v);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    // Ikut ukuran teks sistem (aksesibilitas), dibatasi supaya tidak raksasa.
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.3);
    final button = IconButton(
      tooltip: widget.tooltip,
      onPressed: widget.onTap,
      style: floatingOverlayIconButtonStyle(context, circle: true).copyWith(
        backgroundColor: const WidgetStatePropertyAll(_gold),
        foregroundColor: const WidgetStatePropertyAll(_iconOnGold),
        minimumSize: WidgetStatePropertyAll(
          Size.square(StreetViewPegman._buttonSize * scale),
        ),
      ),
      icon: Icon(FLucideIcons.personStanding, size: 24 * scale),
    );
    final holding = _pressed && !_dragging;
    return Listener(
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: LongPressDraggable<Object>(
        delay: StreetViewPegman._holdDelay,
        maxSimultaneousDrags: 1,
        hapticFeedbackOnStart: true,
        dragAnchorStrategy: pointerDragAnchorStrategy,
        onDragStarted: () => setState(() {
          _discovered = true;
          _dragging = true;
          _pressed = false;
        }),
        onDragEnd: (d) {
          if (mounted) setState(() => _dragging = false);
          widget.onDrop(d.offset + const Offset(0, -StreetViewPegman.feetLift));
        },
        feedback: Transform.translate(
          offset: Offset(
            -StreetViewPegman._pinWidth * scale / 2,
            -StreetViewPegman._pinHeight * scale - StreetViewPegman.feetLift,
          ),
          child: _PegmanFeedback(animate: !reduceMotion, scale: scale),
        ),
        childWhenDragging: Opacity(opacity: 0.35, child: button),
        child: AnimatedScale(
          scale: holding ? 0.88 : 1,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: holding ? 1 : 0),
            duration: holding
                ? StreetViewPegman._holdDelay
                : const Duration(milliseconds: 100),
            builder: (_, v, child) => CustomPaint(
              foregroundPainter: _HoldRingPainter(v, _iconOnGold),
              child: child,
            ),
            child: AnimatedBuilder(
              animation: _wiggle,
              child: button,
              // Ayun teredam: 3 kali bolak-balik, maks ~8 derajat.
              builder: (_, child) => Transform.rotate(
                angle:
                    math.sin(_wiggle.value * 6 * math.pi) *
                    (1 - _wiggle.value) *
                    0.14,
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Cincin yang menyapu 0 -> 360 derajat selama jari menahan tombol.
class _HoldRingPainter extends CustomPainter {
  _HoldRingPainter(this.progress, this.color);

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      (Offset.zero & size).deflate(1.5),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(_HoldRingPainter old) =>
      old.progress != progress || old.color != color;
}

/// Pin pegman: kepala bulat + ujung runcing jadi SATU bentuk (satu outline),
/// ujung = titik kaki. Muncul dari ujung (pop) lalu "bernapas" pelan.
class _PegmanFeedback extends StatefulWidget {
  const _PegmanFeedback({required this.animate, required this.scale});

  final bool animate;
  final double scale;

  @override
  State<_PegmanFeedback> createState() => _PegmanFeedbackState();
}

class _PegmanFeedbackState extends State<_PegmanFeedback>
    with TickerProviderStateMixin {
  late final _pop = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: widget.animate ? 240 : 1),
  )..forward();
  late final _breath = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
    if (widget.animate) _breath.repeat(reverse: true);
  }

  @override
  void dispose() {
    _pop.dispose();
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = StreetViewPegman._pinWidth * widget.scale;
    final h = StreetViewPegman._pinHeight * widget.scale;
    return AnimatedBuilder(
      animation: Listenable.merge([_pop, _breath]),
      builder: (_, _) {
        final pop = Curves.easeOutBack.transform(_pop.value);
        final breath = 1 + 0.04 * Curves.easeInOut.transform(_breath.value);
        return Transform.scale(
          scale: pop * breath,
          alignment: Alignment.bottomCenter, // tumbuh dari ujung/kaki
          child: SizedBox(
            width: w,
            height: h,
            child: CustomPaint(
              painter: _PinPainter(),
              child: Align(
                alignment: const Alignment(0, -0.42),
                child: Icon(
                  FLucideIcons.personStanding,
                  color: _iconOnGold,
                  size: w * 0.5,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Teardrop gold: lingkaran + segitiga ujung digabung (union) jadi satu path.
class _PinPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final r = w / 2;
    final head = Path()
      ..addOval(Rect.fromCircle(center: Offset(r, r), radius: r));
    // Titik singgung ~40 derajat di bawah garis tengah kepala.
    final dx = r * math.cos(math.pi * 40 / 180);
    final dy = r * math.sin(math.pi * 40 / 180);
    final tip = Path()
      ..moveTo(r - dx, r + dy)
      ..lineTo(r + dx, r + dy)
      ..lineTo(r, size.height)
      ..close();
    final pin = Path.combine(PathOperation.union, head, tip);
    canvas.drawPath(
      pin.shift(const Offset(0, 2)),
      Paint()
        ..color = const Color(0x55000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawPath(pin, Paint()..color = _gold);
    canvas.drawPath(
      pin,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_PinPainter old) => false;
}

/// Penanda titik lepas pegman: pin kuning yang menetap (ujung = titik) selama
/// ada proses. [loading] true = spinner di kepala pin. Beri `key` baru tiap
/// drop supaya animasi muncul + cincin mengulang. Taruh di `Stack` peta.
class StreetViewDropMarker extends StatelessWidget {
  const StreetViewDropMarker({
    super.key,
    required this.at,
    required this.loading,
    this.scale = 1,
  });

  final Offset at;
  final bool loading;
  final double scale;

  static const _box = 96.0;

  @override
  Widget build(BuildContext context) {
    final w = StreetViewPegman._pinWidth * scale;
    final h = StreetViewPegman._pinHeight * scale;
    return Positioned(
      left: at.dx - _box / 2,
      top: at.dy - _box / 2,
      width: _box,
      height: _box,
      child: IgnorePointer(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 700),
          builder: (_, t, _) {
            final pop = Curves.easeOutBack.transform((t * 3).clamp(0.0, 1.0));
            return Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                // Cincin sekali jalan di titik jatuh.
                Opacity(
                  opacity: 1 - Curves.easeIn.transform(t),
                  child: Transform.scale(
                    scale: 0.2 + 0.8 * Curves.easeOutCubic.transform(t),
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _gold.withValues(alpha: 0.12),
                        border: Border.all(
                          color: _gold.withValues(alpha: 0.8),
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                ),
                // Pin: ujung tepat di tengah kotak (= titik lepas).
                Positioned(
                  left: (_box - w) / 2,
                  bottom: _box / 2,
                  width: w,
                  height: h,
                  child: Transform.scale(
                    scale: pop,
                    alignment: Alignment.bottomCenter,
                    child: CustomPaint(
                      painter: _PinPainter(),
                      child: Align(
                        alignment: const Alignment(0, -0.42),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 150),
                          child: loading
                              ? SizedBox(
                                  key: const ValueKey('loading'),
                                  width: w * 0.42,
                                  height: w * 0.42,
                                  child: const CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: _iconOnGold,
                                  ),
                                )
                              : Icon(
                                  FLucideIcons.personStanding,
                                  key: const ValueKey('icon'),
                                  color: _iconOnGold,
                                  size: w * 0.5,
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
