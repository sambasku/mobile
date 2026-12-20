import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/statistics_api.dart';

/// Badge kategori kurasi statistik (compact).
class StatisticCategoryBadge extends StatelessWidget {
  const StatisticCategoryBadge({super.key, required this.category});

  final StatisticCategoryRef category;

  @override
  Widget build(BuildContext context) {
    return FBadge(
      variant: FBadgeVariant.secondary,
      child: Text(
        category.label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}