import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/app_localizations.dart';
import '../../about_router.dart';

/// Placeholder penawaran sponsorship (konten nyata sesi lanjut).
class SponsorshipFormPage extends StatelessWidget {
  const SponsorshipFormPage({super.key});

  static const path = '/about/sponsorship/form';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    return FScaffold(
      childPad: true,
      header: FHeader.nested(
        title: Text(l10n.aboutSponsorshipFormTitle),
        prefixes: [
          FHeaderAction.back(
            onPress: () => context.canPop()
                ? context.pop()
                : context.go(AboutRouter.sponsorshipTeam.path),
          ),
        ],
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            l10n.aboutSponsorshipFormComingSoon,
            textAlign: TextAlign.center,
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
              height: 1.45,
            ),
          ),
        ),
      ),
    );
  }
}
