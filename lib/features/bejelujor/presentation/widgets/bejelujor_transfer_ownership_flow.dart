import 'dart:async';

import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../../shared/widgets/app_password_field.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../../data/bejelujor_providers.dart';
import '../../data/bejelujor_sync_api.dart';

/// Serah pemilik silsilah online: pilih anggota aktif, konfirmasi kata sandi, API.
Future<void> startTransferOwnershipFlow(
  BuildContext context,
  WidgetRef ref,
  String treeId, {
  String? preselectedUserId,
  String entry = 'tree',
}) async {
  final api = ref.read(bejelujorSyncApiProvider);
  final l10n = AppLocalizations.of(context);

  var targetUserId = preselectedUserId;
  targetUserId ??= await showModalBottomSheet<String>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sheetContext) => _BejelujorTransferPickSheet(
      loadCandidates: () async {
        final members = await api.listMembers(treeId);
        return members.where((m) => m.role != 'owner').toList();
      },
    ),
  );
  if (targetUserId == null || !context.mounted) return;

  final displayName = await _recipientLabel(l10n, api, treeId, targetUserId);

  if (!context.mounted) return;
  final password = await showModalBottomSheet<String>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sheetContext) => _BejelujorTransferConfirmSheet(
      recipientLabel: displayName,
    ),
  );
  if (password == null || !context.mounted) return;

  try {
    final repo = await ref.read(bejelujorRepositoryProvider.future);
    String? appleCode;
    while (true) {
      try {
        final result = await api.transferOwnership(
          treeId: treeId,
          newOwnerUserId: targetUserId,
          password: password.isEmpty ? null : password,
          appleAuthorizationCode: appleCode,
        );
        await repo.updateLocalMyRole(treeId, result.myRole);
        ref.invalidate(bejelujorTreesProvider);
        ref.invalidate(bejelujorGraphProvider(treeId));
        if (!context.mounted) return;
        unawaited(
          AnalyticsService.instance.logBejelujorOwnershipTransfer(
            treeId: treeId,
            entry: entry,
          ),
        );
        showFToast(
          context: context,
          title: Text(l10n.bejelujorTransferOwnershipDone),
        );
        return;
      } on BejelujorSyncException catch (e) {
        if (e.code == 'APPLE_REAUTH_REQUIRED' && appleCode == null) {
          if (!context.mounted) return;
          appleCode = await _appleAuthorizationCode(context);
          if (appleCode == null || !context.mounted) return;
          continue;
        }
        rethrow;
      }
    }
  } on BejelujorSyncException catch (e) {
    if (!context.mounted) return;
    await showAppErrorSheet(
      context,
      message: _transferErrorMessage(l10n, e.code),
    );
  } catch (_) {
    if (!context.mounted) return;
    await showAppErrorSheet(
      context,
      message: l10n.bejelujorTransferOwnershipErrorGeneric,
    );
  }
}

Future<String?> _appleAuthorizationCode(BuildContext context) async {
  if (!await SignInWithApple.isAvailable()) {
    if (context.mounted) {
      final l10n = AppLocalizations.of(context);
      await showAppErrorSheet(
        context,
        message: l10n.authAppleUnavailable,
      );
    }
    return null;
  }
  try {
    final credential = await SignInWithApple.getAppleIDCredential(
      scopes: const [AppleIDAuthorizationScopes.email],
    );
    final code = credential.authorizationCode;
    return code.isEmpty ? null : code;
  } on SignInWithAppleAuthorizationException catch (e) {
    if (e.code == AuthorizationErrorCode.canceled) return null;
    rethrow;
  }
}

Future<String> _recipientLabel(
  AppLocalizations l10n,
  BejelujorSyncApi api,
  String treeId,
  String targetUserId,
) async {
  try {
    final members = await api.listMembers(treeId);
    for (final m in members) {
      if (m.userId == targetUserId) {
        return _memberLabel(l10n, m);
      }
    }
  } catch (_) {
    // fallback di bawah
  }
  return targetUserId;
}

