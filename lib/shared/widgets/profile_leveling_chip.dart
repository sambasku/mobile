import 'package:material_ui/material_ui.dart' show showModalBottomSheet;
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';

import '../../features/user_profile/domain/entities/public_profile.dart';
import '../../features/user_profile/user_profile_router.dart';
import '../../core/i18n/app_l10n.dart';
import '../../l10n/app_localizations.dart';

/// Chip level + progress di header profil. Tap → bottom sheet penjelasan.
///
/// [alignCenter] true = tab Profil (hero, konten tengah). False = profil
/// publik compact (rata kiri supaya sejajar nama/handle).
class ProfileLevelingChip extends StatelessWidget {
  const ProfileLevelingChip({
    super.key,
    required this.leveling,
    this.alignCenter = true,
    this.username,
  });

  final PublicProfileLeveling leveling;
  final String? username;

  /// false → CrossAxisAlignment.start (profil publik).
  final bool alignCenter;

  static String titleForCode(AppLocalizations l10n, String code) {
    return switch (code) {
      'peninjau' => l10n.levelingTitlePeninjau,
      'pencatat' => l10n.levelingTitlePencatat,
      'penyumbang' => l10n.levelingTitlePenyumbang,
      'pengumpul' => l10n.levelingTitlePengumpul,
      'penggiat' => l10n.levelingTitlePenggiat,
      'penjaga-jejak' => l10n.levelingTitlePenjagaJejak,
      'penghubung' => l10n.levelingTitlePenghubung,
      'pewaris' => l10n.levelingTitlePewaris,
      'penjaga-warisan' => l10n.levelingTitlePenjagaWarisan,
      'sesepuh' => l10n.levelingTitleSesepuh,
      'tetua' => l10n.levelingTitleTetua,
      'pengayom' => l10n.levelingTitlePengayom,
      'pelestari' => l10n.levelingTitlePelestari,
      'empu' => l10n.levelingTitleEmpu,
      'legenda' => l10n.levelingTitleLegenda,
      _ => code,
    };
  }

  /// Deskripsi kelompok gelar (3 level per kelompok); null bila kode tak dikenal.
  static String? groupDescriptionForCode(AppLocalizations l10n, String code) {
    return switch (code) {
      'peninjau' || 'pencatat' || 'penyumbang' => l10n.levelingGroupDescPemula,
      'pengumpul' ||
      'penggiat' ||
      'penjaga-jejak' => l10n.levelingGroupDescPenyumbang,
      'penghubung' ||
      'pewaris' ||
      'penjaga-warisan' => l10n.levelingGroupDescAndalan,
      'sesepuh' || 'tetua' || 'pengayom' => l10n.levelingGroupDescAhli,
      'pelestari' || 'empu' || 'legenda' => l10n.levelingGroupDescLegenda,
      _ => null,
    };
  }

  Future<void> _openSheet(BuildContext context) =>
      showProfileLevelingSheet(context, leveling: leveling, username: username);

