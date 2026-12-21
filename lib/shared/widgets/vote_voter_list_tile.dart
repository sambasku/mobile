import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import 'user_avatar.dart';

/// Diameter avatar di baris daftar pemilih (sheet voter, dll.).
const kVoteVoterListAvatarSize = 28.0;

/// Satu baris pemilih vote: [UserAvatar] + judul + subjudul arah vote.
///
/// Pakai di [showVoteVotersSheet] dan permukaan daftar pemilih lain supaya
/// placeholder foto sama ukuran dengan avatar berfoto.
class VoteVoterListTile extends StatelessWidget with FTileMixin {
  const VoteVoterListTile({
    super.key,
    required this.displayLabel,
    required this.subtitle,
    this.imageUrl,
    this.userId,
    this.username,
    this.onPress,
  });

  final String displayLabel;
  final String subtitle;
  final String? imageUrl;
  final String? userId;
  final String? username;
  final VoidCallback? onPress;

  @override
  Widget build(BuildContext context) {
    return FTile(
      prefix: UserAvatar(
        size: kVoteVoterListAvatarSize,
        name: displayLabel,
        imageUrl: imageUrl,
        userId: userId,
        username: username,
        onlineIndicator: UserAvatarOnlineIndicator.none,
      ),
      title: Text(displayLabel),
      subtitle: Text(subtitle),
      onPress: onPress,
    );
  }
}