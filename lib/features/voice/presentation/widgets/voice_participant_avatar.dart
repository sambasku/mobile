import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../../../../core/theme/f_colors_x.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../../../user_profile/user_profile_router.dart';

/// Ukuran avatar voice - satu sumber, strip tidak gemuk.
abstract final class VoiceParticipantAvatarMetrics {
  static const double stripAvatarSize = 20;
  static const double sheetAvatarSize = 28;
  static const double ringWidth = 1.5;
  static const double muteIconSize = 10;
  static const double stripOverlap = 6;
  static const int stripCompactMax = 5;
}

enum VoiceParticipantRingMode { none, speaking, joinFlash }

class VoiceParticipantAvatar extends StatelessWidget {
  const VoiceParticipantAvatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.username,
    this.size = VoiceParticipantAvatarMetrics.stripAvatarSize,
    this.muted = false,
    this.ringMode = VoiceParticipantRingMode.none,
    this.onTap,
    this.enableProfileTap = true,
  });

  final String name;
  final String? imageUrl;
  final String? username;
  final double size;
  final bool muted;
  final VoiceParticipantRingMode ringMode;
  final VoidCallback? onTap;
  final bool enableProfileTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
  final theme = FTheme.of(context);
    final handle = username?.trim() ?? '';
    final canOpenProfile = enableProfileTap && handle.isNotEmpty;

    String? semanticsLabel;
    switch (ringMode) {
      case VoiceParticipantRingMode.speaking:
        semanticsLabel = l10n.voiceAvatarSpeaking(name);
      case VoiceParticipantRingMode.joinFlash:
        semanticsLabel = l10n.voiceAvatarJoined(name);
      case VoiceParticipantRingMode.none:
        if (muted) {
          semanticsLabel = l10n.voiceAvatarMuted(name);
        }
    }
    if (canOpenProfile) {
      semanticsLabel = [
        if (semanticsLabel != null) semanticsLabel,
        l10n.voiceAvatarOpenProfile(name),
      ].join('. ');
    }

    final Color? ringColor = switch (ringMode) {
      VoiceParticipantRingMode.speaking => theme.colors.primary,
      VoiceParticipantRingMode.joinFlash => theme.colors.success,
      VoiceParticipantRingMode.none => null,
    };

    Widget avatar = UserAvatar(
      name: name,
      imageUrl: imageUrl,
      size: size,
      onlineIndicator: UserAvatarOnlineIndicator.none,
    );

    if (ringColor != null) {
      avatar = DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: ringColor,
            width: VoiceParticipantAvatarMetrics.ringWidth,
          ),
        ),
        child: avatar,
      );
    } else if (muted) {
      avatar = Opacity(opacity: 0.72, child: avatar);
    }

    final child = SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Center(child: avatar),
          if (muted)
            Positioned(
              right: -1,
              bottom: -1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: theme.colors.background,
                  shape: BoxShape.circle,
                  border: Border.all(color: theme.colors.background, width: 1),
                ),
                child: Icon(
                  FLucideIcons.micOff,
                  size: VoiceParticipantAvatarMetrics.muteIconSize,
                  color: theme.colors.mutedForeground,
                ),
              ),
            ),
        ],
      ),
    );

    void handleTap() {
      if (onTap != null) {
        onTap!();
        return;
      }
      if (!canOpenProfile) return;
      UserProfileRouter.open(context, handle, displayName: name);
    }

    return Semantics(
      label: semanticsLabel ?? name,
      button: canOpenProfile || onTap != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: (canOpenProfile || onTap != null) ? handleTap : null,
        child: child,
      ),
    );
  }
}