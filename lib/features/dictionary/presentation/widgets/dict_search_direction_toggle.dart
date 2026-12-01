import 'dart:math' as math;

import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';

/// Durasi animasi toggle + panel daftar kata (selaras [dictSearchPanelTransition]).
const kDictSearchToggleAnim = Duration(milliseconds: 220);

const double _kLangIconWidth = 14;
const double _kLangIconGap = 4;

/// Prefix field cari: label bahasa aktif + ikon swap (ketuk ganti arah).
class DictSearchDirectionFieldPrefix extends StatelessWidget {
  const DictSearchDirectionFieldPrefix({
    super.key,
    required this.searchIn,
    required this.onToggle,
  });

  /// `lemma` = Sambas, `translation` = Indonesia.
  final String searchIn;
  final VoidCallback onToggle;

  bool get _isLemma => searchIn == 'lemma';

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);
    final label =
        _isLemma ? l10n.dictLangSambas : l10n.dictLangIndonesia;
    final semantics = _isLemma
        ? l10n.dictSearchDirectionToggleSemanticsToIndonesia
        : l10n.dictSearchDirectionToggleSemanticsToSambas;
    final labelStyle = theme.typography.body.xs.copyWith(
      fontWeight: FontWeight.w700,
      color: theme.colors.primary,
    );
    final labelSlotWidth = _maxLangLabelWidth(
      context,
      style: labelStyle,
      sambas: l10n.dictLangSambas,
      indonesia: l10n.dictLangIndonesia,
    );

    return Semantics(
      button: true,
      label: semantics,
      child: FTappable(
        onPress: onToggle,
        child: Padding(
          padding: const EdgeInsets.only(left: 10, right: 6),
          child: SizedBox(
            width: labelSlotWidth + _kLangIconGap + _kLangIconWidth,
            child: Row(
              children: [
                SizedBox(
                  width: labelSlotWidth,
                  child: AnimatedSwitcher(
                    duration: kDictSearchToggleAnim,
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: child,
                    ),
                    child: Align(
                      key: ValueKey<String>(searchIn),
                      alignment: Alignment.centerRight,
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: labelStyle,
                      ),
                    ),
                  ),
                ),
                const Gap(_kLangIconGap),
                Icon(
                  FLucideIcons.arrowLeftRight,
                  size: _kLangIconWidth,
                  color: theme.colors.mutedForeground,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

double _maxLangLabelWidth(
  BuildContext context, {
  required TextStyle style,
  required String sambas,
  required String indonesia,
}) {
  final painter = TextPainter(textDirection: Directionality.of(context));
  var maxWidth = 0.0;
  for (final text in [sambas, indonesia]) {
    painter.text = TextSpan(text: text, style: style);
    painter.layout();
    maxWidth = math.max(maxWidth, painter.width);
  }
  return maxWidth.ceilToDouble();
}

/// Cross-fade + slide tipis antar panel (anti glitch layout vertikal).
Widget dictSearchPanelTransition(Widget child, Animation<double> animation) {
  final curved = CurvedAnimation(
    parent: animation,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );
  return FadeTransition(
    opacity: curved,
    child: SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 0.04),
        end: Offset.zero,
      ).animate(curved),
      child: child,
    ),
  );
}