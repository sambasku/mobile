import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/follow/user_follow_api.dart';
import '../../../../shared/follow/user_follow_sheet.dart';
import '../../../../shared/utils/error_bottom_sheet.dart';
import '../../../../shared/widgets/profile_stat_inline.dart';
import '../../../../shared/widgets/small_button.dart';
import '../../../auth/presentation/providers/auth_status_providers.dart';
import '../../domain/entities/public_profile.dart';
import '../providers/user_profile_providers.dart';

class _FollowSnap {
  const _FollowSnap({
    required this.isFollowing,
    required this.followersCount,
    required this.notifyBekesah,
  });

  final bool isFollowing;
  final int followersCount;
  final bool? notifyBekesah;
}

/// Hitungan pengikut plus CTA ikuti. CTA disembunyikan di profil sendiri.
class ProfileFollowSection extends HookConsumerWidget {
  const ProfileFollowSection({
    super.key,
    required this.profile,
    required this.isOwnProfile,
  });

  final PublicProfile profile;
  final bool isOwnProfile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final snap = useState<_FollowSnap?>(null);
    final busy = useState(false);

    useEffect(() {
      snap.value = null;
      return null;
    }, [profile.isFollowing, profile.followersCount, profile.notifyBekesah]);

    final current = snap.value;
    final following = current?.isFollowing ?? profile.isFollowing;
    final followers = current?.followersCount ?? profile.followersCount;
    final notifyOn = current != null
        ? (current.notifyBekesah ?? false)
        : (profile.notifyBekesah ?? false);

    Future<void> presentError(UserFollowFailure error) async {
      if (!context.mounted) return;
      if (error.errorCode == 'RATE_LIMITED') {
        showFToast(context: context, title: Text(error.message));
        return;
      }
      await showAppErrorSheet(context, message: error.message);
    }

    Future<void> onFollowTap() async {
      if (busy.value || isOwnProfile) return;
      busy.value = true;
      try {
        final auth = await ref.read(authStatusProvider.future);
        if (!context.mounted) return;
        if (!auth.isAuth) {
          showFToast(
            context: context,
            title: Text(l10n.profileFollowLoginFirst),
          );
          await context.push('/login');
          return;
        }

        final previous = snap.value;
        if (following) {
          final confirmed = await showUnfollowConfirmSheet(
            context,
            displayName: profile.displayName,
          );
          if (!confirmed || !context.mounted) return;
          final nextCount = followers > 0 ? followers - 1 : 0;
          snap.value = _FollowSnap(
            isFollowing: false,
            followersCount: nextCount,
            notifyBekesah: null,
          );
          try {
            await ref.read(userFollowApiProvider).unfollow(profile.username);
            if (!context.mounted) return;
            unawaited(
              AnalyticsService.instance.logUserUnfollow(
                username: profile.username,
              ),
            );
            _invalidate(ref);
          } on UserFollowFailure catch (error) {
            snap.value = previous;
            await presentError(error);
          }
          return;
        }

        snap.value = _FollowSnap(
          isFollowing: true,
          followersCount: followers + 1,
          notifyBekesah: false,
        );
        try {
          await ref.read(userFollowApiProvider).follow(profile.username);
          if (!context.mounted) return;
          unawaited(
            AnalyticsService.instance.logUserFollow(username: profile.username),
          );
          _invalidate(ref);
        } on UserFollowFailure catch (error) {
          snap.value = previous;
          await presentError(error);
        }
      } finally {
        if (context.mounted) busy.value = false;
      }
    }

    Future<void> onNotify(bool value) async {
      if (busy.value || !following || isOwnProfile) return;
      busy.value = true;
      final previous = snap.value;
      snap.value = _FollowSnap(
        isFollowing: true,
        followersCount: followers,
        notifyBekesah: value,
      );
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
        _invalidate(ref);
      } on UserFollowFailure catch (error) {
        snap.value = previous;
        await presentError(error);
      } finally {
        if (context.mounted) busy.value = false;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 0,
          runSpacing: 2,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ProfileStatInline(
              count: followers,
              label: l10n.profileFollowersLabel,
            ),
            const ProfileStatDot(),
            ProfileStatInline(
              count: profile.followingCount,
              label: l10n.profileFollowingLabel,
            ),
          ],
        ),
        if (!isOwnProfile) ...[
          const Gap(8),
          Align(
            alignment: Alignment.centerLeft,
            child: SmallButton(
              label: following
                  ? l10n.profileFollowingAction
                  : l10n.profileFollowAction,
              variant: following
                  ? FButtonVariant.outline
                  : FButtonVariant.primary,
              prefixIcon: following
                  ? FLucideIcons.userCheck
                  : FLucideIcons.userPlus,
              onPress: busy.value
                  ? null
                  : () {
                      AppHaptics.selection();
                      unawaited(onFollowTap());
                    },
            ),
          ),
          if (following) ...[
            const Gap(8),
            FTileGroup(
              children: [
                FTile(
                  title: Text(l10n.profileFollowNotifyTitle),
                  subtitle: Text(l10n.profileFollowNotifySubtitle),
                  suffix: FSwitch(
                    value: notifyOn,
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
          ],
        ],
      ],
    );
  }

  void _invalidate(WidgetRef ref) {
    ref.invalidate(
      publicProfileProvider(profile.username.trim().toLowerCase()),
    );
  }
}
