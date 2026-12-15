import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:pedigree_view/pedigree_view.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/bejelujor_models.dart';
import 'bejelujor_person_photo.dart';

/// Jarak badge pojok dari tepi foto (hindari nabrak bingkai putus-putus).
const double kBejelujorNodeCornerBadgeInset = 6;

/// Kartu node Bejelujor. Aksi orang terpilih ada di dock bawah layar.
class BejelujorPedigreeNodeCard extends StatelessWidget {
  const BejelujorPedigreeNodeCard({
    super.key,
    required this.node,
    required this.person,
    required this.l10n,
    required this.snapshot,
    required this.pedigreeTheme,
    required this.onEdit,
    this.onAddRelation,
    this.onKinSpouseSetFocal,
    this.collapsedParentsLabel,
  });

  final PedigreeNodeBuildContext node;
  final BejelujorPerson person;
  final AppLocalizations l10n;
  final BejelujorGraphSnapshot snapshot;
  final PedigreeViewTheme pedigreeTheme;
  final VoidCallback onEdit;

  /// Tekan lama: sama dengan tombol tambah relasi di dock.
  final VoidCallback? onAddRelation;

  /// Pindah POV ke pasangan kerabat (shortcut di kartu terpilih).
  final ValueChanged<BejelujorPerson>? onKinSpouseSetFocal;
  final String? collapsedParentsLabel;

  void _onLongPressAdd() {
    HapticFeedback.mediumImpact();
    onAddRelation?.call();
  }

  void _onDoubleTapEdit() {
    HapticFeedback.lightImpact();
    onEdit();
  }

  @override
  Widget build(BuildContext context) {
    final hasOwnTreePath =
        node.collapsedParentCount != null &&
        node.onCollapsedBranchPress != null &&
        collapsedParentsLabel != null;
    final kinSpouses = node.kinSpouseIds
        .map(snapshot.personById)
        .whereType<BejelujorPerson>()
        .toList();
    final kinSpouseNames = kinSpouses
        .map((p) => p.displayLabel(l10n.bejelujorPersonUnknown))
        .toList();

    return PedigreeDefaultNodeCard(
      theme: pedigreeTheme,
      node: node,
      onLongPress: onAddRelation == null ? null : _onLongPressAdd,
      avatarBuilder: (context, personId, size) {
        return Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              // Foto terpilih → profil; belum terpilih → pilih dulu.
              onTap: node.isSelected ? onEdit : node.onToggle,
              onDoubleTap: _onDoubleTapEdit,
              onLongPress: onAddRelation == null ? null : _onLongPressAdd,
              child: BejelujorPersonPhoto(
                size: size.width,
                height: size.height,
                showSexAccent: false,
                localPath: snapshot.primaryPhotoByPersonId[personId],
                semanticsLabel: l10n.bejelujorPrimaryPhoto,
                sex: person.sex,
              ),
            ),
            if (hasOwnTreePath)
              Positioned(
                top: kBejelujorNodeCornerBadgeInset,
                right: kBejelujorNodeCornerBadgeInset,
                child: IgnorePointer(
                  child: Semantics(
                    label: collapsedParentsLabel,
                    child: Icon(
                      FLucideIcons.network,
                      size: 10,
                      color: pedigreeTheme.primary,
                    ),
                  ),
                ),
              ),
            if (node.hiddenDescendantCount != null &&
                node.onHiddenDescendantsPress != null)
              Positioned(
                top: kBejelujorNodeCornerBadgeInset,
                left: kBejelujorNodeCornerBadgeInset,
                child: Semantics(
                  button: true,
                  label: l10n.bejelujorPedigreeHiddenRelatives(
                    node.hiddenDescendantCount!,
                  ),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: node.onHiddenDescendantsPress,
                    child: Padding(
                      padding: const EdgeInsets.all(2),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: pedigreeTheme.primary,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 3,
                            vertical: 1,
                          ),
                          child: Text(
                            '+${node.hiddenDescendantCount}',
                            style: TextStyle(
                              fontSize: 8,
                              height: 1.1,
                              fontWeight: FontWeight.w600,
                              color: pedigreeTheme.background,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            // Kartu terpilih: ikon hati jadi tombol "lihat silsilah pasangan".
            if (kinSpouses.isNotEmpty &&
                node.isSelected &&
                onKinSpouseSetFocal != null)
              Positioned(
                left: 0,
                bottom: 0,
                width: 28,
                height: 28,
                child: Semantics(
                  button: true,
                  label: l10n.bejelujorKinSpouseGoPov(kinSpouseNames.first),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onKinSpouseSetFocal!(kinSpouses.first),
                    child: Center(
                      child: Icon(
                        FLucideIcons.heart,
                        size: 14,
                        color: pedigreeTheme.primary,
                      ),
                    ),
                  ),
                ),
              )
            else if (kinSpouses.isNotEmpty)
              Positioned(
                left: 4,
                bottom: 4,
                child: IgnorePointer(
                  child: Semantics(
                    label: l10n.bejelujorKinSpouse(kinSpouseNames.join(', ')),
                    child: Icon(
                      FLucideIcons.heart,
                      size: 14,
                      color: pedigreeTheme.primary,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
