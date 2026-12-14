import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/word_detail.dart';

/// Bottomsheet multi-check kategori. Return daftar id terpilih (kosong = semua).
Future<List<String>?> showDictCategoryPickerSheet(
  BuildContext context, {
  required List<WordCategory> categories,
  required List<String> selectedIds,
}) {
  return showModalBottomSheet<List<String>>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sheetContext) {
      return _DictCategoryPickerBody(
        categories: categories,
        initialSelectedIds: selectedIds,
      );
    },
  );
}

class _DictCategoryPickerBody extends StatefulWidget {
  const _DictCategoryPickerBody({
    required this.categories,
    required this.initialSelectedIds,
  });

  final List<WordCategory> categories;
  final List<String> initialSelectedIds;

  @override
  State<_DictCategoryPickerBody> createState() => _DictCategoryPickerBodyState();
}

class _DictCategoryPickerBodyState extends State<_DictCategoryPickerBody> {
  late Set<String> _selected;

  @override
  void initState() {
    super.initState();
    _selected = {...widget.initialSelectedIds};
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bottom = MediaQuery.paddingOf(context).bottom;
    final viewInsets = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: viewInsets),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 8, 0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.dictFilterCategorySheetTitle,
                    style: context.theme.typography.body.lg.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                FHeaderAction(
                  icon: const Icon(FLucideIcons.x),
                  onPress: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          const Gap(8),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.5,
            ),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              children: [
                FTileGroup(
                  children: [
                    for (final c in widget.categories)
                      FTile(
                        title: Text(c.name),
                        suffix: FCheckbox(
                          value: _selected.contains(c.id),
                          onChange: (on) {
                            setState(() {
                              if (on) {
                                _selected.add(c.id);
                              } else {
                                _selected.remove(c.id);
                              }
                            });
                          },
                        ),
                        onPress: () {
                          setState(() {
                            if (_selected.contains(c.id)) {
                              _selected.remove(c.id);
                            } else {
                              _selected.add(c.id);
                            }
                          });
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(12, 8, 12, 8 + bottom),
            child: FButton(
              onPress: () =>
                  Navigator.of(context).pop(_selected.toList(growable: false)),
              child: Text(l10n.dictCategoryDrawerApply),
            ),
          ),
        ],
      ),
    );
  }
}
