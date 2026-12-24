import '../../../../core/models/speaker_status.dart';

/// Leveling derived (docs/LEVELING_AND_STREAK_IMPLEMENT.md).
class PublicProfileLeveling {
  const PublicProfileLeveling({
    required this.points,
    required this.level,
    required this.titleCode,
    required this.exploration,
    required this.accuracy,
    required this.depth,
    required this.streakDays,
    this.streakActiveToday,
    this.nextLevelPoints,
  });

  final int points;
  final int level;
  final int? nextLevelPoints;
  final String titleCode;
  final int exploration;
  final int accuracy;
  final int depth;
  final int streakDays;

  /// Hari ini (WIB) sudah ada aktivitas. Null = API lama belum mengirimnya.
  final bool? streakActiveToday;

  /// true = streak merah, false = abu-abu. API lama: ikut jumlah hari saja.
  bool get isStreakActive => streakDays > 0 && (streakActiveToday ?? true);
}

/// Profil publik by username (19-api-profil-publik.md).
class PublicProfile {
  const PublicProfile({
    required this.username,
    required this.displayName,
    required this.role,
    required this.isVerifier,
    required this.joinedAt,
    required this.contributionsApproved,
    required this.wordsApproved,
    required this.correctionsApproved,
    required this.verificationsDone,
    required this.commentsPublished,
    this.userId,
    this.bio,
    this.speakerStatus,
    this.isSponsor = false,
    this.sponsorTier,
    this.displayedRoleBadge,
    this.avatarUrl,
    this.activeBorderUrl,
    this.activeBorderAssetKind = 'image',
    this.leveling,
    this.isFollowing = false,
    this.followersCount = 0,
    this.followingCount = 0,
    this.notifyBekesah,
  });

  /// ID user untuk laporan/blokir; null bila wire lama tanpa `user_id`.
  final String? userId;
  final String username;
  final String displayName;
  final String? bio;
  final SpeakerStatus? speakerStatus;
  final String role;
  final bool isVerifier;
  final bool isSponsor;
  final String? sponsorTier;
  final String? displayedRoleBadge;
  final String joinedAt;
  final int contributionsApproved;
  final int wordsApproved;
  final int correctionsApproved;
  final int verificationsDone;
  final int commentsPublished;
  final String? avatarUrl;

  /// Bingkai profil aktif (asset achievement) - null = tanpa bingkai.
  final String? activeBorderUrl;

  /// `image` | `lottie` dari API profil publik.
  final String activeBorderAssetKind;

  /// Null bila API lama tanpa field leveling.
  final PublicProfileLeveling? leveling;

  /// Viewer sedang mengikuti profil ini. `false` untuk tamu.
  final bool isFollowing;

  final int followersCount;
  final int followingCount;

  /// `true`/`false` hanya saat [isFollowing]. Selain itu `null`.
  final bool? notifyBekesah;
}

class PublicActivityItem {
  const PublicActivityItem({
    required this.id,
    required this.kind,
    required this.occurredAt,
    required this.summary,
    this.wordId,
    this.targetType,
    this.lemma,
    this.visibility = 'public',
    this.previewImageUrl,
    this.mode,
  });
  final String id;
  final String kind;
  final String occurredAt;
  final String summary;
  final String? wordId;

  /// Selaras `target_type` API profil (navigasi tile aktivitas).
  final String? targetType;
  final String? lemma;
  final String visibility;
  final String? previewImageUrl;

  /// #512: mode Tujuman (`daily` | `practice`).
  final String? mode;

  bool get isOwnerOnly => visibility == 'owner_only';
}

/// Kandidat mention untuk autocomplete @username (38-api-mention.md).
class MentionSuggestion {
  const MentionSuggestion({
    required this.id,
    required this.username,
    this.displayName,
    this.avatarUrl,
  });
  final String id;
  final String username;
  final String? displayName;
  final String? avatarUrl;
}
