import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart' show Material, showGeneralDialog;

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/follow/user_follow_api.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../domain/entities/public_profile.dart';
import '../providers/user_profile_providers.dart';

const _kDrawerAnim = Duration(milliseconds: 250);

Future<void> showProfileFollowNotifyDrawer(
  BuildContext context, {
  required PublicProfile profile,
}) {
  final l10n = AppLocalizations.of(context);
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: l10n.profileFollowNotifyTitle,
    transitionDuration: _kDrawerAnim,
    pageBuilder: (context, animation, secondaryAnimation) {
      final width = MediaQuery.sizeOf(context).width;
      final panelWidth = width < 360 ? width * 0.88 : 320.0;
      return Align(
        alignment: Alignment.centerRight,
        child: Material(
          color: context.theme.colors.background,
          elevation: 12,
          child: SafeArea(
            child: SizedBox(
              width: panelWidth,
              height: double.infinity,
              child: _ProfileFollowNotifyDrawerPanel(profile: profile),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      );
    },
  );
}

class _ProfileFollowNotifyDrawerPanel extends HookConsumerWidget {
  const _ProfileFollowNotifyDrawerPanel({required this.profile});

  final PublicProfile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final busy = useState(false);
    final notifyOn = useState(profile.notifyBekesah ?? false);

    useEffect(() {
      notifyOn.value = profile.notifyBekesah ?? false;
      return null;
    }, [profile.notifyBekesah]);

    Future<void> presentError(UserFollowFailure error) async {
      if (!context.mounted) return;
      if (error.errorCode == 'RATE_LIMITED') {
        showFToast(context: context, title: Text(error.message));
        return;
      }
      await showAppErrorSheet(context, message: error.message);
    }

    Future<void> onNotify(bool value) async {
      if (busy.value) return;
      busy.value = true;
      final previous = notifyOn.value;
      notifyOn.value = value;
      try {
        await ref
            .read(userFollowApiProvider)
            .updateNotify(profile.username, value);
        if (!context.mounted) return;
        unawaited(
          AnalyticsService.instance.logUserFollowNotifyToggle(
            username: profile.username,
            enabled: value,
          ),
        );
        ref.invalidate(
          publicProfileProvider(profile.username.trim().toLowerCase()),
        );
      } on UserFollowFailure catch (error) {
        notifyOn.value = previous;
        await presentError(error);
      } finally {
        if (context.mounted) busy.value = false;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
          child: FHeader.nested(
            title: Text(l10n.profileFollowNotifyTitle),
            suffixes: [
              FHeaderAction(
                icon: const Icon(FLucideIcons.x),
                onPress: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
        const Gap(8),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: FTileGroup(
            children: [
              FTile(
                title: Text(l10n.profileFollowNotifyTitle),
                subtitle: Text(l10n.profileFollowNotifySubtitle),
                suffix: FSwitch(
                  value: notifyOn.value,
                  enabled: !busy.value,
                  semanticsLabel: l10n.profileFollowNotifyTitle,
                  onChange: (value) {
                    AppHaptics.selection();
                    unawaited(onNotify(value));
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}