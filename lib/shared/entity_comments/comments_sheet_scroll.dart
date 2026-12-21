import 'package:material_ui/material_ui.dart';

/// Physics daftar komentar di [DraggableScrollableSheet] (overscroll + drag sheet).
const commentsSheetScrollPhysics = BouncingScrollPhysics(
  parent: AlwaysScrollableScrollPhysics(),
);

ScrollPhysics? commentsSheetScrollPhysicsFor(ScrollController? controller) {
  if (controller == null) return null;
  return commentsSheetScrollPhysics;
}