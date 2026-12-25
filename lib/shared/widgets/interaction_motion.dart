import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

/// Durasi pendek untuk kontrol yang sering dipakai.
abstract final class AppMotion {
  static const press = Duration(milliseconds: 90);
  static const release = Duration(milliseconds: 160);
  static const change = Duration(milliseconds: 200);
  static const pop = Duration(milliseconds: 260);

  static AnimationStyle sheet(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context)
      ? AnimationStyle.noAnimation
      : const AnimationStyle(duration: pop, reverseDuration: change);

  static Widget previewTransition(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final eased = animation.drive(CurveTween(curve: Curves.easeOutCubic));
    return FadeTransition(
      opacity: eased,
      child: ScaleTransition(
        scale: Tween(begin: 0.96, end: 1.0).animate(eased),
        child: child,
      ),
    );
  }

  static Widget buttonContent(
    BuildContext context,
    Set<WidgetState> states,
    Widget? child,
  ) => PressScale(
    pressed: states.contains(WidgetState.pressed),
    child: child ?? const SizedBox.shrink(),
  );
}

/// Hanya konten yang mengecil. Area sentuh tetap di ukuran semula.
class PressScale extends StatelessWidget {
  const PressScale({
    super.key,
    required this.pressed,
    required this.child,
    this.scale = 0.94,
  });

  final bool pressed;
  final double scale;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return AnimatedScale(
      scale: pressed ? scale : 1,
      duration: pressed ? AppMotion.press : AppMotion.release,
      curve: Curves.easeOutCubic,
      child: child,
    );
  }
}

/// Pakai highlight InkWell agar drag yang dimenangkan scroll membatalkan tekan.
class PressableRow extends HookWidget {
  const PressableRow({
    super.key,
    required this.onTap,
    required this.child,
    this.borderRadius,
  });

  final VoidCallback? onTap;
  final BorderRadius? borderRadius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final pressed = useState(false);
    return InkWell(
      onTap: onTap,
      borderRadius: borderRadius,
      onHighlightChanged: (value) => pressed.value = value,
      child: PressScale(
        pressed: pressed.value && onTap != null,
        scale: 0.985,
        child: child,
      ),
    );
  }
}

/// Tidak memantul saat pertama dibangun, termasuk saat masuk lagi ke viewport.
class SelectionPop extends HookWidget {
  const SelectionPop({super.key, required this.selected, required this.child});

  /// Null selama memuat data awal. Hanya transisi false ke true yang aktif.
  final bool? selected;
  final Widget child;

  static final _scale = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(
        begin: 1.0,
        end: 1.18,
      ).chain(CurveTween(curve: Curves.easeOut)),
      weight: 35,
    ),
    TweenSequenceItem(
      tween: Tween(
        begin: 1.18,
        end: 1.0,
      ).chain(CurveTween(curve: Curves.easeOutCubic)),
      weight: 65,
    ),
  ]);

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final controller = useAnimationController(duration: AppMotion.pop);
    final previous = usePrevious(selected);
    useEffect(() {
      if (reduced || selected != true) {
        controller.reset();
      } else if (previous == false) {
        controller.forward(from: 0);
      }
      return null;
    }, [selected, reduced]);
    return ScaleTransition(scale: _scale.animate(controller), child: child);
  }
}

/// Nilai lama boleh terlihat sesaat, tetapi pembaca layar hanya membaca
/// angka terbaru. Nilai kosong dipakai saat jumlah kembali ke nol.
class AnimatedCount extends StatelessWidget {
  const AnimatedCount({
    super.key,
    required this.label,
    required this.style,
    this.gap = 0,
  });

  final String label;
  final TextStyle style;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final text = label.isEmpty
        ? const SizedBox.shrink()
        : Padding(
            key: ValueKey(label),
            padding: EdgeInsetsDirectional.only(start: gap),
            child: Text(label, style: style),
          );
    if (MediaQuery.disableAnimationsOf(context)) return text;
    return ClipRect(
      child: AnimatedSwitcher(
        duration: AppMotion.change,
        switchInCurve: Curves.easeOutCubic,
        layoutBuilder: (current, previous) => Stack(
          alignment: Alignment.center,
          children: [
            for (final old in previous) ExcludeSemantics(child: old),
            ?current,
          ],
        ),
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, 0.5),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        ),
        child: text,
      ),
    );
  }
}

/// Chip terpilih naik sedikit tanpa mengubah tata letak strip horizontal.
class MotionFilterChip extends StatelessWidget {
  const MotionFilterChip({
    super.key,
    required this.selected,
    required this.onPress,
    required this.label,
  });

  final bool selected;
  final VoidCallback? onPress;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      child: FTappable(
        onPress: onPress,
        child: AnimatedSlide(
          offset: selected ? const Offset(0, -0.04) : Offset.zero,
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : AppMotion.release,
          curve: Curves.easeOutCubic,
          child: FBadge(
            variant: selected ? FBadgeVariant.primary : FBadgeVariant.secondary,
            child: Text(label),
          ),
        ),
      ),
    );
  }
}

/// Pertahankan satu navigator beserta posisi scroll dan fokus tiap cabang.
class TabContentTransition extends HookWidget {
  const TabContentTransition({
    super.key,
    required this.index,
    required this.child,
  });

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final previous = usePrevious(index);
    final reduced = MediaQuery.disableAnimationsOf(context);
    final controller = useAnimationController(
      duration: AppMotion.release,
      initialValue: 1,
    );
    useEffect(() {
      if (reduced) {
        controller.value = 1;
      } else if (previous != null && previous != index) {
        controller.forward(from: 0);
      }
      return null;
    }, [index, reduced]);
    return FadeTransition(
      opacity: Tween(
        begin: 0.78,
        end: 1.0,
      ).chain(CurveTween(curve: Curves.easeOutCubic)).animate(controller),
      child: child,
    );
  }
}
