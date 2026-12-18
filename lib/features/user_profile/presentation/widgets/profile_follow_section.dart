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
import '../../../../shared/report/content_report_api.dart';
import '../../../../shared/report/content_report_sheet.dart';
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

/// Baris hitungan pengikut / mengikuti (compact, untuk kanan avatar).
class ProfileFollowCounts extends StatelessWidget {
  const ProfileFollowCounts({
    super.key,
    required this.followersCount,
    required this.followingCount,
  });

  final int followersCount;
  final int followingCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: 0,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ProfileStatInline(
          count: followersCount,
          label: l10n.profileFollowersLabel,
        ),
        const ProfileStatDot(),
        ProfileStatInline(
          count: followingCount,
          label: l10n.profileFollowingLabel,
        ),
      ],
    );
  }
}

/// Hitungan pengikut plus CTA ikuti. CTA disembunyikan di profil sendiri.
class ProfileFollowSection extends HookConsumerWidget {
  const ProfileFollowSection({
    super.key,
    required this.profile,
    required this.isOwnProfile,
    this.showCounts = true,
  });

  final PublicProfile profile;
  final bool isOwnProfile;

  /// false bila hitungan sudah di kanan avatar ([ProfileFollowCounts]).
  final bool showCounts;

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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showCounts)
          ProfileFollowCounts(
            followersCount: followers,
            followingCount: profile.followingCount,
          ),
        if (!isOwnProfile) ...[
          if (showCounts) const Gap(8),
          Row(
            children: [
              if (profile.userId?.isNotEmpty ?? false) ...[
                Expanded(
                  child: SmallButton(
                    expand: true,
                    label: l10n.contentReportAction,
                    prefixIcon: FLucideIcons.flag,
                    onPress: busy.value
                        ? null
                        : () {
                            AppHaptics.selection();
                            final userId = profile.userId;
                            if (userId == null || userId.isEmpty) return;
                            unawaited(
                              reportContentFromUi(
                                context,
                                ref,
                                targetType: ContentReportTargetType.user,
                                targetId: userId,
                              ),
                            );
                          },
                  ),
                ),
                const Gap(6),
              ],
              Expanded(
                child: SmallButton(
                  expand: true,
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
            ],
          ),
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
