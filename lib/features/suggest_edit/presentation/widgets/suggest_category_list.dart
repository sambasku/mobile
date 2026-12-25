import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../dictionary/domain/entities/word_detail.dart';
import '../../domain/suggest_category.dart';
import '../suggest_edit_labels.dart';

/// Daftar "apa yang mau diubah": tiap baris menampilkan isi kata sekarang.
/// Kelompok yang jarang dipakai baru muncul setelah "Pilihan lain" diketuk.
class SuggestCategoryList extends StatefulWidget {
  const SuggestCategoryList({
    super.key,
    required this.detail,
    required this.onSelect,
  });

  final WordDetail detail;
  final ValueChanged<SuggestCategory> onSelect;

  @override
  State<SuggestCategoryList> createState() => _SuggestCategoryListState();
}

class _SuggestCategoryListState extends State<SuggestCategoryList> {
  bool _showMore = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final available = suggestCategoriesFor(widget.detail).toSet();
    return ListView(
      padding: const EdgeInsets.fromLTRB(0, 4, 0, 8),
      children: [
        Text(
          l10n.suggestWhatToChange(widget.detail.lemma),
          style: theme.typography.body.md.copyWith(fontWeight: FontWeight.w600),
        ),
        for (final group in SuggestCategoryGroup.values)
          if (_showMore || !group.isAdvanced) ...[
            const Gap(12),
            FTileGroup(
              label: Text(suggestCategoryGroupLabel(group, l10n)),
              children: [
                for (final c in group.categories)
                  if (available.contains(c)) _tile(c, l10n),
              ],
            ),
          ],
        if (!_showMore) ...[
          const Gap(12),
          FTile(
            title: Text(l10n.suggestMoreOptions),
            subtitle: Text(l10n.suggestMoreOptionsDesc),
            suffix: const Icon(FLucideIcons.chevronDown, size: 16),
            onPress: () => setState(() => _showMore = true),
          ),
        ],
      ],
    );
  }

  FTile _tile(SuggestCategory category, AppLocalizations l10n) {
    final current = suggestCurrentSummary(category, widget.detail, l10n);
    return FTile(
      title: Text(suggestCategoryLabel(category, l10n)),
      subtitle: Text(
        current == null
            ? suggestCategoryDescription(category, l10n)
            : l10n.suggestCurrentValue(current),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      suffix: const Icon(FLucideIcons.chevronRight, size: 16),
      onPress: () => widget.onSelect(category),
    );
  }
}
