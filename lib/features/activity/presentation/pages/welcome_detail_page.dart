import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/entity_comments/entity_comment.dart';
import '../../../../shared/entity_comments/entity_comments_section.dart';
import '../../../../shared/utils/public_account_name.dart';
import '../../../../shared/widgets/cached_network_image_with_fallback.dart';
import '../../../user_profile/presentation/providers/user_profile_providers.dart';
import '../../../user_profile/user_profile_router.dart';

/// Detail sapaan welcome: header warga baru + thread komentar.
class WelcomeDetailPage extends ConsumerStatefulWidget {
  const WelcomeDetailPage({super.key, required this.username});

  final String username;

  @override
  ConsumerState<WelcomeDetailPage> createState() => _WelcomeDetailPageState();
}

class _WelcomeDetailPageState extends ConsumerState<WelcomeDetailPage> {
  @override
  void initState() {
    super.initState();
    unawaited(
      AnalyticsService.instance.logWelcomeOpen(username: widget.username),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final profileAsync = ref.watch(publicProfileProvider(widget.username));

    return FScaffold(
      childPad: false,
      scaffoldStyle: .delta(
        footerDecoration: .value(const BoxDecoration()),
      ),
      header: FHeader.nested(
        title: Text(l10n.welcomeDetailTitle),
        prefixes: [
          FHeaderAction.back(
            onPress: () =>
                context.canPop() ? context.pop() : context.go('/'),
          ),
        ],
      ),
      footer: EntityCommentEntryBar(
        target: EntityCommentTarget.welcome,
        entityId: widget.username,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          profileAsync.when(
            loading: () => const Center(child: FCircularProgress(size: .sm)),
            error: (_, _) => FAlert(
              title: Text(l10n.welcomeDetailLoadFailed),
            ),
            data: (p) {
              final name = displayPublicAccountLabel(
                displayName: p.displayName,
                username: p.username,
              );
              return FTileGroup(
                children: [
                  FTile(
                    prefix: ClipOval(
                      child: SizedBox(
                        width: 40,
                        height: 40,
                        child: p.avatarUrl != null && p.avatarUrl!.isNotEmpty
                            ? CachedNetworkImageWithFallback(
                                imageUrl: p.avatarUrl!,
                                fit: BoxFit.cover,
                              )
                            : ColoredBox(
                                color: context.theme.colors.secondary,
                                child: Icon(
                                  FLucideIcons.user,
                                  color: context.theme.colors.mutedForeground,
                                ),
                              ),
                      ),
                    ),
                    title: Text(name),
                    subtitle: Text(l10n.feedKindWelcome),
                    onPress: () {
                      if (!isLinkablePublicUsername(p.username)) return;
                      context.push(
                        UserProfileRouter.profile.path.replaceFirst(
                          ':username',
                          Uri.encodeComponent(p.username),
                        ),
                      );
                    },
                  ),
                ],
              );
            },
          ),
          const Gap(16),
          Text(
            l10n.welcomeDetailHint,
            style: context.theme.typography.body.sm.copyWith(
              color: context.theme.colors.mutedForeground,
            ),
          ),
          const Gap(12),
          EntityCommentsSection(
            target: EntityCommentTarget.welcome,
            entityId: widget.username,
          ),
        ],
      ),
    );
  }
}
