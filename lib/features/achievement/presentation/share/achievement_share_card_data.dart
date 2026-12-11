import '../../domain/entities/achievement.dart';

/// Input render kartu share 1:1.
class AchievementShareCardData {
  const AchievementShareCardData({
    required this.code,
    required this.title,
    required this.description,
    required this.category,
    required this.rewardType,
    required this.username,
    this.badgeUrl,
    this.badgeAssetKind = 'image',
    this.avatarUrl,
    this.repeatCount,
  });

  final String code;
  final String title;
  final String description;
  final String category;
  final String rewardType;
  final String username;
  final String? badgeUrl;
  final String badgeAssetKind;
  final String? avatarUrl;
  final int? repeatCount;

  factory AchievementShareCardData.fromAchievement(
    Achievement item, {
    required String username,
    String? avatarUrl,
  }) {
    return AchievementShareCardData(
      code: item.code,
      title: item.title,
      description: item.description,
      category: item.category,
      rewardType: item.rewardType,
      username: username,
      badgeUrl: item.badgeUrl,
      badgeAssetKind: item.badgeAssetKind,
      avatarUrl: avatarUrl,
      repeatCount: item.repeatCount,
    );
  }
}