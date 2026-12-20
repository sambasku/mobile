import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';

/// Ikon + angka vertikal di band cover profil (streak / lencana).
class ProfileCoverIconMetric extends StatelessWidget {
  const ProfileCoverIconMetric({
    super.key,
    required this.icon,
    required this.count,
    required this.iconColor,
    required this.semanticsLabel,
    this.onTap,
    this.iconSize = 18,
  });

  final IconData icon;
  final int count;
  final Color iconColor;
  final String semanticsLabel;
  final VoidCallback? onTap;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final label = count > 99 ? '99+' : '$count';

    final child = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: iconSize, color: iconColor),
        const Gap(2),
        Text(
          label,
          style: theme.typography.body.xs2.copyWith(
            fontWeight: FontWeight.w700,
            height: 1.1,
          ),
        ),
      ],
    );

    return Semantics(
      button: onTap != null,
      label: semanticsLabel,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          child: child,
        ),
      ),
    );
  }
}

/// Streak dan lencana berdampingan dengan pemisah vertikal.
class ProfileCoverMetricPair extends StatelessWidget {
  const ProfileCoverMetricPair({
    super.key,
    required this.streak,
    required this.achievement,
  });

  final Widget streak;
  final Widget achievement;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        streak,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: SizedBox(
            height: 28,
            width: 1,
            child: ColoredBox(color: theme.colors.border),
          ),
        ),
        achievement,
      ],
    );
  }
}