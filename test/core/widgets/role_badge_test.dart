import 'package:flutter_test/flutter_test.dart';
import 'package:sambasku_mobile/core/widgets/role_badge.dart';

void main() {
  group('effectiveRoleBadge', () {
    test('null when neither role', () {
      expect(
        effectiveRoleBadge(isVerifier: false, isSponsor: false),
        isNull,
      );
    });

    test('default sponsor over verifier', () {
      expect(
        effectiveRoleBadge(isVerifier: true, isSponsor: true),
        RoleBadgeKind.sponsor,
      );
    });

    test('respects displayedRoleBadge when allowed', () {
      expect(
        effectiveRoleBadge(
          isVerifier: true,
          isSponsor: true,
          displayedRoleBadge: 'verifier',
        ),
        RoleBadgeKind.verifier,
      );
    });

    test('ignores displayedRoleBadge outside allowed', () {
      expect(
        effectiveRoleBadge(
          isVerifier: true,
          isSponsor: false,
          displayedRoleBadge: 'sponsor',
        ),
        RoleBadgeKind.verifier,
      );
    });

    test('sponsor only', () {
      expect(
        effectiveRoleBadge(isVerifier: false, isSponsor: true),
        RoleBadgeKind.sponsor,
      );
    });
  });
}
