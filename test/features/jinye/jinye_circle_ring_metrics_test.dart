import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/features/jinye/presentation/widgets/jinye_circle_ring_frame.dart';
import 'package:sambasku_mobile/shared/widgets/user_avatar.dart';

void main() {
  test('stroke badge center sits on ring midline at 45°', () {
    const frame = 60.0;
    const border = 2.5;
    const dot = JinyeCircleRingFrame.addBadgeSize;
    final r = JinyeCircleRingMetrics.ringStrokeCenterRadius(
      frameDiameter: frame,
      borderWidth: border,
    );
    expect(r, 28.75);

    final tl = JinyeCircleRingMetrics.strokeBadgeTopLeft(
      frameDiameter: frame,
      badgeLayoutSize: dot,
      borderWidth: border,
    );
    final center = frame / 2;
    final badgeCenterX = tl.dx + dot / 2;
    final badgeCenterY = tl.dy + dot / 2;
    final dx = badgeCenterX - center;
    final dy = badgeCenterY - center;
    final dist = (dx * dx + dy * dy);
    expect(dist, closeTo(r * r, 0.5));
    expect(dx, closeTo(dy, 0.01));
  });

  test('frame diameter matches avatar + ring + gap', () {
    expect(JinyeCircleRingMetrics.frameDiameter(), 60);
    expect(
      JinyeCircleRingMetrics.frameDiameter(avatarSize: 52, innerPad: 4),
      60,
    );
    expect(JinyeCircleRingFrame.addBadgeSize, 15);
    expect(UserAvatar.onlineDotSize(52), 12);
  });

  test('foto tidak tertimpa cincin', () {
    expect(
      JinyeCircleRingMetrics.defaultInnerPad -
          JinyeCircleRingMetrics.defaultBorderWidth,
      greaterThan(0),
    );
  });

  test('corner presence badge scales from strip with 10px floor', () {
    expect(
      JinyeCircleRingMetrics.cornerPresenceBadgeSize(26),
      10,
    );
    expect(
      JinyeCircleRingMetrics.cornerPresenceBadgeSize(52),
      JinyeCircleRingFrame.addBadgeSize,
    );
  });

  test('dua Jinye membagi cincin dua busur yang menutup lingkaran', () {
    expect(JinyeCircleRingMetrics.segmentGapRadians(1), 0);
    expect(JinyeCircleRingMetrics.segmentSweepRadians(1), 2 * math.pi);
    final gap = JinyeCircleRingMetrics.segmentGapRadians(2);
    final sweep = JinyeCircleRingMetrics.segmentSweepRadians(2);
    expect(gap, greaterThan(0.20));
    // ~3.5px celah terlihat pada cincin 60px.
    expect(gap, lessThan(0.26));
    expect(sweep, greaterThan(gap));
    expect(sweep * 2 + gap * 2, closeTo(2 * math.pi, 0.001));
  });

  test('photo rim badge center on avatar circle at 45°', () {
    const avatar = 26.0;
    const dot = 10.0;
    final center = avatar / 2;
    final tl = JinyeCircleRingMetrics.photoRimBadgeTopLeft(
      avatarSize: avatar,
      badgeLayoutSize: dot,
    );
    final badgeCenterX = tl.dx + dot / 2;
    final badgeCenterY = tl.dy + dot / 2;
    final dx = badgeCenterX - center;
    final dy = badgeCenterY - center;
    expect(dx * dx + dy * dy, closeTo((avatar / 2) * (avatar / 2), 0.5));
    expect(dx, closeTo(dy, 0.01));
  });
}