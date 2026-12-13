import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import 'package:sambasku_mobile/core/theme/forui_palettes.dart';
import 'package:sambasku_mobile/features/achievement/data/models/achievement_dto.dart';
import 'package:sambasku_mobile/features/achievement/domain/entities/achievement.dart';
import 'package:sambasku_mobile/features/achievement/presentation/widgets/achievement_badge_grid.dart';
import 'package:sambasku_mobile/features/achievement/presentation/share/achievement_share_card_canvas.dart';
import 'package:sambasku_mobile/features/achievement/presentation/share/achievement_share_card_data.dart';
import 'package:sambasku_mobile/features/achievement/presentation/share/achievement_share_palette.dart';
import 'package:sambasku_mobile/features/achievement/presentation/widgets/achievement_reward_visual.dart';

Achievement _badge(
  String code, {
  String? family,
  int? level,
  bool owned = true,
}) =>
    Achievement(
      id: code,
      code: code,
      title: code,
      description: '',
      category: 'kontribusi',
      rewardType: 'badge',
      isActive: true,
      family: family,
      level: level,
      userAchievementId: owned ? 'award-$code' : null,
    );

void main() {
  test('topTierPerFamily: hanya level tertinggi per family yang tampil', () {
    final result = AchievementBadgeGrid.topTierPerFamily([
      _badge('kata-1', family: 'kata-disetujui', level: 1),
      _badge('kata-3', family: 'kata-disetujui', level: 3),
      _badge('kata-2', family: 'kata-disetujui', level: 2),
      _badge('beta-tester'),
    ]);

    expect(result.map((e) => e.code), containsAll(['kata-3', 'beta-tester']));
    expect(result.length, 2);
  });

  test('ownedFirstTopTiers: owned di depan; tier locked tidak menimpa owned', () {
    final result = AchievementBadgeGrid.ownedFirstTopTiers([
      _badge('locked-new', owned: false),
      _badge('kata-3', family: 'kata-disetujui', level: 3, owned: false),
      _badge('kata-1', family: 'kata-disetujui', level: 1),
      _badge('owned-a'),
    ]);

    // Owned block first (family best + others), then locked block.
    expect(result.map((e) => e.code).toList(), [
      'kata-1',
      'owned-a',
      'kata-3',
      'locked-new',
    ]);
  });

  test('AchievementDto memetakan award id + border aktif', () {
    final dto = AchievementDto.fromJson(const {
      'id': '01AAAAAAAAAAAAAAAAAAAAAAAA',
      'code': 'angkatan-ke-1',
      'title': 'Angkatan Ke-1',
      'description': 'Kohort pertama',
      'category': 'kohort',
      'reward_type': 'profile_border',
      'badge_url': 'https://cdn.example/border.png',
      'family': null,
      'level': null,
      'is_active': true,
      'user_achievement_id': '01BBBBBBBBBBBBBBBBBBBBBBBB',
      'awarded_at': 1767225600,
      'is_active_border': true,
    });

    expect(dto.rewardType, 'profile_border');
    expect(dto.userAchievementId, '01BBBBBBBBBBBBBBBBBBBBBBBB');
    expect(dto.isActiveBorder, isTrue);
    expect(DateTime.fromMillisecondsSinceEpoch(dto.awardedAt! * 1000).year, 2026);
  });

  test('AchievementDto locked: user_achievement_id absen = belum dimiliki', () {
    final dto = AchievementDto.fromJson(const {
      'id': '01AAAAAAAAAAAAAAAAAAAAAAAA',
      'code': 'beta-tester',
      'title': 'Beta Tester',
      'description': 'Fase closed testing',
      'category': 'kohort',
      'reward_type': 'badge',
      'is_active': true,
    });

    expect(dto.userAchievementId, isNull);
    expect(dto.isActiveBorder, isFalse);
  });

  testWidgets('AchievementRewardVisual: locked + badge_url ada overlay gembok', (
    tester,
  ) async {
    const item = Achievement(
      id: 'x',
      code: 'beta-tester',
      title: 'Beta Tester',
      description: 'd',
      category: 'kohort',
      rewardType: 'badge',
      isActive: true,
      badgeUrl: 'https://cdn.example/beta.png',
    );
    await tester.pumpWidget(
      MaterialApp(
        home: FTheme(
          data: foruiPalettes['zinc']!.light.touch,
          child: const Center(
            child: AchievementRewardVisual(item: item, size: 48),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byIcon(FLucideIcons.lock), findsOneWidget);
  });

  testWidgets('AchievementShareCardCanvas render judul owned badge', (
    tester,
  ) async {
    const data = AchievementShareCardData(
      code: 'beta-tester',
      title: 'Beta Tester',
      description: 'Fase closed testing',
      category: 'kohort',
      rewardType: 'badge',
      username: 'sambas',
    );
    await tester.pumpWidget(
      MaterialApp(
        home: FTheme(
          data: foruiPalettes['zinc']!.light.touch,
          child: Center(
            child: AchievementShareCardCanvas(
              data: data,
              categoryLabel: 'Kohort',
              palette: AchievementSharePalette.of(Brightness.light),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Beta Tester'), findsOneWidget);
    expect(find.text('@sambas'), findsOneWidget);
  });

  testWidgets('AchievementRewardVisual: owned tanpa overlay gembok', (
    tester,
  ) async {
    final item = _badge('owned').copyWith(
      badgeUrl: 'https://cdn.example/owned.png',
    );
    await tester.pumpWidget(
      MaterialApp(
        home: FTheme(
          data: foruiPalettes['zinc']!.light.touch,
          child: Center(
            child: AchievementRewardVisual(item: item, size: 48),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byIcon(FLucideIcons.lock), findsNothing);
  });
}

extension on Achievement {
  Achievement copyWith({
    String? badgeUrl,
  }) {
    return Achievement(
      id: id,
      code: code,
      title: title,
      description: description,
      category: category,
      rewardType: rewardType,
      isActive: isActive,
      badgeUrl: badgeUrl ?? this.badgeUrl,
      badgeAssetKind: badgeAssetKind,
      family: family,
      level: level,
      userAchievementId: userAchievementId,
      awardedAt: awardedAt,
      isActiveBorder: isActiveBorder,
      progress: progress,
      repeatCount: repeatCount,
    );
  }
}
