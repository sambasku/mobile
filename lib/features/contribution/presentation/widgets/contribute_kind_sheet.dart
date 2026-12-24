import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../dictionary/domain/entities/word_detail.dart';
import '../../../dictionary/presentation/dictionary_labels.dart';
import '../../../dictionary/presentation/providers/categories_provider.dart';
import 'category_multi_picker_sheet.dart';
import 'contribute_form_fields.dart';
import 'contribute_sheet_scaffold.dart';

/// Nilai API `word_type`. Yang pertama = bawaan.
const contributeWordTypes = <String>['word', 'idiom', 'peribahasa', 'ungkapan'];

typedef ContributeKind = ({String wordType, Set<String> categoryIds});

/// Panel jenis kata dan kategori topik.
Future<ContributeKind?> showContributeKindSheet(
  BuildContext context, {
  required ContributeKind initial,
}) =>
    showContributeSheet(context, builder: (_) => _KindSheet(initial: initial));

class _KindSheet extends ConsumerStatefulWidget {
  const _KindSheet({required this.initial});

  final ContributeKind initial;

  @override
  ConsumerState<_KindSheet> createState() => _KindSheetState();
}

class _KindSheetState extends ConsumerState<_KindSheet> {
  late String _wordType = widget.initial.wordType;
  late Set<String> _categoryIds = {...widget.initial.categoryIds};

  Future<void> _pickCategories(List<WordCategory> items) async {
    final picked = await showCategoryMultiPickerSheet(
      context,
      items: categoryPickItemsFrom(items),
      selectedIds: _categoryIds,
    );
    if (!mounted || picked == null) return;
    setState(() => _categoryIds = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ContributeSheetScaffold(
      title: l10n.contributeKindCategoryLabel,
      onSave: () =>
          Navigator.of(context)
              .pop((wordType: _wordType, categoryIds: _categoryIds)),
      children: [
        ContributeFieldLabel(l10n.contributeKindLabel),
        ContributeChoiceChips(
          options: contributeWordTypes,
          labelOf: (type) => wordTypeLabel(type, l10n),
          selected: {_wordType},
          onTap: (type) => setState(() => _wordType = type),
        ),
        const Gap(16),
        ContributeFieldLabel(
          l10n.contributeCategoryLabel,
          hint: l10n.contributeCategoryHint,
        ),
        ref
            .watch(categoriesProvider)
            .when(
              loading: () => const ContributeSelectFieldSkeleton(),
              error: (_, _) => ContributeReferenceError(
                message: l10n.contributeCategoryLoadFailed,
                onRetry: () => ref.invalidate(categoriesProvider),
              ),
              data: (items) => ContributeSelectField(
                selectedLabel: [
                  for (final c in items)
                    if (_categoryIds.contains(c.id)) c.name,
                ].join(', '),
                hint: items.isEmpty ? '-' : l10n.contributeCategoryPick,
                onTap: items.isEmpty ? null : () => _pickCategories(items),
              ),
            ),
      ],
    );
  }
}
