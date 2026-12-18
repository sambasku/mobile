import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

/// Tombol kecil (FButton xs) untuk area sempit: header kartu, baris aksi.
class SmallButton extends StatelessWidget {
  const SmallButton({
    super.key,
    required this.label,
    required this.onPress,
    this.variant = FButtonVariant.outline,
    this.prefixIcon,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPress;
  final FButtonVariant variant;
  final IconData? prefixIcon;

  /// Lebar penuh parent (mis. satu baris dua tombol di profil).
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final button = FButton(
      variant: variant,
      size: FButtonSizeVariant.xs,
      onPress: onPress,
      prefix: prefixIcon == null ? null : Icon(prefixIcon),
      child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
    if (!expand) return button;
    return SizedBox(width: double.infinity, child: button);
  }
}
