import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/haptics/app_haptics.dart';
import '../../features/auth/presentation/providers/auth_status_providers.dart';
import '../../l10n/app_localizations.dart';
import '../utils/public_account_name.dart';
import 'blocked_users_provider.dart';
import 'user_block_api.dart';

/// Konfirmasi blokir pengguna. true = berhasil diblokir (atau sudah diblokir).
Future<bool> showUserBlockConfirmSheet(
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
                  l10n.userBlockConfirmTitle,
                  style: theme.typography.body.lg.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Gap(4),
                Text(
                  l10n.userBlockConfirmBody(displayLabel),
                  style: theme.typography.body.sm.copyWith(
                    color: theme.colors.mutedForeground,
                  ),
                ),
                const Gap(16),
                FButton(
                  variant: FButtonVariant.destructive,
                  onPress: () {
                    AppHaptics.medium();
                    Navigator.of(sheetContext).pop(true);
                  },
                  child: Text(l10n.userBlockConfirmAction),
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
  return ok ?? false;
}

/// Alur blokir dari UI: login → konfirmasi → API → invalidate cache.
Future<void> blockUserFromUi(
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
      title: Text(AppLocalizations.of(context).userBlockLoginFirst),
    );
    await context.push('/login');
    return;
  }
  if (auth.userId != null && auth.userId == userId) {
    if (!context.mounted) return;
    showFToast(
      context: context,
      title: Text(AppLocalizations.of(context).userBlockSelfDenied),
    );
    return;
  }
  if (!context.mounted) return;

  final label = displayPublicAccountLabel(
    displayName: displayName,
    username: username,
  );
  final confirmed = await showUserBlockConfirmSheet(
    context,
    displayLabel: label,
  );
  if (!confirmed || !context.mounted) return;

  try {
    await ref.read(userBlockApiProvider).block(userId);
    ref.invalidate(blockedUserIdsProvider);
    ref.invalidate(blockedUsersListProvider);
    if (!context.mounted) return;
    showFToast(
      context: context,
      title: Text(AppLocalizations.of(context).userBlockSent),
      variant: FToastVariant.primary,
    );
  } on UserBlockFailure catch (error) {
    if (!context.mounted) return;
    showFToast(
      context: context,
      title: Text(error.message),
      variant: FToastVariant.destructive,
    );
  }
}
