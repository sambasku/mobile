import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

/// Penanda "area ini bisa di-scroll": ikon chevron di tepi yang masih punya
/// konten tersembunyi (bawah/atas untuk vertikal, kanan/kiri untuk
/// horizontal). Hilang sendiri bila konten muat atau sudah di ujung.
class ScrollHint extends StatefulWidget {
  const ScrollHint({super.key, required this.child});

  /// Scrollable (ListView / SingleChildScrollView) di dalamnya.
  final Widget child;

  @override
  State<ScrollHint> createState() => _ScrollHintState();
}

class _ScrollHintState extends State<ScrollHint> {
  Axis _axis = Axis.vertical;
  bool _before = false;
  bool _after = false;

  bool _onMetrics(ScrollMetrics m, int depth) {
    if (depth != 0) return false;
    final before = m.extentBefore > 1;
    final after = m.extentAfter > 1;
    if (before != _before || after != _after || m.axis != _axis) {
      // Notifikasi dikirim di luar fase build (gesture / post-frame).
      setState(() {
        _before = before;
        _after = after;
        _axis = m.axis;
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final vertical = _axis == Axis.vertical;
    Widget chevron({required bool atEnd}) {
      final icon = vertical
          ? (atEnd ? FLucideIcons.chevronDown : FLucideIcons.chevronUp)
          : (atEnd ? FLucideIcons.chevronRight : FLucideIcons.chevronLeft);
      final from = atEnd
          ? (vertical ? Alignment.topCenter : Alignment.centerLeft)
          : (vertical ? Alignment.bottomCenter : Alignment.centerRight);
      final to = -from;
      final align = atEnd
          ? (vertical ? Alignment.bottomCenter : Alignment.centerRight)
          : (vertical ? Alignment.topCenter : Alignment.centerLeft);
      return Positioned.fill(
        child: IgnorePointer(
          child: Align(
            alignment: align,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: from,
                  end: to,
                  colors: [
                    colors.background.withValues(alpha: 0),
                    colors.background,
                  ],
                ),
              ),
              child: SizedBox(
                width: vertical ? double.infinity : 20,
                height: vertical ? 20 : double.infinity,
                child: Icon(icon, size: 16, color: colors.mutedForeground),
              ),
            ),
          ),
        ),
      );
    }

    return Stack(
      children: [
        NotificationListener<ScrollMetricsNotification>(
          onNotification: (n) => _onMetrics(n.metrics, n.depth),
          child: NotificationListener<ScrollNotification>(
            onNotification: (n) => _onMetrics(n.metrics, n.depth),
            child: widget.child,
          ),
        ),
        if (_before) chevron(atEnd: false),
        if (_after) chevron(atEnd: true),
      ],
    );
  }
}
