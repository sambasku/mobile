import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Material, MaterialType;

import '../layout/pedigree_layout_metrics.dart';
import '../theme/pedigree_view_theme.dart';
import 'pedigree_node_action_bar.dart';
import 'pedigree_node_build_context.dart';
import 'pedigree_node_tap_target.dart';

/// Kartu node default (avatar + label + toolbar opsional).
class PedigreeDefaultNodeCard extends StatelessWidget {
  const PedigreeDefaultNodeCard({
    super.key,
    required this.theme,
    required this.node,
    required this.avatarBuilder,
    this.selectedActions = const [],
  });

  final PedigreeViewTheme theme;
  final PedigreeNodeBuildContext node;
  final PedigreeAvatarBuilder avatarBuilder;
  final List<PedigreeNodeAction> selectedActions;

  @override
  Widget build(BuildContext context) {
    final nameStyle = theme.nameTextStyle.copyWith(
      fontSize: 10,
      fontWeight: node.isFocal || node.isSelected
          ? FontWeight.w700
          : FontWeight.w600,
      color: node.isSelected || node.isFocal ? theme.primary : theme.foreground,
      height: 1.1,
    );
    final metaStyle = theme.secondaryTextStyle.copyWith(
      fontSize: 6.5,
      color: theme.mutedForeground,
      height: 1.1,
    );
    final meta = _personMeta(node.person.secondaryLabel);

    final showToolbar = node.isSelected && selectedActions.isNotEmpty;

    final avatar = SizedBox(
      width: kPedigreeNodeWidth,
      height: kPedigreeAvatarBandHeight,
      child: Center(
        child: _CardAvatar(
          childBuilder: (size) => avatarBuilder(context, node.personId, size),
        ),
      ),
    );

    final labels = Padding(
      padding: const EdgeInsets.only(top: kPedigreeLabelGap),
      child: SizedBox(
        width: kPedigreeNodeWidth,
        height: kPedigreePrimaryLabelHeight + kPedigreeSecondaryLabelHeight,
        child: Column(
          children: [
            Text(
              node.person.primaryLabel,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: nameStyle,
            ),
            if (meta.date != null)
              Text(
                meta.date!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: metaStyle,
              ),
            if (meta.age != null)
              Text(
                meta.age!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: metaStyle,
              ),
          ],
        ),
      ),
    );

    final card = DecoratedBox(
      decoration: BoxDecoration(
        color: theme.background,
        borderRadius: BorderRadius.circular(kPedigreePersonCardRadius),
        border: Border.all(
          color: node.isSelected || node.isFocal ? theme.primary : theme.border,
        ),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [avatar, labels]),
    );

    return SizedBox(
      width: kPedigreeNodeWidth,
      height: kPedigreeNodeHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          PedigreeNodeTapTarget(onToggle: node.onToggle, child: card),
          if (showToolbar)
            Positioned(
              top: 2,
              left: 0,
              right: 0,
              child: Material(
                type: MaterialType.transparency,
                child: PedigreeNodeActionBar(
                  theme: theme,
                  actions: selectedActions,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

({String? date, String? age}) _personMeta(String? raw) {
  final text = raw?.trim();
  if (text == null || text.isEmpty) return (date: null, age: null);
  final parts = text.split(' · ');
  if (parts.length < 2) return (date: text, age: null);
  final date = parts.first.trim();
  final age = parts.sublist(1).join(' · ').trim();
  return (date: date.isEmpty ? null : date, age: age.isEmpty ? null : age);
}

/// Foto sudut membulat di tengah kotak avatar. Seleksi ditandai border kartu.
class _CardAvatar extends StatelessWidget {
  const _CardAvatar({required this.childBuilder});

  final Widget Function(double size) childBuilder;

  static double get _photoSize =>
      kPedigreeAvatarOuterSize -
      (kPedigreeAvatarSelectionRing + kPedigreeAvatarSelectionGap) * 2;

  @override
  Widget build(BuildContext context) {
    final photo = _photoSize;
    return SizedBox.square(
      dimension: kPedigreeAvatarOuterSize,
      child: Center(
        child: SizedBox.square(dimension: photo, child: childBuilder(photo)),
      ),
    );
  }
}
