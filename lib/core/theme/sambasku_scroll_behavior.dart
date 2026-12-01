import 'package:material_ui/material_ui.dart';

/// Scroll default app: drag tutup keyboard bila belum di-set eksplisit di
/// [ScrollView.keyboardDismissBehavior].
class SambaskuScrollBehavior extends MaterialScrollBehavior {
  const SambaskuScrollBehavior();

  @override
  ScrollViewKeyboardDismissBehavior getKeyboardDismissBehavior(
    BuildContext context,
  ) =>
      ScrollViewKeyboardDismissBehavior.onDrag;
}