import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/word_detail.dart';
import '../../domain/entities/word_enrichment_filters.dart';
import 'dict_category_picker_sheet.dart';

const _kDrawerAnim = Duration(milliseconds: 250);

/// Drawer kanan: filter kategori (via sheet) + kelengkapan media.
Future<void> showDictFilterDrawer(
  BuildContext context, {
  required List<WordCategory> categories,
  required WordEnrichmentFilters filters,
  required ValueChanged<WordEnrichmentFilters> onApply,
}) {
  final l10n = AppLocalizations.of(context);
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: l10n.dictFilterDrawerTitle,
    transitionDuration: _kDrawerAnim,
    pageBuilder: (context, animation, secondaryAnimation) {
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
              child: _DictFilterDrawerPanel(
                categories: categories,
                initialFilters: filters,
                onApply: onApply,
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      );
    },
  );
}

class _DictFilterDrawerPanel extends StatefulWidget {
  const _DictFilterDrawerPanel({
    required this.categories,
    required this.initialFilters,
    required this.onApply,
  });

  final List<WordCategory> categories;
  final WordEnrichmentFilters initialFilters;
  final ValueChanged<WordEnrichmentFilters> onApply;

  @override
  State<_DictFilterDrawerPanel> createState() => _DictFilterDrawerPanelState();
}

class _DictFilterDrawerPanelState extends State<_DictFilterDrawerPanel> {
  late WordEnrichmentFilters _draft;

  @override
  void initState() {
    super.initState();
    _draft = widget.initialFilters;
  }

  bool get _draftDirty => _draft.isActive;

  String _categorySubtitle(AppLocalizations l10n) {
    if (_draft.categories.isEmpty) return l10n.dictFilterCategoryAll;
    if (_draft.categories.length == 1) {
      final id = _draft.categories.first;
      for (final c in widget.categories) {
        if (c.id == id) return c.name;
      }
      return l10n.dictFilterCategoryCount(_draft.categories.length);
    }
    return l10n.dictFilterCategoryCount(_draft.categories.length);
  }

  Future<void> _openCategorySheet() async {
    final picked = await showDictCategoryPickerSheet(
      context,
      categories: widget.categories,
      selectedIds: _draft.categories,
    );
    if (!mounted || picked == null) return;
    setState(() {
      _draft = _draft.copyWith(categories: List<String>.from(picked));
    });
  }

  void _reset() {
    setState(() => _draft = WordEnrichmentFilters.empty);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
          child: FHeader.nested(
            title: Text(l10n.dictFilterDrawerTitle),
            suffixes: [
              FHeaderAction(
                icon: const Icon(FLucideIcons.x),
                onPress: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
        const Gap(8),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            children: [
              FTileGroup(
                children: [
                  FTile(
                    title: Text(l10n.dictCategory),
                    subtitle: Text(_categorySubtitle(l10n)),
                    suffix: const Icon(FLucideIcons.chevronRight, size: 18),
                    onPress: _openCategorySheet,
                  ),
                ],
              ),
              const Gap(16),
              Text(
                l10n.dictFilterEnrichmentSection,
                style: context.theme.typography.body.sm.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Gap(8),
              FTileGroup(
                children: [
                  _mediaTile(
                    title: l10n.dictFilterHasAudio,
                    value: _draft.hasAudio,
                    onChange: (v) => setState(
                      () => _draft = _draft.copyWith(hasAudio: v),
                    ),
                  ),
                  _mediaTile(
                    title: l10n.dictFilterHasImage,
                    value: _draft.hasImage,
                    onChange: (v) => setState(
                      () => _draft = _draft.copyWith(hasImage: v),
                    ),
                  ),
                  _mediaTile(
                    title: l10n.dictFilterHasExample,
                    value: _draft.hasExample,
                    onChange: (v) => setState(
                      () => _draft = _draft.copyWith(hasExample: v),
                    ),
                  ),
                  _mediaTile(
                    title: l10n.dictFilterHasPronunciation,
                    value: _draft.hasPronunciation,
                    onChange: (v) => setState(
                      () => _draft = _draft.copyWith(hasPronunciation: v),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FButton(
                  variant: FButtonVariant.outline,
                  onPress: _draftDirty ? _reset : null,
                  child: Text(l10n.dictFilterReset),
                ),
                const Gap(8),
                FButton(
                  onPress: () {
                    widget.onApply(_draft);
                    Navigator.of(context).pop();
                  },
                  child: Text(l10n.dictCategoryDrawerApply),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  FTile _mediaTile({
    required String title,
    required bool value,
    required ValueChanged<bool> onChange,
  }) {
    return FTile(
      title: Text(title),
      suffix: FCheckbox(value: value, onChange: onChange),
      onPress: () => onChange(!value),
    );
  }
}
