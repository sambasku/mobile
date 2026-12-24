import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import 'app_motion.dart';

/// Panel kanan setinggi layar (filter, pilihan jenis, preferensi).
///
/// [barrierLabel] dibaca pembaca layar untuk area di luar panel.
Future<T?> showAppSideDrawer<T>(
  BuildContext context, {
  required String barrierLabel,
  required WidgetBuilder builder,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: barrierLabel,
    transitionDuration: AppMotion.of(context, AppMotion.medium),
    pageBuilder: (context, _, _) {
      final width = MediaQuery.sizeOf(context).width;
      final panelWidth = width < 360 ? width * 0.88 : 320.0;
      return Align(
        alignment: Alignment.centerRight,
        child: Material(
          color: context.theme.colors.background,
          elevation: 12,
          child: SafeArea(
            child: SizedBox(
              width: panelWidth,
              height: double.infinity,
              child: builder(context),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (context, animation, _, child) => SlideTransition(
      position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
          .animate(
            CurvedAnimation(
              parent: animation,
              curve: AppMotion.enter,
              reverseCurve: AppMotion.exit,
            ),
          ),
      child: child,
    ),
  );
}
