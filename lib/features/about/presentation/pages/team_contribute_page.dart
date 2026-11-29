import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../l10n/app_localizations.dart';

/// Halaman sektor yang bisa terlibat + CTA email di bawah.
class TeamContributePage extends StatelessWidget {
  const TeamContributePage({super.key});

  static const path = '/about/contribute';

  static final Uri _teamEmailUri = Uri(
    scheme: 'mailto',
    path: 'mail@sambasku.com',
    queryParameters: {
      'subject': 'Minat gabung tim SambasKu',
      'body':
          'Halo Tim SambasKu,\n\nSaya ingin ikut berkontribusi.\n\nMinat / sektor:\n- \n\nKeahlian:\n- \n\nHal yang ingin saya bagikan:\n- \n',
    },
  );

  Future<void> _openTeamEmail(BuildContext context) async {
    final ok = await launchUrl(_teamEmailUri);
    if (!ok && context.mounted) {
      showFToast(
        context: context,
        title: Text(AppLocalizations.of(context).aboutOpenEmailFailed),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);
    final sectors = <(String, String)>[
      (l10n.aboutContributeSectorCultureTitle, l10n.aboutContributeSectorCultureBody),
      (l10n.aboutContributeSectorLanguageTitle, l10n.aboutContributeSectorLanguageBody),
      (l10n.aboutContributeSectorProgrammerTitle, l10n.aboutContributeSectorProgrammerBody),
      (l10n.aboutContributeSectorDataTitle, l10n.aboutContributeSectorDataBody),
      (l10n.aboutContributeSectorDesignTitle, l10n.aboutContributeSectorDesignBody),
      (l10n.aboutContributeSectorWritingTitle, l10n.aboutContributeSectorWritingBody),
      (l10n.aboutContributeSectorMediaTitle, l10n.aboutContributeSectorMediaBody),
      (l10n.aboutContributeSectorCommunityTitle, l10n.aboutContributeSectorCommunityBody),
      (l10n.aboutContributeSectorMapTitle, l10n.aboutContributeSectorMapBody),
    ];

    return FScaffold(
      childPad: true,
      header: FHeader.nested(
        title: Text(l10n.aboutContributeWhoTitle),
        prefixes: [
          FHeaderAction.back(
            onPress: () => context.canPop()
                ? context.pop()
                : context.go('/about/sponsorship?tab=team'),
          ),
        ],
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(0, 8, 0, 32),
        children: [
          _EmailCtaBlock(onPress: () => _openTeamEmail(context)),
          const Gap(16),
          Text(
            l10n.aboutContributeWhoIntro,
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
              height: 1.4,
            ),
          ),
          const Gap(16),
          for (var i = 0; i < sectors.length; i++) ...[
            _SectorBlock(title: sectors[i].$1, body: sectors[i].$2),
            if (i < sectors.length - 1) const Gap(12),
          ],
        ],
      ),
    );
  }
}

class _SectorBlock extends StatelessWidget {
  const _SectorBlock({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.typography.body.sm.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colors.foreground,
          ),
        ),
        const Gap(2),
        Text(
          body,
          style: theme.typography.body.xs.copyWith(
            color: theme.colors.mutedForeground,
            height: 1.35,
          ),
        ),
      ],
    );
  }
}

class _EmailCtaBlock extends StatelessWidget {
  const _EmailCtaBlock({required this.onPress});

  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onPress,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.aboutTeamCtaTitle,
                      style: theme.typography.body.sm.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.colors.foreground,
                      ),
                    ),
                    const Gap(2),
                    Text(
                      l10n.aboutTeamCtaBody,
                      style: theme.typography.body.xs.copyWith(
                        color: theme.colors.mutedForeground,
                        height: 1.35,
                      ),
                    ),
                    const Gap(4),
                    Text(
                      l10n.aboutTeamCtaEmail,
                      style: theme.typography.body.xs.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colors.primary,
                      ),
                    ),
                    const Gap(4),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          FLucideIcons.mail,
                          size: 12,
                          color: theme.colors.primary,
                        ),
                        const Gap(4),
                        Text(
                          l10n.aboutTeamCtaAction,
                          style: theme.typography.body.xs.copyWith(
                            fontWeight: FontWeight.w600,
                            color: theme.colors.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(
                FLucideIcons.chevronRight,
                size: 16,
                color: theme.colors.mutedForeground,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