  /// Ambang bawah level saat ini - mirror `LEVEL_THRESHOLDS` API.
  static int prevThreshold(int level) {
    const thresholds = [
      0,
      20,
      80,
      200,
      600,
      1400,
      2800,
      5000,
      8000,
      12000,
      18000,
      27000,
      40000,
      60000,
      90000,
    ];
    final idx = (level - 1).clamp(0, thresholds.length - 1);
    return thresholds[idx];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = appL10n(context);
    final theme = context.theme;
    final title = titleForCode(l10n, leveling.titleCode);
    final next = leveling.nextLevelPoints;
    final cross = alignCenter
        ? CrossAxisAlignment.center
        : CrossAxisAlignment.start;

    // Jangan IntrinsicWidth + width infinity - crash layout (constraints
    // infinite). Bar fixed 160; alignment Column yang menentukan kiri/tengah.
    return GestureDetector(
      onTap: () => _openSheet(context),
      behavior: HitTestBehavior.opaque,
      child: Column(
        crossAxisAlignment: cross,
        children: [
          // Streak di baris level (bukan pojok avatar) supaya tidak menutup
          // bingkai achievement profile_border.
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.levelingChipLabel(leveling.level, title),
                textAlign: alignCenter ? TextAlign.center : TextAlign.start,
                style: theme.typography.body.sm.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (leveling.streakDays > 0) ...[
                const Gap(8),
                Semantics(
                  label: l10n.levelingStreakDays(leveling.streakDays),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        FLucideIcons.flame,
                        size: 14,
                        color: theme.colors.destructive,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        '${leveling.streakDays}',
                        style: theme.typography.body.sm.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colors.destructive,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          if (next != null) ...[
            const Gap(6),
            SizedBox(
              width: 160,
              child: _LevelProgressBar(
                points: leveling.points,
                next: next,
                prevThreshold: prevThreshold(leveling.level),
              ),
            ),
            const Gap(2),
            Text(
              l10n.levelingProgress(leveling.points, next),
              textAlign: alignCenter ? TextAlign.center : TextAlign.start,
              style: theme.typography.body.sm.copyWith(
                color: theme.colors.mutedForeground,
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Perisai level + angka di tengah (cover profil).
class ProfileLevelStackBadge extends StatelessWidget {
  const ProfileLevelStackBadge({super.key, required this.level});

  final int level;

  static const double _shieldSize = 24;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final label = level > 99 ? '99+' : '$level';
    final twoDigits = label.length > 1;

    return SizedBox(
      width: _shieldSize,
      height: _shieldSize + 2,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Icon(
            FLucideIcons.shield,
            size: _shieldSize,
            color: theme.colors.primary,
          ),
          Positioned(
            top: 8,
            left: 0,
            right: 0,
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              style: theme.typography.body.xs.copyWith(
                fontSize: twoDigits ? 9 : 10,
                height: 1,
                fontWeight: FontWeight.w800,
                letterSpacing: twoDigits ? -0.3 : 0,
                color: theme.colors.foreground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Level + progress compact untuk app bar profil publik.
///
/// Bentuk: lingkaran level + bar progress (detail poin di sheet).
class ProfileLevelingAppBar extends StatelessWidget {
  const ProfileLevelingAppBar({
    super.key,
    required this.leveling,
    this.username,
    this.expandProgress = false,
    this.dense = false,
    this.showCircleBadge = true,
  });

  final PublicProfileLeveling leveling;
  final String? username;

  /// true = progress bar isi sisa lebar (app bar tanpa judul nama).
  final bool expandProgress;

  /// Band cover profil: lingkaran + bar lebih rapat.
  final bool dense;

  /// false = hanya progress bar (badge dipasang di luar, mis. sebelah medal).
  final bool showCircleBadge;

  @override
  Widget build(BuildContext context) {
    final l10n = appL10n(context);
    final next = leveling.nextLevelPoints;
    final title = ProfileLevelingChip.titleForCode(l10n, leveling.titleCode);

    final progressBar = next == null
        ? null
        : _LevelProgressBar(
            points: leveling.points,
            next: next,
            prevThreshold: ProfileLevelingChip.prevThreshold(leveling.level),
            height: dense ? 5 : 4,
          );

    return GestureDetector(
      onTap: () => showProfileLevelingSheet(
        context,
        leveling: leveling,
        username: username,
      ),
      behavior: HitTestBehavior.opaque,
      child: Semantics(
        button: true,
        label: l10n.levelingChipLabel(leveling.level, title),
        child: Row(
          mainAxisSize: expandProgress ? MainAxisSize.max : MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (showCircleBadge) ...[
              ProfileLevelStackBadge(level: leveling.level),
              if (progressBar != null) Gap(dense ? 4 : 6),
            ],
            if (progressBar != null)
              if (expandProgress)
                Expanded(child: progressBar)
              else
                SizedBox(width: 64, child: progressBar),
          ],
        ),
      ),
    );
  }
}

Future<void> showProfileLevelingSheet(
  BuildContext context, {
  required PublicProfileLeveling leveling,
  String? username,
}) async {
  final l10n = appL10n(context);
  final title = ProfileLevelingChip.titleForCode(l10n, leveling.titleCode);
  final groupDescription = ProfileLevelingChip.groupDescriptionForCode(
    l10n,
    leveling.titleCode,
  );
  final next = leveling.nextLevelPoints;
  final progressLabel = next == null
      ? l10n.levelingMaxReached
      : l10n.levelingProgress(leveling.points, next);

  // Latar eksplisit: Forui approximate Material tidak set
  // surfaceContainerLow, jadi default M3 sheet sering putih di dark mode.
  final theme = context.theme;
  await showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: theme.colors.background,
    builder: (sheetContext) {
      return Padding(
        padding: MediaQuery.viewInsetsOf(sheetContext),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.levelingSheetTitle(leveling.level, title),
                  style: theme.typography.body.lg.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (groupDescription != null) ...[
                  const Gap(4),
                  Text(groupDescription, style: theme.typography.body.sm),
                ],
                const Gap(8),
                Text(
                  progressLabel,
                  style: theme.typography.body.sm.copyWith(
                    color: theme.colors.mutedForeground,
                  ),
                ),
                if (next != null) ...[
                  const Gap(10),
                  _LevelProgressBar(
                    points: leveling.points,
                    next: next,
                    prevThreshold: ProfileLevelingChip.prevThreshold(
                      leveling.level,
                    ),
                  ),
                ],
                const Gap(12),
                Text(l10n.levelingSheetHint, style: theme.typography.body.sm),
                if (leveling.streakDays > 0) ...[
                  const Gap(8),
                  Text(
                    l10n.levelingStreakDays(leveling.streakDays),
                    style: theme.typography.body.sm.copyWith(
                      color: theme.colors.mutedForeground,
                    ),
                  ),
                  const Gap(4),
                  Text(
                    l10n.levelingStreakWindowHint,
                    style: theme.typography.body.sm.copyWith(
                      color: theme.colors.mutedForeground,
                    ),
                  ),
                ],
                const Gap(16),
                FButton(
                  onPress: () => Navigator.of(sheetContext).pop(),
                  child: Text(l10n.infoSheetUnderstood),
                ),
                if (username != null && username.trim().isNotEmpty) ...[
                  const Gap(8),
                  FButton(
                    variant: FButtonVariant.outline,
                    onPress: () {
                      Navigator.of(sheetContext).pop();
                      UserProfileRouter.openExpHistory(
                        context,
                        username.trim(),
                      );
                    },
                    child: Text(l10n.expHistoryViewAll),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _LevelProgressBar extends StatelessWidget {
  const _LevelProgressBar({
    required this.points,
    required this.next,
    required this.prevThreshold,
    this.height = 6,
  });

  final int points;
  final int next;
  final int prevThreshold;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final span = (next - prevThreshold).clamp(1, 1 << 30);
    final value = ((points - prevThreshold) / span).clamp(0.0, 1.0);
    // Lebar eksplisit wajib: SizedBox(height:) saja di Column stretch
    // bisa dapat lebar 0 / unbounded tergantung alignment induk.
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth.isFinite && constraints.maxWidth > 0
            ? constraints.maxWidth
            : 160.0;
        return ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: SizedBox(
            width: w,
            height: height,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(color: theme.colors.muted),
                FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: value,
                  child: ColoredBox(color: theme.colors.primary),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
