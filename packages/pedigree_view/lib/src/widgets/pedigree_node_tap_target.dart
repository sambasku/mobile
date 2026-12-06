import 'package:flutter/widgets.dart';

/// Tap node: [GestureDetector] opaque di area kartu (bukan toolbar).
class PedigreeNodeTapTarget extends StatelessWidget {
  const PedigreeNodeTapTarget({
    super.key,
    required this.onToggle,
    required this.child,
    this.onLongPress,
  });

  final VoidCallback onToggle;
  final VoidCallback? onLongPress;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onToggle,
      onLongPress: onLongPress,
      child: child,
    );
  }
}
