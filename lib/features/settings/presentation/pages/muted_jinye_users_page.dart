import 'dart:async';

import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/report/jinye_mute_api.dart';
import '../../../../shared/report/jinye_muted_users_provider.dart';
import '../../../../shared/utils/public_account_name.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../../jinye/data/jinye_providers.dart';
import '../../../user_profile/user_profile_router.dart';

/// Daftar author Jinye yang dibisukan + aksi buka bisu.
class MutedJinyeUsersPage extends ConsumerWidget {
  const MutedJinyeUsersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final auth = ref.watch(authStatusProvider).value;
    final async = ref.watch(jinyeMutedUsersListProvider);

    return FScaffold(
      childPad: true,
      header: FHeader.nested(
        title: Text(l10n.settingsMutedJinyeUsersTitle),
        prefixes: [FHeaderAction.back(onPress: context.pop)],
      ),
      child: auth == null || !auth.isAuth
          ? Center(
              child: Text(
                l10n.jinyeMuteLoginFirst,
                style: theme.typography.body.sm.copyWith(
                  color: theme.colors.mutedForeground,
                ),
              ),
            )
          : async.when(
              loading: () => const Center(child: FCircularProgress()),
              error: (error, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    error is JinyeMuteFailure
                        ? error.message
                        : l10n.jinyeMuteListFailed,
                    textAlign: TextAlign.center,
                    style: theme.typography.body.sm.copyWith(
                      color: theme.colors.destructive,
                    ),
                  ),
                ),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return Center(
                    child: Text(
                      l10n.settingsMutedJinyeUsersEmpty,
                      style: theme.typography.body.sm.copyWith(
                        color: theme.colors.mutedForeground,
                      ),
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(0, 4, 0, 32),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const Gap(4),
                  itemBuilder: (context, index) {
                    final user = items[index];
                    final label = displayPublicAccountLabel(
                      displayName: user.displayName,
                      username: user.username,
                    );
                    return FTile(
                      prefix: UserAvatar(
                        imageUrl: user.avatarUrl,
                        username: user.username,
                        userId: user.userId,
                        size: 36,
                      ),
                      title: Text(label),
                      subtitle: user.username == null ||
                              user.username!.trim().isEmpty
                          ? null
                          : Text('@${user.username}'),
                      suffix: FButton(
                        variant: FButtonVariant.outline,
                        onPress: () => _unmute(context, ref, user),
                        child: Text(l10n.settingsMutedJinyeUsersUnmute),
                      ),
                      onPress: user.username == null ||
                              user.username!.trim().isEmpty
                          ? null
                          : () => UserProfileRouter.open(
                                context,
                                user.username!,
                              ),
                    );
                  },
                );
              },
            ),
    );
  }

  Future<void> _unmute(
    BuildContext context,
    WidgetRef ref,
    MutedJinyeUser user,
  ) async {
    final l10n = AppLocalizations.of(context);
    try {
      await ref.read(jinyeMuteApiProvider).unmute(user.userId);
      ref.invalidate(jinyeMutedUserIdsProvider);
      ref.invalidate(jinyeMutedUsersListProvider);
      ref.invalidate(jinyeCirclesProvider);
      invalidateJinyeProfileSurfaces(ref, user.username);
      unawaited(
        AnalyticsService.instance.logJinyeUnmute(userId: user.userId),
      );
      if (!context.mounted) return;
      showFToast(
        context: context,
        title: Text(l10n.settingsMutedJinyeUsersUnmuted),
        variant: FToastVariant.primary,
      );
    } on JinyeMuteFailure catch (error) {
      if (!context.mounted) return;
      showFToast(
        context: context,
        title: Text(error.message),
        variant: FToastVariant.destructive,
      );
    }
  }
}
