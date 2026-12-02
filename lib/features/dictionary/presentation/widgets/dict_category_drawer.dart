import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/word_detail.dart';

const _kDrawerAnim = Duration(milliseconds: 250);

/// Drawer kanan: pilih kategori glosarium (mode Sambas), terapkan lewat CTA.
Future<void> showDictCategoryDrawer(
  BuildContext context, {
  required List<WordCategory> categories,
  required String? selectedCategoryId,
  required ValueChanged<String?> onApply,
}) {
  final l10n = AppLocalizations.of(context);
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: l10n.dictCategoryDrawerTitle,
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
              child: _DictCategoryDrawerPanel(
                categories: categories,
                selectedCategoryId: selectedCategoryId,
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

class _DictCategoryDrawerPanel extends StatefulWidget {
  const _DictCategoryDrawerPanel({
    required this.categories,
    required this.selectedCategoryId,
    required this.onApply,
  });

  final List<WordCategory> categories;
  final String? selectedCategoryId;
  final ValueChanged<String?> onApply;

  @override
  State<_DictCategoryDrawerPanel> createState() =>
      _DictCategoryDrawerPanelState();
}

class _DictCategoryDrawerPanelState extends State<_DictCategoryDrawerPanel> {
  String? _draftCategoryId;

  @override
  void initState() {
    super.initState();
    _draftCategoryId = widget.selectedCategoryId;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
          child: FHeader.nested(
            title: Text(l10n.dictCategoryDrawerTitle),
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
                    title: Text(l10n.dictCategoryDrawerAll),
                    suffix: _draftCategoryId == null
                        ? Icon(
                            FLucideIcons.check,
                            size: 18,
                            color: theme.colors.primary,
                          )
                        : null,
                    onPress: () => setState(() => _draftCategoryId = null),
                  ),
                  for (final c in widget.categories)
                    FTile(
                      title: Text(c.name),
                      suffix: _draftCategoryId == c.id
                          ? Icon(
                              FLucideIcons.check,
                              size: 18,
                              color: theme.colors.primary,
                            )
                          : null,
                      onPress: () => setState(() => _draftCategoryId = c.id),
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
            child: FButton(
              onPress: () {
                widget.onApply(_draftCategoryId);
                Navigator.of(context).pop();
              },
              child: Text(l10n.dictCategoryDrawerApply),
            ),
          ),
        ),
      ],
    );
  }
}