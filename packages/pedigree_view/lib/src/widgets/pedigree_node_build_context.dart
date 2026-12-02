import 'package:flutter/widgets.dart';

import '../models/pedigree_node_data.dart';

/// State saat membangun satu node (inject ke [PedigreeNodeBuilder]).
class PedigreeNodeBuildContext {
  const PedigreeNodeBuildContext({
    required this.person,
    required this.personId,
    required this.isSelected,
    required this.isFocal,
    required this.onToggle,
    this.collapsedParentCount,
    this.onCollapsedBranchPress,
    this.kinSpouseIds = const [],
    this.hiddenDescendantCount,
    this.onHiddenDescendantsPress,
  });

  final PedigreeNodeData person;
  final String personId;
  final bool isSelected;
  final bool isFocal;
  final VoidCallback onToggle;

  /// Orang tua ada di data tapi disembunyikan (sudut pandang lain).
  final int? collapsedParentCount;
  final VoidCallback? onCollapsedBranchPress;

  /// Id pasangan kerabat yang ada di POV aktif. Kartunya tidak disatukan di layout.
  final List<String> kinSpouseIds;

  /// Keturunan lain leluhur ini yang dilipat (paman, sepupu, dst).
  final int? hiddenDescendantCount;
  final VoidCallback? onHiddenDescendantsPress;
}

typedef PedigreeNodeBuilder = Widget Function(
  BuildContext context,
  PedigreeNodeBuildContext node,
);

typedef PedigreeAvatarBuilder = Widget Function(
  BuildContext context,
  String personId,
  double size,
);
