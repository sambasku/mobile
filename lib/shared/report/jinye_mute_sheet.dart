import 'dart:async';

import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/services/analytics_service.dart';
import '../../features/auth/presentation/providers/auth_status_providers.dart';
import '../../features/jinye/data/jinye_providers.dart';
import '../../l10n/app_localizations.dart';
import '../utils/public_account_name.dart';
import 'jinye_mute_api.dart';
import 'jinye_muted_users_provider.dart';

/// Konfirmasi bisu Jinye. true = dikonfirmasi di sheet.
Future<bool> showJinyeMuteConfirmSheet(
  BuildContext context, {
  required String displayLabel,
}) async {
  final ok = await showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) {
      final l10n = AppLocalizations.of(sheetContext);
      final theme = sheetContext.theme;
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.jinyeMuteConfirmTitle,
                  style: theme.typography.body.lg.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Gap(4),
                Text(
                  l10n.jinyeMuteConfirmBody(displayLabel),
                  style: theme.typography.body.sm.copyWith(
                    color: theme.colors.mutedForeground,
                  ),
                ),
                const Gap(16),
                FButton(
                  onPress: () => Navigator.of(sheetContext).pop(true),
                  child: Text(l10n.jinyeMuteConfirmAction),
                ),
                const Gap(8),
                FButton(
                  variant: FButtonVariant.outline,
                  onPress: () => Navigator.of(sheetContext).pop(false),
                  child: Text(l10n.commonCancel),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
  return ok == true;
}

Future<void> muteJinyeAuthorFromUi(
  BuildContext context,
  WidgetRef ref, {
  required String userId,
  String? username,
  String? displayName,
}) async {
  final auth = await ref.read(authStatusProvider.future);
  if (!auth.isAuth) {
    if (!context.mounted) return;
    showFToast(
      context: context,
      title: Text(AppLocalizations.of(context).jinyeMuteLoginFirst),
    );
    await context.push('/login');
    return;
  }
  if (auth.userId != null && auth.userId == userId) {
    if (!context.mounted) return;
    showFToast(
      context: context,
      title: Text(AppLocalizations.of(context).jinyeMuteSelfDenied),
    );
    return;
  }
  if (!context.mounted) return;

  final label = displayPublicAccountLabel(
    displayName: displayName,
    username: username,
  );
  final confirmed = await showJinyeMuteConfirmSheet(
    context,
    displayLabel: label,
  );
  if (!confirmed || !context.mounted) return;

  try {
    await ref.read(jinyeMuteApiProvider).mute(userId);
    ref.invalidate(jinyeMutedUserIdsProvider);
    ref.invalidate(jinyeMutedUsersListProvider);
    ref.invalidate(jinyeCirclesProvider);
    invalidateJinyeProfileSurfaces(ref, username);
    unawaited(AnalyticsService.instance.logJinyeMute(userId: userId));
    if (!context.mounted) return;
    showFToast(
      context: context,
      title: Text(AppLocalizations.of(context).jinyeMuteSent),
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
