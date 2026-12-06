import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

/// Chip pilihan tunggal - gaya sama kategori feed beranda (`FBadge` pill).
class BejelujorSelectChips<T> extends StatelessWidget {
  const BejelujorSelectChips({
    super.key,
    required this.options,
    required this.selected,
    required this.labelOf,
    required this.onChanged,
    this.enabled = true,
    this.height = 32,
    this.padding = EdgeInsets.zero,
  });

  final List<T> options;
  final T? selected;
  final String Function(T value) labelOf;
  final ValueChanged<T>? onChanged;
  final bool enabled;
  final double height;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: padding,
        itemCount: options.length,
        separatorBuilder: (_, _) => const Gap(6),
        itemBuilder: (context, i) {
          final option = options[i];
          final isSelected = selected != null && option == selected;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: !enabled || onChanged == null
                ? null
                : () => onChanged!(option),
            child: FBadge(
              variant: isSelected
                  ? FBadgeVariant.primary
                  : FBadgeVariant.secondary,
              child: Text(labelOf(option)),
            ),
          );
        },
      ),
    );
  }
}