String _transferErrorMessage(AppLocalizations l10n, String code) =>
    switch (code) {
      'NETWORK' => l10n.bejelujorGoOnlineErrorNetwork,
      'INVALID_CREDENTIALS' => l10n.bejelujorTransferOwnershipErrorCredentials,
      'APPLE_REAUTH_REQUIRED' => l10n.deleteAccountAppleReauthRequired,
      'FORBIDDEN_ROLE' => l10n.bejelujorMembersErrorForbidden,
      'SAME_USER' => l10n.bejelujorMembersAlreadyOwner,
      _ => l10n.bejelujorTransferOwnershipErrorGeneric,
    };

class _BejelujorTransferPickSheet extends StatefulWidget {
  const _BejelujorTransferPickSheet({required this.loadCandidates});

  final Future<List<BejelujorTreeMember>> Function() loadCandidates;

  @override
  State<_BejelujorTransferPickSheet> createState() =>
      _BejelujorTransferPickSheetState();
}

class _BejelujorTransferPickSheetState extends State<_BejelujorTransferPickSheet> {
  var _loading = true;
  Object? _error;
  List<BejelujorTreeMember> _candidates = const [];

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await widget.loadCandidates();
      if (!mounted) return;
      setState(() {
        _candidates = list;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(12, 8, 12, 8 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(24),
              child: FCircularProgress(size: .sm),
            )
          else if (_error != null)
            FTileGroup(
              children: [
                FTile(title: Text(l10n.bejelujorMembersErrorGeneric)),
                FTile(
                  title: const SizedBox.shrink(),
                  suffix: FButton(
                    onPress: _load,
                    child: Text(l10n.errorSheetRetry),
                  ),
                ),
              ],
            )
          else if (_candidates.isEmpty)
            FTileGroup(
              children: [
                FTile(
                  title: Text(l10n.bejelujorTransferOwnershipPickTitle),
                  subtitle: Text(l10n.bejelujorTransferOwnershipPickEmpty),
                ),
              ],
            )
          else
            FTileGroup(
              label: Text(l10n.bejelujorTransferOwnershipPickTitle),
              children: [
                for (final m in _candidates)
                  FTile(
                    prefix: UserAvatar(
                      name: m.displayName ?? m.username,
                      imageUrl: m.avatarUrl,
                      userId: m.userId,
                      username: m.username,
                      size: 32,
                    ),
                    title: Text(_memberLabel(l10n, m)),
                    subtitle: Text(_roleLabel(l10n, m.role)),
                    onPress: () => Navigator.pop(context, m.userId),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

String _memberLabel(AppLocalizations l10n, BejelujorTreeMember m) {
  final name = m.displayName?.trim();
  if (name != null && name.isNotEmpty) return name;
  final user = m.username?.trim();
  if (user != null && user.isNotEmpty) return user;
  return _roleLabel(l10n, m.role);
}

String _roleLabel(AppLocalizations l10n, String role) => switch (role) {
  'editor' => l10n.bejelujorMembersRoleEditor,
  'viewer' => l10n.bejelujorMembersRoleViewer,
  _ => role,
};

class _BejelujorTransferConfirmSheet extends HookWidget {
  const _BejelujorTransferConfirmSheet({required this.recipientLabel});

  final String recipientLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final password = useTextEditingController();
    final busy = useState(false);
    useListenable(password);

    final bottom = MediaQuery.paddingOf(context).bottom;
    final insets = MediaQuery.viewInsetsOf(context).bottom;

    void submit() {
      if (busy.value) return;
      busy.value = true;
      Navigator.pop(context, password.text);
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(12, 8, 12, 8 + bottom + insets),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FTileGroup(
            children: [
              FTile(
                title: Text(l10n.bejelujorTransferOwnershipTitle),
                subtitle: Text(
                  l10n.bejelujorTransferOwnershipBody(recipientLabel),
                ),
              ),
            ],
          ),
          const Gap(8),
          AppPasswordField(
            controller: password,
            hint: l10n.deleteAccountPasswordHint,
            label: Text(l10n.deleteAccountPasswordLabel),
            textInputAction: TextInputAction.done,
            onSubmit: (_) => submit(),
          ),
          const Gap(8),
          FButton(
            onPress: busy.value ? null : submit,
            prefix: busy.value ? const FCircularProgress() : null,
            child: Text(l10n.bejelujorTransferOwnershipConfirm),
          ),
          const Gap(6),
          FButton(
            variant: FButtonVariant.outline,
            onPress: busy.value ? null : () => Navigator.pop(context),
            child: Text(l10n.bejelujorCancel),
          ),
        ],
      ),
    );
  }
}