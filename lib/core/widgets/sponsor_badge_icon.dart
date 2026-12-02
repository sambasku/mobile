import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../../l10n/app_localizations.dart';
import '../../shared/utils/info_bottom_sheet.dart';
import '../theme/f_colors_x.dart';

/// Lencana handshake berwarna tier sponsor (di samping nama akun).
class SponsorBadgeIcon extends StatelessWidget {
  const SponsorBadgeIcon({
    super.key,
    this.tier,
    this.size = 18,
    this.onTap,
  });

  /// perak | emas | intan | mustika | null (= emas visual).
  final String? tier;
  final double size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final icon = Icon(
      FLucideIcons.handshake,
      size: size,
      color: context.theme.colors.sponsorTierColor(tier),
    );
    if (onTap == null) return icon;
    return Semantics(
      button: true,
      label: AppLocalizations.of(context).sponsorBadgeSemantics,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(padding: const EdgeInsets.all(4), child: icon),
      ),
    );
  }
}

Future<void> showSponsorBadgeInfo(BuildContext context, {String? tier}) {
  final l10n = AppLocalizations.of(context);
  final (title, message) = switch (tier) {
    'perak' => (l10n.sponsorBadgeTitlePerak, l10n.sponsorBadgeBodyPerak),
    'emas' => (l10n.sponsorBadgeTitleEmas, l10n.sponsorBadgeBodyEmas),
    'intan' => (l10n.sponsorBadgeTitleIntan, l10n.sponsorBadgeBodyIntan),
    'mustika' => (l10n.sponsorBadgeTitleMustika, l10n.sponsorBadgeBodyMustika),
    _ => (l10n.sponsorBadgeTitle, l10n.sponsorBadgeBody),
  };
  return showAppInfoSheet(context, title: title, message: message);
}
