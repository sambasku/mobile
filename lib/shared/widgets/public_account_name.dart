import 'package:flutter/widgets.dart';
import 'package:gap/gap.dart';

import '../../core/widgets/role_badge.dart';
import '../../core/widgets/sponsor_badge_icon.dart';
import '../../core/widgets/verified_badge_icon.dart';
import '../../l10n/app_localizations.dart';

/// Nama akun publik + satu lencana peran (verifikator atau sponsor).
///
/// Dual peran: default sponsor; [displayedRoleBadge] override dari owner.
class PublicAccountName extends StatelessWidget {
  const PublicAccountName({
    super.key,
    required this.label,
    this.isVerifier = false,
    this.isSponsor = false,
    this.sponsorTier,
    this.displayedRoleBadge,
    this.style,
    this.onTap,
    this.badgeSize = 13,
    this.maxLines = 1,
  });

  final String label;
  final bool isVerifier;
  final bool isSponsor;
  final String? sponsorTier;
  final String? displayedRoleBadge;
  final TextStyle? style;
  final VoidCallback? onTap;
  final double badgeSize;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      label,
      style: style,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
    );
    final name = onTap == null
        ? text
        : Semantics(
            button: true,
            label: AppLocalizations.of(context).publicAccountViewProfile(label),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: text,
            ),
          );

    final badge = effectiveRoleBadge(
      isVerifier: isVerifier,
      isSponsor: isSponsor,
      displayedRoleBadge: displayedRoleBadge,
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: name),
        if (badge == RoleBadgeKind.verifier) ...[
          const Gap(3),
          VerifiedBadgeIcon(
            size: badgeSize,
            onTap: () => showVerifierBadgeInfo(context),
          ),
        ],
        if (badge == RoleBadgeKind.sponsor) ...[
          const Gap(3),
          SponsorBadgeIcon(
            tier: sponsorTier,
            size: badgeSize,
            onTap: () => showSponsorBadgeInfo(context, tier: sponsorTier),
          ),
        ],
      ],
    );
  }
}
