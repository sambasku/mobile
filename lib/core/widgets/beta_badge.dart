import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';

/// Label kecil "BETA" warna destructive. Toggle lewat `F.isBeta`.
class BetaBadge extends StatelessWidget {
  const BetaBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.destructive,
        borderRadius: BorderRadius.circular(3),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1.5),
        child: Text(
          'BETA',
          style: context.theme.typography.body.xs.copyWith(
            fontSize: 7,
            height: 1,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.4,
            color: colors.destructiveForeground,
          ),
        ),
      ),
    );
  }
}
