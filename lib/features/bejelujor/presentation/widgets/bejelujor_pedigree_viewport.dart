import 'package:material_ui/material_ui.dart';
import 'package:pedigree_view/pedigree_view.dart';

import '../pedigree/bejelujor_pedigree_layout_facade.dart';

double bejelujorPedigreeFitScale({
  required BejelujorPedigreeLayout layout,
  required Size viewportSize,
  double padding = 40,
}) => pedigreeFitScale(
  layout: layout,
  viewportSize: viewportSize,
  padding: padding,
);

void bejelujorFocusPedigreeOnFocal({
  required TransformationController controller,
  required Size viewportSize,
  required BejelujorPedigreeLayout layout,
  double padding = 40,
}) => pedigreeFocusOnFocal(
  controller: controller,
  viewportSize: viewportSize,
  layout: layout,
  padding: padding,
  gutter: PedigreeViewportGutter.bejelujor,
);

void bejelujorFocusPedigreeViewport({
  required TransformationController controller,
  required Size viewportSize,
  required BejelujorPedigreeLayout layout,
  double padding = 40,
}) => pedigreeFocusViewport(
  controller: controller,
  viewportSize: viewportSize,
  layout: layout,
  padding: padding,
);

void bejelujorFocusPedigreeOnPerson({
  required TransformationController controller,
  required Size viewportSize,
  required BejelujorPedigreeLayout layout,
  required String personId,
  double scale = 1.0,
  double padding = 32,
}) => pedigreeFocusOnPerson(
  controller: controller,
  viewportSize: viewportSize,
  layout: layout,
  personId: personId,
  scale: scale,
  gutter: PedigreeViewportGutter.bejelujor,
);
